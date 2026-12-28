#!/usr/bin/env bash
set -euo pipefail

# Deterministic, slim-simulator screenshot capture harness for Ficha.
# Produces Light & Dark PNGs in docs/screenshots/:
#   - hero-widgets-{dark,light}.png
#   - gallery-iphone-{dark,light}.png
#   - builder-iphone-{dark,light}.png
#   - duo-studio-{dark,light}.png

export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$REPO_ROOT/docs/screenshots}"
CACHE_DIR="$HOME/.cache/ficha-screenshots"
export TMPDIR="$CACHE_DIR/tmp"
BUNDLE_ID="com.biermancollective.ficha.app"

mkdir -p "$OUT_DIR" "$TMPDIR"

if ! command -v simslim >/dev/null 2>&1; then
  echo "error: simslim is required (never boot unslimmed simulators for screenshot capture)." >&2
  exit 1
fi

find_sim_udid() {
  local name="$1"
  xcrun simctl list devices available | awk -v target="$name" '
    index($0, target " (") {
      if (match($0, /\([0-9A-F-]{36}\)/)) {
        print substr($0, RSTART + 1, RLENGTH - 2)
        exit
      }
    }
  '
}

IPHONE_UDID="${IPHONE_UDID:-$(find_sim_udid "iPhone 18 Pro Max")}"
if [ -z "$IPHONE_UDID" ]; then
  IPHONE_UDID="$(find_sim_udid "iPhone 17e")"
fi
DUO_UDID="${DUO_UDID:-$(find_sim_udid "iPhone Duo")}"

if [ -z "$IPHONE_UDID" ] || [ -z "$DUO_UDID" ]; then
  echo "error: could not find required simulators (IPHONE_UDID='$IPHONE_UDID', DUO_UDID='$DUO_UDID')." >&2
  exit 1
fi

BOOTED_SIMS=()
cleanup() {
  for udid in "${BOOTED_SIMS[@]:-}"; do
    [ -n "$udid" ] && xcrun simctl shutdown "$udid" 2>/dev/null || true
  done
  rm -rf "$CACHE_DIR"
}
trap cleanup EXIT

boot_slim_sim() {
  local udid="$1"
  local label="$2"
  echo "=== Ensuring slimmed simulator: $label ($udid) ==="
  xcrun simctl shutdown "$udid" 2>/dev/null || true
  simslim on "$udid" --no-boot >/dev/null
  xcrun simctl boot "$udid"
  BOOTED_SIMS+=("$udid")
  xcrun simctl bootstatus "$udid" -b
  local status_out
  status_out="$(simslim status "$udid")"
  echo "$status_out"
  if ! grep -qi "slim" <<<"$status_out"; then
    echo "error: simulator $udid is not slimmed ($status_out); refusing to proceed." >&2
    exit 1
  fi
  xcrun simctl status_bar "$udid" override \
    --time "9:41" \
    --dataNetwork wifi \
    --wifiMode active \
    --wifiBars 3 \
    --cellularMode active \
    --cellularBars 4 \
    --batteryState charged \
    --batteryLevel 100
}

capture_shot() {
  local udid="$1"
  local appearance="$2"
  local out_file="$3"
  local max_width="$4"
  local display_flag="$5"
  shift 5

  xcrun simctl ui "$udid" appearance "$appearance"
  xcrun simctl terminate "$udid" "$BUNDLE_ID" 2>/dev/null || true
  xcrun simctl launch "$udid" "$BUNDLE_ID" --ficha-screenshot-mode --ficha-appearance "$appearance" "$@" >/dev/null
  sleep 3
  if [ -n "$display_flag" ]; then
    xcrun simctl io "$udid" screenshot --type=png "$display_flag" "$out_file" >/dev/null
  else
    xcrun simctl io "$udid" screenshot --type=png "$out_file" >/dev/null
  fi
  xcrun simctl terminate "$udid" "$BUNDLE_ID" 2>/dev/null || true

  if command -v sips >/dev/null 2>&1; then
    local width
    width="$(sips -g pixelWidth "$out_file" 2>/dev/null | awk '/pixelWidth:/ {print $2}')"
    if [ -n "$width" ] && [ "$width" -gt "$max_width" ]; then
      sips --resampleWidth "$max_width" "$out_file" >/dev/null
    fi
  fi
  echo "Captured: $out_file"
}

cd "$REPO_ROOT"

echo "=== 1. Render deterministic Hero Widget Collage via SwiftUI ImageRenderer ==="
FICHA_RENDER_COLLAGE_DIR="$OUT_DIR" nice -n 10 swift test --filter WidgetCollageSnapshotTests
if command -v sips >/dev/null 2>&1; then
  for collage in "$OUT_DIR/hero-widgets-dark.png" "$OUT_DIR/hero-widgets-light.png"; do
    width="$(sips -g pixelWidth "$collage" 2>/dev/null | awk '/pixelWidth:/ {print $2}')"
    if [ -n "$width" ] && [ "$width" -gt 1800 ]; then
      sips --resampleWidth 1800 "$collage" >/dev/null
    fi
  done
fi

echo "=== 2. Generate Xcode project & build FichaApp once ==="
xcodegen generate
nice -n 10 xcodebuild build \
  -project "$REPO_ROOT/Ficha.xcodeproj" \
  -scheme FichaApp \
  -destination "platform=iOS Simulator,id=$IPHONE_UDID" \
  -jobs 3 \
  -derivedDataPath "$CACHE_DIR/dd" \
  CODE_SIGNING_ALLOWED=NO >/dev/null

APP_PATH="$CACHE_DIR/dd/Build/Products/Debug-iphonesimulator/FichaApp.app"
if [ ! -d "$APP_PATH" ]; then
  echo "error: expected built app at $APP_PATH" >&2
  exit 1
fi

echo "=== 3. Capture iPhone Gallery & Visual Builder screenshots (Light + Dark) ==="
boot_slim_sim "$IPHONE_UDID" "iPhone"
xcrun simctl install "$IPHONE_UDID" "$APP_PATH"

capture_shot "$IPHONE_UDID" dark  "$OUT_DIR/gallery-iphone-dark.png"  880 "" --ficha-tab gallery
capture_shot "$IPHONE_UDID" light "$OUT_DIR/gallery-iphone-light.png" 880 "" --ficha-tab gallery
capture_shot "$IPHONE_UDID" dark  "$OUT_DIR/builder-iphone-dark.png"  880 "" --ficha-tab builder --ficha-preset github-repo-pulse --ficha-select-node 0
capture_shot "$IPHONE_UDID" light "$OUT_DIR/builder-iphone-light.png" 880 "" --ficha-tab builder --ficha-preset github-repo-pulse --ficha-select-node 0

xcrun simctl shutdown "$IPHONE_UDID" 2>/dev/null || true

echo "=== 4. Capture iPhone Duo Split-View Studio screenshots (Light + Dark) ==="
boot_slim_sim "$DUO_UDID" "iPhone Duo"
xcrun simctl install "$DUO_UDID" "$APP_PATH"

DUO_DISPLAY="${DUO_DISPLAY:---display=1}"
capture_shot "$DUO_UDID" dark  "$OUT_DIR/duo-studio-dark.png"  1080 "$DUO_DISPLAY" --ficha-tab widgets --ficha-preset github-repo-pulse --ficha-select-node 0
capture_shot "$DUO_UDID" light "$OUT_DIR/duo-studio-light.png" 1080 "$DUO_DISPLAY" --ficha-tab widgets --ficha-preset github-repo-pulse --ficha-select-node 0

xcrun simctl shutdown "$DUO_UDID" 2>/dev/null || true

echo "=== Done! Generated screenshots in $OUT_DIR ==="
ls -lh "$OUT_DIR"/*.png
