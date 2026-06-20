//
//  ListEditViewModel.swift
//  Todeoy
//
//  Drives the add/edit-checklist sheet: name + icon, creating or updating via the
//  repository.
//

import Foundation
import Observation

@Observable
@MainActor
final class ListEditViewModel {
    enum Mode {
        case add
        case edit(UUID)
    }

    private let repository: any ChecklistRepository
    private let mode: Mode

    var name: String = ""
    var iconName: String = ChecklistIcons.none

    private var editingChecklist: Checklist?

    init(repository: any ChecklistRepository, mode: Mode) {
        self.repository = repository
        self.mode = mode
    }

    var title: String {
        switch mode {
        case .add: "Add Checklist"
        case .edit: "Edit Checklist"
        }
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func load() {
        guard case .edit(let id) = mode, let checklist = try? repository.checklist(with: id) else {
            return
        }
        editingChecklist = checklist
        name = checklist.name
        iconName = checklist.iconName
    }

    /// Persist the checklist. Returns whether it succeeded.
    @discardableResult
    func save() -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        do {
            if let checklist = editingChecklist {
                checklist.name = trimmed
                checklist.iconName = iconName
                try repository.save()
            } else {
                try repository.createChecklist(name: trimmed, iconName: iconName)
            }
            return true
        } catch {
            print("ListEditViewModel: failed to save checklist: \(error)")
            return false
        }
    }
}
