// Source - https://stackoverflow.com/a/76937102
// Posted by joshmitchell99, modified by community. See post 'Timeline' for change history
// Retrieved 2026-02-26, License - CC BY-SA 4.0

import DeviceActivity
import UserNotifications
import Foundation
import MoriUtils
let totalMinutesKey = "totalMinutesWasted"
let timeStampKey = "usageTimestamps"

let dailyOutcomesKey = "dailyOutcomes"

enum DayOutcome: String {
    case success = "success"
    case failed = "failed"
    case noUsage = "noUsage"
    case inProgress = "inProgress"
}


func scheduleNotification(with title: String) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
        if granted {
            let content = UNMutableNotificationContent()
            content.title = title // Using the custom title here
            content.body = "Here is the body text of the notification."
            content.sound = UNNotificationSound.default
            
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false) // 5 seconds from now
            
            let request = UNNotificationRequest(identifier: "MyNotification", content: content, trigger: trigger)
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                }
            }
        } else {
            print("Permission denied. \(error?.localizedDescription ?? "")")
        }
    }
}

// Optionally override any of the functions below.
// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    let sharedDefaults: UserDefaults

    override init() {
        // Initialize properties FIRST
        if let suite = UserDefaults(suiteName:suiteName) {
            self.sharedDefaults = suite
        } else {
            self.sharedDefaults = UserDefaults.standard
        }
        
        // THEN call super.init()
        super.init()
        
        scheduleNotification(with: "Extension initialized")
        
        // Check if app group worked
        if sharedDefaults.description.contains(suiteName) {
            scheduleNotification(with: "App group: SUCCESS")
        } else {
            scheduleNotification(with: "App group: FAILED - using standard defaults")
        }
    }
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        
        // Handle the start of the interval.
        print("Interval began")
        scheduleNotification(with: "interval did start")
        
    }
    
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        scheduleNotification(with: "interval did end A")

        let currentValue = sharedDefaults.integer(forKey: totalMinutesKey)
        sharedDefaults.set(currentValue + 1, forKey: totalMinutesKey)
        
        
        scheduleNotification(with: "interval did end B")
        
    }
    
    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        
        // Log with timestamp for debugging delays
        let timestamp = Date()
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        let timeString = formatter.string(from: timestamp)
        
        print("Threshold reached at \(timeString): \(event.rawValue)")
        
        // Update data
        let currentTotal = sharedDefaults.integer(forKey: totalMinutesKey)
        sharedDefaults.set(currentTotal + 1, forKey: totalMinutesKey)
        
        var timestamps = sharedDefaults.array(forKey: timeStampKey) as? [Date] ?? []
        timestamps.append(timestamp)
        sharedDefaults.set(timestamps, forKey: timeStampKey)
        log_message("hello i made it here")
        // Notify with details
        scheduleNotification(with: "Event: \(event.rawValue) at \(timeString) | Total: \(currentTotal + 1)min")
    }
    
    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        super.intervalWillStartWarning(for: activity)
        
        // Handle the warning before the interval starts.
        print("Interval will start")
        scheduleNotification(with: "interval will start warning")
    }
    
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        
        // Handle the warning before the interval ends.
        print("Interval will end")
//        scheduleNotification(with: "interval will end warning")
    }
    
    override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        
        // Handle the warning before the event reaches its threshold.
        print("Interval will reach threshold")
//        scheduleNotification(with: "event will reach threshold warning")
    }
}
