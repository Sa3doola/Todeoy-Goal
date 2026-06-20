//
//  ItemEditView.swift
//  Todeoy
//
//  Add/edit-item sheet: text, a "Remind me" toggle, and an inline date picker shown
//  when reminders are on. Cancel/Done route dismissal through the coordinator.
//

import SwiftUI

struct ItemEditView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var viewModel: ItemEditViewModel

    init(viewModel: ItemEditViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                SwiftUI.Section {
                    TextField("Item", text: $viewModel.text)
                }
                SwiftUI.Section("Reminder") {
                    Toggle("Remind me", isOn: $viewModel.shouldRemind)
                        .onChange(of: viewModel.shouldRemind) {
                            Task { await viewModel.reminderToggled() }
                        }
                    if viewModel.shouldRemind {
                        DatePicker(
                            "Due date",
                            selection: $viewModel.dueDate,
                            in: Date.now...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }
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
    let checklistID = (try? deps.checklists.checklists())?.first?.id ?? UUID()
    ItemEditView(
        viewModel: ItemEditViewModel(
            repository: deps.checklists,
            notifications: deps.notifications,
            mode: .add(checklistID: checklistID)
        )
    )
    .environment(AppCoordinator())
}
