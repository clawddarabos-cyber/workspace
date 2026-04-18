# Thrill Analytics TestFlight Setup

This project is close to a device-testable prototype, but TestFlight still needs signing and App Store Connect setup.

## Current assumptions

- Bundle ID prefix: `com.johndarabos`
- iPhone app: `com.johndarabos.thrillanalytics`
- Watch app: `com.johndarabos.thrillanalytics.watchkitapp`
- Watch extension: `com.johndarabos.thrillanalytics.watchkitapp.extension`

If you want a different prefix, change those values in `project.yml`, regenerate the project with `xcodegen generate`, and rebuild.

## What still has to happen in Xcode

1. Sign in to Xcode with the Apple Developer account that owns the app.
2. Open `ThrillAnalytics.xcodeproj`.
3. For each target, set the Team under Signing & Capabilities:
   - `ThrillAnalyticsiOS`
   - `ThrillAnalyticsWatchApp`
   - `ThrillAnalyticsWatchExtension`
4. Keep signing set to Automatic.
5. Let Xcode create provisioning profiles if prompted.

## What still has to happen in App Store Connect

1. Create a new app record for **Thrill Analytics**.
2. Use the iPhone app bundle ID: `com.johndarabos.thrillanalytics`.
3. Enable TestFlight for the app.
4. Upload an archive from Xcode.
5. Add yourself as an internal tester first.

## Strong recommendation

Before bothering with TestFlight, install directly from Xcode on your own iPhone and Watch and test:

- Start on watch
- Wait a short time
- Stop on watch
- Confirm the session syncs to iPhone
- Confirm the iPhone app shows the session

That will catch obvious signing, runtime, and WatchConnectivity issues faster than a TestFlight round-trip.

## Important risk to remember

The current extended-runtime setup on watchOS is still a prototype choice. It is useful for device testing, but it may need to change before broader TestFlight or App Store distribution.
