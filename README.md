# Coords

Shows your current latitude and longitude, lets you copy or share them, switch between DMS, UTM and MGRS, see altitude and compass heading, and open the point in Apple Maps, Google Maps or Waze.

Native SwiftUI, iOS 17+, iPhone and iPad. Version 2.0 replaces the 1.x Flutter app (same bundle ID `com.dev.honcharov.coords`); the Flutter code is in git history.

## Getting started

```bash
brew install xcodegen swiftlint
cp Config/Local.xcconfig.example Config/Local.xcconfig   # set DEVELOPMENT_TEAM
xcodegen generate
open Coords.xcodeproj
```

Run the tests on the Mac (no simulator needed):

```bash
scripts/test-all.sh
```

More: [DEVELOPMENT.md](DEVELOPMENT.md) · [ARCHITECTURE.md](ARCHITECTURE.md) · [docs/ROADMAP.md](docs/ROADMAP.md) · [CHANGELOG.md](CHANGELOG.md)
