//
//  TodayView.swift
//  Todeoy
//
//  The Today home screen: a progress gauge plus the day's habits grouped into
//  prayers and personal habits, each with a check-off control. Tapping a row
//  navigates to the habit's detail through the coordinator; the view holds no
//  business logic.
//

import SwiftUI

struct TodayView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @State private var viewModel: TodayViewModel

    init(viewModel: TodayViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            SwiftUI.Section {
                ProgressHeader(
                    progress: viewModel.progress,
                    completed: viewModel.completedCount,
                    total: viewModel.totalCount
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            habitSection("Prayers", kind: .prayer)
            habitSection("Habits", kind: .personal)
        }
        .navigationTitle("Today")
        .task { viewModel.load() }
        .onAppear { viewModel.load() }
    }

    @ViewBuilder
    private func habitSection(_ title: LocalizedStringKey, kind: HabitKind) -> some View {
        let habits = viewModel.habits(ofKind: kind)
        if !habits.isEmpty {
            SwiftUI.Section(title) {
                ForEach(habits) { habit in
                    HabitRow(
                        habit: habit,
                        isCompleted: viewModel.isCompleted(habit),
                        streak: viewModel.streak(for: habit),
                        toggle: { viewModel.toggle(habit) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { coordinator.push(.habits(.detail(habit.id))) }
                }
            }
        }
    }
}

// MARK: - Progress header

private struct ProgressHeader: View {
    let progress: Double
    let completed: Int
    let total: Int

    var body: some View {
        HStack(spacing: Spacing.l) {
            Gauge(value: progress) {
                EmptyView()
            } currentValueLabel: {
                Text(progress, format: .percent.precision(.fractionLength(0)))
                    .font(.caption)
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(Color.appAccent)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Today")
                    .font(.headline)
                Text("\(completed) of \(total) completed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Spacing.m)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Progress: \(completed) of \(total) completed")
    }
}

// MARK: - Habit row

private struct HabitRow: View {
    let habit: Habit
    let isCompleted: Bool
    let streak: Int
    let toggle: () -> Void

    var body: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: habit.iconName)
                .font(.title3)
                .foregroundStyle(Color.appAccent)
                .frame(width: 28)

            Text(habit.name)

            Spacer()

            if streak > 0 {
                StreakBadge(streak: streak)
            }

            Button(action: toggle) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isCompleted ? Color.appSuccess : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(habit.name)
            .accessibilityValue(isCompleted ? "Completed" : "Not completed")
            .accessibilityAddTraits(isCompleted ? [.isButton, .isSelected] : .isButton)
        }
        .padding(.vertical, Spacing.xs)
    }
}

// MARK: - Streak badge

private struct StreakBadge: View {
    let streak: Int

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "flame.fill")
            Text("\(streak)")
                .font(.caption.weight(.semibold))
        }
        .font(.caption)
        .foregroundStyle(.orange)
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, 2)
        .background(.orange.opacity(0.12), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak) day streak")
    }
}

#Preview {
    NavigationStack {
        TodayView(viewModel: TodayViewModel(repository: AppDependencies.makePreview().habits))
    }
    .environment(AppCoordinator())
}
