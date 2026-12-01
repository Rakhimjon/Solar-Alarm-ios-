//
//  FocusShieldAction.swift
//  SolarAlarmShieldAction
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  "Yopish" on the Deep Work shield closes the blocked app.
//

import ManagedSettings

final class FocusShieldAction: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(.close)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(.close)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(.close)
    }
}
