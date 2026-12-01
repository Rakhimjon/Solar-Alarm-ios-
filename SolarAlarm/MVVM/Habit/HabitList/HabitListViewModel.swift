//
//  HabitListViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class HabitListViewModel {
    private(set) var habits: [Habit] = []
    var form: HabitListModel.FormRequest?
    /// Shows archived habits instead of active ones.
    var showsArchive = false {
        didSet { load() }
    }
    var layout: HabitListModel.Layout {
        didSet { defaults.set(layout.rawValue, forKey: "habits.layout") }
    }

    private let repository: HabitRepository
    private let router: AppRouter
    private let defaults: UserDefaults
    private let makeForm: (Habit?, @escaping () -> Void) -> HabitFormViewModel

    init(repository: HabitRepository, router: AppRouter, defaults: UserDefaults = .standard,
         makeForm: @escaping (Habit?, @escaping () -> Void) -> HabitFormViewModel) {
        self.repository = repository
        self.router = router
        self.defaults = defaults
        self.makeForm = makeForm
        layout = defaults.string(forKey: "habits.layout").flatMap(HabitListModel.Layout.init(rawValue:)) ?? .grid
    }

    func load() {
        habits = repository.all().filter { $0.isArchived == showsArchive }
    }

    /// "3 / 5 bugun", for the header.
    var todaySummary: (done: Int, total: Int) {
        let scheduled = habits.filter { $0.isScheduled(on: .now) }
        return (scheduled.filter { $0.isDone(on: .now) }.count, scheduled.count)
    }

    func didToggle(_ habit: Habit, on day: Date = .now) {
        repository.toggle(habit, on: day)
        load()
    }

    func didSelect(_ habit: Habit) {
        router.push(.habitDetail(habit.id))
    }

    func didTapAdd() {
        form = .init(habit: nil)
    }

    func formViewModel(for request: HabitListModel.FormRequest) -> HabitFormViewModel {
        makeForm(request.habit) { [weak self] in
            self?.form = nil
            self?.load()
        }
    }
}
