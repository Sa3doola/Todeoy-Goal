//
//  StreakCalculatorTests.swift
//  TodeoyTests
//
//  Edge-case coverage for the pure streak logic.
//

import Foundation
import Testing
@testable import Todeoy

struct StreakCalculatorTests {

    /// Deterministic calendar (gregorian, UTC) so day math is stable across machines.
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    /// A fixed "today": 2024-06-15 12:00 UTC.
    private let today = Date(timeIntervalSince1970: 1_718_452_800)

    /// `today` minus `n` days (noon, to prove time-of-day is ignored).
    private func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: today)!
    }

    private func streak(_ days: [Date]) -> Int {
        StreakCalculator.currentStreak(completedDays: days, today: today, calendar: calendar)
    }

    @Test("no completed days is a zero streak")
    func empty() {
        #expect(streak([]) == 0)
    }

    @Test("only today completed is a streak of one")
    func onlyToday() {
        #expect(streak([daysAgo(0)]) == 1)
    }

    @Test("an unbroken run including today counts every day")
    func allComplete() {
        #expect(streak([daysAgo(0), daysAgo(1), daysAgo(2), daysAgo(3)]) == 4)
    }

    @Test("today incomplete but a prior run still counts (grace for today)")
    func todayIncompleteWithPriorRun() {
        // Yesterday and earlier done, today not yet — streak is the run ending yesterday.
        #expect(streak([daysAgo(1), daysAgo(2), daysAgo(3)]) == 3)
    }

    @Test("today and yesterday both incomplete is a zero streak")
    func todayAndYesterdayIncomplete() {
        #expect(streak([daysAgo(2), daysAgo(3)]) == 0)
    }

    @Test("a gap stops the count at the gap")
    func gapStopsCount() {
        // today, yesterday done; day -2 missing; day -3 done -> streak is 2.
        #expect(streak([daysAgo(0), daysAgo(1), daysAgo(3), daysAgo(4)]) == 2)
    }

    @Test("multiple completions on the same day collapse to one")
    func sameDayDuplicates() {
        let morning = today
        let evening = calendar.date(byAdding: .hour, value: 6, to: today)!
        #expect(streak([morning, evening, daysAgo(1)]) == 2)
    }
}
