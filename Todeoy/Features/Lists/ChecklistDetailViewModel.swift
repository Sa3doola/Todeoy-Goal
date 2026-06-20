//
//  ChecklistDetailViewModel.swift
//  Todeoy
//
//  Drives a single checklist's items: load, toggle complete (cancelling or
//  rescheduling the reminder), and delete (cancelling the reminder).
//

import Foundation
import Observation

@Observable
@MainActor
final class ChecklistDetailViewModel {
    private let repository: any ChecklistRepository
    private let notifications: any NotificationScheduler
    private let checklistID: UUID

    private(set) var checklist: Checklist?

    init(
        repository: any ChecklistRepository,
        notifications: any NotificationScheduler,
        checklistID: UUID
    ) {
        self.repository = repository
        self.notifications = notifications
        self.checklistID = checklistID
    }

    var title: String { checklist?.name ?? "" }

    /// Items in display order.
    var items: [ChecklistItem] {
        (checklist?.items ?? []).sorted { $0.sortIndex < $1.sortIndex }
    }

    func load() {
        checklist = try? repository.checklist(with: checklistID)
    }

    /// Toggle an item's completion. A completed item has no pending reminder; an
    /// un-completed item with a future reminder is rescheduled.
    func toggle(_ item: ChecklistItem) {
        item.isChecked.toggle()
        if item.isChecked {
            notifications.cancel(id: item.id)
        } else if ReminderRule.shouldSchedule(shouldRemind: item.shouldRemind, dueDate: item.dueDate),
                  let dueDate = item.dueDate {
            notifications.schedule(id: item.id, title: "Reminder", body: item.text, at: dueDate)
        }
        save()
    }

    func delete(_ item: ChecklistItem) {
        notifications.cancel(id: item.id)
        do {
            try repository.delete(item)
            load()
        } catch {
            print("ChecklistDetailViewModel: failed to delete item: \(error)")
        }
    }

    func delete(at offsets: IndexSet) {
        let current = items
        for index in offsets where current.indices.contains(index) {
            delete(current[index])
        }
    }

    private func save() {
        do {
            try repository.save()
        } catch {
            print("ChecklistDetailViewModel: failed to save: \(error)")
        }
    }
}
