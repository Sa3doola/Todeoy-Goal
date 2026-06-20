//
//  RootView.swift
//  Todeoy
//
//  The root adaptive layout: a `NavigationSplitView` whose sidebar lists the app
//  sections and whose detail is a `NavigationStack` bound to the coordinator's
//  typed path. A single `.navigationDestination(for: AppRoute.self)` routes every
//  pushed route through `ViewFactory`. Collapses on iPhone, expands on iPad/Mac.
//

import SwiftUI

struct RootView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(AppDependencies.self) private var dependencies

    var body: some View {
        @Bindable var coordinator = coordinator

        NavigationSplitView {
            List(selection: sidebarSelection) {
                ForEach(Section.allCases) { section in
                    Label(section.title, systemImage: section.systemImage)
                        .tag(section)
                }
            }
            .navigationTitle("Todeoy")
        } detail: {
            NavigationStack(path: $coordinator.path) {
                ViewFactory.rootView(for: coordinator.selectedSection, dependencies: dependencies)
                    .navigationDestination(for: AppRoute.self) { route in
                        ViewFactory.view(for: route, dependencies: dependencies)
                    }
            }
        }
        .sheet(item: $coordinator.presentedSheet) { sheet in
            ViewFactory.sheetView(for: sheet, dependencies: dependencies)
        }
    }

    /// Bridges the sidebar's optional single-selection to the coordinator's
    /// non-optional `selectedSection`. Re-selecting the same row keeps the section.
    private var sidebarSelection: Binding<Section?> {
        Binding(
            get: { coordinator.selectedSection },
            set: { newValue in
                if let newValue {
                    coordinator.selectedSection = newValue
                }
            }
        )
    }
}

#Preview {
    RootView()
        .environment(AppCoordinator())
        .environment(AppDependencies.makePreview())
}
