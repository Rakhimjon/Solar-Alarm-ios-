//
//  HabitFormModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum HabitFormModel {
    struct Draft: Equatable {
        var name = ""
        var symbol = "star.fill"
        var color: HabitColor = .amber
        var weekdays: [Int] = []
        var dailyTarget = 1
        var reminderEvent: SolarEvent?
        var reminderOffset = 0

        init() {}

        init(_ habit: Habit) {
            name = habit.name
            symbol = habit.icon
            color = habit.color
            weekdays = habit.weekdays
            dailyTarget = habit.dailyTarget
            reminderEvent = habit.reminderEvent
            reminderOffset = habit.reminderOffset
        }

        var isValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}
