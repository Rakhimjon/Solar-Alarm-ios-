//
//  FocusMonitor.swift
//  SolarAlarmMonitor
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Lifts the Deep Work shield when the focus schedule ends, even if the
//  app is not running.
//

import DeviceActivity

final class FocusMonitor: DeviceActivityMonitor {
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        FocusShield.clearShield()
    }
}
