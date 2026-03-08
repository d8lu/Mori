# Mori - Screen Time Waste Tracker

Track exactly how much time you've wasted on apps like Instagram over the year.

## 🎯 What This App Does

- Continuously tracks screen time for apps you select (like Instagram, TikTok, etc.)
- Shows you **exactly** how many minutes/hours/days you've wasted over:
  - Today
  - This week
  - This month
  - This year
  - **Your entire lifetime** (since you started tracking)
- Gives you "reality checks" showing what else you could have done with that time

## 📋 Setup Instructions

### 1. Configure App Groups

You **MUST** set up an App Group to share data between your main app and the monitoring extension.

1. In Xcode, select your main app target
2. Go to "Signing & Capabilities"
3. Click "+ Capability" and add "App Groups"
4. Create a new App Group: `group.com.yourname.mori`
   - Replace "yourname" with your actual name or organization
5. **IMPORTANT**: Do the same for your DeviceActivityMonitor extension target

### 2. Update the App Group Name in Code

Search for `"group.com.yourname.mori"` in these files and update it:
- `DeviceActivityMonitorExtension.swift`
- `ScreenTimeManager.swift`
- `ScreenTimeStatsView.swift`

Replace with YOUR actual App Group identifier (e.g., `group.com.john.mori`).

### 3. Create the DeviceActivityMonitor Extension

If you haven't already:

1. File → New → Target
2. Search for "Device Activity Monitor Extension"
3. Name it (e.g., "MoriMonitor")
4. Add it to your project
5. Replace the default monitor code with the code from `DeviceActivityMonitorExtension.swift`

### 4. Set Up Permissions in Info.plist

Your main app needs:
- `NSFamilyControlsUsageDescription` - Add a string explaining why you need Screen Time access
  - Example: "This app tracks your screen time to help you understand your app usage patterns."

### 5. Build and Run

1. Build for a **real device** (Screen Time APIs don't work in the simulator)
2. Go to Setup tab
3. Request permission (iOS will show a system prompt)
4. Select the apps you want to track (e.g., Instagram, TikTok)
5. Use those apps for 5+ minutes
6. Check the Stats tab to see your accumulated time!

## 🔧 How It Works

### The Tracking System

1. **DeviceActivityMonitor Extension**: Runs in the background and monitors app usage
   - Every 5 minutes of cumulative usage, it fires an event
   - Adds 5 minutes to your lifetime counter
   - Stores a timestamp for period-based tracking

2. **Shared UserDefaults**: Data is shared via App Groups
   - Main app and extension communicate through shared storage
   - Key: `lifetimeWastedMinutes` - Total minutes tracked
   - Key: `usageTimestamps` - Array of Date objects for period calculations

3. **24-Hour Repeating Schedule**: 
   - Monitoring runs continuously, resetting at midnight
   - Tracks across days, weeks, months, years

### Data Structure

```swift
// Stored in App Group UserDefaults
"lifetimeWastedMinutes": Int  // Total minutes accumulated
"usageTimestamps": [Date]     // When each 5-minute threshold was hit
```

## 📱 App Structure

- **ContentView**: Main tab view with Stats and Setup tabs
- **SetupView**: Request permissions and select apps to track
- **SelectAppsView**: UI for choosing which apps to monitor
- **ScreenTimeStatsView**: Displays all your wasted time statistics
- **ScreenTimeManager**: Centralized manager for tracking operations
- **DeviceActivityMonitorExtension**: Background extension that does the actual monitoring

## 🚨 Important Notes

### Threshold Behavior

The DeviceActivityEvent fires every 5 minutes of **cumulative usage within the monitoring period**. 

**Important:** The threshold does NOT automatically reset after firing. This means:
- Once you use an app for 5 minutes in a day, the event fires
- It won't fire again until the next monitoring period (next day at midnight)
- To track continuous 5-minute increments, you'd need to implement multiple rotating events

**Current Limitation**: This app tracks in 5-minute chunks per day. For more granular tracking, you'd need to:
1. Use multiple event names ("event1", "event2", etc.)
2. Rotate between them as each fires
3. Or track at the minute level using multiple 1-minute events

### Testing Tips

- **Real Device Only**: Screen Time APIs don't work in the Simulator
- **Threshold Testing**: Use a 1-minute threshold during testing, then change to 5 minutes for production
- **Debug Reset**: Use the "Reset All Stats" button in the app to clear data while testing
- **Console Logs**: Check console for "📊 Threshold reached!" messages to see when events fire

### Privacy Considerations

- All data stays on device (stored in App Group)
- No network calls
- User has full control over which apps to track
- Can reset all data at any time

## 🎨 Customization Ideas

1. **Add Graphs**: Use Swift Charts to visualize trends over time
2. **Daily Notifications**: Remind users of their usage
3. **Goals**: Set daily/weekly limits
4. **Per-App Breakdown**: Track each app separately (would need multiple events)
5. **Export Data**: CSV export for external analysis
6. **Widgets**: Show today's wasted time on home screen

## 🐛 Troubleshooting

### "Cannot find UserDefaults in scope"
- Make sure `import Foundation` is at the top of the file

### "Main actor-isolated" errors
- Add `nonisolated` before `override` in DeviceActivityMonitor methods

### Extension not firing
- Check that App Groups are configured correctly in BOTH targets
- Verify the App Group name matches in all code files
- Check device Console for error messages
- Make sure you're testing on a real device

### Data not showing up
- Verify App Group name is identical everywhere
- Check that monitoring actually started (look for console logs)
- Make sure you've used the selected apps for at least 5 minutes total

### Events only fire once per day
- This is expected behavior with a single event
- To track more frequently, you need to implement event rotation
- Or wait until midnight for the schedule to reset

## 📚 Framework References

- **FamilyControls**: Request authorization to access Screen Time data
- **DeviceActivity**: Monitor app usage and receive threshold events
- **ManagedSettings**: Optional - can block/shield apps
- **Foundation**: UserDefaults for data persistence

## 🔮 Future Enhancements

- [ ] Per-app time tracking (requires multiple events)
- [ ] Historical data graphs
- [ ] Weekly/monthly reports
- [ ] Export to CSV
- [ ] Home Screen widget
- [ ] Daily reminders/notifications
- [ ] Comparison with device averages
- [ ] "Productive time" tracking (inverse tracking)

---

**Remember**: The goal isn't to shame yourself, but to have awareness. Use this data to make intentional choices about your time! 📱⏰
