//
//  PlanListView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  "Rejalar": the day's tasks with a focus target and a progress bar;
//  "Boshlash" hands a task to the hourglass.
//

import SwiftUI

struct PlanListView: View {
    @State private var viewModel: PlanListViewModel

    init(viewModel: PlanListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            dayHeader
            ForEach(viewModel.tasks) { task in
                row(task)
                    .swipeActions {
                        Button("O'chirish", systemImage: "trash", role: .destructive) { viewModel.didDelete(task) }
                    }
                    .swipeActions(edge: .leading) {
                        Button(task.isCompleted ? "Qaytarish" : "Bajarildi", systemImage: "checkmark") { viewModel.didToggleDone(task) }
                            .tint(Color.solarSuccess)
                    }
            }
        }
        .listStyle(.plain)
        .listRowSpacing(AppSpacing.s8)
        .scrollContentBackground(.hidden)
        .background(Color.solarBackground)
        .overlay {
            if viewModel.tasks.isEmpty {
                EmptyStateView(
                    symbol: "checklist",
                    title: "Reja bo'sh",
                    message: "Kun uchun 3 ta muhim ishni yozing va qumsoat bilan bajaring.",
                    actionTitle: "Reja qo'shish",
                    action: viewModel.didTapAdd
                )
                .padding(.top, 120)
            }
        }
        .navigationTitle("Rejalar")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Qo'shish", systemImage: "plus", action: viewModel.didTapAdd)
                    .accessibilityIdentifier("plan_add")
            }
        }
        .sheet(item: $viewModel.form) { request in
            PlanFormView(viewModel: viewModel.formViewModel(for: request))
        }
        .onAppear { viewModel.load() }
    }

    private var dayHeader: some View {
        VStack(spacing: AppSpacing.s12) {
            HStack {
                Button("Oldingi kun", systemImage: "chevron.left") { viewModel.didChangeDay(by: -1) }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
                Spacer()
                VStack(spacing: AppSpacing.s4) {
                    Text(viewModel.day, format: .dateTime.weekday(.wide))
                        .font(.appCaption)
                        .foregroundStyle(Color.solarTextMuted)
                    Text(viewModel.day, format: .dateTime.day().month(.wide))
                        .font(.appTitle)
                        .foregroundStyle(Color.solarTextPrimary)
                }
                .onTapGesture(perform: viewModel.didTapToday)
                Spacer()
                Button("Keyingi kun", systemImage: "chevron.right") { viewModel.didChangeDay(by: 1) }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.solarPrimary)
            if !viewModel.tasks.isEmpty {
                HStack {
                    stat("\(viewModel.doneCount)/\(viewModel.tasks.count)", "bajarildi")
                    Divider().frame(height: 32)
                    stat("\(viewModel.focusedMinutes)", "daqiqa fokus")
                }
            }
        }
        .solarCard()
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
    }

    private func stat(_ value: String, _ title: String) -> some View {
        VStack(spacing: AppSpacing.s4) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold).monospacedDigit())
                .foregroundStyle(Color.solarTextPrimary)
            Text(title)
                .font(.appCaption)
                .foregroundStyle(Color.solarTextMuted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func row(_ task: PlanTask) -> some View {
        HStack(spacing: AppSpacing.s12) {
            Button { viewModel.didToggleDone(task) } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                    .foregroundStyle(task.isCompleted ? Color.solarSuccess : Color.solarTextMuted)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Bajarilgan" : "Bajarildi deb belgilash")
            .accessibilityIdentifier("plan_done")
            .sensoryFeedback(.success, trigger: task.isCompleted) { _, new in new }

            Button { viewModel.didSelect(task) } label: {
                VStack(alignment: .leading, spacing: AppSpacing.s8) {
                    Text(task.title)
                        .font(.appHeadline)
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? Color.solarTextMuted : Color.solarTextPrimary)
                    if task.useTimer {
                        ProgressView(value: task.progress)
                            .tint(Color.solarPrimary)
                        Text("\(task.completedMinutes) / \(task.targetMinutes) daq\(task.category.map { " · \($0)" } ?? "")")
                            .font(.appCaption)
                            .foregroundStyle(Color.solarTextMuted)
                    } else if let category = task.category {
                        Text(category)
                            .font(.appCaption)
                            .foregroundStyle(Color.solarTextMuted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            if task.useTimer && !task.isCompleted {
                Button { viewModel.didTapStart(task) } label: {
                    Image(systemName: "play.fill")
                        .font(.headline)
                        .foregroundStyle(Color.solarPrimaryText)
                        .frame(width: 44, height: 44)
                        .background(Color.solarPrimarySoft, in: .circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(task.title): qumsoatni boshlash")
                .accessibilityIdentifier("plan_start")
            }
        }
        .solarCard(padding: AppSpacing.s12)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
    }
}

#Preview {
    NavigationStack {
        PlanListView(viewModel: AppContainer.preview.makePlanListViewModel(onStartFocus: { _ in }))
    }
}
