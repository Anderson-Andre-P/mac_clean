#!/usr/bin/env bash
# Builds the macOS release app. Extra arguments go straight to `flutter build`.
set -euo pipefail
cd "$(dirname "$0")/.."

exec flutter build macos --release "$@"
