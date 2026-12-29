#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

ver="${1:-}"
if [[ "$ver" == "--dry-run" || -z "$ver" ]]; then
  ver=""
elif [[ ! "$ver" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
  echo "Usage: ./scripts/release.sh [--dry-run | <major.minor.patch[-pre][+build]>]" >&2
  exit 64
else
  if [[ -n "$(git status --porcelain -- ':!CHANGELOG.md')" ]]; then
    echo "Error: working tree is not clean (only CHANGELOG.md may have uncommitted changes)." >&2
    exit 1
  fi

  current_ver="$(sed -n 's/^version:[[:space:]]*\([^[:space:]#]*\).*/\1/p' pubspec.yaml | head -n1)"
  if [[ -z "$current_ver" ]]; then
    echo "Error: could not read current version from pubspec.yaml." >&2
    exit 1
  elif [[ "$current_ver" == "$ver" ]]; then
    echo "Error: pubspec.yaml is already at version $ver." >&2
    exit 1
  elif git rev-parse -q --verify "refs/tags/v$ver" >/dev/null; then
    echo "Error: tag v$ver already exists." >&2
    exit 1
  fi
fi

dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos --fatal-warnings
dart test

if [[ -z "$ver" ]]; then
  dart pub publish --dry-run
  exit 0
fi

committed=0
cleanup() {
  if [[ "$committed" -eq 1 ]]; then
    git reset --quiet --mixed HEAD~1 || true
  fi
  git checkout HEAD -- pubspec.yaml 2>/dev/null || true
}
trap cleanup EXIT

VER="$ver" perl -i -pe 's/^version:[ \t]*[^\s#]+/version: $ENV{VER}/' pubspec.yaml
git add pubspec.yaml
if [[ -n "$(git status --porcelain -- CHANGELOG.md)" ]]; then
  git add CHANGELOG.md
fi
git commit -m "release: v$ver"
committed=1

dart pub publish --dry-run

trap - EXIT
git tag -a "v$ver" -m "Release v$ver"
echo "Release v$ver prepared. Run: git push origin HEAD v$ver && dart pub publish"
