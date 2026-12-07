#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ms1_log_dir="evidence/MS1/checks/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$ms1_log_dir"
ms1_result=FAIL
trap 'printf "%s\n" "$ms1_result" > "$ms1_log_dir/status.txt"' EXIT

dart format --output=none --set-exit-if-changed lib test 2>&1 | tee "$ms1_log_dir/format.log"
flutter analyze --no-pub 2>&1 | tee "$ms1_log_dir/analyze.log"
flutter test --no-pub --concurrency=1 test/widget_test.dart test/ms1/behavior_test.dart --reporter expanded 2>&1 | tee "$ms1_log_dir/behavior.log"
flutter test --no-pub --concurrency=1 --dart-define=MS1_EXTRA_LAYOUTS=true test/ms1/capture_test.dart --reporter expanded 2>&1 | tee "$ms1_log_dir/layouts.log"
grep -q "All tests passed!" "$ms1_log_dir/layouts.log"
if [[ "${1:-}" == '--capture' ]]; then
  flutter test --no-pub --concurrency=1 --dart-define=CAPTURE_MS1=true test/ms1/capture_test.dart --reporter expanded 2>&1 | tee "$ms1_log_dir/captures.log"
fi
ms1_result=PASS
printf '\nMS1 checks passed. Logs: %s\n' "$ms1_log_dir"
