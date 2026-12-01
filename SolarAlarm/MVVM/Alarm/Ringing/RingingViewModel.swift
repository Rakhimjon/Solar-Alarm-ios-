//
//  RingingViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The in-app ringing screen. A mission alarm can be stopped only after the
//  sun is tapped `RingingModel.sunTaps` times.
//

import Foundation

@MainActor
@Observable
final class RingingViewModel {
    let label: String
    let requiresMission: Bool
    let affirmation = RingingModel.affirmations.randomElement() ?? ""
    private(set) var remainingTaps = RingingModel.sunTaps

    private let ringingID: UUID
    private let scheduler: AlarmScheduler
    private let onFinish: () -> Void
    private let onFocus: () -> Void

    init(ringing: RingingCenter.Ringing, item: AlarmItem?, scheduler: AlarmScheduler,
         onFinish: @escaping () -> Void, onFocus: @escaping () -> Void) {
        ringingID = ringing.id
        label = item?.label ?? "Uyg'otgich"
        requiresMission = item?.requiresMission ?? true
        self.scheduler = scheduler
        self.onFinish = onFinish
        self.onFocus = onFocus
    }

    var canStop: Bool { !requiresMission || remainingTaps == 0 }

    func didTapSun() {
        guard remainingTaps > 0 else { return }
        remainingTaps -= 1
        if remainingTaps == 0 { didTapStop() }
    }

    func didTapStop() {
        guard canStop else { return }
        scheduler.stop(ringingID)
        onFinish()
    }

    func didTapSnooze() {
        scheduler.snooze(ringingID)
        onFinish()
    }

    /// Stops the alarm and opens the hourglass, like the Flutter app.
    func didTapFocus() {
        guard canStop else { return }
        scheduler.stop(ringingID)
        onFinish()
        onFocus()
    }
}
