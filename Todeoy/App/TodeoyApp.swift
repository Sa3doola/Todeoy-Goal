//
//  TodeoyApp.swift
//  Todeoy
//
//  Application entry point and composition root. Builds the SwiftData
//  `ModelContainer`, assembles `AppDependencies`, runs the one-time legacy data
//  import, and injects the coordinator and dependencies into the environment.
//

import SwiftUI
import SwiftData

@main
struct TodeoyApp: App {
    @State private var coordinator = AppCoordinator()
    @State private var dependencies: AppDependencies
    private let container: ModelContainer

    init() {
        let schema = Schema([
            Checklist.self,
            ChecklistItem.self,
            Habit.self,
            HabitEntry.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            // Unrecoverable at launch: the app cannot function without its store.
            fatalError("Failed to create ModelContainer: \(error)")
        }
        _dependencies = State(initialValue: AppDependencies(container: container))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(coordinator)
                .environment(dependencies)
                .task { runStartupTasks() }
        }
        .modelContainer(container)
    }

    /// One-time launch work: migrate legacy data, then seed the default habits. Both
    /// steps guard themselves with flags, so this is safe to call on every launch.
    @MainActor
    private func runStartupTasks() {
        runLegacyImportIfNeeded()
        seedDefaultHabitsIfNeeded()
    }

    private func runLegacyImportIfNeeded() {
        let plistURL = URL.documentsDirectory.appending(path: "CheckLists.plist")
        let importer = LegacyChecklistImporter(
            context: container.mainContext,
            plistURL: plistURL,
            defaults: .standard
        )
        do {
            let count = try importer.importIfNeeded()
            if count > 0 {
                print("Todeoy: imported \(count) legacy checklist(s).")
            }
        } catch {
            print("Todeoy: legacy import failed: \(error)")
        }
    }

    private func seedDefaultHabitsIfNeeded() {
        let seeder = DefaultHabitSeeder(context: container.mainContext, defaults: .standard)
        do {
            let count = try seeder.seedIfNeeded()
            if count > 0 {
                print("Todeoy: seeded \(count) default habit(s).")
            }
        } catch {
            print("Todeoy: habit seeding failed: \(error)")
        }
    }
}
