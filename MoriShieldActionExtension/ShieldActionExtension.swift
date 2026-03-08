//
//  ShieldActionExtension.swift
//  MoriShieldActionExtension
//
//  Created by David Lu on 2026-03-03.
//

import ManagedSettings
import Foundation
import MoriUtils


// Override the functions below to customize the shield actions used in various situations.
// The system provides a default response for any functions that your subclass doesn't override.
// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.

class ShieldActionExtension: ShieldActionDelegate {
    let sharedDefault: UserDefaults
    override init() {
        sharedDefault = UserDefaults(suiteName: suiteName) ?? UserDefaults()
        super.init()
    }
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        // Handle the action as needed.
        log_message("MORILOG swift statement hit")
        switch action {
        case .primaryButtonPressed:
            log_message("primary button hit")
            completionHandler(.close)
        case .secondaryButtonPressed:
            log_message("secondary button hit")
            completionHandler(.defer)

        @unknown default:
            fatalError()
        }
    }
    
    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        // Handle the action as needed.
        log_message("handle button pressed")
        completionHandler(.close)
    }
    
    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        // Handle the action as needed.
        log_message("handle action")
        completionHandler(.close)
    }
}
