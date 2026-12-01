//
//  SolarClockView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  "Namoz": the next time, large, with how long until it, then the six
//  times as a plain list. Long-press a time to set an alarm for it.
//

import SwiftUI

struct SolarClockView: View {
    @State private var viewModel: SolarClockViewModel

    init(viewModel: SolarClockViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s32) {
                    switch viewModel.state {
                    case .loading:
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 320)
                    case .loaded(let cycle):
                        let next = viewModel.nextTime(after: context.date)
                        if let next {
                            hero(next, now: context.date)
                        }
                        VStack(spacing: 0) {
                            ForEach(cycle.times) { time in
                                row(time, now: context.date, isNext: isSame(time, next))
                            }
                        }
                        Text("\(cycle.source.rawValue) · \(viewModel.region.rawValue)")
                            .font(.appCaption)
                            .foregroundStyle(Color.solarTextMuted)
                    }
                }
                .padding(.horizontal, AppSpacing.s20)
                .padding(.vertical, AppSpacing.s16)
            }
            .task(id: Calendar.current.component(.day, from: context.date)) {
                await viewModel.tick(context.date)
            }
        }
        .background(Color.solarBackground)
        .navigationTitle("Namoz")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { regionMenu }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Sozlamalar", systemImage: "gearshape") { viewModel.didTapSettings() }
                    .accessibilityIdentifier("solar_settings")
            }
        }
        .task { await viewModel.load() }
    }

    private var regionMenu: some View {
        Menu {
            Picker("Hudud", selection: Binding(
                get: { viewModel.region },
                set: { region in Task { await viewModel.didSelectRegion(region) } }
            )) {
                ForEach(Region.allCases) { Text($0.rawValue).tag($0) }
            }
        } label: {
            Text(viewModel.region.rawValue)
                .font(.appBody)
        }
        .accessibilityLabel("Hudud: \(viewModel.region.rawValue)")
        .accessibilityIdentifier("solar_region")
    }

    private func hero(_ next: SolarTime, now: Date) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            HStack(alignment: .firstTextBaseline) {
                Text(next.event.title)
                    .font(.system(.largeTitle, weight: .semibold))
                    .foregroundStyle(Color.solarTextPrimary)
                Spacer()
                Text(next.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                    .font(.system(size: 44, weight: .light).monospacedDigit())
                    .foregroundStyle(Color.solarTextPrimary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            Text(remaining(to: next.date, now: now))
                .font(.appBody)
                .foregroundStyle(Color.solarTextMuted)
                .contentTransition(.numericText(countsDown: true))
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("solar_countdown")
    }

    private func row(_ time: SolarTime, now: Date, isNext: Bool) -> some View {
        let isPast = time.date < now && !isNext
        return HStack {
            Text(time.event.title)
            Spacer()
            Text(time.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                .monospacedDigit()
            Circle()
                .fill(isNext ? Color.solarPrimary : .clear)
                .frame(width: 6, height: 6)
                .padding(.leading, AppSpacing.s8)
        }
        .font(isNext ? .system(.body, weight: .semibold) : .body)
        .foregroundStyle(isPast ? Color.solarTextMuted : Color.solarTextPrimary)
        .frame(minHeight: 48)
        .contentShape(.rect)
        .contextMenu {
            Button("Uyg'otgich qo'yish", systemImage: "alarm") { viewModel.didTapCreateAlarm(time.event) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isNext ? .isSelected : [])
        .accessibilityAction(named: "Uyg'otgich qo'yish") { viewModel.didTapCreateAlarm(time.event) }
        .accessibilityIdentifier("solar_alarm_\(time.event.rawValue)")
    }

    private func isSame(_ time: SolarTime, _ next: SolarTime?) -> Bool {
        guard let next else { return false }
        return next.event == time.event && Calendar.current.isDate(next.date, inSameDayAs: time.date)
    }

    /// "1 soat 12 daqiqadan so'ng" / "5 daqiqadan so'ng".
    private func remaining(to date: Date, now: Date) -> String {
        let minutes = max(0, Int(date.timeIntervalSince(now) / 60))
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return m == 0 ? "Hozir" : "\(m) daqiqadan so'ng" }
        return m == 0 ? "\(h) soatdan so'ng" : "\(h) soat \(m) daqiqadan so'ng"
    }
}

#Preview {
    NavigationStack {
        SolarClockView(viewModel: AppContainer.preview.makeSolarClockViewModel(onCreateAlarm: { _ in }, onOpenSettings: {}))
    }
}
