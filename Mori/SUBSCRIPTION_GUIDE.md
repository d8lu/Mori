# 💰 Subscription Setup Guide

## Overview

Your app now includes a subscription system that limits free users to tracking **3 apps**, while premium subscribers ($12/year) can track **unlimited apps**.

## What's Been Added

### 1. **SubscriptionManager.swift**
- Singleton class that manages all StoreKit interactions
- Checks subscription status
- Handles purchases and restores
- Provides helper methods like `canAddMoreApps()`

### 2. **PaywallView.swift**
- Beautiful subscription screen
- Shows features and pricing
- Handles purchase flow
- Includes restore purchases button

### 3. **Updated SelectAppsView.swift**
- Now enforces the 3-app limit for free users
- Shows premium badge for subscribers
- Displays paywall when limit is reached
- Shows "X/3 apps" counter for free users

### 4. **Configuration.storekit**
- Test configuration for local development
- Pre-configured with a $11.99/year product

## Testing Locally (No App Store Connect Needed)

### Step 1: Enable StoreKit Testing

1. In Xcode, select your app scheme (top toolbar)
2. Click "Edit Scheme..."
3. Select "Run" in the left sidebar
4. Go to the "Options" tab
5. Under "StoreKit Configuration", select `Configuration.storekit`

### Step 2: Run and Test

```swift
// Free user flow:
1. Open app
2. Select "Select Apps to Track"
3. Pick 3 apps → Works fine ✅
4. Try to add a 4th app → Shows upgrade alert 🚫
5. Tap "Upgrade to Premium" → Shows paywall

// Premium user flow:
1. Tap "Subscribe Now" in paywall
2. Complete test purchase (no real money in simulator!)
3. You can now add unlimited apps ✅
```

### Step 3: Test Subscription Features

In Xcode, go to **Debug → StoreKit → Manage Transactions** to:
- View active subscriptions
- Expire subscriptions
- Refund purchases
- Test various scenarios

## Setting Up Real Subscriptions (Production)

### Step 1: Create Product in App Store Connect

1. Log in to [App Store Connect](https://appstoreconnect.apple.com)
2. Select your app
3. Go to **Features → Subscriptions**
4. Click **+** to create a subscription group (name it "Premium")
5. Add a subscription:
   - **Reference Name**: Premium Yearly
   - **Product ID**: `com.yourapp.premium.yearly` (or customize)
   - **Price**: $11.99/year
   - **Localization**: Add descriptions in English (and other languages)

### Step 2: Update Product ID

In `SubscriptionManager.swift`, update the product ID:

```swift
// Line 12
private let premiumSubscriptionID = "com.yourapp.premium.yearly"
```

**Replace** `com.yourapp.premium.yearly` with your actual product ID from App Store Connect.

### Step 3: Add App Capabilities

1. In Xcode, select your project
2. Select your target
3. Go to **Signing & Capabilities**
4. Click **+ Capability**
5. Add **In-App Purchase** (should already be included if using StoreKit)

### Step 4: Test with TestFlight

1. Archive and upload to App Store Connect
2. Create a TestFlight build
3. Add test users in App Store Connect → Users and Access → Sandbox Testers
4. Install TestFlight build on device
5. Test subscription flow with sandbox account

## How It Works

### Free Users (Default)

```
┌─────────────────────────────────┐
│  Free User Can Track:           │
│  ✅ App 1                        │
│  ✅ App 2                        │
│  ✅ App 3                        │
│  🚫 App 4 → Shows paywall       │
└─────────────────────────────────┘
```

### Premium Subscribers

```
┌─────────────────────────────────┐
│  Premium User Can Track:        │
│  ✅ App 1                        │
│  ✅ App 2                        │
│  ✅ ...                          │
│  ✅ App 99                       │
│  ✅ Unlimited! ♾️                │
└─────────────────────────────────┘
```

## Customization Options

### Change Free App Limit

In `SubscriptionManager.swift`:

```swift
// Line 16 - Change from 3 to whatever you want
static let freeAppLimit = 5  // Now 5 free apps
```

### Change Price

Update in:
1. **App Store Connect** (production)
2. **Configuration.storekit** (testing) - line 78: `"displayPrice": "11.99"`

### Add More Features

In `PaywallView.swift`, add more `FeatureRow` items:

```swift
FeatureRow(
    icon: "sparkles",
    title: "Your Feature",
    description: "Cool new feature"
)
```

## Checking Subscription Status Anywhere

```swift
// Import at top
@State private var subscriptionManager = SubscriptionManager.shared

// In your view
if subscriptionManager.isSubscribed {
    // User is premium
} else {
    // User is free
}

// Check if can add apps
if subscriptionManager.canAddMoreApps(currentCount: myApps.count) {
    // Allow adding
} else {
    // Show paywall
}
```

## Privacy & Terms

### Required Info.plist Descriptions

Already added if you have Screen Time permissions, but ensure you have clear descriptions.

### Privacy Policy & Terms

Apple requires these for subscriptions. Create simple pages:

1. **Privacy Policy**: Explain you don't collect user data
2. **Terms of Service**: Standard subscription terms
3. Add links in App Store Connect metadata

Example terms to include:
- Payment charged to iTunes Account
- Auto-renewal terms
- How to cancel (Settings → Apple ID → Subscriptions)
- Refund policy

## Managing Subscriptions

Users can manage their subscription:
1. Open **Settings** app
2. Tap their **Apple ID** at the top
3. Select **Subscriptions**
4. Find your app
5. Cancel or change plan

## Revenue & Analytics

View subscription metrics in App Store Connect:
- **Sales and Trends**: See purchases over time
- **Analytics → Subscriptions**: Retention, renewal rates
- **Financial Reports**: Actual revenue after Apple's 30% cut

### Expected Revenue

```
$11.99/year × 70% (your cut) = $8.39 per subscriber per year
100 subscribers = $839/year
1,000 subscribers = $8,390/year
10,000 subscribers = $83,900/year
```

## Troubleshooting

### "Product not found" error

**Solution**: 
- Ensure product ID matches exactly
- Wait 2-4 hours after creating product in App Store Connect
- Ensure app is using the correct bundle ID
- Sign in with sandbox tester account on device

### Subscription not restoring

**Solution**:
- Use the same Apple ID that made original purchase
- Check if subscription expired
- Try signing out of App Store and back in

### Testing shows real prices

**Solution**:
- Make sure you're using a sandbox tester account
- Device should show "[Environment: Sandbox]" in purchase sheet
- Never use your real Apple ID for testing

## Next Steps

1. ✅ Test locally with StoreKit configuration
2. ✅ Create subscription in App Store Connect
3. ✅ Update product ID in code
4. ✅ Test with TestFlight
5. ✅ Add privacy policy & terms
6. ✅ Submit for review
7. ✅ Launch and make money! 💰

## Support

Common scenarios:

### User accidentally hits limit
They can tap "Restore Purchases" if they already subscribed on another device.

### User wants to try before buying
Consider adding a 3-day free trial in App Store Connect (optional but increases conversions).

### User wants monthly option
Add a second subscription product (e.g., $1.99/month) in App Store Connect. Then update `SubscriptionManager` to load both products.

---

**You're all set!** 🎉 Your app now has a professional subscription system that limits free users to 3 apps while offering unlimited tracking for $12/year.
