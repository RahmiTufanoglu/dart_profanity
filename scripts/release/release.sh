#!/bin/bash

set -euo pipefail

# ─────────────────────────────────────────────────────────────
# 🚀 Interactive Package Release CLI
#
# Based on PartyDrop's release architecture.
# Delegates to the pure Dart implementation:
#   scripts/release/release.dart
#
# Usage:
#   ./scripts/release/release.sh [options]
# ─────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if ! GIT_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)"; then
  echo "❌ Error: No Git repository found." >&2
  exit 1
fi

cd "$GIT_ROOT"

# Resolve Dart SDK (prefer standalone dart, fallback to flutter's bundled dart)
if command -v dart >/dev/null 2>&1; then
  exec dart run scripts/release/release.dart "$@"
fi

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_BIN="$(command -v flutter)"
  DART_BIN="$(dirname "$FLUTTER_BIN")/dart"
  if [[ -x "$DART_BIN" ]]; then
    exec "$DART_BIN" run scripts/release/release.dart "$@"
  fi
  exec flutter dart run scripts/release/release.dart "$@"
fi

echo "❌ Error: Neither Dart nor Flutter SDK was found in PATH." >&2
exit 1
