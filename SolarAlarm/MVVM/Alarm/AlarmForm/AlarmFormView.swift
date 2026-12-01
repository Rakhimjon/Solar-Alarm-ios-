//
//  AlarmFormView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  New / edit alarm: a clock time, or a solar time with an offset.
//

import SwiftUI

struct AlarmFormView: View {
    @State private var viewModel: AlarmFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: AlarmFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                timeSection
                Section("Takrorlash") {
                    WeekdayPicker(selection: $viewModel.draft.repeatDays)
                        .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    Text(DayKey.scheduleText(viewModel.draft.repeatDays, emptyMeansEveryDay: false))
                        .font(.appCaption)
                        .foregroundStyle(Color.solarTextMuted)
                }
                Section {
                    TextField("Nomi (masalan, Ish)", text: $viewModel.draft.label)
                        .font(.appBody)
                        .accessibilityIdentifier("alarm_label_field")
                    Picker("Ovoz", selection: $viewModel.draft.sound) {
                        ForEach(AlarmSound.allCases) { Text($0.title).tag($0) }
                    }
                } header: {
                    Text("Sozlamalar")
                }
                Section {
                    Toggle(isOn: $viewModel.draft.requiresMission) {
                        Label("Quyosh missiyasi", systemImage: "sun.max.fill")
                    }
                    .tint(Color.solarPrimary)
                } footer: {
                    Text("O'chirish uchun quyoshga 5 marta bosish kerak. To'xtatilsa, 1 daqiqadan so'ng qayta chalinadi.")
                }
                if let error = viewModel.error {
                    Section { Text(error).foregroundStyle(Color.solarDanger) }
                }
                if viewModel.isEditing {
                    Section {
                        Button("Uyg'otgichni o'chirish", role: .destructive) { viewModel.didTapDelete() }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.solarBackground)
            .navigationTitle(viewModel.isEditing ? "Tahrirlash" : "Yangi uyg'otgich")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Bekor", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Saqlash", systemImage: "checkmark") { Task { await viewModel.didTapSave() } }
                        .disabled(viewModel.isSaving)
                        .accessibilityIdentifier("alarm_save")
                }
            }
            .task { await viewModel.loadCycle() }
        }
    }

    @ViewBuilder
    private var timeSection: some View {
        Section {
            Toggle(isOn: Binding(get: { viewModel.draft.linkedEvent != nil }, set: { viewModel.didToggleSolarLink($0) })) {
                Label("Quyosh vaqtiga bog'lash", systemImage: "sun.horizon.fill")
            }
            .tint(Color.solarPrimary)
            .accessibilityIdentifier("alarm_solar_toggle")
            if let event = viewModel.draft.linkedEvent {
                Picker("Vaqt", selection: Binding(get: { event }, set: { viewModel.draft.linkedEvent = $0 })) {
                    ForEach(SolarEvent.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                Stepper(value: $viewModel.draft.offsetMinutes, in: -120...120, step: 5) {
                    Text(offsetText(viewModel.draft.offsetMinutes))
                }
                Picker("Hudud", selection: $viewModel.draft.region) {
                    ForEach(Region.allCases) { Text($0.rawValue).tag($0) }
                }
                if let preview = viewModel.solarPreview {
                    HStack {
                        Text("Bugun chalinadi")
                            .foregroundStyle(Color.solarTextMuted)
                        Spacer()
                        Text(preview, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                            .font(.appTime)
                            .foregroundStyle(Color.solarPrimary)
                    }
                }
            } else {
                DatePicker("Vaqt", selection: $viewModel.draft.time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func offsetText(_ minutes: Int) -> String {
        if minutes == 0 { return "Aynan vaqtida" }
        return "\(abs(minutes)) daqiqa \(minutes < 0 ? "oldin" : "keyin")"
    }
}
