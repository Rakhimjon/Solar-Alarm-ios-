//
//  ChipLabel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Capsule used for presets, weekdays and filters.
//

import SwiftUI

struct ChipLabel: View {
    let title: String
    var isSelected: Bool

    var body: some View {
        Text(title)
            .font(.appCaption)
            .padding(.horizontal, AppSpacing.s16)
            .frame(minHeight: 44)
            .foregroundStyle(isSelected ? Color.solarPrimaryText : Color.solarTextPrimary)
            .background(isSelected ? Color.solarPrimarySoft : Color.solarCard, in: .capsule)
            .contentShape(.capsule)
    }
}
