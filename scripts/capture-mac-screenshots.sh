#!/usr/bin/env bash
# Captures the Mac App Store screenshots (1440x900 points) from the real app window.
# Opens windows and takes focus, so run it on a CI runner, never on a machine in use.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$REPO_ROOT/docs/app-store/screenshots/macos}"
DD="${DERIVED_DATA:-$HOME/.cache/ficha-mac-screenshots/dd}"
mkdir -p "$OUT_DIR" "$DD"
cd "$REPO_ROOT"

xcodegen generate
xcodebuild build -project Ficha.xcodeproj -scheme FichaApp -destination 'platform=macOS' \
  -jobs 3 -derivedDataPath "$DD" CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO >/dev/null
APP="$DD/Build/Products/Debug/FichaApp.app"

swift "$REPO_ROOT/scripts/mac-window-shot.swift" --display

capture() {
  local name="$1" appearance="$2"
  shift 2
  # Without NSTreatUnknownArgumentsAsOpen, AppKit treats "dark" and "gallery" as files
  # to open and SwiftUI never creates its window.
  open -n "$APP" --args -NSTreatUnknownArgumentsAsOpen NO --ficha-screenshot-mode --ficha-appearance "$appearance" \
    -ApplePersistenceIgnoreState YES "$@"
  local pid
  for _ in $(seq 30); do
    pid="$(pgrep -nx FichaApp)" && break
    sleep 1
  done
  sleep 5
  # A reopen event, in case the app launched without a window.
  open "$APP"
  if ! swift "$REPO_ROOT/scripts/mac-window-shot.swift" "${pid:?FichaApp did not start}" "$OUT_DIR/$name.png"; then
    screencapture -x "$OUT_DIR/failed-screen.png" || true
    exit 1
  fi
  pkill -x FichaApp || true
  sleep 2
}

capture 01-gallery dark --ficha-tab gallery
capture 02-builder dark --ficha-tab builder --ficha-preset github-repo-pulse --ficha-select-node 0
capture 03-widgets dark --ficha-tab widgets --ficha-preset github-repo-pulse
capture 04-light light --ficha-tab gallery

sips -g pixelWidth -g pixelHeight "$OUT_DIR"/*.png
