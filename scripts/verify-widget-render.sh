#!/bin/bash
# Draws every Liquid Glass preset (plus a sample of the rest) in the real widget extension on a simulator
# Home Screen and fails when one comes out blank. macOS with Xcode only; about 10 minutes per run.
#
#   scripts/verify-widget-render.sh <out-dir> [iphone|ipad] [light|dark]
#   FICHA_SWEEP_SIZES=extraLarge scripts/verify-widget-render.sh <out-dir> ipad
#
# The simulator lives in its own device set, so tools that slim the default simulators (disabling chronod,
# which draws widgets) leave it alone. Set FICHA_SWEEP_UDID to reuse a prepared one, for example after
# choosing the Tinted or Clear Home Screen style by hand.
set -euo pipefail
cd "$(dirname "$0")/.."

out=${1:?output directory}
device=${2:-iphone}
appearance=${3:-light}
set_dir=${FICHA_SWEEP_SET:-$HOME/.cache/ficha-render-sweep/simset}
interval=${FICHA_SWEEP_INTERVAL:-8}
derived=${FICHA_SWEEP_DERIVED_DATA:-$HOME/.cache/ficha-render-sweep/derived}
app=com.biermancollective.ficha.app
sim() { xcrun simctl --set "$set_dir" "$@"; }

rects=${FICHA_SWEEP_RECTS:-}
case $device in
  iphone)
    type=com.apple.CoreSimulator.SimDeviceType.iPhone-17; sizes=${FICHA_SWEEP_SIZES:-medium,large}
    # Where those two widgets sit in an iPhone 17 screenshot.
    if [ "$sizes" = medium,large ]; then rects=${FICHA_SWEEP_RECTS:-"medium=81,273,1128,762;large=81,873,1128,1965"}; fi ;;
  ipad)
    type=com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-12GB; sizes=${FICHA_SWEEP_SIZES:-small,medium,large}
    if [ "$sizes" = small,medium,large ]; then rects=${FICHA_SWEEP_RECTS:-"small=279,111,594,426;medium=279,501,990,819;large=1077,111,1785,819"}; fi
    if [ "$sizes" = extraLarge ]; then rects=${FICHA_SWEEP_RECTS:-"extraLarge=285,111,1776,816"}; fi ;;
  *) echo "unknown device $device" >&2; exit 2 ;;
esac

mkdir -p "$out" "$set_dir"
xcodegen generate >/dev/null
nice -n 10 xcodebuild -project Ficha.xcodeproj -scheme FichaApp -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$derived" -jobs 3 build \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) FICHA_RENDER_SWEEP' ${FICHA_SWEEP_XCODEBUILD_ARGS:-} \
  >"$out/build.log" 2>&1 || { tail -20 "$out/build.log"; exit 1; }

udid=${FICHA_SWEEP_UDID:-}
if [ -z "$udid" ]; then
  udid=$(sim create "ficha-sweep-$device" "$type")
  trap 'sim shutdown "$udid" >/dev/null 2>&1; sim delete "$udid"' EXIT
else
  trap 'sim shutdown "$udid" >/dev/null 2>&1' EXIT
fi
sim boot "$udid" 2>/dev/null || true
sim bootstatus "$udid" -b >/dev/null
sim install "$udid" "$derived/Build/Products/Release-iphonesimulator/FichaApp.app"
sim launch "$udid" $app >/dev/null
sleep 20
group=$(sim get_app_container "$udid" $app group.com.biermancollective.ficha)
springboard="$set_dir/$udid/data/Library/SpringBoard"

sim shutdown "$udid"
python3 scripts/widget_render_sweep.py layout "$springboard" "$sizes"
rm -f "$group/render-sweep-names.txt"
start=$(($(date +%s) + 150))
echo "$start $interval" >"$group/render-sweep.txt"
sim boot "$udid"
sim bootstatus "$udid" -b >/dev/null
sim ui "$udid" appearance "$appearance"
# A reused simulator keeps the last run's timeline; installing again makes WidgetKit ask for a new one.
sim install "$udid" "$derived/Build/Products/Release-iphonesimulator/FichaApp.app"
sim launch "$udid" $app >/dev/null
sleep 5
sim terminate "$udid" $app
sim launch "$udid" com.apple.mobilecal >/dev/null
sim terminate "$udid" com.apple.mobilecal

sleep $((start - $(date +%s)))
count=$(($(wc -l <"$group/render-sweep-names.txt") + 1))
cp "$group/render-sweep-names.txt" "$out/names.txt"
for ((i = 0; i < count; i++)); do
  wait=$((start + i * interval + interval * 3 / 4 - $(date +%s)))
  if ((wait > 0)); then sleep "$wait"; fi
  sim io "$udid" screenshot "$out/$(printf %03d $i).png" >/dev/null 2>&1
done
echo "$count screenshots in $out"
if [ -z "$rects" ]; then
  echo "no widget rectangles for this layout: set FICHA_SWEEP_RECTS to check the screenshots" >&2
  exit 2
fi
python3 scripts/widget_render_sweep.py check "$out" "$out/names.txt" "$rects" | tee "$out/result.txt"
