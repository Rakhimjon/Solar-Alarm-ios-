//
//  AppFont.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  Type scale matched to the Flutter app: SF Pro (not rounded), light
//  weights for big numbers, compact 12-18 pt text. Every style except the
//  hero is relative to a text style, so Dynamic Type scales it.
//

import SwiftUI

extension Font {
    /// The big clock on the solar and focus screens (Flutter: 64, w200).
    /// Pair with `.minimumScaleFactor` so it fits small phones (iPhone SE).
    static let appHero = Font.system(size: 64, weight: .ultraLight).monospacedDigit()
    /// Alarm times in the list (Flutter: 34, w300).
    static let appTime = Font.system(.largeTitle, weight: .light).monospacedDigit()
    /// Section and screen titles (Flutter: 18, bold).
    static let appTitle = Font.system(.title3, weight: .bold)
    /// Row titles and buttons (Flutter: 14-15, w500-w600).
    static let appHeadline = Font.system(.subheadline, weight: .semibold)
    static let appBody = Font.system(.subheadline)
    /// Secondary text (Flutter: 12-13).
    static let appCaption = Font.system(.footnote, weight: .medium)
}
