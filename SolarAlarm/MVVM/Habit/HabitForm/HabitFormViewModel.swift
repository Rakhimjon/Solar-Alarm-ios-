//
//  HabitFormViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class HabitFormViewModel {
    var draft: HabitFormModel.Draft
    let isEditing: Bool

    private let habit: Habit?
    private let repository: HabitRepository
    private let onFinish: () -> Void

    init(habit: Habit?, repository: HabitRepository, onFinish: @escaping () -> Void) {
        self.habit = habit
        self.isEditing = habit != nil
        self.draft = habit.map(HabitFormModel.Draft.init) ?? .init()
        self.repository = repository
        self.onFinish = onFinish
    }

    func didTapSave() {
        guard draft.isValid else { return }
        let target = habit ?? Habit(name: "")
        target.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        target.symbol = draft.symbol
        target.color = draft.color
        // All seven days is the same as every day.
        target.weekdays = draft.weekdays.count == 7 ? [] : draft.weekdays.sorted()
        target.setDailyTarget(draft.dailyTarget)
        target.reminderEvent = draft.reminderKind == .prayer ? draft.reminderEvent : nil
        target.reminderOffset = draft.reminderKind == .prayer ? draft.reminderOffset : 0
        let time = Calendar.current.dateComponents([.hour, .minute], from: draft.reminderTime)
        target.reminderMinutes = draft.reminderKind == .time ? (time.hour ?? 8) * 60 + (time.minute ?? 0) : nil
        repository.save(target)
        onFinish()
    }
}
