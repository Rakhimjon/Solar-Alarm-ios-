//
//  LaunchIntroModel.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//

import Foundation

enum LaunchIntroModel {
    enum Phase: Equatable {
        /// Same frame as the system launch screen: the icon, centred.
        case icon
        /// The sun inside the icon glows.
        case glow
        /// The icon lifts and the wordmark appears under it.
        case wordmark
    }

    /// Point size of the icon; matches the `LaunchIcon` image at 1x.
    static let iconSize: CGFloat = 180
    static let glowDelay: Duration = .milliseconds(250)
    static let wordmarkDelay: Duration = .milliseconds(450)
    static let holdDelay: Duration = .milliseconds(1100)
    /// Where the rounded tile sits inside the icon image.
    static let tileInsetRatio: CGFloat = 0.125
    static let tileCornerRatio: CGFloat = 0.17
    static let crossfadeDelay: Duration = .milliseconds(700)
}
