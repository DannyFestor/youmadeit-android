#!/usr/bin/env bash
# Usage: scripts/android-lint.sh <gradle command...>
set -uo pipefail

if [ -z "${AI_AGENT:-}" ]; then
    exec "$@" lint
fi

rm -f app/build/reports/lint-results-*.txt

if output=$("$@" lint 2>&1); then
    exit 0
else
    status=$?
    if compgen -G 'app/build/reports/lint-results-*.txt' >/dev/null; then
        cat app/build/reports/lint-results-*.txt
    else
        printf '%s\n' "${output}"
    fi
    exit "${status}"
fi
