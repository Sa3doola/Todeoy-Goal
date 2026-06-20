//
//  LegacyChecklistImporterTests.swift
//  TodeoyTests
//
//  Verifies the one-time legacy `CheckLists.plist` migration: correct field mapping,
//  idempotency via the flag, fresh-install behavior, and corrupt-data handling.
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct LegacyChecklistImporterTests {

    // MARK: - Fixtures

    /// Legacy encoding mirrors — encode plists exactly as the old app did.
    private struct LegacyItem: Encodable {
        var text: String
        var checked: Bool
        var dueDate: Date
        var shouldRemind: Bool
        var itemID: Int
    }
    private struct LegacyList: Encodable {
        var name: String
        var items: [LegacyItem]
        var iconName: String
    }

    private func makeContext() throws -> ModelContext {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: config)
        return ModelContext(container)
    }

    private func makeDefaults() -> UserDefaults {
        // Isolated suite per test so the migration flag never leaks across tests.
        UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    }

    private func tempURL() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "CheckLists-\(UUID().uuidString).plist")
    }

    private func writeLegacyPlist(_ lists: [LegacyList], to url: URL) throws {
        let encoder = PropertyListEncoder()
        let data = try encoder.encode(lists)
        try data.write(to: url, options: .atomic)
    }

    // MARK: - Tests

    @Test("imports lists and items with correct field mapping and order")
    func importsAndMaps() throws {
        let context = try makeContext()
        let defaults = makeDefaults()
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }

        let due = Date(timeIntervalSince1970: 1_700_000_000)
        try writeLegacyPlist([
            LegacyList(name: "Groceries", items: [
                LegacyItem(text: "Milk", checked: true, dueDate: due, shouldRemind: false, itemID: 0),
                LegacyItem(text: "Eggs", checked: false, dueDate: due, shouldRemind: true, itemID: 1),
            ], iconName: "Shopping"),
            LegacyList(name: "Trip", items: [], iconName: "Trips"),
        ], to: url)

        let importer = LegacyChecklistImporter(context: context, plistURL: url, defaults: defaults)
        let count = try importer.importIfNeeded()
        #expect(count == 2)

        let lists = try context.fetch(
            FetchDescriptor<Checklist>(sortBy: [SortDescriptor(\.sortIndex)])
        )
        #expect(lists.map(\.name) == ["Groceries", "Trip"])
        #expect(lists.map(\.sortIndex) == [0, 1])
        #expect(lists[0].iconName == "Shopping")

        let groceries = lists[0]
        let items = (groceries.items ?? []).sorted { $0.sortIndex < $1.sortIndex }
        #expect(items.map(\.text) == ["Milk", "Eggs"])
        #expect(items.map(\.isChecked) == [true, false])
        #expect(items.map(\.shouldRemind) == [false, true])
        // Due date is kept only when the item asked to be reminded.
        #expect(items[0].dueDate == nil)
        #expect(items[1].dueDate == due)
        #expect((lists[1].items ?? []).isEmpty)
    }

    @Test("is idempotent — a second run imports nothing")
    func idempotent() throws {
        let context = try makeContext()
        let defaults = makeDefaults()
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }

        try writeLegacyPlist([
            LegacyList(name: "One", items: [], iconName: "Folder"),
        ], to: url)

        let importer = LegacyChecklistImporter(context: context, plistURL: url, defaults: defaults)
        #expect(try importer.importIfNeeded() == 1)
        #expect(try importer.importIfNeeded() == 0)

        let lists = try context.fetch(FetchDescriptor<Checklist>())
        #expect(lists.count == 1)
    }

    @Test("fresh install — no plist sets the flag and imports nothing")
    func freshInstall() throws {
        let context = try makeContext()
        let defaults = makeDefaults()
        let url = tempURL() // never written

        let importer = LegacyChecklistImporter(context: context, plistURL: url, defaults: defaults)
        #expect(try importer.importIfNeeded() == 0)
        #expect(defaults.bool(forKey: LegacyChecklistImporter.migrationKey) == true)
        #expect(try context.fetch(FetchDescriptor<Checklist>()).isEmpty)
    }

    @Test("corrupt plist throws and leaves the flag unset and the store empty")
    func corruptData() throws {
        let context = try makeContext()
        let defaults = makeDefaults()
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try Data("not a plist".utf8).write(to: url)

        let importer = LegacyChecklistImporter(context: context, plistURL: url, defaults: defaults)
        #expect(throws: (any Error).self) {
            try importer.importIfNeeded()
        }
        #expect(defaults.bool(forKey: LegacyChecklistImporter.migrationKey) == false)
        #expect(try context.fetch(FetchDescriptor<Checklist>()).isEmpty)
    }
}
