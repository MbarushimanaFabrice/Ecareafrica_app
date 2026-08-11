#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AVD_NAME="${1:-Pixel_4}"
API_URL="${API_URL:-https://backend.ecareafrica.net}"

sdk_dir_from_properties() {
  sed -n 's/^sdk\.dir=//p' "$SCRIPT_DIR/android/local.properties" 2>/dev/null | head -n 1
}

ANDROID_SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$(sdk_dir_from_properties)}}"
ADB="$ANDROID_SDK/platform-tools/adb"
EMULATOR="$ANDROID_SDK/emulator/emulator"

if [[ -z "$ANDROID_SDK" || ! -x "$ADB" || ! -x "$EMULATOR" ]]; then
  echo "Android SDK tools were not found. Check android/local.properties or ANDROID_SDK_ROOT." >&2
  exit 1
fi

device_id="$("$ADB" devices | awk '/^emulator-[0-9]+[[:space:]]+device$/ { print $1; exit }')"

if [[ -z "$device_id" ]]; then
  if ! "$EMULATOR" -list-avds | grep -Fxq "$AVD_NAME"; then
    echo "Android emulator '$AVD_NAME' does not exist." >&2
    echo "Available emulators:" >&2
    "$EMULATOR" -list-avds >&2
    exit 1
  fi

  echo "Starting Android emulator '$AVD_NAME' with software graphics..."
  "$EMULATOR" -avd "$AVD_NAME" -gpu swiftshader_indirect -no-snapshot-load \
    >"${TMPDIR:-/tmp}/ecare_android_emulator.log" 2>&1 &

  for _ in {1..90}; do
    device_id="$("$ADB" devices | awk '/^emulator-[0-9]+[[:space:]]+device$/ { print $1; exit }')"
    [[ -n "$device_id" ]] && break
    sleep 2
  done
fi

if [[ -z "$device_id" ]]; then
  echo "The emulator did not connect to ADB. See ${TMPDIR:-/tmp}/ecare_android_emulator.log." >&2
  exit 1
fi

echo "Waiting for Android to finish booting on $device_id..."
for _ in {1..90}; do
  [[ "$("$ADB" -s "$device_id" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]] && break
  sleep 2
done

if [[ "$("$ADB" -s "$device_id" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" != "1" ]]; then
  echo "Android did not finish booting within three minutes." >&2
  exit 1
fi

cd "$SCRIPT_DIR"
exec flutter run -d "$device_id" --dart-define="API_URL=$API_URL"
