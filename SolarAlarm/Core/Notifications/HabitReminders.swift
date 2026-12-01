//
//  HabitReminders.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Local notifications tied to a prayer time ± offset. Prayer times shift
//  daily, so `reschedule` replaces all habit requests with the next few
//  days; it runs on every habit change, on foreground and in background
//  refresh.
//

import Foundation
import UserNotifications

@MainActor
struct HabitReminders {
    let solar: SolarRepository
    var center: UNUserNotificationCenter = .current()
    /// iOS keeps at most 64 pending requests; alarms do not use this pool.
    static let limit = 60
    static let days = 3
    private static let prefix = "habit."

    func requestAuthorization() async {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
    }

    func reschedule(_ habits: [Habit], region: Region, now: Date = .now) async {
        struct Plan { let id: UUID, title: String, event: SolarEvent, offset: Int, scheduled: [Bool], doneToday: Bool }
        let calendar = Calendar.current
        let days = (0..<Self.days).compactMap { calendar.date(byAdding: .day, value: $0, to: calendar.startOfDay(for: now)) }
        // Snapshot first: a model can change or be deleted while awaiting.
        let plans = habits.compactMap { habit -> Plan? in
            guard !habit.isArchived, let event = habit.reminderEvent else { return nil }
            return Plan(id: habit.id, title: "\(habit.emoji) \(habit.name)", event: event, offset: habit.reminderOffset,
                        scheduled: days.map(habit.isScheduled(on:)), doneToday: habit.isDone(on: now))
        }

        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(Self.prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard !plans.isEmpty else { return }

        var added = 0
        for (index, day) in days.enumerated() {
            let cycle = solar.cycle(for: day, region: region)
            for plan in plans where plan.scheduled[index] && !(index == 0 && plan.doneToday) {
                guard added < Self.limit, let time = cycle.time(of: plan.event) else { continue }
                let fire = time.addingTimeInterval(TimeInterval(plan.offset * 60))
                guard fire > now else { continue }
                let content = UNMutableNotificationContent()
                content.title = plan.title
                content.body = "\(plan.event.title) vaqti. Odatni bajarish vaqti keldi."
                content.sound = .default
                let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
                let request = UNNotificationRequest(
                    identifier: "\(Self.prefix)\(plan.id.uuidString).\(DayKey.string(for: day))",
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                )
                try? await center.add(request)
                added += 1
            }
        }
    }
}
