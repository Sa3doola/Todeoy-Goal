//
//  HabitDetailView.swift
//  Todeoy
//
//  Detail screen for a single habit, reached by tapping a habit on Today. Shows
//  identity, today's status, the current streak, and a 7-day completion strip. Holds
//  no business logic — all derived state comes from the view model.
//

import SwiftUI

struct HabitDetailView: View {
    @State private var viewModel: HabitDetailViewModel

    init(viewModel: HabitDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if let habit = viewModel.habit {
                content(for: habit)
            } else {
                HabitNotFoundView()
            }
        }
        .task { viewModel.load() }
    }

    @ViewBuilder
    private func content(for habit: Habit) -> some View {
        List {
            SwiftUI.Section {
                HStack(spacing: Spacing.m) {
                    Image(systemName: habit.iconName)
                        .font(.largeTitle)
                        .foregroundStyle(Color.appAccent)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(habit.name)
                            .font(.title2.bold())
                        Text(habit.kind == .prayer ? "Prayer" : "Habit")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, Spacing.s)
            }

            SwiftUI.Section("Today") {
                Label(
                    viewModel.isCompletedToday ? "Completed" : "Not completed",
                    systemImage: viewModel.isCompletedToday ? "checkmark.circle.fill" : "circle"
                )
                .foregroundStyle(viewModel.isCompletedToday ? Color.appSuccess : Color.secondary)

                Label {
                    Text(streakText(viewModel.currentStreak))
                } icon: {
                    Image(systemName: "flame.fill").foregroundStyle(.orange)
                }
            }

            SwiftUI.Section("Last 7 Days") {
                WeekStrip(days: viewModel.weekSummary)
                    .padding(.vertical, Spacing.s)
            }
        }
        .navigationTitle(habit.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func streakText(_ streak: Int) -> String {
        switch streak {
        case 0: "No current streak"
        case 1: "1 day streak"
        default: "\(streak) day streak"
        }
    }
}

/// Shown when a habit id no longer resolves (e.g. it was deleted).
struct HabitNotFoundView: View {
    var body: some View {
        ContentUnavailableView(
            "Habit Not Found",
            systemImage: "questionmark.circle",
            description: Text("This habit may have been deleted.")
        )
    }
}

// MARK: - Week strip

private struct WeekStrip: View {
    let days: [DayCompletion]

    var body: some View {
        HStack(spacing: Spacing.s) {
            ForEach(days) { day in
                VStack(spacing: Spacing.xs) {
                    Text(weekdayInitial(day.date))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Image(systemName: day.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(day.isCompleted ? Color.appSuccess : Color.secondary.opacity(0.4))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityLabel(for: day))
            }
        }
    }

    private func weekdayInitial(_ date: Date) -> String {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        let index = Calendar.current.component(.weekday, from: date) - 1
        return symbols.indices.contains(index) ? symbols[index] : ""
    }

    private func accessibilityLabel(for day: DayCompletion) -> String {
        let formatted = day.date.formatted(.dateTime.weekday(.wide))
        return "\(formatted): \(day.isCompleted ? "completed" : "not completed")"
    }
}

#Preview {
    let dependencies = AppDependencies.makePreview()
    let id = (try? dependencies.habits.habits())?.first?.id ?? UUID()
    NavigationStack {
        HabitDetailView(
            viewModel: HabitDetailViewModel(repository: dependencies.habits, habitID: id)
        )
    }
}
