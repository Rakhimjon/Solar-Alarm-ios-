//
//  AlarmFormModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum AlarmFormModel {
    /// Editable copy of an alarm; written back only on save.
    struct Draft: Equatable {
        var time: Date
        var label: String
        var sound: AlarmSound
        var repeatDays: [Int]
        var requiresMission: Bool
        var linkedEvent: SolarEvent?
        var offsetMinutes: Int
        var region: Region

        static func new(region: Region, linkedTo event: SolarEvent? = nil) -> Draft {
            let time = Calendar.current.date(bySettingHour: 6, minute: 0, second: 0, of: .now) ?? .now
            return Draft(time: time, label: event?.title ?? "", sound: .loudBeep, repeatDays: event == nil ? [] : Array(1...7),
                         requiresMission: false, linkedEvent: event, offsetMinutes: 0, region: region)
        }

        init(time: Date, label: String, sound: AlarmSound, repeatDays: [Int], requiresMission: Bool,
             linkedEvent: SolarEvent?, offsetMinutes: Int, region: Region) {
            self.time = time
            self.label = label
            self.sound = sound
            self.repeatDays = repeatDays
            self.requiresMission = requiresMission
            self.linkedEvent = linkedEvent
            self.offsetMinutes = offsetMinutes
            self.region = region
        }

        init(_ item: AlarmItem) {
            self.init(
                time: Calendar.current.date(bySettingHour: item.hour, minute: item.minute, second: 0, of: .now) ?? .now,
                label: item.label, sound: item.sound, repeatDays: item.repeatDays,
                requiresMission: item.requiresMission, linkedEvent: item.linkedEvent,
                offsetMinutes: item.solarOffsetMinutes, region: item.region
            )
        }

        func apply(to item: AlarmItem) {
            let c = Calendar.current.dateComponents([.hour, .minute], from: time)
            item.hour = c.hour ?? 6
            item.minute = c.minute ?? 0
            let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
            item.label = trimmed.isEmpty ? (linkedEvent?.title ?? "Uyg'otgich") : trimmed
            item.sound = sound
            item.repeatDays = repeatDays.sorted()
            item.requiresMission = requiresMission
            item.linkedEvent = linkedEvent
            item.solarOffsetMinutes = linkedEvent == nil ? 0 : offsetMinutes
            item.region = region
        }
    }
}
