//
//  ChecklistDetailViewModelTests.swift
//  TodeoyTests
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct ChecklistDetailViewModelTests {

    private func makeRepo() throws -> SwiftDataChecklistRepository {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: schema, configurations: config))
        return SwiftDataChecklistRepository(context: context)
    }

    @Test("completing an item cancels its notification")
    func toggleCancels() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")
        let item = try repo.addItem(to: checklist, text: "Task", dueDate: .now.addingTimeInterval(3600), shouldRemind: true)

        let vm = ChecklistDetailViewModel(repository: repo, notifications: spy, checklistID: checklist.id)
        vm.load()
        vm.toggle(item)

        #expect(item.isChecked)
        #expect(spy.cancelledIDs.contains(item.id))
    }

    @Test("un-completing an item with a future reminder reschedules it")
    func toggleBackReschedules() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")
        let item = try repo.addItem(to: checklist, text: "Task", dueDate: .now.addingTimeInterval(3600), shouldRemind: true)

        let vm = ChecklistDetailViewModel(repository: repo, notifications: spy, checklistID: checklist.id)
        vm.load()
        vm.toggle(item) // complete -> cancel
        vm.toggle(item) // uncomplete -> reschedule

        #expect(!item.isChecked)
        #expect(spy.scheduledIDs.contains(item.id))
    }

    @Test("deleting an item cancels its notification and removes it")
    func deleteCancels() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")
        let item = try repo.addItem(to: checklist, text: "Task", dueDate: nil, shouldRemind: false)

        let vm = ChecklistDetailViewModel(repository: repo, notifications: spy, checklistID: checklist.id)
        vm.load()
        vm.delete(item)

        #expect(spy.cancelledIDs.contains(item.id))
        #expect(try repo.item(with: item.id) == nil)
    }
}
