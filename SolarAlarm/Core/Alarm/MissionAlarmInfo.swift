//
//  MissionAlarmInfo.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Label and sound of a mission alarm, kept so a repeat ring scheduled from
//  the Stop intent (without the database) sounds and reads the same.
//

import Foundation

nonisolated struct MissionAlarmInfo: Codable, Sendable {
    var label: String
    var sound: AlarmSound

    func save(_ id: UUID, defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: "alarm.mission.\(id.uuidString)")
    }

    static func load(_ id: UUID, defaults: UserDefaults) -> MissionAlarmInfo? {
        guard let data = defaults.data(forKey: "alarm.mission.\(id.uuidString)") else { return nil }
        return try? JSONDecoder().decode(MissionAlarmInfo.self, from: data)
    }
}
