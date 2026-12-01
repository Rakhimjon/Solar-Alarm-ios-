//
//  PlanRepository.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation
import SwiftData

@MainActor
final class PlanRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func tasks(on day: Date) -> [PlanTask] {
        let start = Calendar.current.startOfDay(for: day)
        let descriptor = FetchDescriptor<PlanTask>(
            predicate: #Predicate { $0.day == start },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func task(_ id: UUID) -> PlanTask? {
        try? context.fetch(FetchDescriptor<PlanTask>(predicate: #Predicate { $0.id == id })).first
    }

    func save(_ task: PlanTask) {
        if task.modelContext == nil { context.insert(task) }
        try? context.save()
    }

    func addFocus(minutes: Int, to id: UUID) {
        task(id)?.addFocus(minutes: minutes)
        try? context.save()
    }

    func toggleDone(_ task: PlanTask) {
        task.isCompleted.toggle()
        try? context.save()
    }

    func delete(_ task: PlanTask) {
        context.delete(task)
        try? context.save()
    }
}
