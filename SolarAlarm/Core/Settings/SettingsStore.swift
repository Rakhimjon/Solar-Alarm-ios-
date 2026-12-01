//
//  SettingsStore.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  App-wide preferences persisted in UserDefaults: appearance and region.
//

import Foundation

@MainActor
@Observable
final class SettingsStore {
    private let defaults: UserDefaults

    var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: "theme") }
    }

    var region: Region {
        didSet { defaults.set(region.rawValue, forKey: "region") }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: "theme").flatMap(AppTheme.init(rawValue:)) ?? .system
        region = defaults.string(forKey: "region").flatMap(Region.init(rawValue:)) ?? .toshkent
    }
}
