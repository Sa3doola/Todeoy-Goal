//
//  ReminderRuleTests.swift
//  TodeoyTests
//

import Foundation
import Testing
@testable import Todeoy

struct ReminderRuleTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    @Test("schedules when reminder is on and the due date is in the future")
    func futureRemind() {
        let future = now.addingTimeInterval(3600)
        #expect(ReminderRule.shouldSchedule(shouldRemind: true, dueDate: future, now: now))
    }

    @Test("does not schedule when the reminder is off")
    func reminderOff() {
        let future = now.addingTimeInterval(3600)
        #expect(!ReminderRule.shouldSchedule(shouldRemind: false, dueDate: future, now: now))
    }

    @Test("does not schedule without a due date")
    func noDueDate() {
        #expect(!ReminderRule.shouldSchedule(shouldRemind: true, dueDate: nil, now: now))
    }

    @Test("does not schedule for a past due date")
    func pastDueDate() {
        let past = now.addingTimeInterval(-3600)
        #expect(!ReminderRule.shouldSchedule(shouldRemind: true, dueDate: past, now: now))
    }
}
