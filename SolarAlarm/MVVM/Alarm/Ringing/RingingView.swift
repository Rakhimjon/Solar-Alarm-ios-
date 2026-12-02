//
//  RingingView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//

import SwiftUI

struct RingingView: View {
    @State private var viewModel: RingingViewModel
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: RingingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: AppSpacing.s24) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                VStack(spacing: AppSpacing.s8) {
                    Text(context.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                        .font(.system(size: 76, weight: .ultraLight).monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(viewModel.label)
                        .font(.appTitle)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(.top, AppSpacing.s24)

            Text(viewModel.affirmation)
                .font(.appBody)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(AppSpacing.s20)
                .background(.white.opacity(0.08), in: .rect(cornerRadius: AppSpacing.cardRadius))

            Spacer()

            if viewModel.requiresMission && viewModel.remainingTaps > 0 {
                mission
            }

            Spacer()

            VStack(spacing: AppSpacing.s12) {
                Button("To'xtatish") { viewModel.didTapStop() }
                    .buttonStyle(.solarPrimary)
                    .disabled(!viewModel.canStop)
                    .opacity(viewModel.canStop ? 1 : 0.4)
                HStack(spacing: AppSpacing.s12) {
                    Button { viewModel.didTapSnooze() } label: {
                        Label("5 daqiqa", systemImage: "zzz").frame(maxWidth: .infinity, minHeight: 52)
                    }
                    // Snooze would skip the sun mission, so it waits for it like Stop.
                    .disabled(!viewModel.canStop)
                    Button { viewModel.didTapFocus() } label: {
                        Label("Fokus", systemImage: "hourglass").frame(maxWidth: .infinity, minHeight: 52)
                    }
                    .disabled(!viewModel.canStop)
                }
                .font(.appHeadline)
                .buttonStyle(.bordered)
                .tint(.white)
            }
        }
        .padding(.horizontal, AppSpacing.s24)
        .padding(.bottom, AppSpacing.s24)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .interactiveDismissDisabled()
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.remainingTaps)
        .onAppear { pulse = true }
    }

    private var mission: some View {
        VStack(spacing: AppSpacing.s16) {
            Button { viewModel.didTapSun() } label: {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(Color.solarAccent)
                    .frame(width: 150, height: 150)
                    .background(Color.solarAccent.opacity(0.15), in: .circle)
                    .scaleEffect(reduceMotion ? 1 : (pulse ? 1.08 : 0.92))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Quyoshga bosing, \(viewModel.remainingTaps) marta qoldi")
            Text("Quyoshga yana \(viewModel.remainingTaps) marta bosing")
                .font(.appHeadline)
                .contentTransition(.numericText())
        }
    }
}
