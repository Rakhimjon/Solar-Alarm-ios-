//
//  FocusTimerViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The hourglass. Time is kept as an end date, so it stays right while the
//  app is in the background; an AlarmKit timer rings at the end.
//

import FamilyControls
import Foundation
import UIKit

@MainActor
@Observable
final class FocusTimerViewModel {
    private(set) var status: FocusTimerModel.Status = .idle
    private(set) var totalSeconds: TimeInterval = 25 * 60
    private(set) var task: FocusTimerModel.LinkedTask?
    var keepsScreenOn = true
    /// Deep Work: shield the picked apps while the timer runs.
    private(set) var isDeepWorkEnabled = FocusShield.isEnabled {
        didSet { FocusShield.isEnabled = isDeepWorkEnabled }
    }
    var blockedApps = FocusShield.selection {
        didSet { FocusShield.selection = blockedApps }
    }

    private let scheduler: AlarmScheduler
    private let plans: PlanRepository
    private var timerID: UUID?

    init(scheduler: AlarmScheduler, plans: PlanRepository) {
        self.scheduler = scheduler
        self.plans = plans
        // No session survives a relaunch, so no shield should either.
        FocusShield.stop()
    }

    var blockedCount: Int {
        blockedApps.applicationTokens.count + blockedApps.categoryTokens.count + blockedApps.webDomainTokens.count
    }

    /// True while a running session is actually blocking apps.
    var isLocked: Bool { isRunning && isDeepWorkEnabled && blockedCount > 0 }

    /// Turning on asks for Screen Time permission; denied keeps it off.
    func didToggleDeepWork(_ isOn: Bool) async {
        guard isOn else { isDeepWorkEnabled = false; return }
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isDeepWorkEnabled = true
        } catch {
            isDeepWorkEnabled = false
        }
    }

    var selectedMinutes: Int { Int(totalSeconds / 60) }

    func remaining(at now: Date) -> TimeInterval {
        switch status {
        case .idle: totalSeconds
        case .running(let end): max(0, end.timeIntervalSince(now))
        case .paused(let left): left
        case .completed: 0
        }
    }

    /// 0 when full, 1 when all the sand has fallen.
    func progress(at now: Date) -> Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1, max(0, 1 - remaining(at: now) / totalSeconds))
    }

    var isRunning: Bool {
        if case .running = status { return true }
        return false
    }

    func didSelectPreset(_ minutes: Int) {
        guard !isRunning else { return }
        totalSeconds = TimeInterval(minutes * 60)
        status = .idle
    }

    func attach(_ task: PlanTask) {
        guard !isRunning else { return }
        self.task = .init(id: task.id, title: task.title)
        let left = max(5, task.targetMinutes - task.completedMinutes)
        didSelectPreset(min(left, 120))
    }

    func didTapDetachTask() {
        guard !isRunning else { return }
        task = nil
    }

    func didTapStart() async {
        let left: TimeInterval
        switch status {
        case .paused(let remaining): left = remaining
        case .running: return
        default: left = totalSeconds
        }
        let end = Date.now.addingTimeInterval(left)
        status = .running(endsAt: end)
        FocusShield.start(until: end)
        UIApplication.shared.isIdleTimerDisabled = keepsScreenOn
        _ = await scheduler.requestAuthorization()
        let id = UUID()
        timerID = id
        await scheduler.scheduleTimer(id: id, seconds: left, title: task?.title ?? "Fokus tugadi")
    }

    func didTapPause() {
        guard case .running(let end) = status else { return }
        status = .paused(remaining: max(0, end.timeIntervalSinceNow))
        cancelTimer()
    }

    func didTapReset() {
        status = .idle
        cancelTimer()
    }

    /// Called every second by the view; finishes the session at zero.
    func tick(_ now: Date) {
        guard case .running(let end) = status, now >= end else { return }
        status = .completed
        UIApplication.shared.isIdleTimerDisabled = false
        timerID = nil
        FocusShield.stop()
        if let task {
            plans.addFocus(minutes: Int(totalSeconds / 60), to: task.id)
        }
    }

    private func cancelTimer() {
        UIApplication.shared.isIdleTimerDisabled = false
        FocusShield.stop()
        if let timerID { scheduler.cancel(timerID) }
        timerID = nil
    }
}
