#!/usr/bin/env bash
# Runs the app on this Mac. Extra arguments go straight to `flutter run`.
set -euo pipefail
cd "$(dirname "$0")/.."

exec flutter run -d macos "$@"
