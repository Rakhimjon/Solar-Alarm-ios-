//
//  HabitDetailModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum HabitDetailModel {
    struct Stats: Equatable {
        let current: Int
        let best: Int
        let total: Int
        /// Last 30 days, 0…1.
        let rate: Double
        /// Loop-style habit strength, 0…1.
        let strength: Double
    }

    struct Note: Identifiable, Equatable {
        let id: String
        let day: Date
        let text: String
    }

    /// Newest first, at most `limit`.
    static func notes(of habit: Habit, limit: Int = 10) -> [Note] {
        habit.notes.keys.sorted(by: >).prefix(limit).compactMap { key in
            guard let day = DayKey.date(from: key), let text = habit.notes[key] else { return nil }
            return Note(id: key, day: day, text: text)
        }
    }

    /// Cells of one month view: nil pads the first week to Monday.
    static func monthDays(for month: Date, calendar: Calendar = .current) -> [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let count = calendar.range(of: .day, in: .month, for: month)?.count
        else { return [] }
        let lead = DayKey.weekday(of: interval.start, calendar: calendar) - 1
        let days = (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        return Array(repeating: nil, count: lead) + days.map { Optional($0) }
    }
}
