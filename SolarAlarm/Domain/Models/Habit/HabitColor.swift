//
//  HabitColor.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Habit colors, each with the feeling it carries, so the color tells the
//  user something: green grows, blue calms, red limits. System colors adapt
//  to dark mode and Increase Contrast on their own. Raw values are stored in
//  `Habit.colorIndex`, so never reorder the cases.
//

import SwiftUI

nonisolated enum HabitColor: Int, CaseIterable, Identifiable, Sendable {
    case amber, orange, red, pink, purple, indigo, blue, teal, green, mint

    var id: Int { rawValue }

    var color: Color {
        switch self {
        case .amber: Color(red: 0.96, green: 0.62, blue: 0.04)
        case .orange: .orange
        case .red: .red
        case .pink: .pink
        case .purple: .purple
        case .indigo: .indigo
        case .blue: .blue
        case .teal: .teal
        case .green: .green
        case .mint: .mint
        }
    }

    var name: String {
        switch self {
        case .amber: "Sariq"
        case .orange: "To'q sariq"
        case .red: "Qizil"
        case .pink: "Pushti"
        case .purple: "Binafsha"
        case .indigo: "To'q ko'k"
        case .blue: "Ko'k"
        case .teal: "Feruza"
        case .green: "Yashil"
        case .mint: "Yalpiz"
        }
    }

    /// What the color suggests, shown under the picker.
    var meaning: String {
        switch self {
        case .amber: "tong, energiya"
        case .orange: "harakat, sport"
        case .red: "tashlash, chegaralash"
        case .pink: "o'ziga g'amxo'rlik"
        case .purple: "ijod, mulohaza"
        case .indigo: "uyqu, ibodat"
        case .blue: "xotirjamlik, fokus"
        case .teal: "suv, tetiklik"
        case .green: "salomatlik, o'sish"
        case .mint: "yengillik, tozalik"
        }
    }
}
