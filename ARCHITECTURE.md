# Architecture

Clean Architecture + MVVM. Dependencies point inwards only.

```
Coords (app target)                  composition root + dumb SwiftUI views
  App/             CoordsApp, AppDIContainer (builds every object)
  App/Adapters     SystemClipboard, SystemURLOpener (UIKit behind Presentation ports)
  Features/Coords  CoordsView + Components (card, actions, compass, locating)
  Resources/       Info.plist, Assets.xcassets (AppIcon, AccentColor, LaunchBackground)
CoordsWidgets (iOS app extension)    Home Screen widget (small, medium, large) + Live Activity views
Shared/Adapters                      WidgetLastCoordinatePublisher (both apps)
Shared/LiveActivity                  ActivityAttributes + Stop intent (iOS app and CoordsWidgets)
Shared/Privacy                       PrivacyInfo.xcprivacy (every target)
Watch/CoordsWatch (watchOS 10 app)  WatchDIContainer, WatchCoordsView, WidgetLastCoordinatePublisher
Watch/CoordsWatchWidgets             WidgetKit complications: LastLocationWidget reads the App Group store
        │
        ▼
Packages/CoordsKit                    local Swift package, `swift test` on the Mac
  CoordsDesign         tokens (palette, typography, spacing, radii, elevation, motion)
                       + reusable components (buttons, glass card, badges, splash, background)
  CoordsPresentation   CoordsViewModel, display models, ports, CoordinateFormatter
  CoordsData           CoreLocationRepository, CoreLocationHeadingRepository, map providers
  CoordsDomain         Coordinate, CoordinateFormat, LocationError, repository protocols,
                       use cases, MapProvider (Strategy), UTMConverter (UTM + MGRS)
```

`CoordsPresentation` → `CoordsDomain` ← `CoordsData`. `CoordsDesign` depends on nothing but SwiftUI. Only `AppDIContainer` sees concrete Data types and adapters.

## Layers and their jobs

| Layer | Owns | Never does |
|---|---|---|
| Domain | Entities, rules, use cases, protocols | Import UIKit/SwiftUI/CoreLocation |
| Data | CoreLocation, URL schemes | Hold UI state |
| Presentation | State machine, display models (`CoordinateCardModel`, `HeadingBadgeModel`, `StatusMessage`), formatting, ports (`ClipboardWriting`, `ExternalURLOpening`) | Import SwiftUI or UIKit |
| Design | Tokens and generic components | Know about coordinates or view models |
| App views | Layout from display models; forward taps to view model methods | Format, decide, copy, open URLs, start `Task`s |

## Data flow

1. `CoordsView` appears → `CoordsViewModel.onAppear()` → `FetchCurrentLocationUseCase` → `LocationRepository.currentLocation()`.
2. The use case races the repository against `timeout` (15 s, injected clock). The loser is cancelled; a timeout throws `LocationError.timedOut`.
3. `CoreLocationRepository` asks for permission if needed (all callers wait on one prompt), calls `requestLocation()`, and resumes a checked continuation from the delegate.
4. The view model maps the result to `State`, keeps the last fix during refresh, and exposes `content: CoordsScreenContent` (`blank`, `locating`, `coordinates(card)`, `status(message)`).
5. `trackHeading()` reads the heading stream for as long as the view's task lives and unwraps angles so the arrow turns the short way.
6. When the scene becomes active in `denied` or `failed`, the view model retries (user may have fixed Settings).

## Watch and widgets

- The watch app runs CoreLocation itself (`CoordsData` builds for iOS and watchOS) and shares `CoordinateTracker` with the phone: one state machine for locating, retry and heading, composed by `CoordsViewModel` and `WatchCoordsViewModel`.
- Each new fix goes through `LastCoordinatePublishing`: the adapter saves it to the App Group `group.com.dev.honcharov.coords` and reloads widget timelines. iPhone and Watch have separate stores.
- `QualityGuardedCoordinateStore` applies `CoordinateQualityPolicy`: a rougher fix never replaces a sharper one that is under 5 minutes old and from the same place.
- Timelines use `.never`; there is no refresh timer. The iPhone widget declares `NSWidgetWantsLocation`, so iOS also reloads it after a significant location change. `RefreshStoredCoordinateUseCase` then takes one fix, only if the stored one is older than 5 minutes.
- The watch widget never asks for location.
- Widgets show the date and time of the fix, not a relative age, so an old fix can't look recent.

## Live updates

- `LiveUpdatesSession` (Presentation) owns the mode: off by default, ends after 1 hour, on Stop, or when permission is lost. Both view models expose it as `isLiveUpdatesOn`.
- `CoreLocationLiveRepository` runs background location with While Using permission. It takes every fix until accuracy is 10 m or better, then only after 10 m of movement.
- On iPhone `LiveActivityPresenter` shows each fix in a Live Activity; its Stop button runs `StopLiveUpdatesIntent` in the app process.
- Widget reloads are spaced 5 minutes apart during a live session to protect the system's refresh budget; the last fix is published on stop.

## Concurrency

Swift 6 strict, complete checking. Rules in `CODE_QUALITY.md` › Concurrency. Key points:

- Repositories, use cases and view models are `@MainActor`. CoreLocation delegate methods are `nonisolated` and hop with `MainActor.assumeIsolated` (managers are created on main).
- Every continuation is resumed exactly once: pending requests are stored with an id; a newer request cancels the older one with `.cancelled`; task cancellation only completes its own request.
- Heading streams carry an id so a finished stream can't stop a newer one.
- View model `Task`s capture `[weak self]`, are stored, and are cancelled before being replaced.

## Platform code

CoreLocation types in `CoordsData` are `#if os(iOS)`, so the package builds and tests on macOS. `CoordsDesign` builds on both (dynamic colours via `UIColor`/`NSColor`).
