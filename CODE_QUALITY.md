# Code quality

Read before writing or reviewing code. Applies to app and packages.

## Naming instead of comments

- No comments. If code needs one, rename or extract until it doesn't: `minimumHeadingChangeDegrees`, not `2 // degrees`.
- Units in names: `horizontalAccuracyMeters`, `timeout: Duration`.
- Booleans read as questions: `isCopyConfirmed`, `allowsLocationUpdates`.
- Functions say what happens: `scheduleCopyConfirmationReset()`, `completePendingLocationRequest(with:)`.
- Tests: name says the behaviour (`timesOutWhenRepositoryNeverAnswers`). Reference data goes in the name (`pyprojReferenceCases`).

## Dumb views

- A view takes display models and closures. It does not format, branch on domain errors, copy, open URLs, hold timers or start `Task`s for work.
- View-only `@State` is fine for pure visuals (an appear flag for an animation).
- Platform services (pasteboard, `UIApplication`) sit behind Presentation ports and are implemented in `App/Adapters`.
- Screen content is an enum from the view model (`CoordsScreenContent`); the view only switches over it.

## DRY

- Repeated look: component or modifier in `CoordsDesign` (see `DESIGN.md`).
- Repeated logic: Domain or Presentation function with a test.
- Constants: one named `static let` near its use, or a token.

## Concurrency checklist

- [ ] Every `CheckedContinuation` is resumed exactly once on every path (success, error, cancel, replaced).
- [ ] Cancellation handlers only touch their own request (match by id).
- [ ] Async work races (timeouts) use a task group and `cancelAll()`; the losing child must honour cancellation.
- [ ] `Task { }` in a class captures `[weak self]`, is stored, and the previous one is cancelled before replacing it.
- [ ] `AsyncStream.onTermination` uses `[weak self]` and an id guard so an old stream can't stop a new one.
- [ ] No blocking waits on the main actor (`DispatchSemaphore`, `sleep`, sync `DispatchQueue.main`).
- [ ] Clocks and durations are injected so tests don't sleep for real.
- [ ] Types crossing actors are `Sendable`; no `@unchecked Sendable` or `nonisolated(unsafe)` without a review note in the PR.

## Testing

- Swift Testing, fakes and spies in `TestDoubles.swift`; no real CoreLocation.
- New behaviour in Domain or Presentation ships with a test.
- `scripts/test-all.sh` must be green with 0 SwiftLint warnings.

## Review before you push

`swift test`, `swiftlint lint --strict`, app build with 0 warnings, simulator check for UI changes, `CHANGELOG.md` entry.
