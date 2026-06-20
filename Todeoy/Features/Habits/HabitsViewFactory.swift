//
//  HabitsViewFactory.swift
//  Todeoy
//
//  Builds Habits-feature destination views from routes, injecting repositories.
//  View construction lives next to the feature; the top-level `ViewFactory` stays
//  UI-free aside from delegation.
//

import SwiftUI

enum HabitsViewFactory {

    /// Maps a `HabitsRoute` to its destination view.
    @MainActor
    @ViewBuilder
    static func view(for route: HabitsRoute, dependencies: AppDependencies) -> some View {
        switch route {
        case .detail(let id):
            HabitDetailView(
                viewModel: HabitDetailViewModel(repository: dependencies.habits, habitID: id)
            )
        }
    }
}
