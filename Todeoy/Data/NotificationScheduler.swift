//
//  NotificationScheduler.swift
//  Todeoy
//
//  Service abstraction over local notifications. View models depend on the protocol
//  so scheduling can be faked in tests. Each item's notification uses the item's
//  UUID as its identifier, so rescheduling/cancelling is a stable lookup.
//

import Foundation
import UserNotifications

@MainActor
protocol NotificationScheduler {
    /// Ask for alert/sound authorization. Returns whether it was granted.
    @discardableResult
    func requestAuthorization() async -> Bool
    /// Schedule (replacing any existing) a one-shot reminder for `id` at `date`.
    func schedule(id: UUID, title: String, body: String, at date: Date)
    /// Cancel the pending reminder for `id`, if any.
    func cancel(id: UUID)
}

@MainActor
final class UserNotificationScheduler: NotificationScheduler {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func schedule(id: UUID, title: String, body: String, at date: Date) {
        cancel(id: id)

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: id.uuidString, content: content, trigger: trigger)
        center.add(request)
    }

    func cancel(id: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }
}

/// No-op scheduler for previews (and any context that shouldn't touch the system center).
@MainActor
final class NoopNotificationScheduler: NotificationScheduler {
    @discardableResult
    func requestAuthorization() async -> Bool { true }
    func schedule(id: UUID, title: String, body: String, at date: Date) {}
    func cancel(id: UUID) {}
}
