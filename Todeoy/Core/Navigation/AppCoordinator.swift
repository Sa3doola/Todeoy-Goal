//
//  AppCoordinator.swift
//  Todeoy
//
//  Owns all navigation state for the app: the selected sidebar section, the typed
//  detail path, and the presented sheet. Views call intents on this type; they
//  never construct destinations or mutate the path directly. Contains no View code,
//  so it is fully unit-testable.
//

import Observation

@Observable
@MainActor
final class AppCoordinator {

    /// The selected sidebar section. Changing it pops the detail stack to root so
    /// each section starts at its own home screen.
    var selectedSection: Section = .today {
        didSet {
            if oldValue != selectedSection {
                path.removeAll()
            }
        }
    }

    /// The typed detail navigation path. Bound to the detail `NavigationStack`.
    var path: [AppRoute] = []

    /// The currently presented sheet, if any.
    var presentedSheet: AppSheet?

    init() {}

    // MARK: - Stack intents

    /// Push a route onto the detail stack.
    func push(_ route: AppRoute) {
        path.append(route)
    }

    /// Pop the top route. Safe no-op when the stack is already at its root.
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    /// Pop every route, returning the detail stack to its root.
    func popToRoot() {
        path.removeAll()
    }

    // MARK: - Sheet intents

    /// Present a sheet.
    func present(_ sheet: AppSheet) {
        presentedSheet = sheet
    }

    /// Dismiss any presented sheet.
    func dismiss() {
        presentedSheet = nil
    }

    // MARK: - Ergonomic feature overloads

    /// Push a Today route without spelling out the `AppRoute` wrapper at the call site.
    func push(_ route: TodayRoute) {
        push(.today(route))
    }

    /// Push a Habits route without spelling out the `AppRoute` wrapper at the call site.
    func push(_ route: HabitsRoute) {
        push(.habits(route))
    }

    /// Push a Lists route without spelling out the `AppRoute` wrapper at the call site.
    func push(_ route: ListsRoute) {
        push(.lists(route))
    }

    /// Present a Lists sheet without spelling out the `AppSheet` wrapper at the call site.
    func present(_ sheet: ListsSheet) {
        present(.lists(sheet))
    }
}
