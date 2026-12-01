//
//  MainTabViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The shell: selected tab, one router per tab, and the tab roots, made
//  once. Cross-tab requests (solar row → new alarm, plan → hourglass) go
//  through here.
//

import Foundation

@MainActor
@Observable
final class MainTabViewModel {
    // `-tab alarm` as a launch argument opens that tab (used for UI checks).
    var selection: AppTab = UserDefaults.standard.string(forKey: "tab").flatMap(AppTab.init(rawValue:)) ?? .solar
    let routers: [AppTab: AppRouter]

    @ObservationIgnored private(set) var solar: SolarClockViewModel!
    @ObservationIgnored private(set) var focus: FocusTimerViewModel!
    @ObservationIgnored private(set) var planner: PlanListViewModel!
    @ObservationIgnored private(set) var alarms: AlarmListViewModel!
    @ObservationIgnored private(set) var habits: HabitListViewModel!

    init(container: AppContainer) {
        routers = Dictionary(uniqueKeysWithValues: AppTab.allCases.map { ($0, AppRouter()) })
        focus = container.focusTimer
        solar = container.makeSolarClockViewModel(
            onCreateAlarm: { [weak self] event in self?.openNewAlarm(linkedTo: event) },
            onOpenSettings: { [weak self] in self?.router(.solar).push(.settings) }
        )
        planner = container.makePlanListViewModel(onStartFocus: { [weak self] task in self?.openFocus(with: task) })
        alarms = container.makeAlarmListViewModel()
        habits = container.makeHabitListViewModel(router: router(.habits))
    }

    func router(_ tab: AppTab) -> AppRouter {
        routers[tab] ?? AppRouter()
    }

    func openNewAlarm(linkedTo event: SolarEvent) {
        router(.alarm).popToRoot()
        selection = .alarm
        Task { await alarms.didTapAdd(linkedTo: event) }
    }

    func openFocus(with task: PlanTask) {
        focus.attach(task)
        router(.focus).popToRoot()
        selection = .focus
    }

    func openFocus() {
        selection = .focus
    }
}
