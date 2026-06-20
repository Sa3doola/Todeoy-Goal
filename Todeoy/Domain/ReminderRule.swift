//
//  ReminderRule.swift
//  Todeoy
//
//  Pure rule deciding whether a checklist item's reminder should be scheduled.
//  No SwiftUI/SwiftData/UserNotifications — just the decision.
//

import Foundation

enum ReminderRule {

    /// Whether a local notification should be scheduled for an item: the reminder
    /// must be enabled and the due date must exist and be in the future.
    static func shouldSchedule(shouldRemind: Bool, dueDate: Date?, now: Date = .now) -> Bool {
        guard shouldRemind, let dueDate else { return false }
        return dueDate > now
    }
}
