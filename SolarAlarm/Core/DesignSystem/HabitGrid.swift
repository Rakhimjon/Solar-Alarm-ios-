//
//  HabitGrid.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  HabitKit-style grid: one rounded tile per day, columns are weeks
//  (Monday on top), the last column is the current week. With `weeks` nil
//  it fits as many weeks as the width allows.
//

import SwiftUI

struct HabitGrid: View {
    let habit: Habit
    var weeks: Int?
    var cell: CGFloat = 12
    var today: Date = .now

    var body: some View {
        let gap = cell * 0.27
        if let weeks {
            canvas(weeks: weeks, gap: gap)
                .frame(width: CGFloat(weeks) * (cell + gap) - gap, height: 7 * (cell + gap) - gap)
        } else {
            GeometryReader { proxy in
                let count = max(1, min(53, Int((proxy.size.width + gap) / (cell + gap))))
                canvas(weeks: count, gap: gap)
                    .frame(width: proxy.size.width, alignment: .trailing)
            }
            .frame(height: 7 * (cell + gap) - gap)
        }
    }

    private func canvas(weeks: Int, gap: CGFloat) -> some View {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: today)
        let mondayOffset = DayKey.weekday(of: start) - 1
        let firstMonday = calendar.date(byAdding: .day, value: -mondayOffset - (weeks - 1) * 7, to: start) ?? start
        let created = calendar.startOfDay(for: habit.createdAt)
        let color = habit.color.color
        return Canvas { context, size in
            let width = CGFloat(weeks) * (cell + gap) - gap
            let originX = size.width - width
            for w in 0..<weeks {
                for d in 0..<7 {
                    guard let day = calendar.date(byAdding: .day, value: w * 7 + d, to: firstMonday), day <= start else { continue }
                    let rect = CGRect(x: originX + CGFloat(w) * (cell + gap), y: CGFloat(d) * (cell + gap), width: cell, height: cell)
                    let path = Path(roundedRect: rect, cornerRadius: cell * 0.28)
                    let shading: GraphicsContext.Shading
                    let progress = habit.progress(on: day)
                    if progress >= 1 {
                        shading = .color(color)
                    } else if progress > 0 {
                        // Part of a multi-tap target.
                        shading = .color(color.opacity(0.16 + 0.6 * progress))
                    } else if day < created || !habit.isScheduled(on: day) {
                        shading = .color(color.opacity(0.06))
                    } else {
                        shading = .color(color.opacity(0.16))
                    }
                    context.fill(path, with: shading)
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(habit.name): \(habit.totalCompletions) kun bajarilgan")
    }
}
