//
//  QUICK_START_CHECKLIST.md
//  
//  Follow this checklist to get your app running!
//

# ✅ Quick Start Checklist

## Step 1: App Groups (CRITICAL!)
- [ ] Select your **main app target** in Xcode
- [ ] Go to "Signing & Capabilities" tab
- [ ] Click "+ Capability" button
- [ ] Add "App Groups"
- [ ] Click "+" under App Groups
- [ ] Create: `group.com.YOURNAME.mori` (replace YOURNAME)
- [ ] **Repeat for your DeviceActivityMonitor extension target!**

## Step 2: Update App Group in Code
Search for `"group.com.yourname.mori"` and replace with your actual group name in:
- [ ] `DeviceActivityMonitorExtension.swift` (line ~11)
- [ ] `ScreenTimeManager.swift` (line ~15)
- [ ] `ScreenTimeStatsView.swift` (line ~23)

## Step 3: Info.plist Configuration
- [ ] Open your main app's Info.plist
- [ ] Add key: `NSFamilyControlsUsageDescription`
- [ ] Add value: "This app tracks screen time to help you understand app usage patterns."

## Step 4: Verify Extension Setup
- [ ] Make sure you have a DeviceActivityMonitor extension target
- [ ] If not, create one: File → New → Target → "Device Activity Monitor Extension"
- [ ] Verify it uses the code from `DeviceActivityMonitorExtension.swift`
- [ ] Verify extension has App Groups capability too!

## Step 5: Build Configuration
- [ ] Select a **REAL iOS DEVICE** (not Simulator!)
- [ ] Screen Time APIs only work on actual devices
- [ ] Build and run

## Step 6: First Run
- [ ] Open app
- [ ] Go to "Setup" tab
- [ ] Tap "Request Permission"
- [ ] Grant Screen Time permission in system alert
- [ ] Tap "Select Apps to Track"
- [ ] Choose apps you want to track (Instagram, TikTok, etc.)
- [ ] Tap "Done"

## Step 7: Testing
- [ ] Use one of your selected apps for 5+ minutes
- [ ] Return to your app
- [ ] Check "Stats" tab
- [ ] You should see time accumulated!

## 🐛 If It's Not Working:

1. **Check Console logs for:**
   - "✅ Started tracking X apps"
   - "📊 Threshold reached!"

2. **Verify App Group:**
   - Both targets have the SAME App Group
   - App Group name in code matches exactly

3. **Check Permission:**
   - Settings → Screen Time → check if your app is listed
   - Should say "Active"

4. **Wait for threshold:**
   - Default is 5 minutes of cumulative usage
   - For testing, you can change to 1 minute in code
   - Search for `DateComponents(minute: 5)` and change to `minute: 1`

## 🎯 Customization Options

### Change Threshold Time
In `ScreenTimeManager.swift`, line ~40:
```swift
threshold: DateComponents(minute: 5)  // Change this number
```

### Enable App Blocking
In `SelectAppsView.swift`, uncomment line ~29:
```swift
store.shield.applications = selection.applicationTokens
```
This will block/shield the apps you're tracking (makes it harder to use them).

### Change Update Frequency
In `ScreenTimeStatsView.swift`, line ~23:
```swift
let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
```
Change `every: 1` to update stats less frequently (saves battery).

---

That's it! You now have a working screen time tracking app that will track your usage forever! 📱⏰
