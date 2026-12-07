//
//  HabitIconTests.swift
//  SolarAlarmTests
//
//  Created by Rakhim Abdullayev on 02.12.2026.
//

import Testing
import SwiftUI
@testable import SolarAlarm

struct HabitIconTests {
    /// A misspelled symbol draws nothing, so every name must resolve.
    @Test func everySymbolExists() {
        let names = HabitIcon.all.map(\.symbol) + Array(HabitIcon.legacy.values)
        for name in names {
            #expect(UIImage(systemName: name) != nil, "\(name) is not an SF Symbol")
        }
    }

    @Test func oldEmojiHabitGetsMatchingIcon() {
        let habit = Habit(name: "Suv", symbol: "")
        habit.emoji = "💧"
        #expect(habit.icon == "drop.fill")
    }

    @Test func missedDayIsGrayNotHabitColor() {
        let start = Calendar.current.date(byAdding: .day, value: -3, to: .now) ?? .now
        let habit = Habit(name: "x", color: .green, createdAt: start)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
        #expect(habit.tileColor(on: yesterday) == Color.gray.opacity(0.2))
        habit.toggle(yesterday)
        #expect(habit.tileColor(on: yesterday) == HabitColor.green.color)
    }
}

struct HabitReminderTimeTests {
    @Test func clockTimeFiresAtThatMinute() {
        let day = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 2)) ?? .now
        let cycle = SolarRepository().cycle(for: day, region: .toshkent)
        let fire = HabitReminders.fireDate(event: nil, offset: 0, minutes: 21 * 60 + 30, on: day, cycle: cycle)
        let parts = fire.map { Calendar.current.dateComponents([.day, .hour, .minute], from: $0) }
        #expect(parts?.day == 2 && parts?.hour == 21 && parts?.minute == 30)
    }

    @Test func prayerTimeUsesOffset() {
        let day = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 2)) ?? .now
        let cycle = SolarRepository().cycle(for: day, region: .toshkent)
        let fajr = cycle.time(of: .fajr)
        let fire = HabitReminders.fireDate(event: .fajr, offset: -10, minutes: nil, on: day, cycle: cycle)
        #expect(fire == fajr?.addingTimeInterval(-600))
    }
}
