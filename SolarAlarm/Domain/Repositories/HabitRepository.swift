//
//  HabitRepository.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Habits in SwiftData. Every change also refreshes the prayer-linked
//  reminders.
//

import Foundation
import SwiftData

@MainActor
final class HabitRepository {
    private let context: ModelContext
    private let reminders: HabitReminders?
    private let region: () -> Region

    init(context: ModelContext, reminders: HabitReminders? = nil, region: @escaping () -> Region = { .toshkent }) {
        self.context = context
        self.reminders = reminders
        self.region = region
    }

    func all() -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.createdAt)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func habit(_ id: UUID) -> Habit? {
        try? context.fetch(FetchDescriptor<Habit>(predicate: #Predicate { $0.id == id })).first
    }

    func save(_ habit: Habit) {
        if habit.modelContext == nil {
            habit.sortOrder = (all().map(\.sortOrder).max() ?? -1) + 1
            context.insert(habit)
        }
        try? context.save()
        let asksPermission = habit.reminderEvent != nil || habit.reminderMinutes != nil
        Task {
            // Ask before scheduling, or the first requests are dropped.
            if asksPermission { await reminders?.requestAuthorization() }
            await resyncReminders()
        }
    }

    func toggle(_ habit: Habit, on day: Date) {
        habit.toggle(day)
        commit()
    }

    func setNote(_ text: String, for habit: Habit, on day: Date) {
        habit.setNote(text, on: day)
        try? context.save()
    }

    func setArchived(_ habit: Habit, _ archived: Bool) {
        habit.isArchived = archived
        commit()
    }

    func delete(_ habit: Habit) {
        context.delete(habit)
        commit()
    }

    func resyncReminders() async {
        await reminders?.reschedule(all(), region: region())
    }

    private func commit() {
        try? context.save()
        Task { await resyncReminders() }
    }
}
