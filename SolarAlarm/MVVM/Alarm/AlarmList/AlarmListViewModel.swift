//
//  AlarmListViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class AlarmListViewModel {
    private(set) var alarms: [AlarmItem] = []
    private(set) var permission: AlarmListModel.Permission = .unknown
    private(set) var error: String?
    var form: AlarmListModel.FormRequest?

    private let repository: AlarmRepository
    private let scheduler: AlarmScheduler
    private let settings: SettingsStore
    private let makeForm: (AlarmListModel.FormRequest, @escaping () -> Void) -> AlarmFormViewModel

    init(repository: AlarmRepository, scheduler: AlarmScheduler, settings: SettingsStore,
         makeForm: @escaping (AlarmListModel.FormRequest, @escaping () -> Void) -> AlarmFormViewModel) {
        self.repository = repository
        self.scheduler = scheduler
        self.settings = settings
        self.makeForm = makeForm
    }

    func load() async {
        permission = scheduler.isAuthorized ? .authorized : (scheduler.isDenied ? .denied : .unknown)
        await repository.resync()
        alarms = repository.all()
    }

    /// The soonest enabled ring, for the header.
    var nextRing: Date? {
        alarms.filter(\.isEnabled).compactMap(\.scheduledFor).filter { $0 > .now }.min()
    }

    func didTapAdd(linkedTo event: SolarEvent? = nil) async {
        guard await ensurePermission() else { return }
        form = .init(item: nil, draft: .new(region: settings.region, linkedTo: event))
    }

    func didSelect(_ item: AlarmItem) {
        form = .init(item: item, draft: .init(item))
    }

    func didToggle(_ item: AlarmItem, _ enabled: Bool) async {
        if enabled, !(await ensurePermission()) { return }
        do {
            try await repository.setEnabled(item, enabled)
            error = nil
        } catch {
            item.isEnabled = false
            self.error = error.localizedDescription
        }
        alarms = repository.all()
    }

    func didDelete(_ item: AlarmItem) {
        repository.delete(item)
        alarms = repository.all()
    }

    func formViewModel(for request: AlarmListModel.FormRequest) -> AlarmFormViewModel {
        makeForm(request) { [weak self] in
            self?.form = nil
            Task { await self?.load() }
        }
    }

    private func ensurePermission() async -> Bool {
        let granted = await scheduler.requestAuthorization()
        permission = granted ? .authorized : .denied
        return granted
    }
}
