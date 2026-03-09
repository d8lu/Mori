//
//  ShieldConfigurationExtension.swift
//  MoriShieldConfiguration
//
//  Created by David Lu on 2026-03-06.
//

import ManagedSettings
import ManagedSettingsUI
import UIKit
import MoriUtils

class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        // Customize the shield as needed for applications.
        log_message("shield configuration extension hit")
        return ShieldConfiguration(
            primaryButtonLabel: ShieldConfiguration.Label(text: "fddddasd!", color: .white),
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Break 👀", color: .black)
    
            )
    }
    
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        ShieldConfiguration()
    }
    
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        ShieldConfiguration()
    }
    
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        ShieldConfiguration()
    }
}
