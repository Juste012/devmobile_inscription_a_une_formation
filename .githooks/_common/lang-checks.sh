#!/usr/bin/env bash
# Format, lint and static analysis for the languages present in the scope.
# A missing tool is reported as NOT CHECKED. With STRICT_TOOLS=1 (CI) it is a failure.
# Add project-specific checks here.
set -uo pipefail

SCOPE="${QUALITY_GATE_SCOPE:-staged}"
FAILED=0
FILES=()

collect() { # collect <regex> -> FILES, false when empty
  FILES=()
  local f
  while IFS= read -r f; do
    [ -n "$f" ] && FILES+=("$f")
  done < <(
    if [ "$SCOPE" = full ]; then git ls-files; else git diff --cached --name-only --diff-filter=ACMR; fi |
      grep -E "$1" | grep -vE '(^|/)(node_modules|vendor|dist|build|target|\.venv|venv)/|^(\.github|\.gouvernance|\.claude|\.agents)/'
  )
  [ "${#FILES[@]}" -gt 0 ]
}
have() { command -v "$1" >/dev/null 2>&1; }
nbin() { [ -x "node_modules/.bin/$1" ]; }
missing() {
  if [ "${STRICT_TOOLS:-0}" = 1 ]; then
    echo "[gate] FAIL: $1 is not available." >&2
    FAILED=1
  else
    echo "[gate] NOT CHECKED: $1 is not available."
  fi
}
run() { echo "[gate] ${1##*/} ${2:-}"; "$@" || FAILED=1; }

if collect '\.py$'; then
  ruff=ruff
  [ -x .venv/bin/ruff ] && ruff=.venv/bin/ruff
  if have "$ruff"; then
    run "$ruff" check "${FILES[@]}"
    run "$ruff" format --check "${FILES[@]}"
  else
    missing ruff
  fi
  if [ "$SCOPE" = full ]; then
    if grep -qs '^\[tool\.mypy' pyproject.toml || [ -f mypy.ini ]; then
      if have mypy; then run mypy .; else missing mypy; fi
    fi
    if have bandit; then run bandit -q --skip B101 "${FILES[@]}"; fi
    if have pip-audit && [ -f requirements.txt ]; then run pip-audit -r requirements.txt; fi
  fi
fi

if collect '\.(js|jsx|ts|tsx|mjs|cjs)$'; then
  if [ -f biome.json ] || [ -f biome.jsonc ]; then
    if nbin biome; then run node_modules/.bin/biome check "${FILES[@]}"; else missing biome; fi
  elif compgen -G 'eslint.config.*' >/dev/null || compgen -G '.eslintrc*' >/dev/null; then
    if nbin eslint; then run node_modules/.bin/eslint --max-warnings=0 "${FILES[@]}"; else missing eslint; fi
  else
    missing "a configured JavaScript linter (ESLint or Biome)"
  fi
  if nbin prettier; then run node_modules/.bin/prettier --check "${FILES[@]}"; fi
  if nbin oxlint; then run node_modules/.bin/oxlint --deny-warnings "${FILES[@]}"; fi
  if [ "$SCOPE" = full ]; then
    if [ -f tsconfig.json ]; then
      if nbin tsc; then run node_modules/.bin/tsc --noEmit; else missing tsc; fi
    fi
    if [ -f .dependency-cruiser.cjs ] && nbin depcruise; then run node_modules/.bin/depcruise --validate .dependency-cruiser.cjs .; fi
    if [ -f package-lock.json ] && have npm; then
      npm audit --audit-level=high --omit=dev || echo "[gate] WARNING: npm audit reports high or critical vulnerabilities."
    fi
    if have semgrep; then run semgrep scan --config auto --error --quiet "${FILES[@]}"; fi
  fi
fi

if collect '\.go$'; then
  if have gofmt; then
    unformatted="$(gofmt -l "${FILES[@]}")"
    if [ -n "$unformatted" ]; then
      echo "[gate] gofmt needed: $unformatted" >&2
      FAILED=1
    fi
    if [ "$SCOPE" = full ] && [ -f go.mod ]; then run go vet ./...; fi
  else
    missing go
  fi
fi

if collect '\.rs$'; then
  if have cargo; then
    run cargo fmt --all -- --check
    if [ "$SCOPE" = full ]; then run cargo clippy --all-targets -- -D warnings; fi
  else
    missing cargo
  fi
fi

if collect '\.php$'; then
  if have php; then
    for f in "${FILES[@]}"; do php -l "$f" >/dev/null || FAILED=1; done
  else
    missing php
  fi
fi

if collect '\.dart$'; then
  if have dart; then
    run dart format --output=none --set-exit-if-changed "${FILES[@]}"
    if [ "$SCOPE" = full ] && have flutter; then run flutter analyze; fi
  else
    missing dart
  fi
fi

if [ -f .clang-format ] && collect '\.(c|cc|cpp|cxx|h|hpp)$'; then
  if have clang-format; then run clang-format --dry-run --Werror "${FILES[@]}"; else missing clang-format; fi
fi

if collect '(\.sh$|^\.githooks/(pre-commit|commit-msg|pre-push)$)'; then
  for f in "${FILES[@]}"; do bash -n "$f" || FAILED=1; done
fi

exit "$FAILED"
