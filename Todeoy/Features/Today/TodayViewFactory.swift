//
//  TodayViewFactory.swift
//  Todeoy
//
//  Builds the Today screen and its view model, injecting the habit repository from
//  the app dependencies. Keeps the top-level `ViewFactory` and the coordinator UI-free.
//

import SwiftUI

enum TodayViewFactory {

    /// The Today section's home screen (the detail stack's root for `.today`).
    @MainActor
    static func rootView(dependencies: AppDependencies) -> some View {
        TodayView(viewModel: TodayViewModel(repository: dependencies.habits))
    }

    /// Maps a `TodayRoute` to its destination view. Today has no dedicated pushed
    /// screens yet (navigation from Today targets `HabitsRoute`), so its placeholder
    /// detail route renders the Today home.
    @MainActor
    @ViewBuilder
    static func view(for route: TodayRoute, dependencies: AppDependencies) -> some View {
        switch route {
        case .detail:
            rootView(dependencies: dependencies)
        }
    }
}
