//
//  Checklist.swift
//  Todeoy
//
//  A user checklist: a named, icon-tagged collection of items. The modern
//  SwiftData replacement for the legacy `Checklist` class.
//
//  CloudKit-compatible: every property has a default, identity is a plain `UUID`
//  attribute (no unique constraint), and the relationship is optional.
//

import Foundation
import SwiftData

@Model
final class Checklist {
    /// Stable identity. A normal attribute (not `@Attribute(.unique)`) so CloudKit
    /// can honor it; replaces the legacy integer item IDs.
    var id: UUID = UUID()
    var name: String = ""
    var iconName: String = "Folder"
    var createdAt: Date = Date.now
    /// Display order within the list of checklists.
    var sortIndex: Int = 0

    /// Items in this checklist. Optional (CloudKit requirement); deleting a
    /// checklist cascades to its items.
    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.checklist)
    var items: [ChecklistItem]?

    init(
        id: UUID = UUID(),
        name: String = "",
        iconName: String = "Folder",
        createdAt: Date = .now,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.createdAt = createdAt
        self.sortIndex = sortIndex
    }
}
