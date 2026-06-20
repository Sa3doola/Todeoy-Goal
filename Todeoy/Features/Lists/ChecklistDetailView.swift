//
//  ChecklistDetailView.swift
//  Todeoy
//
//  The items screen for one checklist. Navigation (add / edit item) routes through
//  the coordinator; toggling and deletion go through the view model.
//

import SwiftUI

struct ChecklistDetailView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var viewModel: ChecklistDetailViewModel

    init(viewModel: ChecklistDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.checklist == nil {
                ContentUnavailableView("List Not Found", systemImage: "questionmark.circle")
            } else {
                itemList
            }
        }
        .navigationTitle(viewModel.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    if let id = viewModel.checklist?.id {
                        coordinator.present(.addItem(checklistID: id))
                    }
                } label: {
                    Label("Add Item", systemImage: "plus")
                }
            }
        }
        .task { viewModel.load() }
        .onChange(of: coordinator.presentedSheet) { _, newValue in
            if newValue == nil { viewModel.load() }
        }
    }

    private var itemList: some View {
        List {
            ForEach(viewModel.items) { item in
                row(for: item)
            }
            .onDelete { viewModel.delete(at: $0) }
        }
        .overlay {
            if viewModel.items.isEmpty {
                ContentUnavailableView("No Items", systemImage: "checklist", description: Text("Tap + to add an item."))
            }
        }
    }

    private func row(for item: ChecklistItem) -> some View {
        HStack(spacing: Spacing.m) {
            Button {
                viewModel.toggle(item)
            } label: {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isChecked ? Color.appSuccess : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.text)
            .accessibilityValue(item.isChecked ? "Completed" : "Not completed")

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(item.text)
                if item.shouldRemind, let dueDate = item.dueDate {
                    Label {
                        Text(dueDate, format: .dateTime.month().day().hour().minute())
                    } icon: {
                        Image(systemName: "bell")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(.vertical, Spacing.xs)
        .contentShape(Rectangle())
        .onTapGesture { coordinator.present(.editItem(itemID: item.id)) }
    }
}

#Preview {
    let deps = AppDependencies.makePreview()
    let id = (try? deps.checklists.checklists())?.first?.id ?? UUID()
    NavigationStack {
        ChecklistDetailView(
            viewModel: ChecklistDetailViewModel(
                repository: deps.checklists,
                notifications: deps.notifications,
                checklistID: id
            )
        )
    }
    .environment(AppCoordinator())
}
