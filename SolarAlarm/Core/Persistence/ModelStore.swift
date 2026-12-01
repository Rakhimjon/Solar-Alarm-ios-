//
//  ModelStore.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The SwiftData container. In-memory for previews and tests.
//

import SwiftData

enum ModelStore {
    static func make(inMemory: Bool = false) -> ModelContainer {
        let schema = Schema([AlarmItem.self, Habit.self, PlanTask.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            // A broken store must not brick the app: start empty in memory.
            Log.data.fault("Store failed: \(error.localizedDescription, privacy: .public)")
            return try! ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        }
    }
}
