//
//  ListsRoute.swift
//  Todeoy
//
//  Push routes owned by the Lists feature. Cases carry stable ids, not model
//  objects. Free of SwiftUI.
//

import Foundation

enum ListsRoute: Hashable {
    /// The items screen for a single checklist.
    case checklistDetail(UUID)
}
