//
//  HabitColor.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  HabitKit-style palette: saturated, readable on light and dark cards.
//

import SwiftUI

nonisolated enum HabitColor: Int, CaseIterable, Identifiable, Sendable {
    case amber, orange, red, pink, purple, indigo, blue, teal, green, lime

    var id: Int { rawValue }

    var color: Color {
        switch self {
        case .amber: Color(red: 0.96, green: 0.62, blue: 0.04)
        case .orange: Color(red: 0.98, green: 0.45, blue: 0.09)
        case .red: Color(red: 0.94, green: 0.27, blue: 0.27)
        case .pink: Color(red: 0.93, green: 0.28, blue: 0.60)
        case .purple: Color(red: 0.66, green: 0.33, blue: 0.97)
        case .indigo: Color(red: 0.39, green: 0.40, blue: 0.95)
        case .blue: Color(red: 0.23, green: 0.51, blue: 0.96)
        case .teal: Color(red: 0.08, green: 0.72, blue: 0.65)
        case .green: Color(red: 0.13, green: 0.77, blue: 0.37)
        case .lime: Color(red: 0.52, green: 0.80, blue: 0.09)
        }
    }
}
