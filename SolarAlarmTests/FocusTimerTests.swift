//
//  FocusTimerTests.swift
//  SolarAlarmTests
//
//  Created by Rakhim Abdullayev on 07.12.2026.
//

import Foundation
import Testing
@testable import SolarAlarm

struct FocusTimerTests {
    private let base = Date(timeIntervalSinceReferenceDate: 0)

    private func at(_ minutes: Double) -> Date { base.addingTimeInterval(minutes * 60) }

    @Test func everyFourthSessionGetsLongBreak() {
        let breaks = (1...8).map { FocusTimerModel.breakMinutes(afterSession: $0, short: 5, long: 15) }
        #expect(breaks == [5, 5, 5, 15, 5, 5, 5, 15])
    }

    @Test func prayerInsideSessionIsFound() {
        let times = [SolarTime(event: .dhuhr, date: at(30)), SolarTime(event: .asr, date: at(10))]
        // The earliest one wins, whatever the array order.
        #expect(FocusTimerModel.prayer(in: times, from: at(0), to: at(60))?.event == .asr)
    }

    @Test func sunriseAndOutsideTimesAreIgnored() {
        let times = [
            SolarTime(event: .sunrise, date: at(10)),
            SolarTime(event: .fajr, date: at(-5)),
            SolarTime(event: .dhuhr, date: at(25)),
        ]
        #expect(FocusTimerModel.prayer(in: times, from: at(0), to: at(25)) == nil)
    }
}
