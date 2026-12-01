//
//  AstronomicalCalculator.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The islom.uz calendar, offline: Fajr and Isha at 15°, Hanafi Asr, Shom
//  at sunset. Fitted to the official API samples
//  (developers.islom.uz/docs, prayer-times, Toshkent October 2026); that
//  API needs a server-side key, so the app does not call it.
//

import Foundation

nonisolated struct AstronomicalCalculator: Sendable {
    func cycle(for day: Date, latitude: Double, longitude: Double, calendar: Calendar = .current) -> DaySolarCycle {
        let start = calendar.startOfDay(for: day)
        let c = calendar.dateComponents([.year, .month, .day], from: start)
        let jd = julianDate(year: c.year ?? 2000, month: c.month ?? 1, day: c.day ?? 1)
        let d = jd - 2451545.0

        let g = (357.529 + 0.98560028 * d).truncatingRemainder(dividingBy: 360) * .pi / 180
        let q = (280.459 + 0.98564736 * d).truncatingRemainder(dividingBy: 360)
        let l = (q + 1.915 * sin(g) + 0.020 * sin(2 * g)).truncatingRemainder(dividingBy: 360) * .pi / 180
        let e = (23.439 - 0.00000036 * d) * .pi / 180

        let decl = asin(sin(e) * sin(l))
        var ra = atan2(cos(e) * sin(l), cos(l)) * 180 / .pi / 15
        ra = ra.truncatingRemainder(dividingBy: 24)
        if ra < 0 { ra += 24 }
        var eqt = q / 15 - ra
        // Keep the equation of time within ±12 h after the modulo wrap.
        if eqt > 12 { eqt -= 24 }
        if eqt < -12 { eqt += 24 }

        let tzHours = Double(calendar.timeZone.secondsFromGMT(for: start)) / 3600
        let noon = 12 + tzHours - longitude / 15 - eqt
        let lat = latitude * .pi / 180

        func hourAngle(_ altitude: Double) -> Double? {
            let alt = altitude * .pi / 180
            let cosH = (sin(alt) - sin(lat) * sin(decl)) / (cos(lat) * cos(decl))
            guard (-1...1).contains(cosH) else { return nil }
            return acos(cosH) * 180 / .pi / 15
        }

        let sunHA = hourAngle(-0.833) ?? 6
        // Hanafi: the shadow is twice the object's length plus its noon shadow.
        let asrAlt = atan(1 / (2 + tan(abs(lat - decl)))) * 180 / .pi
        let hours: [(SolarEvent, Double)] = [
            (.fajr, noon - (hourAngle(-15) ?? 6)),
            (.sunrise, noon - sunHA),
            (.dhuhr, noon),
            (.asr, noon + (hourAngle(asrAlt) ?? 3)),
            (.maghrib, noon + sunHA),
            (.isha, noon + (hourAngle(-15) ?? 6)),
        ]
        let times = hours.map { event, h in
            SolarTime(event: event, date: start.addingTimeInterval((h * 60).rounded() * 60))
        }
        return DaySolarCycle(day: start, times: times, source: .islomUz)
    }

    private func julianDate(year: Int, month: Int, day: Int) -> Double {
        var y = Double(year), m = Double(month)
        if m <= 2 { y -= 1; m += 12 }
        let a = (y / 100).rounded(.down)
        let b = 2 - a + (a / 4).rounded(.down)
        return (365.25 * (y + 4716)).rounded(.down) + (30.6001 * (m + 1)).rounded(.down) + Double(day) + b - 1524.5
    }
}
