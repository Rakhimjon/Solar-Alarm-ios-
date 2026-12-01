//
//  FocusShieldConfiguration.swift
//  SolarAlarmShield
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  The screen iOS shows over a blocked app during Deep Work: dark
//  background, amber hourglass and button, matching the Qumsoat screen.
//

import ManagedSettings
import ManagedSettingsUI
import UIKit

final class FocusShieldConfiguration: ShieldConfigurationDataSource {
    private static let amber = UIColor(red: 0xF5 / 255, green: 0x9E / 255, blue: 0x0B / 255, alpha: 1)
    private static let background = UIColor(red: 0x0F / 255, green: 0x14 / 255, blue: 0x1C / 255, alpha: 1)
    private static let text = UIColor(red: 0xF1 / 255, green: 0xF5 / 255, blue: 0xF9 / 255, alpha: 1)
    private static let muted = UIColor(red: 0x94 / 255, green: 0xA3 / 255, blue: 0xB8 / 255, alpha: 1)

    private func make() -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.background,
            icon: UIImage(systemName: "hourglass.bottomhalf.filled")?
                .withTintColor(Self.amber, renderingMode: .alwaysOriginal),
            title: .init(text: "Fokusda bo'ling", color: Self.text),
            subtitle: .init(text: "Qumsoat tugaguncha bu ilova yopiq.", color: Self.muted),
            primaryButtonLabel: .init(text: "Yopish", color: Self.background),
            primaryButtonBackgroundColor: Self.amber
        )
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration { make() }
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration { make() }
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration { make() }
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration { make() }
}
