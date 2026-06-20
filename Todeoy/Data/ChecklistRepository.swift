//
//  ChecklistRepository.swift
//  Todeoy
//
//  Repository abstraction over checklist persistence. View models depend on the
//  protocol, never on `ModelContext` directly, so the domain stays testable with
//  in-memory fakes.
//

import Foundation
import SwiftData

@MainActor
protocol ChecklistRepository {
    /// All checklists, ordered by `sortIndex` then name.
    func checklists() throws -> [Checklist]
    /// The checklist with the given stable id, if it exists.
    func checklist(with id: UUID) throws -> Checklist?
    /// The item with the given stable id, if it exists.
    func item(with id: UUID) throws -> ChecklistItem?
    /// Create and persist a checklist, appended after existing ones.
    @discardableResult
    func createChecklist(name: String, iconName: String) throws -> Checklist
    /// Delete a checklist (cascades to its items).
    func delete(_ checklist: Checklist) throws
    /// Create and persist an item appended to the given checklist.
    @discardableResult
    func addItem(to checklist: Checklist, text: String, dueDate: Date?, shouldRemind: Bool) throws -> ChecklistItem
    /// Delete a single item.
    func delete(_ item: ChecklistItem) throws
    /// Persist pending changes.
    func save() throws
}

@MainActor
final class SwiftDataChecklistRepository: ChecklistRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func checklists() throws -> [Checklist] {
        let descriptor = FetchDescriptor<Checklist>(
            sortBy: [
                SortDescriptor(\.sortIndex),
                SortDescriptor(\.name),
            ]
        )
        return try context.fetch(descriptor)
    }

    func checklist(with id: UUID) throws -> Checklist? {
        var descriptor = FetchDescriptor<Checklist>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func item(with id: UUID) throws -> ChecklistItem? {
        var descriptor = FetchDescriptor<ChecklistItem>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    @discardableResult
    func createChecklist(name: String, iconName: String) throws -> Checklist {
        let nextIndex = try checklists().count
        let checklist = Checklist(name: name, iconName: iconName, sortIndex: nextIndex)
        context.insert(checklist)
        try context.save()
        return checklist
    }

    func delete(_ checklist: Checklist) throws {
        context.delete(checklist)
        try context.save()
    }

    @discardableResult
    func addItem(to checklist: Checklist, text: String, dueDate: Date?, shouldRemind: Bool) throws -> ChecklistItem {
        let nextIndex = (checklist.items ?? []).count
        let item = ChecklistItem(
            text: text,
            dueDate: dueDate,
            shouldRemind: shouldRemind,
            sortIndex: nextIndex
        )
        item.checklist = checklist
        context.insert(item)
        try context.save()
        return item
    }

    func delete(_ item: ChecklistItem) throws {
        context.delete(item)
        try context.save()
    }

    func save() throws {
        try context.save()
    }
}
