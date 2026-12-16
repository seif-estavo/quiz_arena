#!/usr/bin/env bash
# Runs every test without human interaction and writes the logs and a
# scoreboard to test-results/<time>/. Works on Linux and macOS.
#
#   scripts/run_all_tests.sh
#
# Uses the connected phone or emulator (or ANDROID_SERIAL). With none, it
# starts the first Android virtual device without a window.
set -uo pipefail
cd "$(dirname "$0")/.."

app=com.example.quiz_arena
apk=build/app/outputs/flutter-apk/app-debug.apk
# A copy, because the integration run overwrites $apk with its test build.
app_apk=build/app/outputs/flutter-apk/app-under-test.apk
out="test-results/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out"
summary="$out/summary.txt"
failed=0

sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
PATH="$PATH:$sdk/platform-tools:$sdk/emulator"

for tool in flutter adb python3; do
  if ! command -v "$tool" >/dev/null; then
    echo "Missing '$tool'. Add it to PATH (see README.md)." | tee "$summary"
    exit 2
  fi
done

record() { printf '%-18s %s\n' "$1" "$2" | tee -a "$summary"; }

# step NAME COMMAND... : logs the command and notes whether it passed.
step() {
  local name=$1
  shift
  if "$@" >"$out/$name.log" 2>&1; then
    record "$name" PASS
  else
    record "$name" "FAIL (see $out/$name.log)"
    failed=1
  fi
}

connected() { adb devices | awk '$2 == "device" { print $1; exit }'; }

device="${ANDROID_SERIAL:-$(connected)}"
if [ -z "$device" ] && command -v emulator >/dev/null; then
  avd="$(emulator -list-avds | head -n 1)"
  if [ -n "$avd" ]; then
    echo "Starting emulator $avd..."
    emulator -avd "$avd" -no-window -no-audio -no-boot-anim \
      >"$out/emulator.log" 2>&1 &
    started=$!
    trap 'kill "$started" 2>/dev/null' EXIT
    for _ in $(seq 60); do
      device="$(connected)"
      if [ -n "$device" ] && [ "$(adb -s "$device" shell getprop \
        sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; then
        break
      fi
      sleep 5
    done
  fi
fi

step pub_get flutter pub get
step analyze flutter analyze --no-pub
step unit_and_widget flutter test --no-pub \
  --file-reporter="json:$out/unit_and_widget.json"
step layouts flutter test --no-pub test/ms1/capture_test.dart \
  --dart-define=MS1_EXTRA_LAYOUTS=true \
  --file-reporter="json:$out/layouts.json"

if command -v firebase >/dev/null && java -version >/dev/null 2>&1; then
  step firestore_rules firebase emulators:exec --only auth,firestore \
    --project demo-quiz-arena \
    "flutter test --no-pub test/rules --file-reporter=json:$out/firestore_rules.json"
else
  record firestore_rules "SKIPPED (needs the Firebase CLI and Java)"
fi

if [ -z "$device" ]; then
  record device "FAIL (no phone or emulator)"
  failed=1
else
  echo "Device: $device"
  build() { flutter build apk --debug --no-pub && cp "$apk" "$app_apk"; }
  step build build
  # -g grants the permissions, so no dialog waits for a tap.
  step install adb -s "$device" install -r -g "$app_apk"
  step integration flutter test --no-pub integration_test -d "$device" \
    --file-reporter="json:$out/integration.json"

  # The integration run removes the app, so install it again and start it.
  # The database file shows that the app's own start-up code ran.
  smoke() {
    adb -s "$device" install -r -g "$app_apk" &&
      adb -s "$device" shell pm clear "$app" &&
      adb -s "$device" logcat -c &&
      adb -s "$device" shell am start -W -n "$app/.MainActivity" || return 1
    for _ in $(seq 30); do
      adb -s "$device" shell run-as "$app" ls databases/quiz_arena.db \
        >/dev/null 2>&1 && break
      sleep 2
    done
    adb -s "$device" shell run-as "$app" ls databases/quiz_arena.db &&
      adb -s "$device" shell pidof "$app" &&
      ! adb -s "$device" logcat -d | grep -E "FATAL EXCEPTION|Unhandled Exception"
  }
  step launch smoke
  adb -s "$device" logcat -d >"$out/logcat.log" 2>&1
fi

python3 scripts/scoreboard.py "$out" | tee -a "$summary"
echo "Logs: $out"
exit $failed
