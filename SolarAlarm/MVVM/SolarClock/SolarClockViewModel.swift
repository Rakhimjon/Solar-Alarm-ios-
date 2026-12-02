//
//  SolarClockViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//

import Foundation

@MainActor
@Observable
final class SolarClockViewModel {
    private(set) var state: SolarClockModel.State = .loading
    /// Tomorrow's cycle, for the countdown after Xufton.
    private(set) var tomorrow: DaySolarCycle?
    /// Prayers with at least one enabled alarm linked to them.
    private(set) var alarmedEvents: Set<SolarEvent> = []

    let settings: SettingsStore
    private let repository: SolarRepository
    private let alarms: AlarmRepository
    private let onCreateAlarm: (SolarEvent) -> Void
    private let onOpenSettings: () -> Void

    init(settings: SettingsStore, repository: SolarRepository, alarms: AlarmRepository, onCreateAlarm: @escaping (SolarEvent) -> Void, onOpenSettings: @escaping () -> Void) {
        self.settings = settings
        self.repository = repository
        self.alarms = alarms
        self.onCreateAlarm = onCreateAlarm
        self.onOpenSettings = onOpenSettings
    }

    var region: Region { settings.region }

    func load() async {
        let today = Date.now
        let cycle = repository.cycle(for: today, region: region)
        state = .loaded(cycle)
        if let next = Calendar.current.date(byAdding: .day, value: 1, to: today) {
            tomorrow = repository.cycle(for: next, region: region)
        }
    }

    /// Reloads when the day has rolled over since the last load.
    func tick(_ now: Date) async {
        if case .loaded(let cycle) = state, !Calendar.current.isDate(cycle.day, inSameDayAs: now) {
            await load()
        }
    }

    func didSelectRegion(_ region: Region) async {
        settings.region = region
        state = .loading
        await load()
    }

    /// The next time across today and tomorrow.
    func nextTime(after now: Date) -> SolarTime? {
        guard case .loaded(let cycle) = state else { return nil }
        return cycle.next(after: now) ?? tomorrow?.times.first
    }

    func refreshAlarms() {
        alarmedEvents = Set(alarms.all().filter(\.isEnabled).compactMap(\.linkedEvent))
    }

    func didTapCreateAlarm(_ event: SolarEvent) { onCreateAlarm(event) }

    func didTapSettings() { onOpenSettings() }
}
