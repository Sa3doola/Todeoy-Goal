//
//  HabitDetailViewModel.swift
//  Todeoy
//
//  Drives the habit detail screen: loads the habit and exposes its derived insight
//  state (today's status, current streak, 7-day history) via the pure domain logic.
//

import Foundation
import Observation

@Observable
@MainActor
final class HabitDetailViewModel {
    private let repository: any HabitRepository
    private let habitID: UUID
    private let today: Date

    private(set) var habit: Habit?

    init(repository: any HabitRepository, habitID: UUID, today: Date = .now) {
        self.repository = repository
        self.habitID = habitID
        self.today = today
    }

    func load() {
        habit = try? repository.habit(with: habitID)
    }

    var name: String { habit?.name ?? "" }
    var kind: HabitKind? { habit?.kind }

    var isCompletedToday: Bool {
        weekSummary.last?.isCompleted ?? false
    }

    var currentStreak: Int {
        StreakCalculator.currentStreak(completedDays: habit?.completedDates ?? [], today: today)
    }

    var weekSummary: [DayCompletion] {
        WeekSummary.last7Days(completedDays: habit?.completedDates ?? [], today: today)
    }
}
