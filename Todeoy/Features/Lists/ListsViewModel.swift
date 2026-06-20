//
//  ListsViewModel.swift
//  Todeoy
//
//  Drives the all-checklists screen: loads checklists, derives each one's subtitle,
//  and deletes (cancelling any pending item reminders first).
//

import Foundation
import Observation

@Observable
@MainActor
final class ListsViewModel {
    private let repository: any ChecklistRepository
    private let notifications: any NotificationScheduler

    private(set) var checklists: [Checklist] = []

    init(repository: any ChecklistRepository, notifications: any NotificationScheduler) {
        self.repository = repository
        self.notifications = notifications
    }

    func load() {
        do {
            checklists = try repository.checklists()
        } catch {
            print("ListsViewModel: failed to load checklists: \(error)")
        }
    }

    /// Subtitle for a checklist row: "No Items", "All Done", or "N Remaining".
    func subtitle(for checklist: Checklist) -> String {
        let items = checklist.items ?? []
        guard !items.isEmpty else { return "No Items" }
        let remaining = ChecklistProgress.remaining(checkedStates: items.map(\.isChecked))
        return remaining == 0 ? "All Done" : "\(remaining) Remaining"
    }

    func delete(_ checklist: Checklist) {
        for item in checklist.items ?? [] {
            notifications.cancel(id: item.id)
        }
        do {
            try repository.delete(checklist)
            load()
        } catch {
            print("ListsViewModel: failed to delete checklist: \(error)")
        }
    }

    func delete(at offsets: IndexSet) {
        for index in offsets {
            guard checklists.indices.contains(index) else { continue }
            delete(checklists[index])
        }
    }
}
