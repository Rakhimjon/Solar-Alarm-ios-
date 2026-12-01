//
//  AlarmIntents.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Buttons on the system alarm alert. They run in the app's process.
//
//  iOS always lets Stop end the ring, so a mission alarm stopped without
//  the mission rings again a minute later, until the mission is solved in
//  the app.
//

import AlarmKit
import AppIntents
import Foundation

/// Stop. For a mission alarm, schedules a repeat ring in a minute.
struct StopAlarmIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "To'xtatish"
    static let isDiscoverable = false

    @Parameter(title: "Alarm ID") var alarmID: String
    @Parameter(title: "Mission") var requiresMission: Bool

    init() {}

    init(alarmID: UUID, requiresMission: Bool) {
        self.alarmID = alarmID.uuidString
        self.requiresMission = requiresMission
    }

    func perform() async throws -> some IntentResult {
        guard let id = UUID(uuidString: alarmID) else { return .result() }
        try? AlarmManager.shared.stop(id: id)
        if requiresMission {
            await AlarmScheduler.shared.scheduleMissionRepeat(after: id)
        }
        return .result()
    }
}

/// Opens the app on the ringing screen, where the mission is solved.
struct OpenRingingIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Missiyani yechish"
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground

    @Parameter(title: "Alarm ID") var alarmID: String

    init() {}

    init(alarmID: UUID) {
        self.alarmID = alarmID.uuidString
    }

    func perform() async throws -> some IntentResult {
        .result()
    }
}
