//
//  AppTab.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum AppTab: String, CaseIterable, Identifiable {
    case solar, focus, planner, alarm, habits

    var id: String { rawValue }

    var title: String {
        switch self {
        case .solar: "Namoz"
        case .focus: "Qumsoat"
        case .planner: "Rejalar"
        case .alarm: "Uyg'otgich"
        case .habits: "Odatlar"
        }
    }

    var symbol: String {
        switch self {
        case .solar: "sun.max.fill"
        case .focus: "hourglass"
        case .planner: "checklist"
        case .alarm: "alarm.fill"
        case .habits: "square.grid.3x3.fill"
        }
    }
}
