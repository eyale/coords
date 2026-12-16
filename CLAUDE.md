# Coords

SwiftUI iOS 17+ app, Clean Architecture + MVVM. Bundle `com.dev.honcharov.coords`. Plan and model guide: `docs/ROADMAP.md`.

- Project is generated: edit `project.yml`, never commit `*.xcodeproj`. Run `xcodegen` after adding files.
- Layers: `Domain` (pure Swift, no UIKit/CoreLocation) ← `Data` and `Presentation`. Wire concrete types only in `App/AppDIContainer.swift`.
- View models are `@MainActor @Observable`; views take them via init.
- Colors come from `Assets.xcassets` through `Theme.Colors`; no hard-coded colors in views.
- Every animation respects `accessibilityReduceMotion`.
- Tests use Swift Testing (`import Testing`) in `CoordsTests/`, with fakes instead of real CoreLocation.
- Build/test: `xcodebuild test -scheme Coords -destination 'platform=iOS Simulator,name=iPhone 16'`.

## Saving tokens

- Search with the `scout` agent (Haiku). Small mechanical edits: `tidy` (Haiku). Features and fixes: main session on Sonnet. Architecture, concurrency, animation: `architect` (Opus).
- Show diffs, not whole files. Paste only failing build lines.
