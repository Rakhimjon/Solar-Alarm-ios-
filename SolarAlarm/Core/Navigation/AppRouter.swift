//
//  AppRouter.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  One router per tab owns that tab's NavigationPath.
//

import SwiftUI

@MainActor
@Observable
final class AppRouter {
    var path = NavigationPath()

    func push(_ route: Route) { path.append(route) }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() { path = NavigationPath() }
}
