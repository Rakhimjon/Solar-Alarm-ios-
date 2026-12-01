//
//  HabitDetailViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class HabitDetailViewModel {
    private(set) var habit: Habit?
    private(set) var month = Calendar.current.startOfDay(for: .now)
    var isEditing = false
    var isConfirmingDelete = false
    /// The day whose note is being edited.
    var noteDay: Date?
    var noteText = ""

    private let habitID: UUID
    private let repository: HabitRepository
    private let router: AppRouter
    private let makeForm: (Habit?, @escaping () -> Void) -> HabitFormViewModel

    init(habitID: UUID, repository: HabitRepository, router: AppRouter,
         makeForm: @escaping (Habit?, @escaping () -> Void) -> HabitFormViewModel) {
        self.habitID = habitID
        self.repository = repository
        self.router = router
        self.makeForm = makeForm
    }

    func load() {
        habit = repository.habit(habitID)
    }

    var stats: HabitDetailModel.Stats? {
        guard let habit else { return nil }
        return .init(current: habit.currentStreak(), best: habit.bestStreak(),
                     total: habit.totalCompletions, rate: habit.completionRate(), strength: habit.strength())
    }

    var notes: [HabitDetailModel.Note] {
        habit.map { HabitDetailModel.notes(of: $0) } ?? []
    }

    func didTapNote(_ day: Date) {
        noteText = habit?.note(on: day) ?? ""
        noteDay = day
    }

    func didSaveNote() {
        guard let habit, let day = noteDay else { return }
        repository.setNote(noteText, for: habit, on: day)
        noteDay = nil
        load()
    }

    func didToggleArchive() {
        guard let habit else { return }
        repository.setArchived(habit, !habit.isArchived)
        // Archiving leaves the screen; restoring stays.
        if habit.isArchived { router.pop() } else { load() }
    }

    var monthDays: [Date?] { HabitDetailModel.monthDays(for: month) }

    var canGoForward: Bool {
        !Calendar.current.isDate(month, equalTo: .now, toGranularity: .month)
    }

    func didChangeMonth(by value: Int) {
        guard let next = Calendar.current.date(byAdding: .month, value: value, to: month) else { return }
        if value > 0 && !canGoForward { return }
        month = next
    }

    /// Past and today only; the future cannot be ticked.
    func didToggle(_ day: Date) {
        guard let habit, day <= .now else { return }
        repository.toggle(habit, on: day)
        load()
    }

    func formViewModel() -> HabitFormViewModel {
        makeForm(habit) { [weak self] in
            self?.isEditing = false
            self?.load()
        }
    }

    func didConfirmDelete() {
        guard let habit else { return }
        repository.delete(habit)
        router.pop()
    }
}
