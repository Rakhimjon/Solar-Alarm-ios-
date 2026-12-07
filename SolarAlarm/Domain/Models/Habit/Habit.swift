//
//  Habit.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  A habit done up to `dailyTarget` times per day; a day counts as done once
//  it reaches the target. Streak rules match the Flutter app: an unscheduled
//  day is skipped, and today not done yet does not break the streak.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var name: String
    /// Emoji from before icons existed; new habits use `symbol`.
    var emoji: String
    /// SF Symbol name; empty on habits saved before icons existed.
    var symbol: String = ""
    var colorIndex: Int
    /// 1 = Monday … 7 = Sunday; empty = every day.
    var weekdays: [Int]
    var createdAt: Date
    /// "yyyy-MM-dd" keys of completed days.
    var completedDays: [String]
    var sortOrder: Int
    /// Taps needed per day (HabitKit's "completions per day").
    var dailyTarget: Int = 1
    /// Taps per "yyyy-MM-dd" key. Days without an entry come from `completedDays`.
    var counts: [String: Int] = [:]
    /// One short note per "yyyy-MM-dd" key.
    var notes: [String: String] = [:]
    var isArchived: Bool = false
    /// `SolarEvent` raw value the reminder follows; nil = no reminder.
    var reminderEventRaw: String?
    var reminderOffset: Int = 0
    /// Clock-time reminder as minutes after midnight; nil = none. Used
    /// instead of `reminderEventRaw` when the user picks a plain time.
    var reminderMinutes: Int?

    init(
        id: UUID = UUID(),
        name: String,
        symbol: String = "star.fill",
        color: HabitColor = .amber,
        weekdays: [Int] = [],
        createdAt: Date = .now,
        completedDays: [String] = [],
        sortOrder: Int = 0,
        dailyTarget: Int = 1
    ) {
        self.id = id
        self.name = name
        self.emoji = ""
        self.symbol = symbol
        self.colorIndex = color.rawValue
        self.weekdays = weekdays
        self.createdAt = createdAt
        self.completedDays = completedDays
        self.sortOrder = sortOrder
        self.dailyTarget = max(1, dailyTarget)
    }

    /// The SF Symbol to draw, mapping an old emoji when there is no symbol yet.
    var icon: String {
        symbol.isEmpty ? (HabitIcon.legacy[emoji] ?? "star.fill") : symbol
    }

    /// Fill for a past day's tile: the habit color means done, a lighter tint
    /// means partly done, gray means missed, a faint gray means not scheduled.
    func tileColor(on day: Date) -> Color {
        let progress = progress(on: day)
        if progress >= 1 { return color.color }
        if progress > 0 { return color.color.opacity(0.3 + 0.5 * progress) }
        let created = Calendar.current.startOfDay(for: createdAt)
        let scheduled = isScheduled(on: day) && day >= created
        return Color.gray.opacity(scheduled ? 0.2 : 0.08)
    }

    var color: HabitColor {
        get { HabitColor(rawValue: colorIndex) ?? .amber }
        set { colorIndex = newValue.rawValue }
    }

    var scheduleText: String { DayKey.scheduleText(weekdays, emptyMeansEveryDay: true) }

    func isScheduled(on day: Date) -> Bool {
        weekdays.isEmpty || weekdays.contains(DayKey.weekday(of: day))
    }

    func isDone(on day: Date) -> Bool {
        completedDays.contains(DayKey.string(for: day))
    }

    var reminderEvent: SolarEvent? {
        get { reminderEventRaw.flatMap(SolarEvent.init(rawValue:)) }
        set { reminderEventRaw = newValue?.rawValue }
    }

    func count(on day: Date) -> Int {
        let key = DayKey.string(for: day)
        return counts[key] ?? (completedDays.contains(key) ? dailyTarget : 0)
    }

    /// 0…1 share of the daily target.
    func progress(on day: Date) -> Double {
        min(1, Double(count(on: day)) / Double(max(1, dailyTarget)))
    }

    /// One more tap; past the target it wraps to zero, like HabitKit.
    func toggle(_ day: Date) {
        let current = count(on: day)
        setCount(current >= dailyTarget ? 0 : current + 1, on: day)
    }

    func setCount(_ value: Int, on day: Date) {
        let key = DayKey.string(for: day)
        counts[key] = value > 0 ? value : nil
        completedDays.removeAll { $0 == key }
        if value >= dailyTarget { completedDays.append(key) }
    }

    /// Changes the target and re-marks the days that have a tap count.
    func setDailyTarget(_ value: Int) {
        dailyTarget = max(1, value)
        for (key, value) in counts {
            completedDays.removeAll { $0 == key }
            if value >= dailyTarget { completedDays.append(key) }
        }
    }

    func note(on day: Date) -> String? { notes[DayKey.string(for: day)] }

    func setNote(_ text: String, on day: Date) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        notes[DayKey.string(for: day)] = clean.isEmpty ? nil : clean
    }

    /// Loop Habit Tracker's score, 0…1: each scheduled day pulls the score
    /// toward its progress, so one miss lowers it a little instead of
    /// resetting it. Today counts only once it is done.
    func strength(today: Date = .now, calendar: Calendar = .current) -> Double {
        let multiplier = pow(0.5, 1.0 / 13.0)
        let end = calendar.startOfDay(for: today)
        var cursor = calendar.startOfDay(for: createdAt)
        var score = 0.0
        while cursor <= end {
            if isScheduled(on: cursor) && (cursor < end || isDone(on: cursor)) {
                score = score * multiplier + progress(on: cursor) * (1 - multiplier)
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return score
    }

    var totalCompletions: Int { completedDays.count }

    func currentStreak(today: Date = .now, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: createdAt)
        var cursor = calendar.startOfDay(for: today)
        if isScheduled(on: cursor) && !isDone(on: cursor) {
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        var streak = 0
        while cursor >= start {
            if isScheduled(on: cursor) {
                guard isDone(on: cursor) else { break }
                streak += 1
            }
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }

    func bestStreak(today: Date = .now, calendar: Calendar = .current) -> Int {
        let end = calendar.startOfDay(for: today)
        var cursor = calendar.startOfDay(for: createdAt)
        var best = 0
        var current = 0
        while cursor <= end {
            if isScheduled(on: cursor) {
                if isDone(on: cursor) {
                    current += 1
                    best = max(best, current)
                } else if cursor < end {
                    // Today not done yet does not end a run.
                    current = 0
                }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return best
    }

    /// Share of scheduled days done in the last `days` days, 0…1.
    func completionRate(days: Int = 30, today: Date = .now, calendar: Calendar = .current) -> Double {
        let end = calendar.startOfDay(for: today)
        let start = max(calendar.startOfDay(for: createdAt), calendar.date(byAdding: .day, value: -(days - 1), to: end) ?? end)
        var scheduled = 0
        var done = 0
        var cursor = start
        while cursor <= end {
            if isScheduled(on: cursor) {
                scheduled += 1
                if isDone(on: cursor) { done += 1 }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return scheduled == 0 ? 0 : Double(done) / Double(scheduled)
    }
}
