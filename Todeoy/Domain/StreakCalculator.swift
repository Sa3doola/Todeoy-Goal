//
//  StreakCalculator.swift
//  Todeoy
//
//  Pure domain logic for habit streaks. Operates on plain dates only — no SwiftUI,
//  no SwiftData — so it stays exhaustively testable and free of the persistence layer.
//

import Foundation

enum StreakCalculator {

    /// The current streak: the number of consecutive completed days ending at today.
    ///
    /// Grace for today: if today is already completed it is included; if today is not
    /// yet completed, the streak is the run ending *yesterday* (an in-progress day does
    /// not break the streak). A gap stops the count. Multiple timestamps on the same day
    /// collapse to a single day.
    ///
    /// - Parameters:
    ///   - completedDays: dates on which the habit was completed (any time of day).
    ///   - today: the reference "today".
    ///   - calendar: calendar used to normalize days.
    static func currentStreak(
        completedDays: some Sequence<Date>,
        today: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        let completed = Set(completedDays.map { calendar.startOfDay(for: $0) })
        guard !completed.isEmpty else { return 0 }

        var day = calendar.startOfDay(for: today)

        // If today isn't done yet, start counting from yesterday.
        if !completed.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else {
                return 0
            }
            day = yesterday
        }

        var streak = 0
        while completed.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else {
                break
            }
            day = previous
        }
        return streak
    }
}
