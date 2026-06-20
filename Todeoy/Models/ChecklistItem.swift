//
//  ChecklistItem.swift
//  Todeoy
//
//  A single item within a checklist, with an optional due date and reminder flag.
//  The modern SwiftData replacement for the legacy `CheckListItem` class.
//

import Foundation
import SwiftData

@Model
final class ChecklistItem {
    /// Stable identity (replaces the legacy monotonic integer `itemID`).
    var id: UUID = UUID()
    var text: String = ""
    var isChecked: Bool = false
    /// Optional — an item need not have a due date.
    var dueDate: Date?
    var shouldRemind: Bool = false
    /// Display order within the owning checklist.
    var sortIndex: Int = 0

    /// The checklist this item belongs to. Optional (CloudKit requirement); this is
    /// the inverse of `Checklist.items`.
    var checklist: Checklist?

    init(
        id: UUID = UUID(),
        text: String = "",
        isChecked: Bool = false,
        dueDate: Date? = nil,
        shouldRemind: Bool = false,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.text = text
        self.isChecked = isChecked
        self.dueDate = dueDate
        self.shouldRemind = shouldRemind
        self.sortIndex = sortIndex
    }
}
