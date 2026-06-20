//
//  ListEditView.swift
//  Todeoy
//
//  Add/edit-checklist sheet: name field plus an inline icon grid. Cancel/Done route
//  dismissal through the coordinator.
//

import SwiftUI

struct ListEditView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var viewModel: ListEditViewModel

    init(viewModel: ListEditViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                SwiftUI.Section("Name") {
                    TextField("Checklist name", text: $viewModel.name)
                }
                SwiftUI.Section("Icon") {
                    IconGrid(selection: $viewModel.iconName)
                        .padding(.vertical, Spacing.s)
                }
            }
            .navigationTitle(viewModel.title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { coordinator.dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if viewModel.save() { coordinator.dismiss() }
                    }
                    .disabled(!viewModel.canSave)
                }
            }
            .task { viewModel.load() }
        }
    }
}

#Preview {
    let deps = AppDependencies.makePreview()
    ListEditView(viewModel: ListEditViewModel(repository: deps.checklists, mode: .add))
        .environment(AppCoordinator())
}
