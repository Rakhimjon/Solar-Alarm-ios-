//
//  PlanListModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum PlanListModel {
    struct FormRequest: Identifiable {
        let id = UUID()
        let task: PlanTask?
    }
}
