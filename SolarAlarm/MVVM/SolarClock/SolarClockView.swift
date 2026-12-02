//
//  SolarClockView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  "Namoz": the next time, large, with how long until it, then the six
//  times as a plain list. The bell on each row sets an alarm for that time
//  and is filled when one is already on.
//

import SwiftUI

struct SolarClockView: View {
    @State private var viewModel: SolarClockViewModel
    @Environment(\.dynamicTypeSize) private var typeSize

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
        .navigationSubtitle(todayText)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { regionMenu }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Sozlamalar", systemImage: "gearshape") { viewModel.didTapSettings() }
                    .accessibilityIdentifier("solar_settings")
            }
        }
        .task { await viewModel.load() }
        .onAppear { viewModel.refreshAlarms() }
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
        let hasAlarm = viewModel.alarmedEvents.contains(time.event)
        let clock = Text(time.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
            .monospacedDigit()
            .lineLimit(1)
            .fixedSize()
        return HStack {
            // At accessibility sizes the name goes above the time so neither breaks.
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: AppSpacing.s4) {
                    Text(time.event.title)
                    clock
                }
                Spacer()
            } else {
                Text(time.event.title)
                Spacer()
                clock
            }
            Circle()
                .fill(isNext ? Color.solarPrimary : .clear)
                .frame(width: 6, height: 6)
                .padding(.leading, AppSpacing.s8)
            Button("Uyg'otgich qo'yish", systemImage: hasAlarm ? "bell.fill" : "bell") {
                viewModel.didTapCreateAlarm(time.event)
            }
            .labelStyle(.iconOnly)
            .foregroundStyle(hasAlarm ? Color.solarPrimary : Color.solarTextMuted)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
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
        .accessibilityValue(hasAlarm ? "Uyg'otgich bor" : "")
        .accessibilityAction(named: "Uyg'otgich qo'yish") { viewModel.didTapCreateAlarm(time.event) }
        .accessibilityIdentifier("solar_alarm_\(time.event.rawValue)")
    }

    /// "2-dekabr, chorshanba · 11 Jumodul-avval 1448".
    private var todayText: String {
        let uz = Locale(identifier: "uz_Latn_UZ")
        var hijri = Date.FormatStyle(date: .long, time: .omitted, locale: uz, calendar: Calendar(identifier: .islamicUmmAlQura))
        hijri.timeZone = .current
        let gregorian = Date.now.formatted(.dateTime.day().month(.wide).weekday(.wide).locale(uz))
        return "\(gregorian) · \(Date.now.formatted(hijri))"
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
