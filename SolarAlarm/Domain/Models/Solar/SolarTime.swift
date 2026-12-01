//
//  SolarTime.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

nonisolated struct SolarTime: Identifiable, Hashable, Sendable {
    let event: SolarEvent
    let date: Date

    var id: SolarEvent { event }
}
