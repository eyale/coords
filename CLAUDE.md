# Coords — project rules

Read `AGENTS.md` first (commands, rules, definition of done, doc map). UI work: `DESIGN.md`. Any code: `CODE_QUALITY.md`. Plan: `docs/ROADMAP.md`.

- Everything runs locally: `xcodegen generate`, `scripts/test-all.sh`, Xcode. No CI.
- Model routing: Opus plans/reviews, Sonnet implements, Haiku explores (`DEVELOPMENT.md` › Roles; agents in `.claude/agents/`).
- Show diffs, not whole files. Paste only failing build lines. Run one suite with `swift test --filter` while fixing.
