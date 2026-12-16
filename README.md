# Coords

Shows your current latitude and longitude, lets you copy or share them, and opens them in Apple Maps, Google Maps or Waze.

Native SwiftUI app, iOS 17+, iPhone and iPad. Version 2.0.0 replaces the 1.x Flutter app (same bundle ID `com.dev.honcharov.coords`). The Flutter code lives in git history before this change.

## Build

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen), so it never causes merge conflicts.

```sh
brew install xcodegen   # once
xcodegen                # creates Coords.xcodeproj
open Coords.xcodeproj
```

Run `xcodegen` again after adding or moving files.

## Architecture

Clean Architecture + MVVM. Dependencies point inwards only: Presentation → Domain ← Data.

```
Coords/
  App/            Composition root: CoordsApp, AppDIContainer (builds every object)
  Domain/         Pure Swift, no frameworks
    Entities/       Coordinate, LocationError
    Repositories/   LocationRepository protocol
    UseCases/       FetchCurrentLocationUseCase
    Maps/           MapProvider protocol (Strategy pattern)
  Data/           Framework-backed implementations
    Repositories/   CoreLocationRepository (CLLocationManager → async/await)
    Maps/           Apple Maps, Google Maps, Waze providers
  Presentation/   SwiftUI views + @Observable view models
    CoordsScreen/   CoordsView, CoordsViewModel, Components/
    Common/         CoordinateFormatter
    Splash/         SplashContainer (animated launch, glyph-mask reveal)
  DesignSystem/   Theme tokens, gradient + shadow button styles, AnimatedBackground (MeshGradient on iOS 18+)
  Resources/      Info.plist, Assets.xcassets (colors with light and dark variants)
```

Add a maps app: write a new `MapProvider` and add it to `AppDIContainer.mapProviders`.

## Release

Bump `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` in `project.yml`, run `xcodegen`, then Product › Archive in Xcode and upload to App Store Connect.
