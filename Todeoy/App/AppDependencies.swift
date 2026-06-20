//
//  AppDependencies.swift
//  Todeoy
//
//  The dependency container assembled by the composition root and injected into the
//  environment. Holds the app's repositories behind their protocols; feature view
//  models receive these via their initializers (built by the per-feature factories).
//

import Observation
import SwiftData

@Observable
@MainActor
final class AppDependencies {
    let checklists: any ChecklistRepository
    let habits: any HabitRepository
    let notifications: any NotificationScheduler

    /// Builds repositories backed by the container's main context.
    init(container: ModelContainer) {
        let context = container.mainContext
        checklists = SwiftDataChecklistRepository(context: context)
        habits = SwiftDataHabitRepository(context: context)
        notifications = UserNotificationScheduler()
    }

    /// Inject already-constructed dependencies (useful for previews and tests).
    init(
        checklists: any ChecklistRepository,
        habits: any HabitRepository,
        notifications: any NotificationScheduler
    ) {
        self.checklists = checklists
        self.habits = habits
        self.notifications = notifications
    }
}
