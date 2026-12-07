//
//  HabitFormView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import SwiftUI

struct HabitFormView: View {
    @State private var viewModel: HabitFormViewModel
    @State private var pickedColor = false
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
                        VStack(alignment: .leading, spacing: AppSpacing.s16) {
                            ForEach(HabitIcon.groups) { group in
                                VStack(alignment: .leading, spacing: AppSpacing.s8) {
                                    Text(group.title)
                                        .font(.appCaption)
                                        .foregroundStyle(Color.solarTextMuted)
                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 5), spacing: AppSpacing.s8) {
                                        ForEach(group.icons) { icon in iconButton(icon) }
                                    }
                                }
                            }
                        }
                    }
                    section("Rang") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s8), count: 5), spacing: AppSpacing.s12) {
                            ForEach(HabitColor.allCases) { color in
                                Button {
                                    viewModel.draft.color = color
                                    pickedColor = true
                                } label: {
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
                                .accessibilityLabel("\(color.name), \(color.meaning)")
                                .accessibilityAddTraits(viewModel.draft.color == color ? .isSelected : [])
                            }
                        }
                        Text("\(viewModel.draft.color.name): \(viewModel.draft.color.meaning)")
                            .font(.appCaption)
                            .foregroundStyle(Color.solarTextMuted)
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
                            Picker("Eslatma", selection: $viewModel.draft.reminderKind) {
                                ForEach(HabitFormModel.ReminderKind.allCases) { Text($0.title).tag($0) }
                            }
                            .pickerStyle(.segmented)
                            switch viewModel.draft.reminderKind {
                            case .none:
                                EmptyView()
                            case .prayer:
                                Picker("Namoz vaqti", selection: $viewModel.draft.reminderEvent) {
                                    ForEach(SolarEvent.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Stepper(value: $viewModel.draft.reminderOffset, in: -120...120, step: 5) {
                                    Text(offsetText(viewModel.draft.reminderOffset))
                                        .font(.appBody)
                                }
                            case .time:
                                DatePicker("Vaqt", selection: $viewModel.draft.reminderTime, displayedComponents: .hourAndMinute)
                                    .font(.appBody)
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
            Image(systemName: viewModel.draft.symbol)
                .font(.title)
                .foregroundStyle(viewModel.draft.color.color)
                .frame(width: 64, height: 64)
                .background(viewModel.draft.color.color.opacity(0.2), in: .rect(cornerRadius: 18))
            Text(viewModel.draft.name.isEmpty ? "Yangi odat" : viewModel.draft.name)
                .font(.appTitle)
                .foregroundStyle(viewModel.draft.name.isEmpty ? Color.solarTextMuted : Color.solarTextPrimary)
        }
        .accessibilityHidden(true)
    }

    /// Picking an icon also picks its color, until the user chooses a color
    /// themselves or is editing a habit that already has one.
    private func iconButton(_ icon: HabitIcon) -> some View {
        let isSelected = viewModel.draft.symbol == icon.symbol
        let tint = viewModel.draft.color.color
        return Button {
            viewModel.draft.symbol = icon.symbol
            if !pickedColor && !viewModel.isEditing { viewModel.draft.color = icon.color }
        } label: {
            Image(systemName: icon.symbol)
                .font(.title3)
                .foregroundStyle(isSelected ? tint : Color.solarTextPrimary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(isSelected ? tint.opacity(0.2) : Color.solarCard, in: .rect(cornerRadius: 14))
                .overlay {
                    if isSelected { RoundedRectangle(cornerRadius: 14).strokeBorder(tint, lineWidth: 2) }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(icon.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
