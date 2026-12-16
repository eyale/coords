#!/usr/bin/env bash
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
