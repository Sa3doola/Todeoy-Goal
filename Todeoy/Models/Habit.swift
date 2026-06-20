//
//  Habit.swift
//  Todeoy
//
//  A trackable daily habit — either one of the five daily prayers or a personal
//  habit (English practice, programming, gym, etc.). Completion history is kept as
//  per-day `HabitEntry` records.
//

import Foundation
import SwiftData

/// The category a habit belongs to. String-raw so it persists CloudKit-safely.
enum HabitKind: String, Codable, CaseIterable, Sendable {
    case prayer
    case personal
}

@Model
final class Habit {
    var id: UUID = UUID()
    var name: String = ""
    var iconName: String = "checkmark.circle"
    /// Optional design-system color token name; `nil` uses the default accent.
    var colorName: String?
    var kind: HabitKind = HabitKind.personal
    var createdAt: Date = Date.now
    /// Display order within the list of habits.
    var sortIndex: Int = 0

    /// Per-day completion records. Optional (CloudKit requirement); deleting a habit
    /// cascades to its entries.
    @Relationship(deleteRule: .cascade, inverse: \HabitEntry.habit)
    var entries: [HabitEntry]?

    init(
        id: UUID = UUID(),
        name: String = "",
        iconName: String = "checkmark.circle",
        colorName: String? = nil,
        kind: HabitKind = .personal,
        createdAt: Date = .now,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorName = colorName
        self.kind = kind
        self.createdAt = createdAt
        self.sortIndex = sortIndex
    }

    /// Dates on which this habit was completed. The single bridge from the SwiftData
    /// relationship to the plain `[Date]` consumed by the pure domain logic.
    var completedDates: [Date] {
        (entries ?? []).filter(\.isCompleted).map(\.date)
    }
}
