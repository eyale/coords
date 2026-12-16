#!/usr/bin/env bash
# Runs `swift test` in every local package (on the Mac, no simulator needed), then lints.
set -euo pipefail
cd "$(dirname "$0")/.."
for pkg in Packages/*/; do
  echo "▶ $(basename "$pkg")"
  (cd "$pkg" && swift test --quiet)
done
if command -v swiftlint > /dev/null; then
  echo "▶ swiftlint"
  swiftlint lint --quiet --strict
fi
echo "✓ all green"
