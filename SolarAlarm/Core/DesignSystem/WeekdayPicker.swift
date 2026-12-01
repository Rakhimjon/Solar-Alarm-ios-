//
//  WeekdayPicker.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Seven round toggles, Monday first. Shared by the alarm and habit forms.
//

import SwiftUI

struct WeekdayPicker: View {
    @Binding var selection: [Int]
    var tint: Color = .solarPrimary

    var body: some View {
        HStack(spacing: AppSpacing.s4) {
            ForEach(1...7, id: \.self) { day in
                let isOn = selection.contains(day)
                Button {
                    if isOn { selection.removeAll { $0 == day } } else { selection.append(day) }
                } label: {
                    Text(DayKey.shortNames[day] ?? "")
                        .font(.appCaption)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .fontWeight(isOn ? .bold : .medium)
                        .foregroundStyle(isOn ? tint : Color.solarTextPrimary)
                        .background(isOn ? tint.opacity(0.18) : Color.solarBackground, in: .rect(cornerRadius: 12))
                        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(isOn ? tint.opacity(0.5) : .clear) }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
