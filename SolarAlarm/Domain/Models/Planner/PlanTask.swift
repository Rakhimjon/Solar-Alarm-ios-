//
//  PlanTask.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  A task for the day with a focus target in minutes. The hourglass adds to
//  `completedMinutes` as focus sessions finish.
//

import Foundation
import SwiftData

@Model
final class PlanTask {
    @Attribute(.unique) var id: UUID
    var title: String
    var targetMinutes: Int
    var completedMinutes: Int
    var isCompleted: Bool
    var useTimer: Bool
    var category: String?
    var createdAt: Date
    var day: Date

    init(
        id: UUID = UUID(),
        title: String,
        targetMinutes: Int = 25,
        completedMinutes: Int = 0,
        isCompleted: Bool = false,
        useTimer: Bool = true,
        category: String? = nil,
        createdAt: Date = .now,
        day: Date = Calendar.current.startOfDay(for: .now)
    ) {
        self.id = id
        self.title = title
        self.targetMinutes = targetMinutes
        self.completedMinutes = completedMinutes
        self.isCompleted = isCompleted
        self.useTimer = useTimer
        self.category = category
        self.createdAt = createdAt
        self.day = day
    }

    var progress: Double {
        guard targetMinutes > 0 else { return isCompleted ? 1 : 0 }
        return min(Double(completedMinutes) / Double(targetMinutes), 1)
    }

    /// Adds focused minutes; reaching the target completes the task.
    func addFocus(minutes: Int) {
        completedMinutes += minutes
        if completedMinutes >= targetMinutes { isCompleted = true }
    }
}
