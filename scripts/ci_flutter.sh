#!/usr/bin/env bash
# Installs the pinned Flutter on a CI machine and adds it to the job's PATH.
set -euo pipefail

version="$(cat "$(dirname "$0")/../.flutter-version")"
git clone --quiet --depth 1 --branch "$version" \
  https://github.com/flutter/flutter.git "$RUNNER_TEMP/flutter"
echo "$RUNNER_TEMP/flutter/bin" >>"$GITHUB_PATH"
"$RUNNER_TEMP/flutter/bin/flutter" --version
