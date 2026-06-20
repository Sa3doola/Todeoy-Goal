//
//  Section.swift
//  Todeoy
//
//  The top-level sidebar destinations. Each `Section` is a sidebar row in the
//  `NavigationSplitView` and the root of its own detail stack.
//

import SwiftUI

/// A sidebar section. Selecting one resets the detail navigation stack to its root.
enum Section: String, CaseIterable, Identifiable, Hashable {
    case today
    case habits
    case lists
    case stats

    var id: String { rawValue }

    /// User-facing title for the sidebar row.
    var title: LocalizedStringKey {
        switch self {
        case .today: "Today"
        case .habits: "Habits"
        case .lists: "Lists"
        case .stats: "Stats"
        }
    }

    /// SF Symbol shown alongside the title.
    var systemImage: String {
        switch self {
        case .today: "sun.max"
        case .habits: "checkmark.circle"
        case .lists: "list.bullet"
        case .stats: "chart.bar"
        }
    }
}
