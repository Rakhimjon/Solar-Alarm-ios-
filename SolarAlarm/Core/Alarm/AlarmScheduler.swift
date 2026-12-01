//
//  AlarmScheduler.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The only place that talks to AlarmKit. A plain alarm is a relative
//  (weekly or one-time) schedule; a solar-linked alarm is a fixed date the
//  repository recomputes each day.
//

import AlarmKit
import Foundation
import SwiftUI

// Stateless (all state lives in AlarmKit and UserDefaults), so it is
// Sendable and runs off the main actor, where AlarmManager expects calls.
nonisolated final class AlarmScheduler: Sendable {
    static let shared = AlarmScheduler()

    private var manager: AlarmManager { .shared }
    private var defaults: UserDefaults { .standard }
    /// Repeat-ring id → the user alarm it stands in for.
    private let repeatsKey = "alarm.missionRepeats"
    static let snoozeSeconds: TimeInterval = 5 * 60

    var isAuthorized: Bool { manager.authorizationState == .authorized }
    var isDenied: Bool { manager.authorizationState == .denied }

    /// Asks once; returns whether alarms may be scheduled.
    func requestAuthorization() async -> Bool {
        switch manager.authorizationState {
        case .authorized: return true
        case .denied: return false
        case .notDetermined:
            return (try? await manager.requestAuthorization()) == .authorized
        @unknown default: return false
        }
    }

    var updates: some AsyncSequence<[Alarm], Never> { manager.alarmUpdates }

    var scheduledIDs: Set<UUID> { Set(((try? manager.alarms) ?? []).map(\.id)) }

    func alarm(_ id: UUID) -> Alarm? {
        try? manager.alarms.first { $0.id == id }
    }

    /// Schedules (or replaces) `item`. `fixedDate` is set for solar alarms.
    func schedule(_ item: AlarmItem, fixedDate: Date?) async throws {
        cancel(item.id)
        let when: Alarm.Schedule
        if let fixedDate {
            when = .fixed(fixedDate)
        } else {
            let time = Alarm.Schedule.Relative.Time(hour: item.hour, minute: item.minute)
            let days = item.repeatDays.sorted().compactMap(Self.weekday)
            when = .relative(.init(time: time, repeats: days.isEmpty ? .never : .weekly(days)))
        }
        try await schedule(
            id: item.id,
            schedule: when,
            label: item.label,
            symbol: item.linkedEvent?.symbol ?? "alarm.fill",
            requiresMission: item.requiresMission,
            sound: item.sound
        )
    }

    func cancel(_ id: UUID) {
        try? manager.cancel(id: id)
    }

    /// Ends a ring for good (mission solved, or a plain Stop in the app).
    func stop(_ id: UUID) {
        try? manager.stop(id: id)
        clearRepeats(of: originalID(for: id))
    }

    /// Snoozes the ringing alarm for `snoozeSeconds`.
    func snooze(_ id: UUID) {
        try? manager.countdown(id: id)
    }

    /// The user alarm behind `id`, which may be a mission repeat.
    func originalID(for id: UUID) -> UUID {
        repeats[id.uuidString].flatMap(UUID.init(uuidString:)) ?? id
    }

    func scheduleMissionRepeat(after id: UUID) async {
        let original = originalID(for: id)
        let repeatID = UUID()
        let descriptor = MissionAlarmInfo.load(original, defaults: defaults)
        do {
            try await schedule(
                id: repeatID,
                schedule: .fixed(.now.addingTimeInterval(60)),
                label: descriptor?.label ?? "Uyg'otgich",
                symbol: "sun.max.fill",
                requiresMission: true,
                sound: descriptor?.sound ?? .loudBeep
            )
            var map = repeats
            map[repeatID.uuidString] = original.uuidString
            defaults.set(map, forKey: repeatsKey)
        } catch {
            Log.alarm.error("Mission repeat failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// A one-shot countdown that rings when a focus session ends, even with
    /// the app closed.
    func scheduleTimer(id: UUID, seconds: TimeInterval, title: String) async {
        let stop = AlarmButton(text: "Tayyor", textColor: .white, systemImageName: "checkmark.circle")
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(
                alert: .init(title: LocalizedStringResource(stringLiteral: title), stopButton: stop),
                countdown: .init(title: "Fokus")
            ),
            metadata: SolarAlarmMetadata(label: title, requiresMission: false, symbol: "hourglass"),
            tintColor: Color(red: 0.98, green: 0.57, blue: 0.24)
        )
        do {
            _ = try await manager.schedule(id: id, configuration: .timer(duration: seconds, attributes: attributes, sound: .named(AlarmSound.gentleChime.rawValue)))
        } catch {
            Log.alarm.error("Focus timer failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: Private

    private var repeats: [String: String] {
        defaults.dictionary(forKey: repeatsKey) as? [String: String] ?? [:]
    }

    private func clearRepeats(of original: UUID) {
        var map = repeats
        for (repeatID, owner) in map where owner == original.uuidString {
            if let id = UUID(uuidString: repeatID) { try? manager.cancel(id: id) }
            map[repeatID] = nil
        }
        defaults.set(map, forKey: repeatsKey)
    }

    private func schedule(
        id: UUID,
        schedule: Alarm.Schedule,
        label: String,
        symbol: String,
        requiresMission: Bool,
        sound: AlarmSound
    ) async throws {
        let stop = AlarmButton(text: "To'xtatish", textColor: .white, systemImageName: "stop.circle")
        let alert: AlarmPresentation.Alert
        if requiresMission {
            let mission = AlarmButton(text: "Missiya", textColor: .white, systemImageName: "sun.max.fill")
            alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: label), stopButton: stop,
                                            secondaryButton: mission, secondaryButtonBehavior: .custom)
        } else {
            let snooze = AlarmButton(text: "5 daqiqa", textColor: .white, systemImageName: "zzz")
            alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: label), stopButton: stop,
                                            secondaryButton: snooze, secondaryButtonBehavior: .countdown)
        }
        let countdown = AlarmPresentation.Countdown(title: "Kechiktirildi")
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert, countdown: countdown),
            metadata: SolarAlarmMetadata(label: label, requiresMission: requiresMission, symbol: symbol),
            tintColor: Color(red: 0.98, green: 0.57, blue: 0.24)
        )
        let configuration = AlarmManager.AlarmConfiguration<SolarAlarmMetadata>(
            countdownDuration: .init(preAlert: nil, postAlert: Self.snoozeSeconds),
            schedule: schedule,
            attributes: attributes,
            stopIntent: StopAlarmIntent(alarmID: id, requiresMission: requiresMission),
            secondaryIntent: requiresMission ? OpenRingingIntent(alarmID: id) : nil,
            sound: .named(sound.rawValue)
        )
        _ = try await manager.schedule(id: id, configuration: configuration)
        if requiresMission {
            MissionAlarmInfo(label: label, sound: sound).save(id, defaults: defaults)
        }
        Log.alarm.info("Scheduled \(id.uuidString, privacy: .public)")
    }

    private static func weekday(_ day: Int) -> Locale.Weekday? {
        switch day {
        case 1: .monday
        case 2: .tuesday
        case 3: .wednesday
        case 4: .thursday
        case 5: .friday
        case 6: .saturday
        case 7: .sunday
        default: nil
        }
    }
}
