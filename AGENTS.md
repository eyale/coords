# AGENTS.md — working on Coords

Instructions for AI coding agents (Claude, Codex, Cursor…). Humans: start at `README.md`.

## Project in one paragraph

iOS app (Swift 6, SwiftUI, iOS 17+, iPhone and iPad) that shows the current latitude and longitude, lets you copy or share them, switch between DMS / UTM / MGRS, see altitude and compass heading, and open the point in Apple Maps, Google Maps or Waze. Version 2.0 replaces the 1.x Flutter app on the same App Store listing (bundle `com.dev.honcharov.coords`). Offline and private: no accounts, analytics or third-party SDKs.

## Build and test (all local, no CI)

```bash
xcodegen generate          # after changing project.yml or adding files under Coords/
scripts/test-all.sh        # swift test in every package + swiftlint (Mac, no simulator)
cd Packages/CoordsKit && swift test --filter UTM   # one suite while fixing
xcodebuild -project Coords.xcodeproj -scheme Coords \
  -destination 'generic/platform=iOS Simulator' build   # app target builds
```

Definition of done: package tests green, 0 SwiftLint warnings, 0 Xcode build warnings, app builds, checked on the simulator when UI changed, `CHANGELOG.md` updated.

## Where things are

| Need | Go to |
|---|---|
| Layers, data flow, concurrency | `ARCHITECTURE.md` |
| Setup, everyday commands, model routing | `DEVELOPMENT.md` |
| Plan and status | `docs/ROADMAP.md` |
| Design | [design canvas](https://claude.ai/artifact/69MmWn39RgbzcgJbyAJFSt) |

## Hard rules

1. **Dependency direction:** `CoordsDomain` imports only Foundation. `CoordsData` and `CoordsPresentation` import Domain. The app target is the composition root (`App/AppDIContainer.swift`) plus SwiftUI views.
2. **Extend, don't branch:** a new maps app is a new `MapProvider`; a new notation is a `CoordinateFormat` case plus a formatter function.
3. **Concurrency:** Swift 6 strict. `@MainActor @Observable` view models; CoreLocation delegates are `nonisolated` and hop with `MainActor.assumeIsolated`.
4. **UI:** colours only from `Theme.Colors` (asset catalog, light + dark); every animation respects Reduce Motion; numbers use `.monospaced` / `.numericText()`.
5. **Tests first** for Domain and Presentation logic, with fakes; never real CoreLocation in tests.
6. **Lint:** fix warnings in code; don't disable rules to silence them.
7. **Git:** commit and push only when the owner asks.
