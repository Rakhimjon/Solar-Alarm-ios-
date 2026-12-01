//
//  FocusTimerModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum FocusTimerModel {
    static let presets = [15, 25, 45, 60]

    enum Status: Equatable {
        case idle
        case running(endsAt: Date)
        case paused(remaining: TimeInterval)
        case completed
    }

    struct LinkedTask: Equatable {
        let id: UUID
        let title: String
    }
}
