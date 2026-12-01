//
//  HabitListModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum HabitListModel {
    enum Layout: String, CaseIterable {
        /// Full grid per habit (HabitKit's default).
        case grid
        /// Last seven days only, each tappable.
        case compact
    }

    struct FormRequest: Identifiable {
        let id = UUID()
        let habit: Habit?
    }
}
