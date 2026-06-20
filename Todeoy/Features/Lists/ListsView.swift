//
//  ListsView.swift
//  Todeoy
//
//  The all-checklists screen. Navigation (open / add / edit / delete) routes through
//  the coordinator; the view holds no business logic.
//

import SwiftUI

struct ListsView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var viewModel: ListsViewModel

    init(viewModel: ListsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            ForEach(viewModel.checklists) { checklist in
                row(for: checklist)
            }
            .onDelete { viewModel.delete(at: $0) }
        }
        .overlay {
            if viewModel.checklists.isEmpty {
                ContentUnavailableView("No Lists", systemImage: "list.bullet", description: Text("Tap + to add a checklist."))
            }
        }
        .navigationTitle("Lists")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    coordinator.present(.addChecklist)
                } label: {
                    Label("Add Checklist", systemImage: "plus")
                }
            }
        }
        .task { viewModel.load() }
        .onChange(of: coordinator.presentedSheet) { _, newValue in
            if newValue == nil { viewModel.load() }
        }
    }

    private func row(for checklist: Checklist) -> some View {
        HStack(spacing: Spacing.m) {
            ChecklistIconView(iconName: checklist.iconName)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(checklist.name)
                Text(viewModel.subtitle(for: checklist))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture { coordinator.push(.checklistDetail(checklist.id)) }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                viewModel.delete(checklist)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            Button {
                coordinator.present(.editChecklist(checklist.id))
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.gray)
        }
    }
}

#Preview {
    let deps = AppDependencies.makePreview()
    NavigationStack {
        ListsView(viewModel: ListsViewModel(repository: deps.checklists, notifications: deps.notifications))
    }
    .environment(AppCoordinator())
}
