//
//  AlarmItem.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  A user alarm. Either a plain clock time, or linked to a solar event with
//  an offset ("Bomdoddan 10 daqiqa oldin"), in which case `hour`/`minute`
//  hold the last resolved time for display.
//

import Foundation
import SwiftData

@Model
final class AlarmItem {
    @Attribute(.unique) var id: UUID
    var hour: Int
    var minute: Int
    var label: String
    var isEnabled: Bool
    var soundRaw: String
    /// 1 = Monday … 7 = Sunday; empty = one time.
    var repeatDays: [Int]
    var requiresMission: Bool
    var linkedEventRaw: String?
    var solarOffsetMinutes: Int
    var regionRaw: String
    var createdAt: Date
    /// When AlarmKit was last told to ring; a passed one-time alarm turns off.
    var scheduledFor: Date?

    init(
        id: UUID = UUID(),
        hour: Int,
        minute: Int,
        label: String = "Uyg'otgich",
        isEnabled: Bool = true,
        sound: AlarmSound = .loudBeep,
        repeatDays: [Int] = [],
        requiresMission: Bool = false,
        linkedEvent: SolarEvent? = nil,
        solarOffsetMinutes: Int = 0,
        region: Region = .toshkent,
        createdAt: Date = .now
    ) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.label = label
        self.isEnabled = isEnabled
        self.soundRaw = sound.rawValue
        self.repeatDays = repeatDays
        self.requiresMission = requiresMission
        self.linkedEventRaw = linkedEvent?.rawValue
        self.solarOffsetMinutes = solarOffsetMinutes
        self.regionRaw = region.rawValue
        self.createdAt = createdAt
    }

    var sound: AlarmSound {
        get { AlarmSound(rawValue: soundRaw) ?? .loudBeep }
        set { soundRaw = newValue.rawValue }
    }

    var linkedEvent: SolarEvent? {
        get { linkedEventRaw.flatMap(SolarEvent.init(rawValue:)) }
        set { linkedEventRaw = newValue?.rawValue }
    }

    var region: Region {
        get { Region(rawValue: regionRaw) ?? .toshkent }
        set { regionRaw = newValue.rawValue }
    }

    var timeText: String { String(format: "%02d:%02d", hour, minute) }

    var repeatText: String { DayKey.scheduleText(repeatDays, emptyMeansEveryDay: false) }

    /// "Bomdoddan 10 daq oldin", or nil for a plain alarm.
    var solarLinkText: String? {
        guard let event = linkedEvent else { return nil }
        let offset = solarOffsetMinutes
        if offset == 0 { return "\(event.title) vaqtida" }
        return "\(event.title)dan \(abs(offset)) daq \(offset < 0 ? "oldin" : "keyin")"
    }

    /// Next clock-time ring after `now` (plain alarms only).
    func nextOccurrence(after now: Date, calendar: Calendar = .current) -> Date {
        AlarmItem.nextOccurrence(hour: hour, minute: minute, repeatDays: repeatDays, after: now, calendar: calendar)
    }

    nonisolated static func nextOccurrence(
        hour: Int,
        minute: Int,
        repeatDays: [Int],
        after now: Date,
        calendar: Calendar = .current
    ) -> Date {
        let start = calendar.startOfDay(for: now)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start),
                  let candidate = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
            else { continue }
            if !repeatDays.isEmpty && !repeatDays.contains(DayKey.weekday(of: day, calendar: calendar)) { continue }
            if candidate > now { return candidate }
        }
        return now.addingTimeInterval(86_400)
    }
}
