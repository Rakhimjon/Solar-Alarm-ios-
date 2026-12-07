//
//  FocusTimerViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The hourglass. Time is kept as an end date, so it stays right while the
//  app is in the background; an AlarmKit timer rings at the end.
//  A finished focus starts a break (Pomodoro), and a prayer time inside a
//  focus pauses it.
//

import FamilyControls
import Foundation
import UIKit

@MainActor
@Observable
final class FocusTimerViewModel {
    private(set) var status: FocusTimerModel.Status = .idle
    private(set) var phase: FocusTimerModel.Phase = .focus
    /// The focus length the user picked.
    private(set) var totalSeconds: TimeInterval = 25 * 60
    private(set) var breakSeconds: TimeInterval = TimeInterval(FocusTimerModel.shortBreakMinutes * 60)
    /// Focus sessions finished since launch; every 4th earns a long break.
    private(set) var finishedSessions = 0
    private(set) var task: FocusTimerModel.LinkedTask?
    /// Set while a focus is paused because its prayer time came.
    private(set) var prayerPause: SolarEvent?
    var keepsScreenOn = true
    var startsBreaks = UserDefaults.standard.object(forKey: Keys.breaks) as? Bool ?? true {
        didSet { UserDefaults.standard.set(startsBreaks, forKey: Keys.breaks) }
    }
    var shortBreakMinutes = UserDefaults.standard.object(forKey: Keys.shortBreak) as? Int ?? FocusTimerModel.shortBreakMinutes {
        didSet { UserDefaults.standard.set(shortBreakMinutes, forKey: Keys.shortBreak) }
    }
    var longBreakMinutes = UserDefaults.standard.object(forKey: Keys.longBreak) as? Int ?? FocusTimerModel.longBreakMinutes {
        didSet { UserDefaults.standard.set(longBreakMinutes, forKey: Keys.longBreak) }
    }
    var pausesForPrayer = UserDefaults.standard.object(forKey: Keys.prayer) as? Bool ?? true {
        didSet { UserDefaults.standard.set(pausesForPrayer, forKey: Keys.prayer) }
    }
    /// Deep Work: shield the picked apps while the timer runs.
    private(set) var isDeepWorkEnabled = FocusShield.isEnabled {
        didSet { FocusShield.isEnabled = isDeepWorkEnabled }
    }
    var blockedApps = FocusShield.selection {
        didSet { FocusShield.selection = blockedApps }
    }

    private enum Keys {
        static let breaks = "focus.startsBreaks"
        static let prayer = "focus.pausesForPrayer"
        static let shortBreak = "focus.shortBreakMinutes"
        static let longBreak = "focus.longBreakMinutes"
    }

    private let scheduler: AlarmScheduler
    private let plans: PlanRepository
    /// Prayer times of today and tomorrow, for the region in settings.
    private let prayerTimes: (Date) -> [SolarTime]
    private var timerID: UUID?
    /// The prayer that will pause the running focus.
    private var prayerStop: SolarTime?

    init(scheduler: AlarmScheduler, plans: PlanRepository, prayerTimes: @escaping (Date) -> [SolarTime]) {
        self.scheduler = scheduler
        self.plans = plans
        self.prayerTimes = prayerTimes
        // No session survives a relaunch, so no shield should either.
        FocusShield.stop()
    }

    var blockedCount: Int {
        blockedApps.applicationTokens.count + blockedApps.categoryTokens.count + blockedApps.webDomainTokens.count
    }

    /// True while a running session is actually blocking apps.
    var isLocked: Bool { isRunning && phase == .focus && isDeepWorkEnabled && blockedCount > 0 }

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

    private var phaseSeconds: TimeInterval { phase == .focus ? totalSeconds : breakSeconds }

    func remaining(at now: Date) -> TimeInterval {
        switch status {
        case .idle: phaseSeconds
        case .running(let end): max(0, end.timeIntervalSince(now))
        case .paused(let left): left
        case .completed: 0
        }
    }

    /// 0 when full, 1 when all the sand has fallen.
    func progress(at now: Date) -> Double {
        guard phaseSeconds > 0 else { return 0 }
        return min(1, max(0, 1 - remaining(at: now) / phaseSeconds))
    }

    var isRunning: Bool {
        if case .running = status { return true }
        return false
    }

    /// The prayer that would pause a focus started (or resumed) at `now`.
    func upcomingPrayer(at now: Date) -> SolarTime? {
        guard pausesForPrayer, phase == .focus else { return nil }
        switch status {
        case .idle, .paused: break
        case .running, .completed: return nil
        }
        return FocusTimerModel.prayer(in: prayerTimes(now), from: now, to: now.addingTimeInterval(remaining(at: now)))
    }

    func didSelectPreset(_ minutes: Int) {
        guard !isRunning else { return }
        totalSeconds = TimeInterval(minutes * 60)
        status = .idle
        phase = .focus
        prayerPause = nil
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
        default: left = phaseSeconds
        }
        let now = Date.now
        let end = now.addingTimeInterval(left)
        prayerStop = phase == .focus && pausesForPrayer
            ? FocusTimerModel.prayer(in: prayerTimes(now), from: now, to: end)
            : nil
        prayerPause = nil
        status = .running(endsAt: end)
        if phase == .focus { FocusShield.start(until: end) }
        UIApplication.shared.isIdleTimerDisabled = keepsScreenOn
        // Rings at the prayer when one comes first, else at the end.
        let ringsAt = prayerStop.map { min($0.date, end) } ?? end
        await ring(in: ringsAt.timeIntervalSince(now), title: ringTitle)
    }

    func didTapPause() {
        guard case .running(let end) = status else { return }
        status = .paused(remaining: max(0, end.timeIntervalSinceNow))
        cancelTimer()
    }

    func didTapReset() {
        status = .idle
        phase = .focus
        prayerPause = nil
        cancelTimer()
    }

    /// Ends the break now and starts the next focus.
    func didTapSkipBreak() async {
        guard phase == .rest else { return }
        didTapReset()
        await didTapStart()
    }

    /// Called every second by the view; moves to the next state when due.
    func tick(_ now: Date) {
        guard case .running(let end) = status else { return }
        if let prayer = prayerStop, now >= prayer.date {
            // Time left is counted from the prayer, so a late tick loses nothing.
            status = .paused(remaining: max(0, end.timeIntervalSince(prayer.date)))
            prayerPause = prayer.event
            endRun()
            return
        }
        guard now >= end else { return }
        endRun()
        if phase == .rest {
            status = .completed
            return
        }
        finishedSessions += 1
        if let task {
            plans.addFocus(minutes: Int(totalSeconds / 60), to: task.id)
        }
        guard startsBreaks else {
            status = .completed
            return
        }
        // The break starts when the focus ended, not when the app noticed.
        phase = .rest
        breakSeconds = TimeInterval(FocusTimerModel.breakMinutes(afterSession: finishedSessions, short: shortBreakMinutes, long: longBreakMinutes) * 60)
        let breakEnd = end.addingTimeInterval(breakSeconds)
        status = .running(endsAt: breakEnd)
        UIApplication.shared.isIdleTimerDisabled = keepsScreenOn
        if breakEnd > now {
            Task { await ring(in: breakEnd.timeIntervalSince(now), title: "Tanaffus tugadi") }
        }
    }

    private var ringTitle: String {
        if phase == .rest { return "Tanaffus tugadi" }
        if let prayer = prayerStop { return "\(prayer.event.title) vaqti" }
        return task?.title ?? "Fokus tugadi"
    }

    private func ring(in seconds: TimeInterval, title: String) async {
        _ = await scheduler.requestAuthorization()
        let id = UUID()
        timerID = id
        await scheduler.scheduleTimer(id: id, seconds: seconds, title: title)
    }

    /// Stops a run early: its ring must not go off.
    private func cancelTimer() {
        if let timerID { scheduler.cancel(timerID) }
        endRun()
    }

    /// A run reached its ring time; the ring itself keeps playing.
    private func endRun() {
        UIApplication.shared.isIdleTimerDisabled = false
        prayerStop = nil
        FocusShield.stop()
        timerID = nil
    }
}
