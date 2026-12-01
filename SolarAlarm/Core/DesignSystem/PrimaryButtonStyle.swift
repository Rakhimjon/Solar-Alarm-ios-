//
//  PrimaryButtonStyle.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Big, full-width button for a screen's main action: a soft amber fill
//  with amber text, no border.
//

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appHeadline)
            .foregroundStyle(Color.solarPrimaryText)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.solarPrimary.opacity(0.14), in: .rect(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var solarPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
