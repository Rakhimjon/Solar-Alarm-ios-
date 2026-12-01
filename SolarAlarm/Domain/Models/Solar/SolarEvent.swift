//
//  SolarEvent.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

nonisolated enum SolarEvent: String, CaseIterable, Codable, Identifiable, Sendable {
    case fajr, sunrise, dhuhr, asr, maghrib, isha

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fajr: "Bomdod"
        case .sunrise: "Quyosh chiqishi"
        case .dhuhr: "Peshin"
        case .asr: "Asr"
        case .maghrib: "Shom"
        case .isha: "Xufton"
        }
    }

    var symbol: String {
        switch self {
        case .fajr: "sun.horizon.fill"
        case .sunrise: "sunrise.fill"
        case .dhuhr: "sun.max.fill"
        case .asr: "sun.min.fill"
        case .maghrib: "sunset.fill"
        case .isha: "moon.stars.fill"
        }
    }
}
