# 🏗️ App Architecture & Data Flow

## How Your Screen Time Tracker Works

### Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                         Main App                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ ContentView  │  │  SetupView   │  │ StatsView    │      │
│  │  (TabView)   │  │ (Permissions)│  │ (Display)    │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                  │                  │               │
│         └──────────────────┴──────────────────┘              │
│                            │                                  │
│                  ┌─────────▼─────────┐                       │
│                  │ ScreenTimeManager │                       │
│                  │  - startTracking()│                       │
│                  │  - getMinutes()   │                       │
│                  └─────────┬─────────┘                       │
│                            │                                  │
│                            │ DeviceActivityCenter            │
│                            │ .startMonitoring()               │
└────────────────────────────┼──────────────────────────────────┘
                             │
                ┌────────────▼────────────┐
                │    App Group Storage    │
                │  UserDefaults Suite     │
                │                         │
                │  Keys:                  │
                │  • lifetimeWastedMinutes│
                │  • usageTimestamps[]    │
                └────────────┬────────────┘
                             │
┌────────────────────────────┼──────────────────────────────────┐
│              DeviceActivityMonitor Extension                   │
│                            │                                   │
│           ┌────────────────▼───────────────┐                  │
│           │       MyMonitor                │                  │
│           │                                │                  │
│           │  eventDidReachThreshold() {   │                  │
│           │    // Every 5 min of usage:   │                  │
│           │    lifetimeMinutes += 5       │                  │
│           │    timestamps.append(now)     │                  │
│           │  }                             │                  │
│           └────────────────────────────────┘                  │
│                                                                │
│  Runs in background, monitored by iOS                         │
└────────────────────────────────────────────────────────────────┘
```

## Data Flow

### 1. Setup Phase (User Action)

```
User opens app
    ↓
Requests FamilyControls permission
    ↓
Selects apps to track (Instagram, TikTok, etc.)
    ↓
ScreenTimeManager.startTracking()
    ↓
DeviceActivityCenter schedules monitoring
    ↓
iOS starts background monitoring
```

### 2. Background Tracking (Automatic)

```
User opens Instagram
    ↓
Uses it for 1 minute... 2 minutes... 3 minutes...
    ↓
Reaches 5 minutes threshold
    ↓
iOS triggers: MyMonitor.eventDidReachThreshold()
    ↓
Extension increments counter in App Group
    ↓
Extension stores timestamp
    ↓
Monitoring continues...
```

### 3. Viewing Stats (User Action)

```
User opens app → Stats tab
    ↓
ScreenTimeStatsView.loadStats()
    ↓
Reads from App Group storage
    ↓
Calculates periods (today, week, month, year)
    ↓
Displays formatted time
    ↓
Timer updates every second
```

## Key Components Explained

### App Group Storage
**Why it exists:** iOS runs your extension in a separate process from your main app. They can't share normal UserDefaults. App Groups create a shared storage space both can access.

**What it stores:**
- `lifetimeWastedMinutes`: Int - Total minutes accumulated since you started tracking
- `usageTimestamps`: [Date] - Array of timestamps when each 5-minute threshold was hit

### DeviceActivityMonitor Extension
**What it is:** A special type of iOS extension that runs in the background even when your app is closed.

**When it runs:** 
- When monitoring schedule is active (24 hours in our case)
- When threshold events occur (every 5 minutes of usage)
- At interval boundaries (midnight, when schedule resets)

**Why it's separate:** iOS system manages it, ensuring it can run even if your main app is terminated.

### ScreenTimeManager
**Purpose:** Centralized controller for all tracking operations.

**Responsibilities:**
- Start/stop monitoring
- Configure schedules and events
- Read statistics from storage
- Calculate time periods

### The Monitoring Schedule

```swift
DeviceActivitySchedule(
    intervalStart: DateComponents(hour: 0, minute: 0),  // Midnight
    intervalEnd: DateComponents(hour: 23, minute: 59),   // 11:59 PM
    repeats: true  // Automatically restarts next day
)
```

This means:
- Monitoring runs all day, every day
- Resets at midnight
- Continues indefinitely until you call stopMonitoring()

### The Threshold Event

```swift
DeviceActivityEvent(
    applications: selectedApps,  // Instagram, TikTok, etc.
    threshold: DateComponents(minute: 5)  // 5 minutes cumulative
)
```

This means:
- iOS tracks usage of ALL selected apps combined
- When total usage hits 5 minutes, event fires
- Counter increments by 5
- **Important:** Threshold doesn't auto-reset within same interval

## Data Persistence

Your data is stored in:
```
Library/Group Containers/group.com.yourname.mori/Library/Preferences/
```

This location:
- Survives app deletion (in some cases)
- Is backed up to iCloud (if user has iCloud Backup enabled)
- Is shared between app and extension
- Persists across app updates

## Performance Considerations

### Battery Impact
- **Low**: DeviceActivity framework is highly optimized by Apple
- Extension only runs when thresholds are hit
- Not polling or checking continuously

### Memory
- Extension is lightweight (~5MB typical)
- Only stores two arrays in UserDefaults
- Main app uses minimal memory for stats calculations

### Network
- **Zero network usage**
- Everything is on-device
- No data sent anywhere

## Privacy & Security

### What Apple Knows
- That your app has Screen Time permission
- That monitoring is active

### What Apple DOESN'T Know
- Which specific apps you're tracking
- Your usage statistics
- Any of your data

### What Your App Stores
- Total minutes used
- Timestamps of threshold events
- Selected app tokens (opaque identifiers, not readable)

### User Control
- Can revoke permission in Settings → Screen Time
- Can delete app to remove all data
- Can use "Reset All Stats" button in app

## Limitations & Known Issues

### 1. Threshold Behavior
- Event fires once per monitoring interval per threshold
- To track multiple 5-minute blocks in one day, you'd need multiple rotating events
- Current implementation: One event = fires once per day

### 2. Granularity
- Minimum threshold: 1 minute
- Can't track second-by-second
- Can't track background usage vs active usage separately

### 3. App Tokens
- Apps are identified by opaque tokens
- Can't get app names directly
- Can't read historical Screen Time data from before your app was installed

### 4. Extension Limits
- Can't show UI from extension
- Can't make network calls
- Limited to basic data storage operations

## Future Enhancement Ideas

### Multiple Events Pattern
```swift
let events = [
    "event1": DeviceActivityEvent(apps: apps, threshold: 5 min),
    "event2": DeviceActivityEvent(apps: apps, threshold: 10 min),
    "event3": DeviceActivityEvent(apps: apps, threshold: 15 min),
    // ... up to 20 events
]
```
This would let you track up to 100 minutes per day (20 events × 5 minutes each).

### Per-App Tracking
Track each app individually:
```swift
for app in selectedApps {
    let event = DeviceActivityEvent(applications: [app], threshold: 5 min)
    // Create separate monitoring for each
}
```

### Smart Notifications
```swift
// In extension:
if currentTotal > 60 {
    // Trigger notification: "You've wasted 1 hour today"
}
```

### Data Export
```swift
func exportToCSV() -> String {
    let timestamps = usageTimestamps
    return timestamps.map { "\($0.ISO8601Format())" }.joined(separator: "\n")
}
```

---

## Summary

Your app is a **passive tracker** that:
1. Monitors selected apps in the background
2. Increments counters when thresholds are reached  
3. Displays accumulated statistics
4. Stores everything on-device for privacy

The beauty is that once set up, it runs **forever** without any user intervention! 🚀
