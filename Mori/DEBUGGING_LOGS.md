# Debugging Logs Guide

## Why You Can't See Print Statements

App extensions (like DeviceActivityMonitor) run in a **separate process** from your main app. They don't appear in Xcode's console by default.

## ✅ Best Method: Console.app on Mac

### Step-by-Step:

1. **Connect your iPhone to your Mac** (USB or wireless debugging)

2. **Open Console.app**:
   - Press `⌘ + Space`
   - Type "Console"
   - Hit Enter

3. **Select your device**:
   - In the left sidebar, find and click your iPhone

4. **Filter the logs**:
   Click in the search box (top right) and enter ONE of these:

   **Option A - Filter by subsystem (recommended):**
   ```
   subsystem:com.davidlu.Mori
   ```

   **Option B - Filter by emoji:**
   ```
   📊
   ```
   
   **Option C - Filter by process:**
   ```
   process:MoriMonitor
   ```

5. **Click "Start"** button (top toolbar) to begin streaming logs

6. **Use your app**:
   - Open your app
   - Start tracking
   - Use Instagram (or tracked app) for 5+ minutes
   - Watch the logs appear in real-time!

### What You Should See:

```
🚀 Starting tracking for 1 apps
📅 Schedule created: 00:00 to 23:59, repeating
⏰ Event threshold set to 5 minutes
✅ Successfully started monitoring
🟢 Interval started for activity: wastedTimeTracking
📊 THRESHOLD REACHED! Event: usage5min, Activity: wastedTimeTracking
📊 New total: 5 minutes
📊 Timestamp added. Total events: 1
```

## Alternative: Xcode Console (Harder)

You can attach to the extension process, but it's tricky:

1. Run your main app from Xcode
2. Go to **Debug** → **Attach to Process by PID or Name...**
3. Type: `MoriMonitor` (or your extension name)
4. Click **Attach**

**Problem**: The extension might not be running when you try to attach, so this is unreliable.

## Using Unified Logging System

We've updated the code to use `Logger` from `os.log`:

```swift
import os.log

private let logger = Logger(subsystem: "com.davidlu.Mori", category: "DeviceActivity")

// In your code:
logger.info("This is an info message")
logger.warning("This is a warning")
logger.error("This is an error")
```

### Benefits:

- ✅ Shows in Console.app with timestamps
- ✅ Survives app termination
- ✅ Can be filtered by subsystem and category
- ✅ Shows log levels (info, warning, error)
- ✅ Better for production debugging

## Troubleshooting

### "No logs appear"

**Check:**
1. ✅ Is your device connected and selected in Console.app?
2. ✅ Is the filter correct? Try searching just `Mori`
3. ✅ Did you click "Start" to begin streaming?
4. ✅ Did you actually trigger the event? (Use tracked app for 5+ mins)

### "Too many logs, can't find mine"

Use multiple filters together:
```
subsystem:com.davidlu.Mori AND category:DeviceActivity
```

Or just search for your emoji:
```
📊
```

### "Extension never runs"

Verify monitoring started:
1. Look for: `✅ Successfully started monitoring`
2. If you see errors, check:
   - Family Controls permission granted?
   - Apps actually selected?
   - Running on real device (not simulator)?

## Testing Checklist

- [ ] Connected iPhone to Mac
- [ ] Opened Console.app
- [ ] Selected device in sidebar
- [ ] Entered filter: `subsystem:com.davidlu.Mori`
- [ ] Clicked "Start" button
- [ ] Ran app from Xcode
- [ ] Granted permissions
- [ ] Selected apps to track
- [ ] Saw: ✅ Started tracking message
- [ ] Used tracked app for 5+ minutes
- [ ] Saw: 📊 THRESHOLD REACHED! message

## Quick Filter Reference

| What you want | Filter to use |
|---------------|---------------|
| All your logs | `subsystem:com.davidlu.Mori` |
| Just extension | `category:DeviceActivity` |
| Just manager | `category:ScreenTimeManager` |
| Threshold events | `📊` |
| Start events | `🟢` |
| Errors only | `subsystem:com.davidlu.Mori AND messageType:error` |

## Production Note

These logs will also appear in:
- TestFlight builds
- App Store builds
- User devices (if they connect to Console.app)

For production, you can:
1. Remove `print()` statements (keep `logger` calls)
2. Use `logger.debug()` for development-only logs (filtered out by default)
3. Use `logger.info()` for important events you want to keep

---

**TL;DR**: Open Console.app on your Mac, connect your iPhone, filter by `subsystem:com.davidlu.Mori`, click Start, and use your app!
