#!/bin/bash
# Launches the Mac app straight into each tab and fails if it dies. macOS with a logged-in session only.
#
#   scripts/verify-mac-launch.sh <path/to/FichaApp.app> [runs]
set -euo pipefail
app=$(cd "${1:?path to FichaApp.app}" && pwd)
runs=${2:-6}
binary="$app/Contents/MacOS/FichaApp"
failed=0
for tab in gallery widgets builder; do
  crashes=0
  for ((i = 0; i < runs; i++)); do
    open -n "$app" --args -NSTreatUnknownArgumentsAsOpen NO --ficha-screenshot-mode --ficha-tab $tab \
      -ApplePersistenceIgnoreState YES
    sleep 8
    pkill -f "$binary" || crashes=$((crashes + 1))
    sleep 1
  done
  echo "$tab: $crashes of $runs launches crashed"
  [ "$crashes" -eq 0 ] || failed=1
done
exit $failed
