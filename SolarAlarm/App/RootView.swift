//
//  RootView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Plays the launch intro once per launch, then shows the tabs.
//

import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var showsIntro = true

    var body: some View {
        ZStack {
            if showsIntro {
                LaunchIntroView(viewModel: LaunchIntroViewModel()) {
                    withAnimation(.easeOut(duration: 0.35)) { showsIntro = false }
                }
                .transition(.opacity)
                .zIndex(1)
            } else {
                MainTabView(container: container)
                    .transition(.opacity)
            }
        }
    }
}

#Preview {
    RootView(container: AppContainer.preview)
}
