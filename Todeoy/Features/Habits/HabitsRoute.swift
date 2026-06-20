//
//  HabitsRoute.swift
//  Todeoy
//
//  Navigation routes owned by the Habits feature. Cases carry the habit's stable
//  `id`, never the model object, so the path stays `Hashable` and testable.
//  Free of SwiftUI.
//

import Foundation

enum HabitsRoute: Hashable {
    /// The detail screen for a single habit.
    case detail(UUID)
}
