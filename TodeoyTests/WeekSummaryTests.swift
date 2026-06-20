//
//  WeekSummaryTests.swift
//  TodeoyTests
//
//  Coverage for the pure 7-day completion summary.
//

import Foundation
import Testing
@testable import Todeoy

struct WeekSummaryTests {

    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    /// A fixed "today": 2024-06-15 12:00 UTC.
    private let today = Date(timeIntervalSince1970: 1_718_452_800)

    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: today)!
    }

    private func summary(_ days: [Date]) -> [DayCompletion] {
        WeekSummary.last7Days(completedDays: days, today: today, calendar: calendar)
    }

    @Test("always returns seven days, oldest first with today last")
    func sevenOrderedDays() {
        let result = summary([])
        #expect(result.count == 7)

        let expectedDates = (0..<7).reversed().map { calendar.startOfDay(for: daysAgo($0)) }
        #expect(result.map(\.date) == expectedDates)
        #expect(result.last?.date == calendar.startOfDay(for: today))
    }

    @Test("flags the correct days as completed")
    func flagsCompletion() {
        let result = summary([daysAgo(0), daysAgo(2), daysAgo(6)])
        // Window order is [6,5,4,3,2,1,0] days ago.
        #expect(result.map(\.isCompleted) == [true, false, false, false, true, false, true])
        #expect(result.filter(\.isCompleted).count == 3)
    }

    @Test("ignores completions outside the 7-day window")
    func ignoresOutsideWindow() {
        let result = summary([daysAgo(7), daysAgo(10)])
        #expect(result.allSatisfy { !$0.isCompleted })
    }

    @Test("same-day duplicates collapse to one completed day")
    func sameDayDuplicates() {
        let morning = today
        let evening = calendar.date(byAdding: .hour, value: 6, to: today)!
        let result = summary([morning, evening])
        #expect(result.filter(\.isCompleted).count == 1)
        #expect(result.last?.isCompleted == true)
    }
}
