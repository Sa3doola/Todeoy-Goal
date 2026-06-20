//
//  AppDependencies+Preview.swift
//  Todeoy
//
//  Preview-only factory that builds an in-memory dependency container seeded with
//  the default habit set, so SwiftUI `#Preview`s have realistic sample data without
//  touching the on-disk store.
//

#if DEBUG
import Foundation
import SwiftData

extension AppDependencies {
    /// An in-memory dependency container seeded with the default habits.
    @MainActor
    static func makePreview() -> AppDependencies {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container: ModelContainer
        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create preview ModelContainer: \(error)")
        }

        // Seed the default habits into a throwaway flag store so the set is populated.
        let seeder = DefaultHabitSeeder(
            context: container.mainContext,
            defaults: UserDefaults(suiteName: "preview.\(UUID().uuidString)") ?? .standard
        )
        do {
            try seeder.seedIfNeeded()
        } catch {
            print("Preview seeding failed: \(error)")
        }

        // A sample checklist with items so list/detail previews have content.
        let checklist = Checklist(name: "Groceries", iconName: "Shopping", sortIndex: 0)
        container.mainContext.insert(checklist)
        for (index, text) in ["Milk", "Eggs", "Bread"].enumerated() {
            let item = ChecklistItem(text: text, isChecked: index == 0, sortIndex: index)
            item.checklist = checklist
            container.mainContext.insert(item)
        }
        try? container.mainContext.save()

        return AppDependencies(
            checklists: SwiftDataChecklistRepository(context: container.mainContext),
            habits: SwiftDataHabitRepository(context: container.mainContext),
            notifications: NoopNotificationScheduler()
        )
    }
}
#endif
