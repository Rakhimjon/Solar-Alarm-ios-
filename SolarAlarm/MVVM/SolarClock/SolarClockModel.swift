//
//  SolarClockModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum SolarClockModel {
    enum State: Equatable {
        case loading
        case loaded(DaySolarCycle)
    }
}
