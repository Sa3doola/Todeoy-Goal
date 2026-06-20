//
//  ChecklistIcons.swift
//  Todeoy
//
//  The checklist icon set (asset-catalog image names, ported from the original app)
//  and a reusable inline grid for picking one.
//

import SwiftUI

enum ChecklistIcons {
    /// Selectable icon names. "No Icon" is the sentinel for "no image".
    static let all = [
        "No Icon", "Appointments", "Birthday", "Folder", "Drinks", "Inbox",
        "Photos", "Shopping", "Trips", "Yoga", "Pool", "Shower", "Spa",
        "Fitness", "Beach",
    ]

    static let none = "No Icon"
}

/// A small view that renders a checklist icon, falling back to an SF Symbol for the
/// "No Icon" sentinel and for any name without a matching asset.
struct ChecklistIconView: View {
    let iconName: String
    var size: CGFloat = 28

    var body: some View {
        Group {
            if iconName == ChecklistIcons.none {
                Image(systemName: "square.dashed")
                    .foregroundStyle(.secondary)
            } else {
                Image(iconName)
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(width: size, height: size)
    }
}

/// Inline, selectable grid of checklist icons (the "icon picker", embedded in the
/// list edit sheet rather than presented as a separate sheet).
struct IconGrid: View {
    @Binding var selection: String

    private let columns = [GridItem(.adaptive(minimum: 56), spacing: Spacing.m)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Spacing.m) {
            ForEach(ChecklistIcons.all, id: \.self) { icon in
                Button {
                    selection = icon
                } label: {
                    ChecklistIconView(iconName: icon, size: 36)
                        .padding(Spacing.s)
                        .background(
                            RoundedRectangle(cornerRadius: CornerRadius.small)
                                .fill(icon == selection ? Color.appAccent.opacity(0.18) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.small)
                                .strokeBorder(icon == selection ? Color.appAccent : Color.clear, lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(icon)
                .accessibilityAddTraits(icon == selection ? [.isButton, .isSelected] : .isButton)
            }
        }
    }
}
