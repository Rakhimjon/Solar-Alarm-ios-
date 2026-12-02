//
//  AlarmListView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  "Uyg'otgich": big times, one toggle each, the next ring on top.
//

import SwiftUI

struct AlarmListView: View {
    @State private var viewModel: AlarmListViewModel
    @Environment(\.openURL) private var openURL

    init(viewModel: AlarmListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            if viewModel.permission == .denied {
                permissionBanner
            }
            if let error = viewModel.error {
                Text(error)
                    .font(.appCaption)
                    .foregroundStyle(Color.solarDanger)
                    .listRowBackground(Color.clear)
            }
            if let next = viewModel.nextRing {
                nextCard(next)
            }
            if viewModel.alarms.isEmpty {
                EmptyStateView(
                    symbol: "alarm",
                    title: "Uyg'otgich yo'q",
                    message: "Oddiy vaqtga yoki Bomdod kabi quyosh vaqtiga bog'langan uyg'otgich qo'shing.",
                    actionTitle: "Uyg'otgich qo'shish",
                    action: { Task { await viewModel.didTapAdd() } }
                )
                // A row, not an overlay, so it stacks below the permission banner.
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            ForEach(viewModel.alarms) { alarm in
                row(alarm)
                    .swipeActions {
                        Button("O'chirish", systemImage: "trash", role: .destructive) { viewModel.didDelete(alarm) }
                    }
            }
        }
        .listStyle(.plain)
        .listRowSpacing(AppSpacing.s8)
        .scrollContentBackground(.hidden)
        .background(Color.solarBackground)
        .navigationTitle("Uyg'otgich")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Qo'shish", systemImage: "plus") { Task { await viewModel.didTapAdd() } }
                    .accessibilityIdentifier("alarm_add")
            }
        }
        .sheet(item: $viewModel.form) { request in
            AlarmFormView(viewModel: viewModel.formViewModel(for: request))
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private func nextCard(_ date: Date) -> some View {
        HStack(spacing: AppSpacing.s12) {
            Image(systemName: "bell.badge.fill")
                .font(.title2)
                .foregroundStyle(Color.solarPrimary)
            VStack(alignment: .leading, spacing: AppSpacing.s4) {
                Text("Keyingi uyg'otgich")
                    .font(.appCaption)
                    .foregroundStyle(Color.solarTextMuted)
                Text(date, format: .relative(presentation: .named))
                    .font(.appHeadline)
                    .foregroundStyle(Color.solarTextPrimary)
            }
        }
        .solarCard(highlighted: true)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
        .accessibilityElement(children: .combine)
    }

    private func row(_ alarm: AlarmItem) -> some View {
        HStack(spacing: AppSpacing.s12) {
            Button { viewModel.didSelect(alarm) } label: {
                VStack(alignment: .leading, spacing: AppSpacing.s4) {
                    Text(alarm.timeText)
                        .font(.appTime)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(alarm.isEnabled ? Color.solarTextPrimary : Color.solarTextMuted)
                    HStack(spacing: AppSpacing.s8) {
                        if let link = alarm.solarLinkText {
                            Label(link, systemImage: alarm.linkedEvent?.symbol ?? "sun.max")
                                .foregroundStyle(Color.solarPrimary)
                        } else {
                            Text(alarm.label)
                        }
                        if alarm.requiresMission {
                            Image(systemName: "sun.max.fill")
                                .foregroundStyle(Color.solarAccent)
                                .accessibilityLabel("Missiya bilan")
                        }
                    }
                    .font(.appCaption)
                    .foregroundStyle(Color.solarTextMuted)
                    Text(alarm.repeatText)
                        .font(.appCaption)
                        .foregroundStyle(Color.solarTextMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("alarm_row")
            Toggle("Yoqilgan", isOn: Binding(
                get: { alarm.isEnabled },
                set: { on in Task { await viewModel.didToggle(alarm, on) } }
            ))
            .labelsHidden()
            .tint(Color.solarPrimary)
            .accessibilityIdentifier("alarm_toggle")
        }
        .solarCard()
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
    }

    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Label("Uyg'otgichlarga ruxsat yo'q", systemImage: "exclamationmark.triangle.fill")
                .font(.appHeadline)
                .foregroundStyle(Color.solarDanger)
            Text("Sozlamalarda Solar Alarm uchun uyg'otgichlarni yoqing, aks holda ular chalinmaydi.")
                .font(.appCaption)
                .foregroundStyle(Color.solarTextMuted)
            Button("Sozlamalarni ochish") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .font(.appHeadline)
        }
        .solarCard()
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

#Preview {
    NavigationStack {
        AlarmListView(viewModel: AppContainer.preview.makeAlarmListViewModel())
    }
}
