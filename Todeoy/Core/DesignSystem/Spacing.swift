//
//  Spacing.swift
//  Todeoy
//
//  Layout spacing and corner-radius tokens. Using a fixed scale keeps padding and
//  rounding consistent across screens.
//

import CoreGraphics

/// Spacing scale, in points.
enum Spacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
}

/// Corner-radius scale, in points.
enum CornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 20
}
