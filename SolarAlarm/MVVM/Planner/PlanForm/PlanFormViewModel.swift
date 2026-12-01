//
//  PlanFormViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class PlanFormViewModel {
    var draft: PlanFormModel.Draft
    let isEditing: Bool

    private let task: PlanTask?
    private let day: Date
    private let repository: PlanRepository
    private let onFinish: () -> Void

    init(task: PlanTask?, day: Date, repository: PlanRepository, onFinish: @escaping () -> Void) {
        self.task = task
        self.day = day
        self.isEditing = task != nil
        self.draft = task.map(PlanFormModel.Draft.init) ?? .init()
        self.repository = repository
        self.onFinish = onFinish
    }

    func didTapSave() {
        guard draft.isValid else { return }
        let target = task ?? PlanTask(title: "", day: Calendar.current.startOfDay(for: day))
        target.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        target.targetMinutes = draft.targetMinutes
        target.category = draft.category
        target.useTimer = draft.useTimer
        repository.save(target)
        onFinish()
    }
}
