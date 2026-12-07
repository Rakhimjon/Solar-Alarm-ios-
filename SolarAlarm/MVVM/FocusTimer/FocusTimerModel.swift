//
//  FocusTimerModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum FocusTimerModel {
    static let presets = [15, 25, 45, 60]

    /// Pomodoro: a short break after each focus, a long one after every 4th.
    /// The user picks both lengths; these are the defaults and the choices.
    static let shortBreakMinutes = 5
    static let longBreakMinutes = 10
    static let shortBreakChoices = [3, 5, 10, 15]
    static let longBreakChoices = [10, 15, 20, 30]
    static let sessionsPerLongBreak = 4

    enum Phase: Equatable {
        case focus
        case rest
    }

    /// Break length after the `session`-th finished focus (1-based).
    static func breakMinutes(afterSession session: Int, short: Int, long: Int) -> Int {
        session > 0 && session.isMultiple(of: sessionsPerLongBreak) ? long : short
    }

    /// The first prayer (sunrise is not one) strictly inside `start...end`.
    static func prayer(in times: [SolarTime], from start: Date, to end: Date) -> SolarTime? {
        times
            .filter { $0.event != .sunrise && $0.date > start && $0.date < end }
            .min { $0.date < $1.date }
    }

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
