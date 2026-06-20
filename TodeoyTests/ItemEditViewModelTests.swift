//
//  ItemEditViewModelTests.swift
//  TodeoyTests
//

import Foundation
import SwiftData
import Testing
@testable import Todeoy

@MainActor
struct ItemEditViewModelTests {

    private func makeRepo() throws -> SwiftDataChecklistRepository {
        let schema = Schema([Checklist.self, ChecklistItem.self, Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let context = ModelContext(try ModelContainer(for: schema, configurations: config))
        return SwiftDataChecklistRepository(context: context)
    }

    @Test("adding an item with a future reminder schedules a notification")
    func addSchedules() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")

        let vm = ItemEditViewModel(repository: repo, notifications: spy, mode: .add(checklistID: checklist.id))
        vm.text = "Call dentist"
        vm.shouldRemind = true
        vm.dueDate = .now.addingTimeInterval(3600)
        #expect(vm.save())

        #expect(spy.scheduledIDs.count == 1)
        let items = checklist.items ?? []
        #expect(items.count == 1)
        #expect(spy.lastScheduled == items.first?.id)
    }

    @Test("adding an item without a reminder schedules nothing")
    func addNoReminder() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")

        let vm = ItemEditViewModel(repository: repo, notifications: spy, mode: .add(checklistID: checklist.id))
        vm.text = "Buy milk"
        vm.shouldRemind = false
        #expect(vm.save())

        #expect(spy.scheduledIDs.isEmpty)
        #expect((checklist.items ?? []).first?.dueDate == nil)
    }

    @Test("a past due date with reminder on is not scheduled")
    func pastDueNotScheduled() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")

        let vm = ItemEditViewModel(repository: repo, notifications: spy, mode: .add(checklistID: checklist.id))
        vm.text = "Past task"
        vm.shouldRemind = true
        vm.dueDate = .now.addingTimeInterval(-3600)
        #expect(vm.save())

        #expect(spy.scheduledIDs.isEmpty)
        // Cancel is always called before deciding (cancel-then-schedule).
        #expect(spy.cancelledIDs.count == 1)
    }

    @Test("editing reschedules: cancels the existing id then schedules again")
    func editReschedules() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")
        let item = try repo.addItem(to: checklist, text: "Old", dueDate: .now.addingTimeInterval(3600), shouldRemind: true)

        let vm = ItemEditViewModel(repository: repo, notifications: spy, mode: .edit(itemID: item.id))
        vm.load()
        vm.text = "New text"
        vm.dueDate = .now.addingTimeInterval(7200)
        #expect(vm.save())

        #expect(spy.cancelledIDs.contains(item.id))
        #expect(spy.scheduledIDs.contains(item.id))
        #expect(item.text == "New text")
    }

    @Test("turning the reminder off on edit cancels and does not reschedule")
    func editTurnOffCancels() throws {
        let repo = try makeRepo()
        let spy = SpyNotificationScheduler()
        let checklist = try repo.createChecklist(name: "L", iconName: "Folder")
        let item = try repo.addItem(to: checklist, text: "Task", dueDate: .now.addingTimeInterval(3600), shouldRemind: true)

        let vm = ItemEditViewModel(repository: repo, notifications: spy, mode: .edit(itemID: item.id))
        vm.load()
        vm.shouldRemind = false
        #expect(vm.save())

        #expect(spy.cancelledIDs.contains(item.id))
        #expect(spy.scheduledIDs.isEmpty)
        #expect(item.dueDate == nil)
    }
}
