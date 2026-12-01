//
//  MainTabView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Five tabs, each with its own NavigationStack and router. The system tab
//  bar (Liquid Glass on iOS 26) keeps the app native and minimal.
//

import SwiftUI

struct MainTabView: View {
    @State private var viewModel: MainTabViewModel
    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: MainTabViewModel(container: container))
    }

    var body: some View {
        TabView(selection: $viewModel.selection) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.symbol, value: tab) {
                    TabStack(router: viewModel.router(tab), container: container) {
                        root(tab)
                    }
                }
            }
        }
        .tint(Color.solarPrimary)
        .fullScreenCover(item: Binding(
            get: { container.ringing.ringing },
            set: { if $0 == nil { container.ringing.clear() } }
        )) { ringing in
            RingingView(viewModel: container.makeRingingViewModel(ringing, onFocus: viewModel.openFocus))
        }
    }

    @ViewBuilder
    private func root(_ tab: AppTab) -> some View {
        switch tab {
        case .solar: SolarClockView(viewModel: viewModel.solar)
        case .focus: FocusTimerView(viewModel: viewModel.focus)
        case .planner: PlanListView(viewModel: viewModel.planner)
        case .alarm: AlarmListView(viewModel: viewModel.alarms)
        case .habits: HabitListView(viewModel: viewModel.habits)
        }
    }
}

private struct TabStack<Root: View>: View {
    @Bindable var router: AppRouter
    let container: AppContainer
    @ViewBuilder let root: () -> Root

    var body: some View {
        NavigationStack(path: $router.path) {
            root()
                // Large titles: the title is the only header a screen needs.
                .navigationBarTitleDisplayMode(.large)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .habitDetail(let id):
                        HabitDetailView(viewModel: container.makeHabitDetailViewModel(id: id, router: router))
                    case .settings:
                        SettingsView(settings: container.settings)
                    }
                }
        }
    }
}

#Preview {
    MainTabView(container: AppContainer.preview)
}
