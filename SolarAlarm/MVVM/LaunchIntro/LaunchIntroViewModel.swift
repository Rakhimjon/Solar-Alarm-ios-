//
//  LaunchIntroViewModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

@MainActor
@Observable
final class LaunchIntroViewModel {
    private(set) var phase: LaunchIntroModel.Phase = .icon

    /// Steps through the phases; throws if cancelled.
    func run(reduceMotion: Bool) async throws {
        if reduceMotion {
            try await Task.sleep(for: LaunchIntroModel.crossfadeDelay)
            phase = .wordmark
            try await Task.sleep(for: LaunchIntroModel.holdDelay)
            return
        }
        try await Task.sleep(for: LaunchIntroModel.glowDelay)
        phase = .glow
        try await Task.sleep(for: LaunchIntroModel.wordmarkDelay)
        phase = .wordmark
        try await Task.sleep(for: LaunchIntroModel.holdDelay)
    }
}
