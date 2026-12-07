//
//  AppContainer.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Composition root: builds every store, repository and view model.
//  Views never create services themselves.
//

import Foundation
import SwiftData

@MainActor
final class AppContainer {
    let modelContainer: ModelContainer
    let settings: SettingsStore
    let scheduler: AlarmScheduler
    let ringing: RingingCenter
    let solar: SolarRepository
    let alarms: AlarmRepository
    let habits: HabitRepository
    let plans: PlanRepository
    /// One hourglass for the whole app, so a running session survives tab switches.
    let focusTimer: FocusTimerViewModel

    init(inMemory: Bool = false) {
        modelContainer = ModelStore.make(inMemory: inMemory)
        let context = modelContainer.mainContext
        settings = SettingsStore()
        scheduler = .shared
        ringing = RingingCenter(scheduler: scheduler)
        solar = SolarRepository()
        alarms = AlarmRepository(context: context, scheduler: scheduler, solar: solar)
        let store = settings
        habits = HabitRepository(context: context, reminders: HabitReminders(solar: solar)) { store.region }
        plans = PlanRepository(context: context)
        focusTimer = FocusTimerViewModel(scheduler: scheduler, plans: plans) { [solar] now in
            // Tomorrow too, so a session past midnight still sees Bomdod.
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now
            return [now, tomorrow].flatMap { solar.cycle(for: $0, region: store.region).times }
        }
    }

    // MARK: Screens

    func makeSolarClockViewModel(onCreateAlarm: @escaping (SolarEvent) -> Void, onOpenSettings: @escaping () -> Void) -> SolarClockViewModel {
        SolarClockViewModel(settings: settings, repository: solar, alarms: alarms, onCreateAlarm: onCreateAlarm, onOpenSettings: onOpenSettings)
    }

    func makeAlarmListViewModel() -> AlarmListViewModel {
        AlarmListViewModel(repository: alarms, scheduler: scheduler, settings: settings) { [unowned self] request, onFinish in
            AlarmFormViewModel(item: request.item, draft: request.draft, repository: alarms, solar: solar, onFinish: onFinish)
        }
    }

    func makeRingingViewModel(_ ringing: RingingCenter.Ringing, onFocus: @escaping () -> Void) -> RingingViewModel {
        RingingViewModel(
            ringing: ringing,
            item: alarms.item(ringing.alarmID),
            scheduler: scheduler,
            onFinish: { [unowned self] in
                self.ringing.clear()
                Task { await self.alarms.resync() }
            },
            onFocus: onFocus
        )
    }

    func makeHabitListViewModel(router: AppRouter) -> HabitListViewModel {
        HabitListViewModel(repository: habits, router: router) { [unowned self] habit, onFinish in
            HabitFormViewModel(habit: habit, repository: habits, onFinish: onFinish)
        }
    }

    func makeHabitDetailViewModel(id: UUID, router: AppRouter) -> HabitDetailViewModel {
        HabitDetailViewModel(habitID: id, repository: habits, router: router) { [unowned self] habit, onFinish in
            HabitFormViewModel(habit: habit, repository: habits, onFinish: onFinish)
        }
    }

    func makePlanListViewModel(onStartFocus: @escaping (PlanTask) -> Void) -> PlanListViewModel {
        PlanListViewModel(repository: plans, onStartFocus: onStartFocus) { [unowned self] task, day, onFinish in
            PlanFormViewModel(task: task, day: day, repository: plans, onFinish: onFinish)
        }
    }
}

#if DEBUG
extension AppContainer {
    /// Shared in-memory container for SwiftUI previews. Kept alive because
    /// factories capture `unowned self`.
    static let preview = AppContainer(inMemory: true)
}
#endif
