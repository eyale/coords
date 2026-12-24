# Coords roadmap

Goal: ship Coords 2.0 (SwiftUI, Clean Architecture + MVVM) as an update to the existing App Store app, then grow it with design polish, new features, a widget and an Apple Watch app.

Each task names the Claude model to use. Rule of thumb: **use the cheapest model that can finish the task in one pass.** A cheaper model that needs three retries costs more than the right model once.

## Model guide

| Model | Price per 1M tokens (in / out) | Use it for | Effort |
|---|---|---|---|
| Haiku 5.5 | $0.10 / $0.50 | Finding code, renames, asset/JSON edits, commit and PR text, App Store copy, localization strings | low |
| Sonnet 5.5 | $2 / $10 | Default. Features, bug fixes, build errors, tests, PR review fixes | medium |
| Opus 5.5 | $4 / $20 | Architecture and module splits, concurrency (CoreLocation, WatchConnectivity), animations and visual design, pre-release review | medium, high for architecture |
| Fable 5.2 | $8 / $40 | Only when Opus has failed twice on the same hard problem | high |

In Claude Code: `/model sonnet` (or `haiku`, `opus`) switches the main session. The subagents in `.claude/agents/` pin their own model, so "use the scout to find…" runs on Haiku automatically.

## Token habits

- One thread or session per feature. Start fresh instead of dragging old context along; `/compact` when a session gets long.
- Paste only the failing lines of a build log, not the whole log.
- Let the Haiku `scout` agent search the codebase; it returns `file:line` lists instead of whole files.
- Keep `CLAUDE.md` short. It is loaded into every request.
- Run only the failing tests while fixing, then the full suite once.
- Ask for diffs, not whole-file rewrites.

## Phase 0: First build on a Mac

| Task | Model |
|---|---|
| `xcodegen generate`, `scripts/test-all.sh`, build, fix any errors | Sonnet |
| Run on device: permission flow, refresh, share, copy, each maps app, splash | (manual) |
| Fix visual issues found on device | Sonnet, Opus if it's an animation problem |

## Phase 1: Safety net

| Task | Model | Status |
|---|---|---|
| Unit tests: formatter, view model, map provider URLs, UTM/MGRS | Sonnet | Done (`Packages/CoordsKit/Tests`) |
| Local package `CoordsKit` (Domain / Data / Presentation), `scripts/test-all.sh` | Opus | Done |
| SwiftLint with a small rule set | Haiku | Done |

## Phase 2: Ship 2.0.0

| Task | Model |
|---|---|
| App icon refresh to match the new look | Opus (design), Haiku (asset catalog) |
| App Store screenshots and "What's New" text | Haiku |
| Archive, TestFlight, submit | (manual) |

## Phase 3: Design polish

Anton reviews on the [design canvas](https://claude.ai/artifact/69MmWn39RgbzcgJbyAJFSt) first, then code follows.

| Task | Model |
|---|---|
| New screen or animation on the canvas | Opus |
| Implement the approved design in SwiftUI | Sonnet (Opus for complex animation) |
| Animated theme or app-icon picker | Opus |

## Phase 4: Features

| Feature | Model | Status |
|---|---|---|
| Saved places (SwiftData), history list with swipe to delete | Opus to design the Domain/Data split, Sonnet to build | |
| More formats: DMS, UTM, MGRS (tap to switch), altitude | Sonnet | Done |
| Compass heading | Sonnet | Done |
| App Intents / Siri: "What are my coordinates?" | Sonnet | |
| Localization (Ukrainian, English) | Haiku | |

## Phase 5: Widget and Apple Watch

| Task | Model | Status |
|---|---|---|
| Share `CoordsKit` with the widget and watch targets | Opus | Done |
| Home Screen widgets, optional live mode with a Live Activity | Sonnet | Built, needs a device test |
| Watch app with complication | Opus to plan, Sonnet to build | Done |
