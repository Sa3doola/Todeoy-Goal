//
//  ListsViewModelTests.swift
//  TodeoyTests
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct ListsViewModelTests {

    private func makeRepo() throws -> SwiftDataChecklistRepository {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: schema, configurations: config))
        return SwiftDataChecklistRepository(context: context)
    }

    @Test("load returns persisted checklists")
    func loads() throws {
        let repo = try makeRepo()
        try repo.createChecklist(name: "A", iconName: "Folder")
        try repo.createChecklist(name: "B", iconName: "Folder")

        let vm = ListsViewModel(repository: repo, notifications: SpyNotificationScheduler())
        vm.load()
        #expect(vm.checklists.count == 2)
    }

    @Test("subtitle reflects remaining items")
    func subtitle() throws {
        let repo = try makeRepo()
        let vm = ListsViewModel(repository: repo, notifications: SpyNotificationScheduler())

        let empty = try repo.createChecklist(name: "Empty", iconName: "Folder")
        #expect(vm.subtitle(for: empty) == "No Items")

        let list = try repo.createChecklist(name: "Mixed", iconName: "Folder")
        let a = try repo.addItem(to: list, text: "a", dueDate: nil, shouldRemind: false)
        _ = try repo.addItem(to: list, text: "b", dueDate: nil, shouldRemind: false)
        #expect(vm.subtitle(for: list) == "2 Remaining")

        a.isChecked = true
        try repo.save()
        #expect(vm.subtitle(for: list) == "1 Remaining")
    }

    @Test("deleting a checklist cancels its items' notifications")
    func deleteCancelsItemNotifications() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let list = try repo.createChecklist(name: "L", iconName: "Folder")
        let a = try repo.addItem(to: list, text: "a", dueDate: .now.addingTimeInterval(3600), shouldRemind: true)
        let b = try repo.addItem(to: list, text: "b", dueDate: .now.addingTimeInterval(7200), shouldRemind: true)

        let vm = ListsViewModel(repository: repo, notifications: spy)
        vm.load()
        vm.delete(list)

        #expect(spy.cancelledIDs.contains(a.id))
        #expect(spy.cancelledIDs.contains(b.id))
        #expect(try repo.checklists().isEmpty)
    }
}
