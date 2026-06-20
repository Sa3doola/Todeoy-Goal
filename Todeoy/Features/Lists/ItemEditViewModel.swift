//
//  ItemEditViewModel.swift
//  Todeoy
//
//  Drives the add/edit-item sheet: text, optional due date, and reminder toggle.
//  On save it creates or updates the item and (re)schedules or cancels its local
//  notification via the pure `ReminderRule` plus the scheduler.
//

import Foundation
import Observation

@Observable
@MainActor
final class ItemEditViewModel {
    enum Mode {
        case add(checklistID: UUID)
        case edit(itemID: UUID)
    }

    private let repository: any ChecklistRepository
    private let notifications: any NotificationScheduler
    private let mode: Mode

    var text: String = ""
    var shouldRemind: Bool = false
    var dueDate: Date = Date.now.addingTimeInterval(3600)

    private var editingItem: ChecklistItem?

    init(
        repository: any ChecklistRepository,
        notifications: any NotificationScheduler,
        mode: Mode
    ) {
        self.repository = repository
        self.notifications = notifications
        self.mode = mode
    }

    var title: String {
        switch mode {
        case .add: "Add Item"
        case .edit: "Edit Item"
        }
    }

    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func load() {
        guard case .edit(let id) = mode, let item = try? repository.item(with: id) else {
            return
        }
        editingItem = item
        text = item.text
        shouldRemind = item.shouldRemind
        if let due = item.dueDate {
            dueDate = due
        }
    }

    /// Request notification authorization when the reminder is switched on.
    func reminderToggled() async {
        guard shouldRemind else { return }
        await notifications.requestAuthorization()
    }

    /// Persist the item and reconcile its notification. Returns whether it succeeded.
    @discardableResult
    func save() -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        let finalDueDate: Date? = shouldRemind ? dueDate : nil

        do {
            let item: ChecklistItem
            if let editing = editingItem {
                editing.text = trimmed
                editing.shouldRemind = shouldRemind
                editing.dueDate = finalDueDate
                try repository.save()
                item = editing
            } else {
                guard case .add(let checklistID) = mode,
                      let checklist = try repository.checklist(with: checklistID) else {
                    return false
                }
                item = try repository.addItem(
                    to: checklist,
                    text: trimmed,
                    dueDate: finalDueDate,
                    shouldRemind: shouldRemind
                )
            }

            reconcileNotification(for: item)
            return true
        } catch {
            print("ItemEditViewModel: failed to save item: \(error)")
            return false
        }
    }

    private func reconcileNotification(for item: ChecklistItem) {
        notifications.cancel(id: item.id)
        if ReminderRule.shouldSchedule(shouldRemind: item.shouldRemind, dueDate: item.dueDate),
           let dueDate = item.dueDate {
            notifications.schedule(id: item.id, title: "Reminder", body: item.text, at: dueDate)
        }
    }
}
