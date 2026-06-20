//
//  TodayViewModelTests.swift
//  TodeoyTests
//
//  Verifies the Today view model: loading habits, progress computation, and that
//  toggling writes/clears a HabitEntry through the repository.
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct TodayViewModelTests {

    /// Builds a repository over a fresh in-memory store seeded with the default habits.
    private func makeRepository() throws -> SwiftDataHabitRepository {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: schema, configurations: config))
        try DefaultHabitSeeder(
            context: context,
            defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        ).seedIfNeeded()
        return SwiftDataHabitRepository(context: context)
    }

    private let today = Date(timeIntervalSince1970: 1_700_000_000)

    @Test("load populates habits with nothing completed")
    func loadPopulates() throws {
        let viewModel = TodayViewModel(repository: try makeRepository(), today: today)
        viewModel.load()

        #expect(viewModel.totalCount == 9)
        #expect(viewModel.completedCount == 0)
        #expect(viewModel.progress == 0)
        #expect(viewModel.habits(ofKind: .prayer).count == 5)
        #expect(viewModel.habits(ofKind: .personal).count == 4)
    }

    @Test("toggle marks a habit complete and updates progress")
    func toggleCompletes() throws {
        let repository = try makeRepository()
        let viewModel = TodayViewModel(repository: repository, today: today)
        viewModel.load()

        let habit = try #require(viewModel.habits.first)
        viewModel.toggle(habit)

        #expect(viewModel.isCompleted(habit))
        #expect(viewModel.completedCount == 1)
        #expect(abs(viewModel.progress - (1.0 / 9.0)) < 0.0001)
        // The completion was persisted as an entry for today.
        #expect(try repository.entry(for: habit, on: today)?.isCompleted == true)
    }

    @Test("toggling twice clears the completion")
    func toggleTwiceClears() throws {
        let repository = try makeRepository()
        let viewModel = TodayViewModel(repository: repository, today: today)
        viewModel.load()

        let habit = try #require(viewModel.habits.first)
        viewModel.toggle(habit)
        viewModel.toggle(habit)

        #expect(!viewModel.isCompleted(habit))
        #expect(viewModel.completedCount == 0)
        #expect(try repository.entry(for: habit, on: today) == nil)
    }

    @Test("load reflects previously persisted completion")
    func loadReflectsPersisted() throws {
        let repository = try makeRepository()
        let habit = try #require(try repository.habits().first)
        try repository.setCompletion(true, for: habit, on: today)

        let viewModel = TodayViewModel(repository: repository, today: today)
        viewModel.load()

        #expect(viewModel.isCompleted(habit))
        #expect(viewModel.completedCount == 1)
    }
}
