//
//  FocusShield.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Deep Work: blocks the apps the user picked while the hourglass runs.
//  Shared by the app and the DeviceActivity monitor extension, which
//  lifts the block at the scheduled end even if the app was killed.
//

import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

enum FocusShield {
    static let appGroup = "group.uz.solaralarm.app"
    private static var activity: DeviceActivityName { DeviceActivityName("focus") }
    private static let selectionKey = "focus.blockedApps"
    private static let enabledKey = "focus.deepWork"

    private static var defaults: UserDefaults { UserDefaults(suiteName: appGroup) ?? .standard }
    /// Same name in both processes, so the extension clears what the app set.
    private static var store: ManagedSettingsStore { ManagedSettingsStore(named: .init("focus")) }

    static var isEnabled: Bool {
        get { defaults.bool(forKey: enabledKey) }
        set { defaults.set(newValue, forKey: enabledKey) }
    }

    /// Opaque app/category tokens from `FamilyActivityPicker`.
    static var selection: FamilyActivitySelection {
        get {
            guard let data = defaults.data(forKey: selectionKey),
                  let value = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return .init() }
            return value
        }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: selectionKey) }
    }

    /// Shields the picked apps now and schedules the extension to lift the
    /// shield at `end`. DeviceActivity needs at least 15 minutes, so a shorter
    /// session schedules 15 and the app lifts the shield itself at `end`.
    static func start(until end: Date) {
        let picked = selection
        guard isEnabled, !(picked.applicationTokens.isEmpty && picked.categoryTokens.isEmpty) else { return }
        let store = store
        store.shield.applications = picked.applicationTokens.isEmpty ? nil : picked.applicationTokens
        store.shield.applicationCategories = picked.categoryTokens.isEmpty ? nil : .specific(picked.categoryTokens)
        store.shield.webDomains = picked.webDomainTokens.isEmpty ? nil : picked.webDomainTokens

        let now = Date.now
        let stop = max(end, now.addingTimeInterval(15 * 60))
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: Calendar.current.dateComponents(parts, from: now),
            intervalEnd: Calendar.current.dateComponents(parts, from: stop),
            repeats: false
        )
        let center = DeviceActivityCenter()
        center.stopMonitoring([activity])
        try? center.startMonitoring(activity, during: schedule)
    }

    /// Lifts the shield and cancels the schedule.
    static func stop() {
        store.clearAllSettings()
        DeviceActivityCenter().stopMonitoring([activity])
    }

    /// Called by the extension when the schedule ends.
    static func clearShield() {
        store.clearAllSettings()
    }
}
