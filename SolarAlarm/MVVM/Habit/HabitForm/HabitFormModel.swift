//
//  HabitFormModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum HabitFormModel {
    enum ReminderKind: String, CaseIterable, Identifiable {
        case none, prayer, time
        var id: String { rawValue }
        var title: String {
            switch self {
            case .none: "Yo'q"
            case .prayer: "Namoz vaqti"
            case .time: "Aniq vaqt"
            }
        }
    }

    struct Draft: Equatable {
        var name = ""
        var symbol = "star.fill"
        var color: HabitColor = .amber
        var weekdays: [Int] = []
        var dailyTarget = 1
        var reminderKind: ReminderKind = .none
        var reminderEvent: SolarEvent = .fajr
        var reminderOffset = 0
        /// Only hour and minute are used.
        var reminderTime = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now) ?? .now

        init() {}

        init(_ habit: Habit) {
            name = habit.name
            symbol = habit.icon
            color = habit.color
            weekdays = habit.weekdays
            dailyTarget = habit.dailyTarget
            if let event = habit.reminderEvent {
                reminderKind = .prayer
                reminderEvent = event
                reminderOffset = habit.reminderOffset
            } else if let minutes = habit.reminderMinutes {
                reminderKind = .time
                reminderTime = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
            }
        }

        var isValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}
