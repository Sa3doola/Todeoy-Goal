//
//  ChecklistProgress.swift
//  Todeoy
//
//  Pure progress math for checklists — the modern replacement for the legacy
//  `countUnchekedItems`. No SwiftUI/SwiftData.
//

enum ChecklistProgress {

    /// The number of unchecked items given each item's checked state.
    static func remaining(checkedStates: some Sequence<Bool>) -> Int {
        checkedStates.reduce(0) { count, isChecked in count + (isChecked ? 0 : 1) }
    }
}
