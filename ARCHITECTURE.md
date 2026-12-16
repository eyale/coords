# Architecture

Clean Architecture + MVVM. Dependencies point inwards only.

```
Coords (app target)                 composition root + SwiftUI views
  App/            CoordsApp, AppDIContainer (builds every object)
  DesignSystem/   Theme tokens, button styles, AnimatedBackground
  Features/Coords CoordsView + Components (card, compass, locating, messages)
  Features/Splash SplashContainer (animated launch)
  Resources/      Info.plist, Assets.xcassets (light + dark colours)
        │
        ▼
Packages/CoordsKit                   local Swift package, `swift test` on the Mac
  CoordsPresentation   CoordsViewModel (@MainActor @Observable), CoordinateFormatter
  CoordsData           CoreLocationRepository, CoreLocationHeadingRepository, map providers
  CoordsDomain         Coordinate, CoordinateFormat, LocationError, repository protocols,
                       use cases, MapProvider (Strategy), UTMConverter (UTM + MGRS)
```

`CoordsPresentation` → `CoordsDomain` ← `CoordsData`. Only `AppDIContainer` sees concrete Data types.

## Data flow

1. `CoordsView` appears → `CoordsViewModel.onAppear()` → `FetchCurrentLocationUseCase` → `LocationRepository.currentLocation()`.
2. `CoreLocationRepository` asks for permission if needed, calls `requestLocation()`, and resumes a checked continuation from the delegate.
3. The view model maps the result to `State` (`loading`, `loaded`, `denied`, `failed`) and keeps the last fix during refresh.
4. `trackHeading()` reads `ObserveHeadingUseCase`'s `AsyncStream` for as long as the view's task lives.

## Concurrency

Swift 6 strict concurrency. Repositories and view models are `@MainActor`. CoreLocation delegate methods are `nonisolated` and hop back with `MainActor.assumeIsolated` (the managers are created on the main thread, so callbacks arrive there). One location request at a time: a new one cancels the previous continuation with `LocationError.cancelled`.

## Platform code

CoreLocation types in `CoordsData` are `#if os(iOS)`, so the package builds and tests on macOS without them.
