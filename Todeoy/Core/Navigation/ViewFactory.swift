//
//  ViewFactory.swift
//  Todeoy
//
//  Maps navigation values to destination views. Switches on the `AppRoute` wrapper
//  and delegates to each feature's own factory, and maps a `Section` to its detail
//  stack's root view. This is the only place that turns routes into SwiftUI.
//

import SwiftUI

enum ViewFactory {

    /// Destination for a pushed route on the detail stack.
    @MainActor
    @ViewBuilder
    static func view(for route: AppRoute, dependencies: AppDependencies) -> some View {
        switch route {
        case .today(let todayRoute):
            TodayViewFactory.view(for: todayRoute, dependencies: dependencies)
        case .habits(let habitsRoute):
            HabitsViewFactory.view(for: habitsRoute, dependencies: dependencies)
        case .lists(let listsRoute):
            ListsViewFactory.view(for: listsRoute, dependencies: dependencies)
        }
    }

    /// Destination for a presented sheet.
    @MainActor
    @ViewBuilder
    static func sheetView(for sheet: AppSheet, dependencies: AppDependencies) -> some View {
        switch sheet {
        case .lists(let listsSheet):
            ListsViewFactory.sheetView(for: listsSheet, dependencies: dependencies)
        }
    }

    /// The root detail view for a sidebar section (shown when the path is empty).
    @MainActor
    @ViewBuilder
    static func rootView(for section: Section, dependencies: AppDependencies) -> some View {
        switch section {
        case .today:
            TodayViewFactory.rootView(dependencies: dependencies)
        case .habits:
            placeholder(section)
        case .lists:
            ListsViewFactory.rootView(dependencies: dependencies)
        case .stats:
            placeholder(section)
        }
    }

    /// Temporary landing view for sections whose features are not built yet.
    @MainActor
    @ViewBuilder
    private static func placeholder(_ section: Section) -> some View {
        ContentUnavailableView {
            Label(section.title, systemImage: section.systemImage)
        } description: {
            Text("Coming soon.")
        }
        .navigationTitle(section.title)
        .background(Color.appBackground)
    }
}
