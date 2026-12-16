# Changelog

## 2.1.0 (unreleased)

- Apple Watch app: live coordinates, DMS / UTM / MGRS, altitude, accuracy, compass.
- Watch complications and Smart Stack widget with the last fix.

## 2.0.0 (2) — submitted for App Review 2026-12-16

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
