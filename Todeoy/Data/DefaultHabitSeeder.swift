//
//  DefaultHabitSeeder.swift
//  Todeoy
//
//  Seeds the default habit set on first run: the five daily prayers plus a starter
//  set of personal habits. Guarded by a flag so it never runs twice. Seeded habits
//  are ordinary records — the user can edit, reorder, or delete them later.
//

import Foundation
import SwiftData

@MainActor
struct DefaultHabitSeeder {
    let context: ModelContext
    /// Store for the seed flag (`.standard` in production, an isolated suite in tests).
    let defaults: UserDefaults

    /// Versioned so a future revision could intentionally seed again.
    static let seedKey = "didSeedDefaultHabits_v1"

    /// A habit to seed: display name, SF Symbol, and category.
    struct Spec {
        let name: String
        let iconName: String
        let kind: HabitKind
    }

    /// The default habits, in display order. Reused by previews.
    static let defaultHabits: [Spec] = [
        Spec(name: "Fajr", iconName: "sunrise", kind: .prayer),
        Spec(name: "Dhuhr", iconName: "sun.max", kind: .prayer),
        Spec(name: "Asr", iconName: "sun.min", kind: .prayer),
        Spec(name: "Maghrib", iconName: "sunset", kind: .prayer),
        Spec(name: "Isha", iconName: "moon.stars", kind: .prayer),
        Spec(name: "English", iconName: "character.book.closed", kind: .personal),
        Spec(name: "Programming", iconName: "chevron.left.forwardslash.chevron.right", kind: .personal),
        Spec(name: "Gym", iconName: "dumbbell", kind: .personal),
        Spec(name: "Healthy eating", iconName: "carrot", kind: .personal),
    ]

    /// Inserts the default habits if seeding hasn't happened yet.
    /// - Returns: the number of habits seeded (0 if already done).
    @discardableResult
    func seedIfNeeded() throws -> Int {
        guard !defaults.bool(forKey: Self.seedKey) else { return 0 }

        for (index, spec) in Self.defaultHabits.enumerated() {
            let habit = Habit(
                name: spec.name,
                iconName: spec.iconName,
                kind: spec.kind,
                sortIndex: index
            )
            context.insert(habit)
        }

        try context.save()
        defaults.set(true, forKey: Self.seedKey)
        return Self.defaultHabits.count
    }
}
