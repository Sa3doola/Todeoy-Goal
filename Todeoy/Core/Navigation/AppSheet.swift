//
//  AppSheet.swift
//  Todeoy
//
//  The single sheet/modal type owned by the coordinator. Composes per-feature sheet
//  routes. Free of SwiftUI.
//

import Foundation

/// Wrapper enum for presented sheets/covers. `AppCoordinator.presentedSheet` is an
/// `AppSheet?` bound to the root `.sheet(item:)`.
enum AppSheet: Identifiable, Hashable {
    case lists(ListsSheet)

    var id: Self { self }
}
