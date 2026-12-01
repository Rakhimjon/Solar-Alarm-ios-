//
//  PlanFormView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import SwiftUI

struct PlanFormView: View {
    @State private var viewModel: PlanFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: PlanFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s24) {
                    TextField("Nima qilasiz?", text: $viewModel.draft.title, axis: .vertical)
                        .font(.appTitle)
                        .accessibilityIdentifier("plan_title_field")
                        .padding(AppSpacing.s16)
                        .background(Color.solarCard, in: .rect(cornerRadius: 14))

                    group("Turkum") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppSpacing.s8) {
                                ForEach(PlanFormModel.categories, id: \.self) { category in
                                    Button {
                                        viewModel.draft.category = viewModel.draft.category == category ? nil : category
                                    } label: {
                                        ChipLabel(title: category, isSelected: viewModel.draft.category == category)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    Toggle(isOn: $viewModel.draft.useTimer) {
                        Label("Qumsoat bilan bajarish", systemImage: "hourglass")
                            .font(.appBody)
                    }
                    .tint(Color.solarPrimary)
                    .solarCard()

                    if viewModel.draft.useTimer {
                        group("Maqsad: \(viewModel.draft.targetMinutes) daqiqa") {
                            HStack(spacing: AppSpacing.s8) {
                                ForEach(PlanFormModel.minutePresets, id: \.self) { minutes in
                                    Button { viewModel.draft.targetMinutes = minutes } label: {
                                        ChipLabel(title: "\(minutes)", isSelected: viewModel.draft.targetMinutes == minutes)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            Stepper("Aniq vaqt", value: $viewModel.draft.targetMinutes, in: 5...240, step: 5)
                                .font(.appBody)
                        }
                    }
                }
                .padding(AppSpacing.s16)
            }
            .background(Color.solarBackground)
            .navigationTitle(viewModel.isEditing ? "Rejani tahrirlash" : "Yangi reja")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Bekor", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Saqlash", systemImage: "checkmark", action: viewModel.didTapSave)
                        .disabled(!viewModel.draft.isValid)
                        .accessibilityIdentifier("plan_save")
                }
            }
        }
        .presentationDetents([.large])
    }

    private func group(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Text(title)
                .font(.appHeadline)
                .foregroundStyle(Color.solarTextMuted)
            content()
        }
    }
}
