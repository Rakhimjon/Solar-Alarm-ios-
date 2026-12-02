//
//  EmptyStateView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import SwiftUI

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: AppSpacing.s16) {
            Image(systemName: symbol)
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(Color.solarPrimary)
                .accessibilityHidden(true)
            Text(title)
                .font(.appTitle)
                .foregroundStyle(Color.solarTextPrimary)
            Text(message)
                .font(.appBody)
                .foregroundStyle(Color.solarTextMuted)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.solarPrimary)
                    .padding(.top, AppSpacing.s8)
            }
        }
        .padding(AppSpacing.s32)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EmptyStateView(symbol: "String", title: "", message: "")
}
