#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PATH:$HOME/flutter/bin:$HOME/.pub-cache/bin"
[ -f .dart_tool/package_config.json ] || dart pub get
[ $# -gt 0 ] && exec jaspr serve "$@"
exec jaspr serve --port "${PORT:-8080}"
