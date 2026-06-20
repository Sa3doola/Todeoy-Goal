//
//  WeekSummary.swift
//  Todeoy
//
//  Pure domain logic for a habit's recent completion history. No SwiftUI/SwiftData.
//

import Foundation

/// Whether a habit was completed on a particular day.
struct DayCompletion: Equatable, Identifiable {
    let date: Date
    let isCompleted: Bool

    var id: Date { date }
}

enum WeekSummary {

    /// The last seven days' completion, ordered oldest → newest (today is last).
    ///
    /// Each day is flagged by membership in the normalized completed-day set, so
    /// multiple timestamps on one day collapse to a single completed day and dates
    /// outside the window are ignored.
    static func last7Days(
        completedDays: some Sequence<Date>,
        today: Date = .now,
        calendar: Calendar = .current
    ) -> [DayCompletion] {
        let completed = Set(completedDays.map { calendar.startOfDay(for: $0) })
        let startOfToday = calendar.startOfDay(for: today)

        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: startOfToday) else {
                return nil
            }
            return DayCompletion(date: day, isCompleted: completed.contains(day))
        }
    }
}
