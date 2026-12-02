//
//  HabitIcon.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 02.12.2026.
//
//  SF Symbols a habit can wear, grouped for the picker. Each icon suggests
//  the color whose meaning fits it (water is teal, sleep is indigo).
//  `legacy` maps the emoji older habits were saved with.
//

import Foundation

nonisolated struct HabitIcon: Identifiable, Sendable {
    let symbol: String
    let name: String
    let color: HabitColor

    var id: String { symbol }

    struct Group: Identifiable, Sendable {
        let title: String
        let icons: [HabitIcon]
        var id: String { title }
    }

    static let groups: [Group] = [
        Group(title: "Ibodat", icons: [
            HabitIcon(symbol: "moon.stars.fill", name: "Namoz", color: .indigo),
            HabitIcon(symbol: "book.closed.fill", name: "Qur'on", color: .indigo),
            HabitIcon(symbol: "hands.and.sparkles.fill", name: "Duo", color: .purple),
            HabitIcon(symbol: "sunrise.fill", name: "Tong", color: .amber),
            HabitIcon(symbol: "heart.fill", name: "Sadaqa", color: .pink),
        ]),
        Group(title: "Salomatlik", icons: [
            HabitIcon(symbol: "drop.fill", name: "Suv", color: .teal),
            HabitIcon(symbol: "figure.walk", name: "Yurish", color: .green),
            HabitIcon(symbol: "figure.run", name: "Yugurish", color: .orange),
            HabitIcon(symbol: "dumbbell.fill", name: "Sport", color: .orange),
            HabitIcon(symbol: "fork.knife", name: "To'g'ri ovqat", color: .green),
            HabitIcon(symbol: "bed.double.fill", name: "Uyqu", color: .indigo),
            HabitIcon(symbol: "pills.fill", name: "Dori", color: .blue),
            HabitIcon(symbol: "nosign", name: "Tashlash", color: .red),
        ]),
        Group(title: "Ong", icons: [
            HabitIcon(symbol: "book.fill", name: "Kitob", color: .blue),
            HabitIcon(symbol: "brain.head.profile", name: "O'rganish", color: .purple),
            HabitIcon(symbol: "character.book.closed.fill", name: "Til", color: .blue),
            HabitIcon(symbol: "pencil.and.scribble", name: "Yozish", color: .purple),
            HabitIcon(symbol: "figure.mind.and.body", name: "Meditatsiya", color: .mint),
            HabitIcon(symbol: "music.note", name: "Musiqa", color: .purple),
        ]),
        Group(title: "Kun tartibi", icons: [
            HabitIcon(symbol: "star.fill", name: "Umumiy", color: .amber),
            HabitIcon(symbol: "target", name: "Maqsad", color: .orange),
            HabitIcon(symbol: "checklist", name: "Reja", color: .blue),
            HabitIcon(symbol: "house.fill", name: "Uy ishlari", color: .mint),
            HabitIcon(symbol: "cup.and.saucer.fill", name: "Choy", color: .amber),
            HabitIcon(symbol: "iphone.slash", name: "Telefonsiz", color: .red),
            HabitIcon(symbol: "leaf.fill", name: "Tabiat", color: .green),
        ]),
    ]

    static let all: [HabitIcon] = groups.flatMap(\.icons)

    static func named(_ symbol: String) -> HabitIcon? {
        all.first { $0.symbol == symbol }
    }

    /// The SF Symbol for an emoji saved before icons existed.
    static let legacy: [String: String] = [
        "⭐": "star.fill", "💧": "drop.fill", "📖": "book.fill", "🏃": "figure.run",
        "🧘": "figure.mind.and.body", "🕌": "moon.stars.fill", "💪": "dumbbell.fill",
        "🥗": "fork.knife", "😴": "bed.double.fill", "✍️": "pencil.and.scribble",
        "🎯": "target", "🌅": "sunrise.fill", "🚭": "nosign", "💊": "pills.fill",
        "🧠": "brain.head.profile", "🎸": "music.note", "🇬🇧": "character.book.closed.fill",
        "🧹": "house.fill", "🚶": "figure.walk", "☕️": "cup.and.saucer.fill",
    ]
}
