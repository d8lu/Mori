//
//  ScreenTimeManager.swift
//  Mori
//
//  Created on 2026-02-22.
//

import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings
import ManagedSettingsUI
import MoriUtils
// Shared constants - must match DeviceActivityMonitorExtension

/// Manages screen time tracking and data storage
class ScreenTimeManager {
    static let shared = ScreenTimeManager()
    
    private let sharedDefaults = UserDefaults(suiteName: suiteName)
    private let center = DeviceActivityCenter()
    private let store = ManagedSettingsStore()
    
    private init() {}
    
    // MARK: - Data Access
    
    var lifetimeMinutes: Int {
        sharedDefaults?.integer(forKey: totalMinutesKey) ?? 0
    }
    
    // MARK: - Streak Properties (Placeholder - to be implemented)
    var currentStreak: Int {
        sharedDefaults?.integer(forKey: "currentStreak") ?? 0
    }
    
    var longestStreak: Int {
        sharedDefaults?.integer(forKey: "longestStreak") ?? 0
    }
    
    var todayUsageMinutes: Int {
        // TODO: Calculate from timestamps for today
        return 0
    }
    
    
    // MARK: - Tracking Control
    
    func startTracking(apps: Set<ApplicationToken>) {
        guard !apps.isEmpty else {
            log_message("no apps")
            return
        }
        
        // Create a 24-hour repeating schedule that resets daily
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        // Create multiple threshold events for granular tracking
        // Each threshold fires ONCE when that cumulative usage is reached
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for minute in 1...1440 { // Track up to 2 hours
            let eventName = DeviceActivityEvent.Name("usage\(minute)min")
            let event = DeviceActivityEvent(
                applications: apps,
                threshold: DateComponents(minute: minute)
            )
            events[eventName] = event
        }
                
        let activityName = DeviceActivityName("wastedTimeTracking")
        
        do {
            // Start monitoring with ALL events
            try center.startMonitoring(
                activityName,
                during: schedule,
                events: events
            )
            log_message("Successfully started monitoring")
        } catch {
            log_message("Failed to start tracking: \(error.localizedDescription)")
        }
    }
    
    func stopTracking() {
        let activityName = DeviceActivityName("wastedTimeTracking")
        center.stopMonitoring([activityName])
        log_message("stopped tracking")
    }
    
    
    func resetAllData() {
        sharedDefaults?.set(0, forKey: totalMinutesKey)
        sharedDefaults?.set([], forKey: timeStampKey)
        log_message("Reset all tracking data")
    }
    
}

enum TimePeriod {
    case today
    case week
    case month
    case year
    case lifetime
}
