//
//  HabitListView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  "Odatlar": a HabitKit-style card per habit with its grid and a big
//  check for today.
//

import SwiftUI

struct HabitListView: View {
    @State private var viewModel: HabitListViewModel

    init(viewModel: HabitListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.s12) {
                if !viewModel.habits.isEmpty {
                    summary
                }
                ForEach(viewModel.habits) { habit in
                    card(habit)
                }
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(Color.solarBackground)
        .overlay {
            if viewModel.habits.isEmpty && viewModel.showsArchive {
                EmptyStateView(
                    symbol: "archivebox",
                    title: "Arxiv bo'sh",
                    message: "Arxivlangan odatlar tarixi bilan shu yerda saqlanadi.",
                    actionTitle: "Odatlarga qaytish",
                    action: { viewModel.showsArchive = false }
                )
            } else if viewModel.habits.isEmpty {
                EmptyStateView(
                    symbol: "square.grid.3x3.fill",
                    title: "Birinchi odatingiz",
                    message: "Har kuni bajargan odatingiz rangli katakka aylanadi. Zanjirni uzmang!",
                    actionTitle: "Odat qo'shish",
                    action: viewModel.didTapAdd
                )
            }
        }
        .navigationTitle(viewModel.showsArchive ? "Arxiv" : "Odatlar")
        .toolbar {
            if !viewModel.habits.isEmpty {
                ToolbarItem(placement: .topBarLeading) {
                Picker("Ko'rinish", selection: $viewModel.layout) {
                    Image(systemName: "square.grid.3x3").tag(HabitListModel.Layout.grid)
                        .accessibilityLabel("To'r")
                    Image(systemName: "rectangle.grid.1x2").tag(HabitListModel.Layout.compact)
                        .accessibilityLabel("Ixcham")
                }
                .pickerStyle(.segmented)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(viewModel.showsArchive ? "Odatlar" : "Arxiv",
                       systemImage: viewModel.showsArchive ? "archivebox.fill" : "archivebox") {
                    viewModel.showsArchive.toggle()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Qo'shish", systemImage: "plus", action: viewModel.didTapAdd)
                    .accessibilityIdentifier("habit_add")
            }
        }
        .sheet(item: $viewModel.form) { request in
            HabitFormView(viewModel: viewModel.formViewModel(for: request))
        }
        .onAppear { viewModel.load() }
    }

    private var summary: some View {
        let (done, total) = viewModel.todaySummary
        return Text("Bugun \(done) / \(total)")
            .font(.appBody)
            .foregroundStyle(Color.solarTextMuted)
            .contentTransition(.numericText())
            .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("habit_summary")
    }

    private func card(_ habit: Habit) -> some View {
        let isDone = habit.isDone(on: .now)
        let tint = habit.color.color
        return VStack(alignment: .leading, spacing: AppSpacing.s12) {
            HStack(spacing: AppSpacing.s12) {
                Image(systemName: habit.icon)
                    .font(.title3)
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(tint.opacity(0.15), in: .rect(cornerRadius: 12))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: AppSpacing.s4) {
                    Text(habit.name)
                        .font(.appHeadline)
                        .foregroundStyle(Color.solarTextPrimary)
                        .lineLimit(2)
                    Text("\(habit.currentStreak()) kun ketma-ket")
                        .font(.appCaption)
                        .foregroundStyle(Color.solarTextMuted)
                }
                Spacer()
                if habit.isScheduled(on: .now) && !habit.isArchived {
                    Button { viewModel.didToggle(habit) } label: {
                        Group {
                            if habit.dailyTarget > 1 && !isDone {
                                Text("\(habit.count(on: .now))/\(habit.dailyTarget)")
                                    .font(.headline.monospacedDigit())
                            } else {
                                Image(systemName: "checkmark")
                                    .font(.title3.weight(.bold))
                            }
                        }
                            .foregroundStyle(isDone ? .white : tint)
                            .frame(width: 44, height: 44)
                            .background(isDone ? tint : .clear, in: .circle)
                            .overlay { Circle().strokeBorder(isDone ? .clear : tint.opacity(0.5), lineWidth: 1.5) }
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.success, trigger: isDone) { _, new in new }
                    .accessibilityLabel(isDone ? "Bajarildi, bekor qilish"
                                        : habit.dailyTarget > 1 ? "\(habit.count(on: .now)) / \(habit.dailyTarget), yana bir marta belgilash"
                                        : "Bugun bajarildi deb belgilash")
                    .accessibilityIdentifier("habit_check")
                }
            }
            switch viewModel.layout {
            case .grid:
                HabitGrid(habit: habit)
            case .compact:
                weekStrip(habit)
            }
        }
        .solarCard()
        .contentShape(.rect)
        .onTapGesture { viewModel.didSelect(habit) }
        .accessibilityAction(named: "Batafsil") { viewModel.didSelect(habit) }
    }

    private func weekStrip(_ habit: Habit) -> some View {
        let calendar = Calendar.current
        let days = (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: .now) }
        return HStack(spacing: AppSpacing.s8) {
            ForEach(days, id: \.self) { day in
                let done = habit.isDone(on: day)
                Button { viewModel.didToggle(habit, on: day) } label: {
                    VStack(spacing: AppSpacing.s4) {
                        Text(DayKey.shortNames[DayKey.weekday(of: day)] ?? "")
                            .font(.caption2)
                            .foregroundStyle(Color.solarTextMuted)
                        RoundedRectangle(cornerRadius: 10)
                            .fill(habit.tileColor(on: day))
                            .overlay {
                                if calendar.isDateInToday(day) && !done {
                                    RoundedRectangle(cornerRadius: 10).strokeBorder(habit.color.color, lineWidth: 2)
                                }
                            }
                            .frame(height: 36)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide).day())): \(done ? "bajarilgan" : habit.count(on: day) > 0 ? "\(habit.count(on: day)) / \(habit.dailyTarget)" : "bajarilmagan")")
            }
        }
    }
}

#Preview {
    NavigationStack {
        HabitListView(viewModel: AppContainer.preview.makeHabitListViewModel(router: AppRouter()))
    }
}
