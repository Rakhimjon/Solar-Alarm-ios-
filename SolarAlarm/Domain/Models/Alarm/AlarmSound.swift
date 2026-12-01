//
//  AlarmSound.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The four bundled sounds carried over from the Flutter app.
//

import Foundation

nonisolated enum AlarmSound: String, CaseIterable, Codable, Identifiable, Sendable {
    case loudBeep = "loud_beep.wav"
    case siren = "siren_alarm.wav"
    case classic = "alarm.wav"
    case gentleChime = "gentle_chime.wav"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .loudBeep: "Baland raqamli"
        case .siren: "Harbiy sirena"
        case .classic: "Klassik budilnik"
        case .gentleChime: "Yumshoq qo'ng'iroq"
        }
    }
}
