//
//  SettingsView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Appearance and region. Small enough to bind the store directly.
//

import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore

    var body: some View {
        Form {
            Section("Ko'rinish") {
                Picker("Mavzu", selection: $settings.theme) {
                    ForEach(AppTheme.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
            Section {
                Picker("Hudud", selection: $settings.region) {
                    ForEach(Region.allCases) { Text($0.rawValue).tag($0) }
                }
            } header: {
                Text("Namoz vaqtlari")
            } footer: {
                Text("Vaqtlar islomapi.uz dan olinadi; internet bo'lmasa, aladhan.com yoki qurilmada hisoblanadi.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.solarBackground)
        .tint(Color.solarPrimary)
        .navigationTitle("Sozlamalar")
    }
}

#Preview {
    NavigationStack {
        SettingsView(settings: SettingsStore())
    }
}
