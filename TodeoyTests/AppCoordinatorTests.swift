//
//  AppCoordinatorTests.swift
//  TodeoyTests
//
//  Verifies the coordinator's navigation intents mutate its state correctly,
//  without involving any SwiftUI views.
//

import Testing
@testable import Todeoy

@MainActor
struct AppCoordinatorTests {

    @Test("push appends a route to the path")
    func pushAppends() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        #expect(coordinator.path == [.today(.detail)])
    }

    @Test("ergonomic push wraps a feature route")
    func ergonomicPushWraps() {
        let coordinator = AppCoordinator()
        coordinator.push(TodayRoute.detail)
        #expect(coordinator.path == [.today(.detail)])
    }

    @Test("push accumulates routes in order")
    func pushAccumulates() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        coordinator.push(.today(.detail))
        #expect(coordinator.path.count == 2)
    }

    @Test("pop removes the last route")
    func popRemovesLast() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        coordinator.push(.today(.detail))
        coordinator.pop()
        #expect(coordinator.path.count == 1)
    }

    @Test("pop on an empty path is a safe no-op")
    func popOnEmptyIsSafe() {
        let coordinator = AppCoordinator()
        coordinator.pop()
        #expect(coordinator.path.isEmpty)
    }

    @Test("popToRoot clears the path")
    func popToRootClears() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        coordinator.push(.today(.detail))
        coordinator.popToRoot()
        #expect(coordinator.path.isEmpty)
    }

    @Test("changing section pops the detail to root")
    func sectionChangeClearsPath() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        coordinator.selectedSection = .habits
        #expect(coordinator.path.isEmpty)
    }

    @Test("selecting the same section keeps the path")
    func sameSectionKeepsPath() {
        let coordinator = AppCoordinator()
        coordinator.push(.today(.detail))
        coordinator.selectedSection = .today
        #expect(coordinator.path.count == 1)
    }

    @Test("dismiss clears the presented sheet")
    func dismissClearsSheet() {
        let coordinator = AppCoordinator()
        coordinator.dismiss()
        #expect(coordinator.presentedSheet == nil)
    }
}
