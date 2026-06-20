//
//  LegacyChecklistImporter.swift
//  Todeoy
//
//  One-time migration of the previously-published app's data. The old version stored
//  a `[Checklist]` array as `CheckLists.plist` (PropertyListEncoder) in the documents
//  directory. On first launch of this version we decode that file using the legacy
//  shapes and insert the lists into SwiftData, guarded by a flag so it never runs
//  twice. Existing users must not lose their lists.
//

import Foundation
import SwiftData

@MainActor
struct LegacyChecklistImporter {
    let context: ModelContext
    /// Location of the legacy plist (documents/`CheckLists.plist` in production).
    let plistURL: URL
    /// Store for the migration flag (`.standard` in production, an isolated suite in tests).
    let defaults: UserDefaults

    /// Versioned so a future migration revision could re-run intentionally.
    static let migrationKey = "didImportLegacyChecklists_v1"

    /// Imports legacy checklists if it hasn't already happened.
    /// - Returns: the number of checklists imported (0 if already done or nothing to import).
    @discardableResult
    func importIfNeeded() throws -> Int {
        guard !defaults.bool(forKey: Self.migrationKey) else { return 0 }

        // Fresh install (or no legacy data): mark done so we never look again.
        guard let data = try? Data(contentsOf: plistURL) else {
            defaults.set(true, forKey: Self.migrationKey)
            return 0
        }

        // Decode failures propagate *without* setting the flag: the plist won't change
        // between launches, so a future build could fix the mapping and retry.
        let legacyLists = try PropertyListDecoder().decode([LegacyChecklist].self, from: data)

        for (listIndex, legacyList) in legacyLists.enumerated() {
            let checklist = Checklist(
                name: legacyList.name,
                iconName: legacyList.iconName,
                sortIndex: listIndex
            )
            context.insert(checklist)

            for (itemIndex, legacyItem) in legacyList.items.enumerated() {
                let item = ChecklistItem(
                    text: legacyItem.text,
                    isChecked: legacyItem.checked,
                    dueDate: legacyItem.shouldRemind ? legacyItem.dueDate : nil,
                    shouldRemind: legacyItem.shouldRemind,
                    sortIndex: itemIndex
                )
                item.checklist = checklist
                context.insert(item)
            }
        }

        try context.save()
        defaults.set(true, forKey: Self.migrationKey)
        return legacyLists.count
    }
}

// MARK: - Legacy decoding shapes

/// Mirrors the old `Checklist` class as encoded by `PropertyListEncoder`.
private struct LegacyChecklist: Decodable {
    var name: String
    var items: [LegacyChecklistItem]
    var iconName: String
}

/// Mirrors the old `CheckListItem` class. The old monotonic `itemID` is decoded for
/// completeness but intentionally dropped — new items use a `UUID`.
private struct LegacyChecklistItem: Decodable {
    var text: String
    var checked: Bool
    var dueDate: Date
    var shouldRemind: Bool
    var itemID: Int
}
