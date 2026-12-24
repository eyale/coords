# Changelog

## 2.1.0 (unreleased)

- iPhone and iPad Home Screen widgets: small, medium and large, at full 6-decimal precision with accuracy and time of the fix.
- Apple Watch complications: rectangular shows 6 decimals with accuracy and time, inline 5, circular 4.
- Live updates (off by default): Lock Screen and Dynamic Island on iPhone, background tracking in the Watch app. Stops after 1 hour or on Stop.
- Battery saver by default: widgets reuse the app's last fix and ask for location only when it is older than 5 minutes.
- A rough fix no longer replaces a sharper recent one from the same place in the widgets.
- Returning to the app refreshes a fix older than 5 minutes; the compass stops while the app is in the background.
- Privacy manifest for the shared App Group storage.
- Location permission text now says the app does not collect the location, since live updates can also appear on a paired Watch.
- Apple Watch app: live coordinates, DMS / UTM / MGRS, altitude, accuracy, compass.
- Watch complications and Smart Stack widget with the last fix.

## 2.0.0 (4)

- Rewritten natively in SwiftUI (iOS 17+, iPhone and iPad), replacing the Flutter app.
- Clean Architecture: `CoordsKit` package with Domain, Data and Presentation targets.
- Open in Apple Maps, Google Maps or Waze; share; copy.
- DMS, UTM and MGRS (tap to switch), altitude, compass heading.
- Animated launch, drifting gradient background, soft shadows, animations (respect Reduce Motion).
- Light and dark mode.
- Locating gives up after 15 seconds and shows "Try again"; returning to the app retries automatically after a failure or denied access.
- `CoordsDesign` package: design tokens and reusable components; views are dumb and driven by display models.
- Concurrency hardening: one permission prompt for all callers, cancellation only completes its own request, heading stream id guard.
- New app icon: airy pale background, brand-gradient arrow with soft shadow, faint radar rings (source in tools/icon).
