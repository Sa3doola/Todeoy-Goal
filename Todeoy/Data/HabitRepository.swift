//
//  HabitRepository.swift
//  Todeoy
//
//  Repository abstraction over habit persistence and per-day completion tracking.
//  View models depend on the protocol, never on `ModelContext` directly.
//

import Foundation
import SwiftData

@MainActor
protocol HabitRepository {
    /// All habits, ordered by `sortIndex` then name.
    func habits() throws -> [Habit]
    /// The habit with the given stable id, if it exists.
    func habit(with id: UUID) throws -> Habit?
    /// Create and persist a habit, appended after existing ones.
    @discardableResult
    func createHabit(name: String, iconName: String, kind: HabitKind) throws -> Habit
    /// Delete a habit (cascades to its entries).
    func delete(_ habit: Habit) throws
    /// The completion record for a habit on a given day, if one exists.
    func entry(for habit: Habit, on day: Date) throws -> HabitEntry?
    /// Set whether a habit is completed on a given day, creating, updating, or
    /// removing the per-day record as needed.
    func setCompletion(_ completed: Bool, for habit: Habit, on day: Date) throws
    /// Persist pending changes.
    func save() throws
}

@MainActor
final class SwiftDataHabitRepository: HabitRepository {
    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    func habits() throws -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            sortBy: [
                SortDescriptor(\.sortIndex),
                SortDescriptor(\.name),
            ]
        )
        return try context.fetch(descriptor)
    }

    func habit(with id: UUID) throws -> Habit? {
        var descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    @discardableResult
    func createHabit(name: String, iconName: String, kind: HabitKind) throws -> Habit {
        let nextIndex = try habits().count
        let habit = Habit(name: name, iconName: iconName, kind: kind, sortIndex: nextIndex)
        context.insert(habit)
        try context.save()
        return habit
    }

    func delete(_ habit: Habit) throws {
        context.delete(habit)
        try context.save()
    }

    func entry(for habit: Habit, on day: Date) throws -> HabitEntry? {
        let target = calendar.startOfDay(for: day)
        return (habit.entries ?? []).first { calendar.isDate($0.date, inSameDayAs: target) }
    }

    func setCompletion(_ completed: Bool, for habit: Habit, on day: Date) throws {
        let target = calendar.startOfDay(for: day)
        let existing = try entry(for: habit, on: target)

        switch (completed, existing) {
        case (true, let entry?):
            entry.isCompleted = true
        case (true, nil):
            let entry = HabitEntry(date: target, isCompleted: true)
            entry.habit = habit
            context.insert(entry)
        case (false, let entry?):
            // Un-checking a day removes its record so history stays sparse.
            context.delete(entry)
        case (false, nil):
            break
        }
        try context.save()
    }

    func save() throws {
        try context.save()
    }
}
