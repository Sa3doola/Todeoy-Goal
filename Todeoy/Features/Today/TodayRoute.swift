//
//  TodayRoute.swift
//  Todeoy
//
//  Navigation routes owned by the Today feature. Cases carry IDs, never model
//  objects, so the path stays `Hashable` and testable. Free of SwiftUI.
//

import Foundation

/// Push destinations within the Today feature.
///
/// The Today home screen is shown as the detail stack's root (via `Section`),
/// so no case is needed for it. Detail routes (e.g. a day summary) are added as
/// the feature grows.
enum TodayRoute: Hashable {
    /// Placeholder detail destination so the route type and its plumbing exist
    /// before real Today detail screens are built.
    case detail
}
