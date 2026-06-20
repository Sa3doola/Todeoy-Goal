//
//  Colors.swift
//  Todeoy
//
//  Semantic color tokens for a clean, calm palette. Views reference these tokens
//  rather than raw colors so the look stays consistent and themeable. Defined with
//  SwiftUI `Color` only (no UIColor/NSColor) so they work on every platform.
//

import SwiftUI

extension Color {

    /// App background — soft, near-white with a faint warm tint.
    static let appBackground = Color(red: 0.97, green: 0.97, blue: 0.96)

    /// Card / grouped content surface.
    static let appSurface = Color(red: 1.0, green: 1.0, blue: 1.0)

    /// Primary text.
    static let appPrimaryText = Color(red: 0.13, green: 0.15, blue: 0.18)

    /// Secondary / supporting text.
    static let appSecondaryText = Color(red: 0.45, green: 0.48, blue: 0.52)

    /// Accent — a calm teal used for interactive elements.
    static let appAccent = Color(red: 0.20, green: 0.55, blue: 0.55)

    /// Positive / completed state — a soft sage green.
    static let appSuccess = Color(red: 0.38, green: 0.64, blue: 0.47)
}
