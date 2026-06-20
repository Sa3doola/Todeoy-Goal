//
//  ChecklistProgressTests.swift
//  TodeoyTests
//

import Testing
@testable import Todeoy

struct ChecklistProgressTests {

    @Test("remaining counts unchecked items")
    func countsUnchecked() {
        #expect(ChecklistProgress.remaining(checkedStates: [true, false, false, true]) == 2)
    }

    @Test("all checked is zero remaining")
    func allChecked() {
        #expect(ChecklistProgress.remaining(checkedStates: [true, true, true]) == 0)
    }

    @Test("empty is zero remaining")
    func empty() {
        #expect(ChecklistProgress.remaining(checkedStates: [Bool]()) == 0)
    }
}
