#!/bin/bash

set -euo pipefail

# Delegate to the interactive release script
exec ./scripts/release/release.sh "$@"
