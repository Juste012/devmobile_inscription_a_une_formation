#!/usr/bin/env bash
# Runs the tests and the coverage gate for every stack that has code.
# It never reports success for something it did not run.
#   .githooks/test.sh   project-specific command; replaces auto-detection when present
#   COVERAGE_MIN=80     minimum coverage (Python, Go, Rust). Node: set it in the "coverage" script.
set -uo pipefail

COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$(git rev-parse --show-toplevel)" || exit 2

MIN="${COVERAGE_MIN:-80}"
RAN=0
FAILED=0
fail() { echo "[tests] FAIL: $*" >&2; FAILED=1; }
limit() {
  if command -v timeout >/dev/null 2>&1; then timeout "${TEST_TIMEOUT:-600}" "$@"; else "$@"; fi
}
have() { command -v "$1" >/dev/null 2>&1; }

ALL="$(git ls-files --cached --others --exclude-standard |
  grep -vE '(^|/)(node_modules|vendor|dist|build|target|\.venv|venv)/|^(\.github|\.githooks|\.gouvernance|\.claude|\.agents)/' || true)"
has() { grep -E "$1" <<<"$ALL" >/dev/null; }

finish() {
  [ "$FAILED" = 0 ] || exit 1
  if [ "$RAN" = 0 ]; then
    echo "[tests] SKIPPED: there is no code to test yet."
  else
    echo "[tests] Passed."
  fi
  exit 0
}

if [ -f .githooks/test.sh ]; then
  RAN=1
  limit bash .githooks/test.sh || fail ".githooks/test.sh failed."
  finish
fi

if has '\.py$'; then
  RAN=1
  py=python3
  [ -x .venv/bin/python ] && py=.venv/bin/python
  if ! "$py" -c 'import pytest, pytest_cov' >/dev/null 2>&1; then
    fail "pytest and pytest-cov are required: $py -m pip install pytest pytest-cov"
  else
    cfg=()
    if [ ! -f .coveragerc ] && ! grep -qs '^\[tool\.coverage' pyproject.toml; then
      cfg=(--cov-config="$COMMON_DIR/coveragerc")
    fi
    limit "$py" -m pytest -q --cov=. --cov-report=term-missing --cov-fail-under="$MIN" ${cfg[@]+"${cfg[@]}"}
    rc=$?
    case $rc in
      0) ;;
      5) fail "there is Python code but no test was found." ;;
      *) fail "Python tests or coverage (minimum ${MIN}%)." ;;
    esac
  fi
fi

if grep -E '\.(js|jsx|ts|tsx|mjs|cjs|vue|svelte)$' <<<"$ALL" | grep -vE '(\.config\.[cm]?[jt]s|\.dependency-cruiser\.cjs)$' >/dev/null; then
  RAN=1
  pm=npm
  [ -f pnpm-lock.yaml ] && pm=pnpm
  [ -f yarn.lock ] && pm=yarn
  if [ -f bun.lock ] || [ -f bun.lockb ]; then pm=bun; fi
  has_script() { node -e 'process.exit((require("./package.json").scripts||{})[process.argv[1]]?0:1)' "$1" 2>/dev/null; }
  if [ ! -f package.json ]; then
    fail "there is JavaScript or TypeScript code but no package.json."
  elif ! have "$pm" || ! have node; then
    fail "$pm and node are required."
  elif has_script coverage; then
    limit "$pm" run coverage || fail "JavaScript tests or coverage."
  else
    if has_script test; then limit "$pm" run test || fail "JavaScript tests."; fi
    fail 'package.json has no "coverage" script. Add one that runs the tests and enforces a threshold, for example "vitest run --coverage --coverage.thresholds.lines=80".'
  fi
fi

if has '\.go$'; then
  RAN=1
  if ! have go; then
    fail "go is required."
  else
    profile="$(mktemp)"
    if limit go test ./... -coverprofile="$profile"; then
      total="$(go tool cover -func="$profile" | awk '/^total:/ { sub("%", "", $NF); print $NF }')"
      awk -v t="${total:-0}" -v m="$MIN" 'BEGIN { exit !(t + 0 >= m + 0) }' || fail "Go coverage is ${total:-0}% (minimum ${MIN}%)."
    else
      fail "Go tests."
    fi
    rm -f "$profile"
  fi
fi

if has '\.rs$'; then
  RAN=1
  if ! have cargo; then
    fail "cargo is required."
  elif cargo llvm-cov --version >/dev/null 2>&1; then
    limit cargo llvm-cov --fail-under-lines "$MIN" || fail "Rust tests or coverage (minimum ${MIN}%)."
  else
    limit cargo test || fail "Rust tests."
    fail "coverage is not measured: cargo install cargo-llvm-cov"
  fi
fi

if has '\.(java|kt)$'; then
  RAN=1
  if [ -f pom.xml ]; then
    mvn=mvn
    [ -x ./mvnw ] && mvn=./mvnw
    limit "$mvn" -q verify || fail "Maven tests."
  elif [ -f build.gradle ] || [ -f build.gradle.kts ]; then
    gradle=gradle
    [ -x ./gradlew ] && gradle=./gradlew
    limit "$gradle" check || fail "Gradle tests."
  else
    fail "Java or Kotlin code without Maven or Gradle: create .githooks/test.sh."
  fi
  echo "[tests] NOT CHECKED: JVM coverage. Configure JaCoCo thresholds in the build."
fi

if has '\.cs$'; then
  RAN=1
  if have dotnet; then limit dotnet test || fail ".NET tests."; else fail "dotnet is required."; fi
  echo "[tests] NOT CHECKED: .NET coverage. Configure a threshold in the test project."
fi

if has '\.php$'; then
  RAN=1
  phpunit=phpunit
  [ -x vendor/bin/phpunit ] && phpunit=vendor/bin/phpunit
  if have "$phpunit"; then limit "$phpunit" || fail "PHP tests."; else fail "PHPUnit is required."; fi
  echo "[tests] NOT CHECKED: PHP coverage. Configure a threshold in phpunit.xml."
fi

if [ "$RAN" = 0 ] && has '\.(c|cc|cpp|cxx|swift|rb|ex|exs|scala|dart)$'; then
  fail "no known test runner for this language: create .githooks/test.sh."
  RAN=1
fi

finish
