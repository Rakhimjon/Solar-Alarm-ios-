//
//  HabitStreakTests.swift
//  SolarAlarmTests
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Ported from the Flutter app's test/features/habit/habit_streak_test.dart.
//

import Foundation
import Testing
@testable import SolarAlarm

struct HabitStreakTests {
    private func day(_ d: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: d, hour: 12)) ?? .now
    }

    private func keys(_ days: [Int]) -> [String] {
        days.map { DayKey.string(for: day($0)) }
    }

    @Test func dailyStreakEndingToday() {
        let habit = Habit(name: "daily", createdAt: day(20), completedDays: keys([24, 25, 26]))
        #expect(habit.currentStreak(today: day(26)) == 3)
    }

    @Test func openTodayDoesNotBreakStreak() {
        let habit = Habit(name: "daily", createdAt: day(20), completedDays: keys([24, 25]))
        #expect(habit.currentStreak(today: day(26)) == 2)
    }

    @Test func weekdayHabitKeepsStreakOverWeekend() {
        let habit = Habit(name: "weekdays", weekdays: [1, 2, 3, 4, 5], createdAt: day(23), completedDays: keys([23, 24, 25, 26, 27]))
        #expect(habit.currentStreak(today: day(27)) == 5)
        #expect(habit.currentStreak(today: day(28)) == 5)
        #expect(habit.currentStreak(today: day(29)) == 5)
    }

    @Test func bestStreakSurvivesGap() {
        let habit = Habit(name: "gap", createdAt: day(20), completedDays: keys([20, 21, 22, 24, 25, 26]))
        #expect(habit.bestStreak(today: day(26)) == 3)
    }

    @Test func emptyHabitHasZeroStreak() {
        let habit = Habit(name: "empty", createdAt: day(20))
        #expect(habit.currentStreak(today: day(26)) == 0)
        #expect(habit.bestStreak(today: day(26)) == 0)
    }

    @Test func toggleAddsAndRemovesDay() {
        let habit = Habit(name: "t", createdAt: day(20))
        habit.toggle(day(21))
        #expect(habit.isDone(on: day(21)))
        habit.toggle(day(21))
        #expect(!habit.isDone(on: day(21)))
    }

    @Test func weekdayNumberingStartsMonday() {
        // 23 Nov 2026 is a Monday.
        #expect(DayKey.weekday(of: day(23)) == 1)
        #expect(DayKey.weekday(of: day(29)) == 7)
    }

    @Test func multiTapReachesTargetThenWraps() {
        let habit = Habit(name: "water", createdAt: day(20), dailyTarget: 3)
        habit.toggle(day(21))
        habit.toggle(day(21))
        #expect(habit.count(on: day(21)) == 2)
        #expect(!habit.isDone(on: day(21)))
        habit.toggle(day(21))
        #expect(habit.isDone(on: day(21)))
        habit.toggle(day(21))
        #expect(habit.count(on: day(21)) == 0)
        #expect(!habit.isDone(on: day(21)))
    }

    @Test func loweringTargetMarksPartialDaysDone() {
        let habit = Habit(name: "water", createdAt: day(20), dailyTarget: 3)
        habit.setCount(2, on: day(21))
        habit.setDailyTarget(2)
        #expect(habit.isDone(on: day(21)))
    }

    @Test func strengthSurvivesOneMiss() {
        let all = Habit(name: "a", createdAt: day(1), completedDays: keys(Array(1...26)))
        let missed = Habit(name: "b", createdAt: day(1), completedDays: keys(Array(1...26).filter { $0 != 25 }))
        #expect(all.strength(today: day(26)) > 0.7)
        #expect(missed.strength(today: day(26)) > 0.6)
        #expect(missed.strength(today: day(26)) < all.strength(today: day(26)))
        // An open today does not lower the score.
        #expect(all.strength(today: day(27)) == all.strength(today: day(26)))
    }

    @Test func dayKeyRoundTrips() {
        #expect(DayKey.date(from: DayKey.string(for: day(9))) == Calendar.current.startOfDay(for: day(9)))
    }
}
