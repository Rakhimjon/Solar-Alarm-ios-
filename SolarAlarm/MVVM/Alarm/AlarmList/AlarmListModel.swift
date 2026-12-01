//
//  AlarmListModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum AlarmListModel {
    /// The open form sheet: a new alarm (maybe linked to a solar time) or an edit.
    struct FormRequest: Identifiable {
        let id = UUID()
        let item: AlarmItem?
        let draft: AlarmFormModel.Draft
    }

    enum Permission {
        case unknown, authorized, denied
    }
}
