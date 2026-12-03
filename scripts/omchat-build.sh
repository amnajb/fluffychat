#!/usr/bin/env bash
# Branded build: scripts/omchat-build.sh <linux|apk|appbundle|windows|ios|macos|web> [flutter args]
#
# Passes brand.json and, if present, the git-ignored brand.local.json
# (deployment values such as BRAND_HOMESERVER) to the Dart side. Gradle and
# CMake read the same files for the application id and name.
set -euo pipefail
cd "$(dirname "$0")/.."

target=${1:?usage: $0 <linux|apk|appbundle|windows|ios|macos|web> [flutter args]}
shift

defines=(--dart-define-from-file=brand.json)
[ -f brand.local.json ] && defines+=(--dart-define-from-file=brand.local.json)

case "$target" in
  apk) extra=(--target-platform android-arm64) ;;
  *) extra=() ;;
esac

exec flutter build "$target" --release "${defines[@]}" "${extra[@]}" "$@"
