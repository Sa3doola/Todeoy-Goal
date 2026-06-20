//
//  TodayViewModel.swift
//  Todeoy
//
//  Drives the Today screen: loads the habit set, tracks which habits are completed
//  today, and exposes overall progress. All persistence goes through the repository
//  protocol; the view holds no business logic.
//

import Foundation
import Observation

@Observable
@MainActor
final class TodayViewModel {
    private let repository: any HabitRepository
    /// The day this screen represents. Injectable for testing/previews.
    private let today: Date

    /// The habits to check off today, in display order.
    private(set) var habits: [Habit] = []
    /// IDs of habits completed today. Mirrored into view-model state so the view
    /// re-renders on toggle and `progress` stays a pure computed value.
    private(set) var completedHabitIDs: Set<UUID> = []

    init(repository: any HabitRepository, today: Date = .now) {
        self.repository = repository
        self.today = today
    }

    // MARK: - Derived state

    var completedCount: Int { completedHabitIDs.count }
    var totalCount: Int { habits.count }

    /// Overall completion for today, 0...1.
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    func isCompleted(_ habit: Habit) -> Bool {
        completedHabitIDs.contains(habit.id)
    }

    /// Habits of a given kind, preserving display order.
    func habits(ofKind kind: HabitKind) -> [Habit] {
        habits.filter { $0.kind == kind }
    }

    /// Current streak for a habit, ending today.
    func streak(for habit: Habit) -> Int {
        StreakCalculator.currentStreak(completedDays: habit.completedDates, today: today)
    }

    // MARK: - Intents

    /// Load habits and today's completion state.
    func load() {
        do {
            habits = try repository.habits()
            recomputeCompletion()
        } catch {
            print("TodayViewModel: failed to load habits: \(error)")
        }
    }

    /// Toggle today's completion for a habit and update derived state.
    func toggle(_ habit: Habit) {
        let nowCompleted = isCompleted(habit)
        do {
            try repository.setCompletion(!nowCompleted, for: habit, on: today)
            if nowCompleted {
                completedHabitIDs.remove(habit.id)
            } else {
                completedHabitIDs.insert(habit.id)
            }
        } catch {
            print("TodayViewModel: failed to toggle habit \(habit.id): \(error)")
        }
    }

    // MARK: - Helpers

    private func recomputeCompletion() {
        var ids: Set<UUID> = []
        for habit in habits {
            if let entry = try? repository.entry(for: habit, on: today), entry.isCompleted {
                ids.insert(habit.id)
            }
        }
        completedHabitIDs = ids
    }
}
