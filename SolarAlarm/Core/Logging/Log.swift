//
//  Log.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Thin OSLog wrapper for app events.
//

import OSLog

nonisolated enum Log {
    static let alarm = Logger(subsystem: "uz.solaralarm.app", category: "alarm")
    static let solar = Logger(subsystem: "uz.solaralarm.app", category: "solar")
    static let data = Logger(subsystem: "uz.solaralarm.app", category: "data")
}
