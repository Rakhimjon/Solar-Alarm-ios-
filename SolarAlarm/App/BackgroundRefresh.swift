//
//  BackgroundRefresh.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Asks iOS to wake the app a few hours from now, so solar-linked alarms
//  move to tomorrow's times even if the app is not opened.
//

import BackgroundTasks

nonisolated enum BackgroundRefresh {
    static let identifier = "uz.solaralarm.refresh"

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = .now.addingTimeInterval(4 * 3600)
        try? BGTaskScheduler.shared.submit(request)
    }
}
