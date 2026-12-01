//
//  AlarmFormViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//

import Foundation

@MainActor
@Observable
final class AlarmFormViewModel {
    var draft: AlarmFormModel.Draft {
        didSet { if draft.region != oldValue.region { Task { await loadCycle() } } }
    }
    private(set) var isSaving = false
    private(set) var error: String?
    private(set) var cycle: DaySolarCycle?

    let isEditing: Bool
    private let item: AlarmItem?
    private let repository: AlarmRepository
    private let solar: SolarRepository
    private let onFinish: () -> Void

    init(item: AlarmItem?, draft: AlarmFormModel.Draft, repository: AlarmRepository, solar: SolarRepository, onFinish: @escaping () -> Void) {
        self.item = item
        self.isEditing = item != nil
        self.draft = draft
        self.repository = repository
        self.solar = solar
        self.onFinish = onFinish
    }

    func loadCycle() async {
        cycle = solar.cycle(for: .now, region: draft.region)
    }

    /// Today's ring time for a solar-linked draft, for the preview line.
    var solarPreview: Date? {
        guard let event = draft.linkedEvent, let time = cycle?.time(of: event) else { return nil }
        return time.addingTimeInterval(TimeInterval(draft.offsetMinutes * 60))
    }

    func didToggleSolarLink(_ on: Bool) {
        draft.linkedEvent = on ? (draft.linkedEvent ?? .fajr) : nil
    }

    func didTapSave() async {
        isSaving = true
        error = nil
        defer { isSaving = false }
        let target = item ?? AlarmItem(hour: 6, minute: 0)
        draft.apply(to: target)
        do {
            try await repository.save(target)
            onFinish()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func didTapDelete() {
        guard let item else { return }
        repository.delete(item)
        onFinish()
    }
}
