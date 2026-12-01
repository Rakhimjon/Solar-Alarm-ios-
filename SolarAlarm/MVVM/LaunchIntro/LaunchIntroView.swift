//
//  LaunchIntroView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  First screen after the system launch screen, which it starts identical
//  to (the icon on `SolarSplash`). The hourglass sun glows, the icon lifts,
//  and the "Solar Alarm" wordmark rises in; then `onFinished` shows the app.
//

import SwiftUI

struct LaunchIntroView: View {
    @State private var viewModel: LaunchIntroViewModel
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: LaunchIntroViewModel, onFinished: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onFinished = onFinished
    }

    var body: some View {
        let phase = viewModel.phase
        let size = LaunchIntroModel.iconSize
        ZStack {
            // Warm light behind the icon, like a sunrise.
            Circle()
                .fill(RadialGradient(colors: [Color.solarPrimary.opacity(0.45), .clear], center: .center, startRadius: 0, endRadius: size))
                .frame(width: size * 2, height: size * 2)
                .scaleEffect(phase == .icon ? 0.6 : 1.1)
                .opacity(phase == .icon ? 0 : 1)
                .offset(y: phase == .wordmark && !reduceMotion ? -40 : 0)

            Image(.launchIcon)
                .resizable()
                .frame(width: size, height: size)
                // The image has a margin of splash colour around the tile;
                // clip to the tile so the glow shows around its corners.
                .mask {
                    RoundedRectangle(cornerRadius: size * LaunchIntroModel.tileCornerRatio, style: .continuous)
                        .padding(size * LaunchIntroModel.tileInsetRatio)
                }
                .scaleEffect(phase == .wordmark && !reduceMotion ? 0.78 : 1)
                .offset(y: phase == .wordmark && !reduceMotion ? -40 : 0)

            VStack(spacing: AppSpacing.s8) {
                Text(verbatim: "Solar Alarm")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)
                Text("Quyosh bilan uyg'oning")
                    .font(.appBody)
                    .foregroundStyle(Color(red: 0.99, green: 0.73, blue: 0.45))
            }
            .offset(y: size / 2 + (phase == .wordmark ? 24 : 48))
            .opacity(phase == .wordmark ? 1 : 0)
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.4) : .spring(duration: 0.7, bounce: 0.2), value: phase)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.solarSplash)
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "Solar Alarm"))
        .task {
            do {
                try await viewModel.run(reduceMotion: reduceMotion)
                onFinished()
            } catch {
                // Cancelled: the intro left the screen before finishing.
            }
        }
    }
}

#Preview {
    LaunchIntroView(viewModel: LaunchIntroViewModel()) {}
}
