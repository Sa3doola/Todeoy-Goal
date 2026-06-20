//
//  AppRoute.swift
//  Todeoy
//
//  The single route type carried by the detail `NavigationStack`'s typed path.
//  It composes the per-feature route enums so one stack can hold multiple
//  feature route types while staying strongly typed. Free of SwiftUI.
//

import Foundation

/// Wrapper enum that composes every feature's route. `AppCoordinator.path` is a
/// `[AppRoute]`, and a single `.navigationDestination(for: AppRoute.self)` routes
/// all of them through `ViewFactory`.
///
/// `HabitsRoute` and `ListsRoute` cases are added in their own prompts.
enum AppRoute: Hashable {
    case today(TodayRoute)
    case habits(HabitsRoute)
    case lists(ListsRoute)
}
