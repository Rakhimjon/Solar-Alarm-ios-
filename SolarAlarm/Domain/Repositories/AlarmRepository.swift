//
//  AlarmRepository.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Alarms in SwiftData, mirrored into AlarmKit. `resync()` is the one
//  reconcile step: it runs at launch, on foreground and in background
//  refresh, re-resolves solar alarms for their next day, turns off passed
//  one-time alarms and drops AlarmKit alarms the database no longer has.
//

import Foundation
import SwiftData

@MainActor
final class AlarmRepository {
    private let context: ModelContext
    private let scheduler: AlarmScheduler
    private let solar: SolarRepository

    init(context: ModelContext, scheduler: AlarmScheduler, solar: SolarRepository) {
        self.context = context
        self.scheduler = scheduler
        self.solar = solar
    }

    func all() -> [AlarmItem] {
        let items = (try? context.fetch(FetchDescriptor<AlarmItem>())) ?? []
        return items.sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
    }

    func item(_ id: UUID) -> AlarmItem? {
        try? context.fetch(FetchDescriptor<AlarmItem>(predicate: #Predicate { $0.id == id })).first
    }

    /// Inserts or updates, then schedules when enabled.
    func save(_ item: AlarmItem) async throws {
        if item.modelContext == nil { context.insert(item) }
        item.isEnabled = true
        try await apply(item)
        try context.save()
    }

    func delete(_ item: AlarmItem) {
        scheduler.cancel(item.id)
        context.delete(item)
        try? context.save()
    }

    func setEnabled(_ item: AlarmItem, _ enabled: Bool) async throws {
        item.isEnabled = enabled
        try await apply(item)
        try context.save()
    }

    func resync(now: Date = .now) async {
        let items = all()
        for item in items where item.isEnabled {
            if item.repeatDays.isEmpty, let due = item.scheduledFor, due <= now {
                // A one-time alarm that already rang.
                item.isEnabled = false
                scheduler.cancel(item.id)
                continue
            }
            if item.linkedEvent != nil || !scheduler.scheduledIDs.contains(item.id) {
                try? await apply(item, now: now)
            }
        }
        let known = Set(items.filter(\.isEnabled).map(\.id))
        for id in scheduler.scheduledIDs where !known.contains(scheduler.originalID(for: id)) {
            scheduler.cancel(id)
        }
        try? context.save()
    }

    private func apply(_ item: AlarmItem, now: Date = .now) async throws {
        guard item.isEnabled else {
            scheduler.cancel(item.id)
            item.scheduledFor = nil
            return
        }
        if let event = item.linkedEvent {
            guard let date = solar.nextOccurrence(
                of: event, offsetMinutes: item.solarOffsetMinutes,
                repeatDays: item.repeatDays, region: item.region, after: now
            ) else { throw AlarmRepositoryError.unresolvedSolarTime }
            let c = Calendar.current.dateComponents([.hour, .minute], from: date)
            item.hour = c.hour ?? item.hour
            item.minute = c.minute ?? item.minute
            item.scheduledFor = date
            try await scheduler.schedule(item, fixedDate: date)
        } else {
            item.scheduledFor = item.nextOccurrence(after: now)
            try await scheduler.schedule(item, fixedDate: nil)
        }
    }
}

enum AlarmRepositoryError: LocalizedError {
    case unresolvedSolarTime

    var errorDescription: String? {
        "Quyosh vaqtini aniqlab bo'lmadi. Internetni tekshirib, qayta urinib ko'ring."
    }
}
