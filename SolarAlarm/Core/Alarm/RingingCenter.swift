//
//  RingingCenter.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Watches AlarmKit and tells the app which of its alarms is ringing, so
//  the full-screen ringing view (and its mission) shows when the app opens.
//

import AlarmKit
import Foundation

@MainActor
@Observable
final class RingingCenter {
    struct Ringing: Identifiable, Equatable {
        let id: UUID
        /// The user alarm, which may differ from `id` for a mission repeat.
        let alarmID: UUID
    }

    private(set) var ringing: Ringing?
    private let scheduler: AlarmScheduler
    private var task: Task<Void, Never>?

    init(scheduler: AlarmScheduler) {
        self.scheduler = scheduler
    }

    func start() {
        guard task == nil else { return }
        task = Task { [weak self] in
            guard let updates = self?.scheduler.updates else { return }
            for await alarms in updates {
                self?.update(alarms)
            }
        }
    }

    private func update(_ alarms: [Alarm]) {
        if let alerting = alarms.first(where: { $0.state == .alerting }) {
            ringing = Ringing(id: alerting.id, alarmID: scheduler.originalID(for: alerting.id))
        } else {
            ringing = nil
        }
    }

    /// Called by the ringing screen once the user stops or snoozes.
    func clear() { ringing = nil }
}
