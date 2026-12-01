//
//  PlanFormModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum PlanFormModel {
    static let categories = ["Ish", "O'qish", "Sport", "Ibodat", "Shaxsiy"]
    static let minutePresets = [15, 25, 45, 60, 90]

    struct Draft: Equatable {
        var title = ""
        var targetMinutes = 25
        var category: String?
        var useTimer = true

        init() {}

        init(_ task: PlanTask) {
            title = task.title
            targetMinutes = task.targetMinutes
            category = task.category
            useTimer = task.useTimer
        }

        var isValid: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}
