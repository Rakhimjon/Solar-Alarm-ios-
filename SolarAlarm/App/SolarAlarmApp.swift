//
//  SolarAlarmApp.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import BackgroundTasks
import SwiftUI

@main
struct SolarAlarmApp: App {
    @State private var container = AppContainer()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .preferredColorScheme(container.settings.theme.colorScheme)
                .task { container.ringing.start() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task {
                    await container.alarms.resync()
                    await container.habits.resyncReminders()
                }
            } else if phase == .background {
                BackgroundRefresh.schedule()
            }
        }
        .backgroundTask(.appRefresh(BackgroundRefresh.identifier)) {
            // Re-resolve solar alarms for their next day while the app sleeps.
            await container.alarms.resync()
            await container.habits.resyncReminders()
            BackgroundRefresh.schedule()
        }
    }
}
