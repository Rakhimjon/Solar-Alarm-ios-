//
//  HabitFormView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import SwiftUI

struct HabitFormView: View {
    @State private var viewModel: HabitFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: HabitFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s24) {
                    preview
                    section("Nomi") {
                        TextField("Masalan, 20 bet kitob o'qish", text: $viewModel.draft.name)
                            .font(.appBody)
                            .accessibilityIdentifier("habit_name_field")
                            .padding(AppSpacing.s16)
                            .background(Color.solarCard, in: .rect(cornerRadius: 14))
                    }
                    section("Belgi") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 5), spacing: AppSpacing.s8) {
                            ForEach(HabitFormModel.emojis, id: \.self) { emoji in
                                Button { viewModel.draft.emoji = emoji } label: {
                                    Text(emoji)
                                        .font(.title2)
                                        .frame(maxWidth: .infinity, minHeight: 52)
                                        .background(viewModel.draft.emoji == emoji ? viewModel.draft.color.color.opacity(0.25) : Color.solarCard,
                                                    in: .rect(cornerRadius: 14))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(viewModel.draft.emoji == emoji ? .isSelected : [])
                            }
                        }
                    }
                    section("Rang") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 5), spacing: AppSpacing.s12) {
                            ForEach(HabitColor.allCases) { color in
                                Button { viewModel.draft.color = color } label: {
                                    Circle()
                                        .fill(color.color)
                                        .frame(width: 44, height: 44)
                                        .overlay {
                                            if viewModel.draft.color == color {
                                                Image(systemName: "checkmark").font(.headline).foregroundStyle(.white)
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Rang \(color.rawValue + 1)")
                                .accessibilityAddTraits(viewModel.draft.color == color ? .isSelected : [])
                            }
                        }
                    }
                    section("Kunlar") {
                        WeekdayPicker(selection: $viewModel.draft.weekdays, tint: viewModel.draft.color.color)
                        Text(DayKey.scheduleText(viewModel.draft.weekdays, emptyMeansEveryDay: true))
                            .font(.appCaption)
                            .foregroundStyle(Color.solarTextMuted)
                    }
                    section("Kuniga") {
                        Stepper(value: $viewModel.draft.dailyTarget, in: 1...20) {
                            Text(viewModel.draft.dailyTarget == 1 ? "1 marta" : "\(viewModel.draft.dailyTarget) marta")
                                .font(.appBody)
                        }
                        .padding(AppSpacing.s16)
                        .background(Color.solarCard, in: .rect(cornerRadius: 14))
                    }
                    section("Eslatma") {
                        VStack(spacing: AppSpacing.s12) {
                            Picker("Namoz vaqti", selection: $viewModel.draft.reminderEvent) {
                                Text("Yo'q").tag(SolarEvent?.none)
                                ForEach(SolarEvent.allCases) { Label($0.title, systemImage: $0.symbol).tag(Optional($0)) }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            if viewModel.draft.reminderEvent != nil {
                                Stepper(value: $viewModel.draft.reminderOffset, in: -120...120, step: 5) {
                                    Text(offsetText(viewModel.draft.reminderOffset))
                                        .font(.appBody)
                                }
                            }
                        }
                        .padding(AppSpacing.s16)
                        .background(Color.solarCard, in: .rect(cornerRadius: 14))
                        .tint(viewModel.draft.color.color)
                    }
                }
                .padding(AppSpacing.s16)
            }
            .background(Color.solarBackground)
            .sensoryFeedback(.selection, trigger: viewModel.draft.color)
            .navigationTitle(viewModel.isEditing ? "Odatni tahrirlash" : "Yangi odat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Bekor", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Saqlash", systemImage: "checkmark", action: viewModel.didTapSave)
                        .disabled(!viewModel.draft.isValid)
                        .accessibilityIdentifier("habit_save")
                }
            }
        }
    }

    private var preview: some View {
        HStack(spacing: AppSpacing.s12) {
            Text(viewModel.draft.emoji)
                .font(.largeTitle)
                .frame(width: 64, height: 64)
                .background(viewModel.draft.color.color.opacity(0.2), in: .rect(cornerRadius: 18))
            Text(viewModel.draft.name.isEmpty ? "Yangi odat" : viewModel.draft.name)
                .font(.appTitle)
                .foregroundStyle(viewModel.draft.name.isEmpty ? Color.solarTextMuted : Color.solarTextPrimary)
        }
        .accessibilityHidden(true)
    }

    private func offsetText(_ minutes: Int) -> String {
        if minutes == 0 { return "Aynan vaqtida" }
        return "\(abs(minutes)) daqiqa \(minutes < 0 ? "oldin" : "keyin")"
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Text(title)
                .font(.appHeadline)
                .foregroundStyle(Color.solarTextMuted)
            content()
        }
    }
}
