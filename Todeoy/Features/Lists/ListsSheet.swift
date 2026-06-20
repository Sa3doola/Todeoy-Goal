//
//  ListsSheet.swift
//  Todeoy
//
//  Sheet/modal routes owned by the Lists feature. Cases carry stable ids. Free of
//  SwiftUI.
//

import Foundation

enum ListsSheet: Identifiable, Hashable {
    case addChecklist
    case editChecklist(UUID)
    case addItem(checklistID: UUID)
    case editItem(itemID: UUID)

    var id: Self { self }
}
