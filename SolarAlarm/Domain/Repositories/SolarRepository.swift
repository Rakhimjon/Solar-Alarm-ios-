//
//  SolarRepository.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  One day's times for a region, computed with the islom.uz method. No
//  network: islom.uz itself calculates in the browser, so this matches it
//  and never fails, and alarms can always be resolved.
//

import Foundation

nonisolated struct SolarRepository: Sendable {
    let calculator: AstronomicalCalculator

    init(calculator: AstronomicalCalculator = .init()) {
        self.calculator = calculator
    }

    func cycle(for day: Date, region: Region) -> DaySolarCycle {
        calculator.cycle(for: day, latitude: region.latitude, longitude: region.longitude)
    }

    /// Next time `event` + `offset` happens after `now` on an allowed weekday.
    func nextOccurrence(of event: SolarEvent, offsetMinutes: Int, repeatDays: [Int], region: Region, after now: Date) -> Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        for dayOffset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            if !repeatDays.isEmpty && !repeatDays.contains(DayKey.weekday(of: day)) { continue }
            guard let time = cycle(for: day, region: region).time(of: event) else { continue }
            let candidate = time.addingTimeInterval(TimeInterval(offsetMinutes * 60))
            if candidate > now { return candidate }
        }
        return nil
    }
}
