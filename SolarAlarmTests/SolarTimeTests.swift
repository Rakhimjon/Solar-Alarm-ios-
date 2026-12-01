//
//  SolarTimeTests.swift
//  SolarAlarmTests
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation
import Testing
@testable import SolarAlarm

struct SolarTimeTests {
    private var tashkent: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tashkent") ?? .current
        return calendar
    }

    /// The first two rows are the official API's own sample (developers.islom.uz
    /// docs, Toshkent). The rest are adhan-js 4 with the fitted parameters
    /// (Other, 15°/15°, Hanafi, Shom = sunset) and islom.uz region coordinates.
    @Test(arguments: [
        ("official", 41.300872, 69.241813, 2026, 10, 9, "05:12 06:28 12:10 16:08 17:52 19:08"),
        ("official", 41.300872, 69.241813, 2026, 10, 10, "05:13 06:29 12:10 16:07 17:50 19:06"),
        ("toshkent", 41.300872, 69.241813, 2026, 12, 1, "06:07 07:29 12:12 15:14 16:55 18:16"),
        ("toshkent", 41.300872, 69.241813, 2026, 6, 21, "03:08 04:50 12:25 17:40 20:00 21:41"),
        ("toshkent", 41.300872, 69.241813, 2026, 3, 20, "05:11 06:27 12:31 16:47 18:35 19:51"),
        ("nukus", 42.471325, 59.616820, 2026, 12, 1, "06:48 08:11 12:50 15:48 17:30 18:53"),
        ("nukus", 42.471325, 59.616820, 2026, 6, 21, "03:38 05:24 13:03 18:21 20:42 22:28"),
        ("termiz", 37.258528, 67.308346, 2026, 3, 20, "05:23 06:35 12:38 16:57 18:42 19:54"),
    ])
    func calculatorMatchesIslomUz(place: String, lat: Double, lon: Double, y: Int, m: Int, d: Int, times: String) throws {
        let calendar = tashkent
        let day = try #require(calendar.date(from: DateComponents(year: y, month: m, day: d)))
        let cycle = AstronomicalCalculator().cycle(for: day, latitude: lat, longitude: lon, calendar: calendar)
        for (event, text) in zip(SolarEvent.allCases, times.split(separator: " ")) {
            let parts = text.split(separator: ":").compactMap { Int($0) }
            let target = try #require(calendar.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: day))
            let actual = try #require(cycle.time(of: event))
            #expect(abs(actual.timeIntervalSince(target)) <= 60, "\(place) \(event) off by \(actual.timeIntervalSince(target) / 60) min")
        }
    }

    @Test func dayProgressRunsFromSunriseToSunset() throws {
        let hours: [SolarEvent: (Int, Int)] = [.fajr: (5, 0), .sunrise: (6, 0), .dhuhr: (12, 0), .asr: (15, 0), .maghrib: (18, 0), .isha: (19, 30)]
        let times = try SolarEvent.allCases.map { event in
            let (h, m) = try #require(hours[event])
            return SolarTime(event: event, date: try #require(Calendar.current.date(bySettingHour: h, minute: m, second: 0, of: .now)))
        }
        let cycle = DaySolarCycle(day: Calendar.current.startOfDay(for: .now), times: times, source: .islomUz)
        let noon = try #require(Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now))
        #expect(abs(cycle.dayProgress(at: noon) - 0.5) < 0.001)
        #expect(cycle.next(after: noon)?.event == .asr)
    }
}
