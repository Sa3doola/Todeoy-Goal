//
//  DefaultHabitSeederTests.swift
//  TodeoyTests
//
//  Verifies the first-run default habit seeding: correct set/order/kinds and
//  idempotency via the flag.
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct DefaultHabitSeederTests {

    private func makeContext() throws -> ModelContext {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: schema, configurations: config))
    }

    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "test.\(UUID().uuidString)")!
    }

    private func sortedHabits(_ context: ModelContext) throws -> [Habit] {
        try context.fetch(FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortIndex)]))
    }

    @Test("seeds the full default set with expected order and kinds")
    func seedsDefaults() throws {
        let context = try makeContext()
        let seeder = DefaultHabitSeeder(context: context, defaults: makeDefaults())

        let count = try seeder.seedIfNeeded()
        #expect(count == 9)

        let habits = try sortedHabits(context)
        #expect(habits.map(\.name) == [
            "Fajr", "Dhuhr", "Asr", "Maghrib", "Isha",
            "English", "Programming", "Gym", "Healthy eating",
        ])
        #expect(habits.prefix(5).allSatisfy { $0.kind == .prayer })
        #expect(habits.suffix(4).allSatisfy { $0.kind == .personal })
        #expect(habits.map(\.sortIndex) == Array(0..<9))
    }

    @Test("is idempotent — a second run seeds nothing")
    func idempotent() throws {
        let context = try makeContext()
        let defaults = makeDefaults()
        let seeder = DefaultHabitSeeder(context: context, defaults: defaults)

        #expect(try seeder.seedIfNeeded() == 9)
        #expect(try seeder.seedIfNeeded() == 0)
        #expect(try sortedHabits(context).count == 9)
    }
}
