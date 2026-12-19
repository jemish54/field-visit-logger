#!/usr/bin/env sh
# Runs the app on an iOS simulator or Android emulator, booting one if none is
# running. Usage: tool/run.sh [device-id]   (or: make run DEVICE=<id>)
set -eu
cd "$(dirname "$0")/.."
FLUTTER=${FLUTTER:-flutter}
NEED=3.50.0

have=$($FLUTTER --version --machine 2>/dev/null |
  sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')
oldest=$(printf '%s\n%s\n' "$NEED" "${have:-0}" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)
if [ -z "$have" ] || [ "$oldest" != "$NEED" ]; then
  echo "Needs Flutter $NEED or newer (found: ${have:-none})." >&2
  echo "Upgrade with 'flutter upgrade', or 'fvm install' to use the pinned version." >&2
  exit 1
fi

# The id of the first running simulator or emulator, if any.
running() {
  $FLUTTER devices 2>/dev/null | grep -E '\((simulator|emulator)\) *$' |
    head -1 | awk -F '•' '{ gsub(/ /, "", $2); print $2 }'
}

boot() {
  # macOS: boot the first available iPhone simulator directly.
  if command -v xcrun >/dev/null 2>&1; then
    iphone=$(xcrun simctl list devices available | grep -E '^ +iPhone' | head -1)
    udid=$(echo "$iphone" | sed -n 's/.*(\([0-9A-F-]\{36\}\)).*/\1/p')
    if [ -n "$udid" ]; then
      echo "Booting $(echo "$iphone" | sed 's/^ *//; s/ (.*//')..."
      xcrun simctl boot "$udid"
      open -b com.apple.iphonesimulator 2>/dev/null || true  # the window, if installed
      return
    fi
  fi
  # Otherwise: the first Android emulator.
  emulator=$($FLUTTER emulators 2>/dev/null | grep '•' | grep -v '^Id ' |
    awk -F '•' '{ gsub(/ /, "", $1); print $1 }' | head -1)
  if [ -z "$emulator" ]; then
    echo "No simulator or emulator found. Install Xcode or an Android emulator, or pass DEVICE=<id>." >&2
    exit 1
  fi
  echo "Booting ${emulator}..."
  $FLUTTER emulators --launch "$emulator" >/dev/null
}

device=${1:-$(running)}
if [ -z "$device" ]; then
  boot
  tries=0
  until device=$(running) && [ -n "$device" ]; do
    tries=$((tries + 1))
    [ "$tries" -gt 60 ] && { echo "Timed out waiting for a device to boot." >&2; exit 1; }
    sleep 3
  done
fi

exec $FLUTTER run -d "$device"
