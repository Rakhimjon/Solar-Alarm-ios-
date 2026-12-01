//
//  SolarAlarmMetadata.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Data AlarmKit carries with each scheduled alarm. Compiled into both the
//  app and the widget extension, which draws the alarm's Live Activity.
//

import AlarmKit

nonisolated struct SolarAlarmMetadata: AlarmMetadata {
    /// The user's label ("Bomdod", "Ish", …).
    var label: String
    /// True when the alarm stops only after the sun-tap mission is solved.
    var requiresMission: Bool
    /// SF Symbol shown in the Live Activity.
    var symbol: String
}
