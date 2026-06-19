# CLAUDE.md — Todeoy

Project context and conventions. Read this before every task. Follow it exactly. If a request conflicts with this file, stop and ask.

## What we're building

Todeoy is a personal productivity tracker for iPhone, iPad, and Mac. It combines two things into one clean app:

1. **Daily habits & worship** — track the five daily prayers plus personal habits (English practice, programming, gym, healthy eating). Each has a per-day check-off, a streak count, and a 7-day history. A "Today" screen shows overall progress.
2. **Lists & goals** — checklists, each containing items with an optional due date and a local-notification reminder. This is the original app's feature, modernized.

This is an update to an already-published app, so existing user data must be preserved.

## Tech stack (use current/modern APIs only)

- **SwiftUI** for all UI. No UIKit, no storyboards, no `.xib` files. Delete `Main.storyboard`, `AppDelegate`, and `SceneDelegate`; use a SwiftUI `@main App` + `WindowGroup`.
- **SwiftData** for persistence (`@Model`). Not Core Data.
- **Observation framework** (`@Observable`) for view models. Do not use `ObservableObject` / `@Published`.
- **CloudKit** for cross-device sync (added in a later phase, but model design must be CloudKit-compatible from the start: every property has a default value or is optional, no unique constraints that CloudKit can't honor).
- **UserNotifications** for reminders.
- **Swift Testing** (`import Testing`, `@Test`) for tests. Not XCTest for new tests.
- **Swift concurrency** (`async`/`await`, `@MainActor` on view models). Aim for strict-concurrency-clean code.
- Deployment targets: **iOS 17, iPadOS 17, macOS 14** (required for SwiftData + Observation).
- Keep the existing bundle id: `Saad-Sherif.CheckLists` (so this ships as an update, not a new listing).

## Architecture (clean, layered, feature-based)

Three layers, dependencies point inward (UI → Domain → Data is wrong; UI and Data both depend on Domain abstractions):

- **Models / Domain** — SwiftData `@Model` entities and pure domain logic (e.g. streak calculation). Domain logic lives in plain testable types/functions, never inside views.
- **Data** — a repository layer behind protocols (`HabitRepository`, `ChecklistRepository`). Views/view models depend on the protocol, not on `ModelContext` directly. This keeps the domain testable with in-memory fakes.
- **Presentation** — one folder per feature. Each screen has a SwiftUI `View` and an `@Observable @MainActor` view model. Views hold no business logic; they render state and forward intents to the view model. **Navigation is owned by coordinators (see the Navigation section), never by hardcoded `NavigationLink(destination:)` inside views.**

Composition root in `App/` wires concrete repositories and the root coordinator into the environment via dependency injection. No singletons, no global mutable state (the old `DataModel` pattern and `UserDefaults` counters are removed).

## Navigation — Coordinator pattern

All navigation state lives in coordinators, not in views. This keeps views dumb, makes flows (push / pop / deep-link) unit-testable, and centralizes navigation across the split view and its stacks on all three platforms.

- **One route enum per feature.** Each feature owns a `Hashable` `enum` route in its own folder (`TodayRoute`, `HabitsRoute`, `ListsRoute`). Cases carry **IDs, not model objects** (e.g. `case checklistDetail(Checklist.ID)`, `case editItem(ChecklistItem.ID)`). Sheet/modal routes are separate enums per feature. Keep route enums free of SwiftUI.
- **`AppRoute` composes them.** In `Core/Navigation`, a single wrapper `enum AppRoute: Hashable { case today(TodayRoute); case habits(HabitsRoute); case lists(ListsRoute) }` is what the navigation stack actually carries. This lets one stack hold multiple feature route types while keeping a single, typed path.
- **`AppCoordinator`** is an `@Observable @MainActor` type that owns: the selected sidebar `Section`, the detail path as a **typed `[AppRoute]`** (not `NavigationPath`, so it stays testable), and the presented sheet/cover state. It exposes intents only: `push(_:)`, `pop()`, `popToRoot()`, `present(_:)`, `dismiss()`. Add ergonomic overloads that wrap feature routes (`push(_ r: HabitsRoute)` → `push(.habits(r))`) so call sites read cleanly. No `View` code inside it.
- **`ViewFactory`** maps an `AppRoute` to its destination `View`. It switches on the wrapper and delegates to a per-feature factory (`HabitsViewFactory.view(for: HabitsRoute)`, etc.) that builds the view model and injects repositories. View construction lives next to each feature; the coordinator stays UI-free and unit-testable.
- **Wiring:** the root view uses `NavigationStack(path:)` bound to `coordinator.path` with a single `.navigationDestination(for: AppRoute.self) { ViewFactory.view(for: $0) }`. Sheets bind to the coordinator's sheet state. The coordinator is injected via the environment; views call intents (`coordinator.push(.checklistDetail(id))`) instead of constructing destinations.
- **Multiplatform:** the single `AppCoordinator` centralizes sidebar selection + detail path. Changing section pops the detail to root; Mac menu commands and keyboard shortcuts call the same intents; deep links resolve to routes the coordinator pushes.

## Folder structure

```
Todeoy/
  App/                 # @main entry, DI/composition root, ModelContainer setup
  Models/              # SwiftData @Model: Habit, HabitEntry, Checklist, ChecklistItem
  Domain/              # pure logic: streaks, progress, scheduling rules (no SwiftUI/SwiftData imports)
  Data/                # repository protocols + SwiftData implementations + plist importer
  Features/
    Today/             # TodayView + TodayViewModel + TodayRoute + TodayViewFactory
    Habits/            # habit list, detail, 7-day view + HabitsRoute + HabitsViewFactory
    Lists/             # checklists + items (ported) + ListsRoute + ListsViewFactory
    Stats/             # streaks / history
  Core/
    Navigation/        # AppRoute (wraps feature routes), AppCoordinator, ViewFactory
    DesignSystem/      # colors, spacing, reusable components
    Extensions/
  Resources/           # assets, localization
  Tests/               # Swift Testing target
```

## Conventions

- No force-unwrapping (`!`) and no `try!` in production code. Handle/propagate errors.
- Every `View` has a `#Preview`. Use in-memory SwiftData containers for previews and tests.
- Localization-ready: user-facing strings use `LocalizedStringKey` / string catalogs. Layouts must be RTL-safe (use leading/trailing, not left/right) — Arabic support may be added later.
- Accessibility: label controls, support Dynamic Type, don't encode meaning in color alone.
- Adaptive layout: a single `AppCoordinator` drives a root `NavigationSplitView` (sidebar = sections, detail = a `NavigationStack` bound to the coordinator's typed path). It collapses on iPhone and expands on iPad/Mac. Views navigate only through coordinator intents; Mac menu commands and shortcuts call the same intents.
- Small, focused commits with clear messages. One logical change per commit.

## Data migration (do not skip)

The old version stored a `[Checklist]` array as `CheckLists.plist` in the documents directory, plus `UserDefaults` keys (`ChecklistIndex`, `FirstTime`, `ChecklistItemID`). On first launch of the new version, read that plist using the legacy `Codable` shapes, insert the data into SwiftData, then set a migration flag so it never runs twice. Existing users must not lose their lists.

## Working style for Claude Code

- **Plan first.** For any non-trivial task, show a short plan and the diffs, and wait for approval before applying.
- Stay within the phase you were asked to do. Don't scope-creep into later phases.
- Write tests for domain logic (streaks, progress, migration) as you build it.
- After each phase, make sure the project builds and tell me how to run/verify it.
