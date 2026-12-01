//
//  SolarCard.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  The one card surface: a quiet fill, no border, no shadow.
//

import SwiftUI

extension View {
    func solarCard(padding: CGFloat = AppSpacing.s16, highlighted: Bool = false) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(highlighted ? Color.solarPrimarySoft : Color.solarCard, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }
}
