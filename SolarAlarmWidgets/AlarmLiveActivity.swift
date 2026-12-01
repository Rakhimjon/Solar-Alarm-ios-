//
//  AlarmLiveActivity.swift
//  SolarAlarmWidgets
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Lock screen and Dynamic Island for a snoozed alarm counting down to its
//  next ring. The ringing alert itself is drawn by the system.
//

import ActivityKit
import AlarmKit
import SwiftUI
import WidgetKit

struct AlarmLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<SolarAlarmMetadata>.self) { context in
            HStack(spacing: 16) {
                Image(systemName: context.attributes.metadata?.symbol ?? "alarm.fill")
                    .font(.title)
                    .foregroundStyle(context.attributes.tintColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.metadata?.label ?? "Uyg'otgich")
                        .font(.headline)
                    Text(String(localized: context.attributes.presentation.alert.title))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                countdown(context.state)
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(context.attributes.tintColor)
            }
            .padding(20)
            .activityBackgroundTint(Color.black.opacity(0.85))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.metadata?.label ?? "Uyg'otgich",
                          systemImage: context.attributes.metadata?.symbol ?? "alarm.fill")
                        .font(.headline)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    countdown(context.state)
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(context.attributes.tintColor)
                }
            } compactLeading: {
                Image(systemName: context.attributes.metadata?.symbol ?? "alarm.fill")
                    .foregroundStyle(context.attributes.tintColor)
            } compactTrailing: {
                countdown(context.state)
                    .monospacedDigit()
                    .frame(maxWidth: 52)
                    .foregroundStyle(context.attributes.tintColor)
            } minimal: {
                Image(systemName: "alarm.fill")
                    .foregroundStyle(context.attributes.tintColor)
            }
        }
    }

    @ViewBuilder
    private func countdown(_ state: AlarmPresentationState) -> some View {
        switch state.mode {
        case .countdown(let countdown):
            Text(timerInterval: Date.now...countdown.fireDate, countsDown: true)
        case .paused(let paused):
            let left = paused.totalCountdownDuration - paused.previouslyElapsedDuration
            Text(Duration.seconds(left), format: .time(pattern: .minuteSecond))
        default:
            Image(systemName: "bell.and.waves.left.and.right.fill")
        }
    }
}
