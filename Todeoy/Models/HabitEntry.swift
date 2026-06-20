//
//  HabitEntry.swift
//  Todeoy
//
//  A per-day completion record for a habit. The repository normalizes `date` to the
//  start of the day, so there is at most one entry per habit per calendar day.
//  Streak and history logic (Domain layer) is built on these records.
//

import Foundation
import SwiftData

@Model
final class HabitEntry {
    var id: UUID = UUID()
    /// The day this record represents (normalized to start-of-day by the repository).
    var date: Date = Date.now
    var isCompleted: Bool = true

    /// The owning habit. Optional (CloudKit requirement); inverse of `Habit.entries`.
    var habit: Habit?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        isCompleted: Bool = true
    ) {
        self.id = id
        self.date = date
        self.isCompleted = isCompleted
    }
}
