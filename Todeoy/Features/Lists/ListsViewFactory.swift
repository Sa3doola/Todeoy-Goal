//
//  ListsViewFactory.swift
//  Todeoy
//
//  Builds Lists-feature destination and sheet views, injecting repositories and the
//  notification scheduler. Keeps the top-level `ViewFactory` and the coordinator
//  UI-free aside from delegation.
//

import SwiftUI

enum ListsViewFactory {

    /// The Lists section's home screen (the detail stack's root for `.lists`).
    @MainActor
    static func rootView(dependencies: AppDependencies) -> some View {
        ListsView(viewModel: ListsViewModel(
            repository: dependencies.checklists,
            notifications: dependencies.notifications
        ))
    }

    /// Maps a pushed `ListsRoute` to its destination view.
    @MainActor
    @ViewBuilder
    static func view(for route: ListsRoute, dependencies: AppDependencies) -> some View {
        switch route {
        case .checklistDetail(let id):
            ChecklistDetailView(viewModel: ChecklistDetailViewModel(
                repository: dependencies.checklists,
                notifications: dependencies.notifications,
                checklistID: id
            ))
        }
    }

    /// Maps a `ListsSheet` to its modal view.
    @MainActor
    @ViewBuilder
    static func sheetView(for sheet: ListsSheet, dependencies: AppDependencies) -> some View {
        switch sheet {
        case .addChecklist:
            ListEditView(viewModel: ListEditViewModel(repository: dependencies.checklists, mode: .add))
        case .editChecklist(let id):
            ListEditView(viewModel: ListEditViewModel(repository: dependencies.checklists, mode: .edit(id)))
        case .addItem(let checklistID):
            ItemEditView(viewModel: ItemEditViewModel(
                repository: dependencies.checklists,
                notifications: dependencies.notifications,
                mode: .add(checklistID: checklistID)
            ))
        case .editItem(let itemID):
            ItemEditView(viewModel: ItemEditViewModel(
                repository: dependencies.checklists,
                notifications: dependencies.notifications,
                mode: .edit(itemID: itemID)
            ))
        }
    }
}
