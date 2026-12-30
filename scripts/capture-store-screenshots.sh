#!/usr/bin/env bash
# Capture and frame the iOS/iPadOS App Store screenshots into docs/app-store/screenshots/.
# Uses two throwaway headless simulators and the shared framer from andrew-bierman/.github.
set -euo pipefail

export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$HOME/.cache/ficha-store-screenshots"
RAW="$WORK/raw"
export TMPDIR="$WORK/tmp"
BUNDLE_ID="com.biermancollective.ficha.app"
SHARED="https://raw.githubusercontent.com/andrew-bierman/.github/main/scripts"

mkdir -p "$TMPDIR" "$RAW/iphone-6-9" "$RAW/ipad-13" "$WORK/framer"

SIMS=()
cleanup() {
  for udid in "${SIMS[@]:-}"; do
    [ -n "$udid" ] || continue
    xcrun simctl shutdown "$udid" 2>/dev/null || true
    xcrun simctl delete "$udid" 2>/dev/null || true
  done
}
trap cleanup EXIT

cd "$REPO_ROOT"
xcodegen generate
nice -n 10 xcodebuild build -project Ficha.xcodeproj -scheme FichaApp \
  -destination 'generic/platform=iOS Simulator' -jobs 3 ARCHS=arm64 \
  -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO -quiet
APP="$WORK/dd/Build/Products/Debug-iphonesimulator/FichaApp.app"

capture() { # udid appearance outfile app-arguments...
  local udid="$1" appearance="$2" out="$3"
  shift 3
  xcrun simctl ui "$udid" appearance "$appearance"
  xcrun simctl terminate "$udid" "$BUNDLE_ID" 2>/dev/null || true
  xcrun simctl launch "$udid" "$BUNDLE_ID" --ficha-screenshot-mode --ficha-appearance "$appearance" "$@" >/dev/null
  sleep "${SETTLE_SECONDS:-8}"
  xcrun simctl io "$udid" screenshot --type=png "$out" >/dev/null
  echo "Captured $out"
}

run_target() { # target device-type third-slide-arguments...
  local target="$1" type="$2" udid
  shift 2
  udid="$(xcrun simctl create "ficha-shots-$target" "$type")"
  SIMS+=("$udid")
  xcrun simctl boot "$udid"
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi --wifiBars 3 \
    --cellularBars 4 --batteryState charged --batteryLevel 100
  xcrun simctl install "$udid" "$APP"
  # A fresh simulator posts first-boot notification banners; let them pass before the first capture.
  sleep "${BOOT_SETTLE_SECONDS:-75}"
  capture "$udid" dark "$RAW/$target/01-gallery.png" --ficha-tab gallery
  capture "$udid" dark "$RAW/$target/02-builder.png" --ficha-tab builder --ficha-preset github-repo-pulse --ficha-select-node 0
  capture "$udid" dark "$RAW/$target/03-widgets.png" "$@"
  capture "$udid" light "$RAW/$target/04-light.png" --ficha-tab gallery
  xcrun simctl shutdown "$udid"
}

run_target iphone-6-9 "${IPHONE_TYPE:-iPhone 17 Pro Max}" --ficha-tab widgets
run_target ipad-13 "${IPAD_TYPE:-iPad Pro 13-inch (M5)}" --ficha-tab builder --ficha-preset hydration

for f in frame_asc_screenshots.py check_screenshot_quality.py; do
  curl -fsSL "$SHARED/$f" -o "$WORK/framer/$f"
done
uv run --no-project --with pillow python "$WORK/framer/frame_asc_screenshots.py" \
  --spec docs/app-store/screenshots.json --input-dir "$RAW" --output-dir docs/app-store/screenshots
