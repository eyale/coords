# DEVELOPMENT

How to work on Coords. Agents: also read [`AGENTS.md`](AGENTS.md).

## Setup

```bash
brew install xcodegen swiftlint
cp Config/Local.xcconfig.example Config/Local.xcconfig   # then set DEVELOPMENT_TEAM
xcodegen generate
open Coords.xcodeproj
```

Run on a simulator (Features › Location to fake a position; the compass needs a real device).

## Everyday commands

| Task | Command |
|---|---|
| All package tests + lint | `scripts/test-all.sh` |
| One package | `cd Packages/CoordsKit && swift test` |
| One suite | `swift test --filter CoordsViewModelTests` |
| Lint (must be 0 warnings) | `swiftlint lint --quiet` |
| App build | `xcodebuild -project Coords.xcodeproj -scheme Coords -destination 'generic/platform=iOS Simulator' build` |

## Workflow

1. **Plan first** for anything non-trivial: add or update the task in `docs/ROADMAP.md`.
2. **Design first** for UI: draft on the design canvas, the owner approves, then code.
3. **TDD**: failing test, code, green.
4. **Definition of done**: tests green, 0 lint warnings, 0 Xcode warnings, app builds, `CHANGELOG.md` updated.
5. **Release**: bump `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` in `project.yml`, `xcodegen generate`, Product › Archive, upload to App Store Connect.

## Roles (model routing)

| Role | Model | Typical work |
|---|---|---|
| Architect / integrator / reviewer | Opus | plans, Domain contracts, wiring, concurrency, animation, pre-release review |
| Implementer | Sonnet | one package target or feature per agent, with tests |
| Explorer | Haiku | finding call sites, reading logs and docs, small mechanical edits |

Subagents in `.claude/agents/`: `architect` (Opus), `scout` and `tidy` (Haiku). Parallel agents get disjoint targets and a fixed contract; the integrator builds, tests and commits.
