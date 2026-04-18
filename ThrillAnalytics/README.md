# Thrill Analytics

Starter workspace for a paired iPhone + Apple Watch app.

## Product goal

Record a ride session from Apple Watch after the user taps Start, then stop cleanly when they tap Stop. In v1, focus on reliable collection of:

- elapsed time
- route samples when GPS is available
- speed
- elevation
- estimated acceleration / g-force

The iPhone app is the better place to review results with richer charts and a route map.

## Current starter setup

- `iPhoneApp/` contains the SwiftUI iPhone shell
- `WatchExtension/` contains the SwiftUI watch experience
- `Shared/` contains shared telemetry models and formatting helpers
- `project.yml` generates the Xcode project with XcodeGen

## Immediate next milestones

1. Generate the Xcode project with `xcodegen generate`
2. Set the Command Line Tools path to full Xcode in Xcode Settings > Locations
3. Implement a real watch recording service with Core Location and Core Motion
4. Persist sessions on watch, then sync to phone with WatchConnectivity
5. Build the iPhone detail view with charts and a route map

## Runtime note

The current prototype attempts to use an extended runtime session on watchOS so the app can keep collecting data after the wrist is lowered. That is useful for device testing, but the App Store policy fit for a roller-coaster telemetry app is still questionable and should be revisited before shipping.
