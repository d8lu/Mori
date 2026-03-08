# 🔥 Streak System Implementation Guide

## Overview

Your app now has a complete streak system that:
- **Locks apps after 15 minutes** of daily usage
- **Shows a shield** with streak information when blocked apps are opened
- **Tracks daily streaks** - increments by 1 each day you resist temptation
- **Allows breaking streaks** - users can choose to break their streak to access the app
- **Auto-increments streaks** - automatically increases streak each new day

---

## How It Works

### 1. **Tracking Phase (Background)**

```
User starts tracking → ScreenTimeManager.startTracking()
    ↓
DeviceActivity monitors app usage
    ↓
After 15 minutes total usage:
    • Shield gets enabled automatically
    • Apps now show warning when opened
```

### 2. **Shield Interaction (User Sees This)**

When user tries to open a blocked app after 15 minutes:

```
┌─────────────────────────────────────────┐
│          🔥 3 day streak! 🏆             │
│                                          │
│           Today: 15 min used             │
│                                          │
│    [    Close App ✓    ]  (Green)       │
│                                          │
│  [ Break Streak & Continue 💔 ]  (Red)  │
└─────────────────────────────────────────┘
```

**User choices:**
- **Close App** → App closes, streak maintained
- **Break Streak & Continue** → Streak resets to 0, app opens

### 3. **Daily Streak Logic**

The streak automatically increments each day when:
1. You use tracked apps (triggers threshold event)
2. System detects it's a new day
3. Streak increments by 1

```swift
Day 1: User resists → Streak = 1
Day 2: User resists → Streak = 2
Day 3: User resists → Streak = 3
Day 3 (later): User breaks → Streak = 0
Day 4: Back to basics → Streak = 1
```

---

## Key Components

### **DeviceActivityMonitorExtension.swift**
- Tracks app usage in background
- Detects 15-minute threshold
- Increments streak at midnight (new day detection)
- Updates `todayUsageMinutes` counter

### **ShieldConfigurationExtension.swift**
- Designs the shield UI that users see
- Shows current streak, longest streak, today's usage
- Customizes button labels and colors
- Reads from shared UserDefaults

### **ShieldActionExtension.swift**
- Handles button presses on the shield
- Primary button (green) → Close app
- Secondary button (red) → Break streak & allow access

### **ScreenTimeManager.swift**
- Central controller for tracking
- Enables shielding after 15 minutes
- Provides streak data to main app
- Methods: `currentStreak`, `longestStreak`, `todayUsageMinutes`

### **StreakView.swift** (NEW!)
- Beautiful SwiftUI view to display streak stats
- Shows current streak with flame animation
- Displays milestones (7, 14, 30, 100 days)
- Auto-refreshes every second

---

## Data Storage (App Group)

All data is stored in `UserDefaults(suiteName: "group.com.david.mori")`:

| Key | Type | Description |
|-----|------|-------------|
| `currentStreak` | Int | Current streak count |
| `longestStreak` | Int | Best streak ever achieved |
| `lastStreakUpdateDate` | Date | Last day streak was updated |
| `todayUsageMinutes` | Int | Minutes used today |
| `lastUsageDate` | Date | Last time app was used |
| `totalMinutesWasted` | Int | Lifetime total minutes |
| `usageTimestamps` | [Date] | Array of threshold events |

---

## Integration with Your App

### Add StreakView to your TabView:

```swift
TabView {
    ContentView()
        .tabItem {
            Label("Home", systemImage: "house.fill")
        }
    
    StreakView()
        .tabItem {
            Label("Streak", systemImage: "flame.fill")
        }
    
    ScreenTimeStatsView()
        .tabItem {
            Label("Stats", systemImage: "chart.bar.fill")
        }
}
```

### Access streak data anywhere:

```swift
let streak = ScreenTimeManager.shared.currentStreak
let longest = ScreenTimeManager.shared.longestStreak
let todayUsage = ScreenTimeManager.shared.todayUsageMinutes

Text("🔥 \(streak) day streak!")
```

---

## Important Behaviors

### ⏰ **Daily Reset**
- Each day at **midnight**, the system:
  - Resets `todayUsageMinutes` to 0
  - Checks if streak should increment
  - Prepares for new 15-minute threshold

### 🔄 **Threshold Reset**
- The 15-minute threshold is **cumulative per day**
- Resets at midnight
- Example:
  - 9 AM: Use 10 minutes → No shield yet
  - 2 PM: Use 5 more minutes → Total 15 min → Shield activates
  - 5 PM: Shield still active
  - **Midnight**: Resets → Need 15 new minutes for shield

### 💔 **Breaking Streaks**
- Breaking streak sets `currentStreak = 0`
- Does NOT reset `longestStreak` (that's your record!)
- Allows app to open via `.defer` response
- User can immediately start building a new streak

### 🏆 **Longest Streak**
- Automatically tracked
- Never decreases
- Shows "🏆 NEW RECORD!" when current == longest

---

## Testing Checklist

1. **Initial Setup**
   - [ ] Request FamilyControls permission
   - [ ] Select apps to track (Instagram, TikTok, etc.)
   - [ ] Start tracking

2. **First Day**
   - [ ] Use app for 15 minutes
   - [ ] Shield appears when opening app
   - [ ] "Close App" button closes the app
   - [ ] "Break Streak" opens app and resets to 0

3. **Multi-Day Testing**
   - [ ] Next day: streak increments to 1 (or 2)
   - [ ] StreakView shows correct count
   - [ ] Longest streak updates when surpassed

4. **Edge Cases**
   - [ ] Missing a day resets streak
   - [ ] Using less than 15 min = no shield
   - [ ] Midnight reset works correctly

---

## Debugging Tips

### Check if streak is updating:
```swift
// In Console app, filter for "Streak"
log_message("Streak incremented to: \(newStreak)")
```

### Verify shield is appearing:
- Open tracked app after 15 minutes
- If shield doesn't appear:
  1. Check that `store.shield.applications` is set in `startTracking()`
  2. Verify 15-minute event fired: Look for notification "🛡️ Shield activated!"
  3. Restart device if needed (shields can be cached)

### Force test shielding:
Change threshold to 1 minute for testing:
```swift
// In ScreenTimeManager.swift
let shieldEvent = DeviceActivityEvent(
    applications: apps,
    threshold: DateComponents(minute: 1) // Changed from 15
)
```

### Manually test streak increment:
```swift
// In your app's debug view
Button("Increment Streak") {
    let current = ScreenTimeManager.shared.currentStreak
    UserDefaults(suiteName: suiteName)?.set(current + 1, forKey: "currentStreak")
}
```

---

## Future Enhancements

### 🎯 Potential Features:
1. **Weekly/Monthly challenges** - "Go 7 days without breaking!"
2. **Streak recovery** - One "mulligan" per month
3. **Social sharing** - "I hit 30 days! 🔥"
4. **Customizable thresholds** - Let users pick 10, 15, or 20 minutes
5. **Progressive warnings** - Show shield at 10 min, then lock at 15
6. **Streak rewards** - Unlock themes or badges
7. **Analytics** - Graph of streak over time
8. **Buddy system** - Compare streaks with friends

### 🐛 Known Limitations:
- Shield can only appear when app is opened (not mid-session)
- Threshold resets at midnight (can't be changed)
- Device Activity framework has ~1-5 minute delay sometimes
- Extensions can't directly communicate with main app in real-time

---

## Summary

You now have a **gamified streak system** that:
- ✅ Automatically locks apps after 15 minutes
- ✅ Shows beautiful shield with streak info
- ✅ Increments daily streak when user resists
- ✅ Allows breaking streak to access apps
- ✅ Tracks longest streak as personal record
- ✅ Displays in stunning SwiftUI interface

**The system runs entirely in the background and requires zero user interaction to track!** 🚀

Every day the user resists temptation and closes the app instead of breaking their streak, the counter goes up. It's a powerful psychological motivator! 🔥

---

## Questions?

- **Q: When exactly does the streak increment?**
  - A: When you use tracked apps on a new day (triggers `eventDidReachThreshold`)

- **Q: What if I don't use tracked apps for a day?**
  - A: Streak won't increment, but it also won't break. It "pauses".

- **Q: Can I manually increment the streak?**
  - A: Yes, via `UserDefaults(suiteName: suiteName)?.set(newValue, forKey: "currentStreak")`

- **Q: How do I reset everything?**
  - A: Call `ScreenTimeManager.shared.resetAllData()` or manually clear App Group storage

---

Made with ❤️ using Swift, SwiftUI, DeviceActivity, and ManagedSettings frameworks.
