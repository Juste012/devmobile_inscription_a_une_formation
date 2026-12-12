#!/usr/bin/env bash
# Project-specific test command for the Flutter/Dart stack.
# Called by _common/run-tests.sh before any auto-detection.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 2

if ! command -v flutter >/dev/null 2>&1; then
  echo "[tests] FAIL: flutter is not available." >&2
  exit 1
fi

flutter test --coverage || { echo "[tests] FAIL: flutter test." >&2; exit 1; }

if [ -f coverage/lcov.info ]; then
  pct="$(awk -F: '/^LF:/{lf+=$2} /^LH:/{lh+=$2} END { if (lf > 0) printf "%.1f", 100*lh/lf; else print "0.0" }' coverage/lcov.info)"
  echo "[tests] Dart line coverage: ${pct}% (reported; threshold not enforced yet)."
fi
