//
//  AlarmScheduleTests.swift
//  SolarAlarmTests
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation
import Testing
@testable import SolarAlarm

struct AlarmScheduleTests {
    private func date(_ d: Int, _ h: Int, _ m: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: d, hour: h, minute: m)) ?? .now
    }

    @Test func oneTimeLaterTodayRingsToday() {
        let next = AlarmItem.nextOccurrence(hour: 7, minute: 0, repeatDays: [], after: date(25, 6, 0))
        #expect(next == date(25, 7, 0))
    }

    @Test func oneTimeEarlierRingsTomorrow() {
        let next = AlarmItem.nextOccurrence(hour: 7, minute: 0, repeatDays: [], after: date(25, 8, 0))
        #expect(next == date(26, 7, 0))
    }

    @Test func weekdaysSkipWeekend() {
        // Friday 27 Nov 2026 after 7:00 → Monday 30 Nov.
        let next = AlarmItem.nextOccurrence(hour: 7, minute: 0, repeatDays: [1, 2, 3, 4, 5], after: date(27, 8, 0))
        #expect(next == date(30, 7, 0))
    }

    @Test func solarLinkText() {
        let item = AlarmItem(hour: 5, minute: 40, linkedEvent: .fajr, solarOffsetMinutes: -10)
        #expect(item.solarLinkText == "Bomdoddan 10 daq oldin")
    }

    @Test func draftKeepsSolarOffsetOnlyWhenLinked() {
        var draft = AlarmFormModel.Draft.new(region: .toshkent, linkedTo: nil)
        draft.offsetMinutes = 15
        let item = AlarmItem(hour: 0, minute: 0)
        draft.apply(to: item)
        #expect(item.solarOffsetMinutes == 0)
        #expect(item.label == "Uyg'otgich")
    }
}
