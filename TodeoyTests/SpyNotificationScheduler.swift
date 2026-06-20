//
//  SpyNotificationScheduler.swift
//  TodeoyTests
//
//  Records scheduling calls so view-model tests can assert reminder behavior without
//  touching the real notification center.
//

import Foundation
@testable import Todeoy

@MainActor
final class SpyNotificationScheduler: NotificationScheduler {
    private(set) var scheduledIDs: [UUID] = []
    private(set) var cancelledIDs: [UUID] = []
    private(set) var authorizationRequested = false

    @discardableResult
    func requestAuthorization() async -> Bool {
        authorizationRequested = true
        return true
    }

    func schedule(id: UUID, title: String, body: String, at date: Date) {
        scheduledIDs.append(id)
    }

    func cancel(id: UUID) {
        cancelledIDs.append(id)
    }

    var lastScheduled: UUID? { scheduledIDs.last }
}
