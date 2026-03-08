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
// Override the functions below to customize the shields used in various situations.
// The system provides a default appearance for any methods that your subclass doesn't override.
// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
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
        // Customize the shield as needed for applications shielded because of their category.
        ShieldConfiguration()
    }
    
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        // Customize the shield as needed for web domains.
        ShieldConfiguration()
    }
    
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        // Customize the shield as needed for web domains shielded because of their category.
        ShieldConfiguration()
    }
}
