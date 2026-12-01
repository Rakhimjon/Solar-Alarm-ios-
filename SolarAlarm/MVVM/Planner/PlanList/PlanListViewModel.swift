//
//  PlanListViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class PlanListViewModel {
    private(set) var tasks: [PlanTask] = []
    private(set) var day = Calendar.current.startOfDay(for: .now)
    var form: PlanListModel.FormRequest?

    private let repository: PlanRepository
    private let onStartFocus: (PlanTask) -> Void
    private let makeForm: (PlanTask?, Date, @escaping () -> Void) -> PlanFormViewModel

    init(repository: PlanRepository, onStartFocus: @escaping (PlanTask) -> Void,
         makeForm: @escaping (PlanTask?, Date, @escaping () -> Void) -> PlanFormViewModel) {
        self.repository = repository
        self.onStartFocus = onStartFocus
        self.makeForm = makeForm
    }

    func load() {
        tasks = repository.tasks(on: day)
    }

    var focusedMinutes: Int { tasks.reduce(0) { $0 + $1.completedMinutes } }
    var doneCount: Int { tasks.filter(\.isCompleted).count }
    var isToday: Bool { Calendar.current.isDateInToday(day) }

    func didChangeDay(by value: Int) {
        day = Calendar.current.date(byAdding: .day, value: value, to: day) ?? day
        load()
    }

    func didTapToday() {
        day = Calendar.current.startOfDay(for: .now)
        load()
    }

    func didTapAdd() { form = .init(task: nil) }

    func didSelect(_ task: PlanTask) { form = .init(task: task) }

    func didToggleDone(_ task: PlanTask) {
        repository.toggleDone(task)
        load()
    }

    func didDelete(_ task: PlanTask) {
        repository.delete(task)
        load()
    }

    func didTapStart(_ task: PlanTask) { onStartFocus(task) }

    func formViewModel(for request: PlanListModel.FormRequest) -> PlanFormViewModel {
        makeForm(request.task, day) { [weak self] in
            self?.form = nil
            self?.load()
        }
    }
}
