//
//  DaySolarCycle.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The six times of one day. "Next" and the sun's position are computed for
//  a given moment, so the screen can tick without fetching again.
//

import Foundation

nonisolated struct DaySolarCycle: Hashable, Sendable {
    let day: Date
    let times: [SolarTime]
    /// Where the times came from, shown under the list.
    let source: Source

    enum Source: String, Sendable {
        case islomUz = "islom.uz usuli"
    }

    func time(of event: SolarEvent) -> Date? {
        times.first { $0.event == event }?.date
    }

    /// The first time after `now`, or nil when the day is over.
    func next(after now: Date) -> SolarTime? {
        times.first { $0.date > now }
    }

    /// 0 at sunrise, 1 at sunset; clamped outside daylight.
    func dayProgress(at now: Date) -> Double {
        guard let rise = time(of: .sunrise), let set = time(of: .maghrib), set > rise else { return 0 }
        if now <= rise { return 0 }
        if now >= set { return 1 }
        return now.timeIntervalSince(rise) / set.timeIntervalSince(rise)
    }

    /// True between sunrise and sunset.
    func isDaylight(at now: Date) -> Bool {
        let p = dayProgress(at: now)
        return p > 0 && p < 1
    }
}
