//
//  Region.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Uzbekistan regions with the coordinates islom.uz uses for each centre
//  (GET https://new.islom.uz/api/v1/regions), so times match the site.
//

import Foundation

nonisolated enum Region: String, CaseIterable, Codable, Identifiable, Sendable {
    case toshkent = "Toshkent"
    case samarqand = "Samarqand"
    case buxoro = "Buxoro"
    case namangan = "Namangan"
    case andijon = "Andijon"
    case fargona = "Farg'ona"
    case qashqadaryo = "Qashqadaryo"
    case surxondaryo = "Surxondaryo"
    case xorazm = "Xorazm"
    case jizzax = "Jizzax"
    case sirdaryo = "Sirdaryo"
    case navoiy = "Navoiy"
    case qoraqalpogiston = "Qoraqalpog'iston"

    var id: String { rawValue }

    var latitude: Double {
        switch self {
        case .toshkent: 41.300872
        case .samarqand: 39.650650
        case .buxoro: 39.772300
        case .namangan: 41.005175
        case .andijon: 40.786215
        case .fargona: 40.376952
        case .qashqadaryo: 38.830248
        case .surxondaryo: 37.258528
        case .xorazm: 41.553823
        case .jizzax: 40.122196
        case .sirdaryo: 40.492550
        case .navoiy: 40.102403
        case .qoraqalpogiston: 42.471325
        }
    }

    var longitude: Double {
        switch self {
        case .toshkent: 69.241813
        case .samarqand: 66.976460
        case .buxoro: 64.423324
        case .namangan: 71.643583
        case .andijon: 72.328205
        case .fargona: 71.793129
        case .qashqadaryo: 65.778764
        case .surxondaryo: 67.308346
        case .xorazm: 60.620611
        case .jizzax: 67.873275
        case .sirdaryo: 68.777611
        case .navoiy: 65.367579
        case .qoraqalpogiston: 59.616820
        }
    }
}
