//
//  DayKey.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Calendar helpers shared by habits, alarms and the planner. Weekdays use
//  the Flutter app's numbering: 1 = Monday … 7 = Sunday.
//

import Foundation

nonisolated enum DayKey {
    /// "yyyy-MM-dd" in the current calendar, the key a habit stores per day.
    static func string(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// The start of the day a "yyyy-MM-dd" key names.
    static func date(from key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// 1 = Monday … 7 = Sunday.
    static func weekday(of date: Date, calendar: Calendar = .current) -> Int {
        (calendar.component(.weekday, from: date) + 5) % 7 + 1
    }

    /// Short Uzbek weekday names, Monday first.
    static let shortNames: [Int: String] = [
        1: "Du", 2: "Se", 3: "Chor", 4: "Pay", 5: "Jum", 6: "Shan", 7: "Yak",
    ]

    /// "Har kuni", "Dush - Juma", "Bir martalik" or a list of short names.
    static func scheduleText(_ days: [Int], emptyMeansEveryDay: Bool) -> String {
        let set = Set(days)
        if set.isEmpty { return emptyMeansEveryDay ? "Har kuni" : "Bir martalik" }
        if set.count == 7 { return "Har kuni" }
        if set == [1, 2, 3, 4, 5] { return "Dush - Juma" }
        if set == [6, 7] { return "Dam olish kunlari" }
        return set.sorted().compactMap { shortNames[$0] }.joined(separator: ", ")
    }
}
