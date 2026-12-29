#!/usr/bin/env bash
# Usage: scripts/android-lint.sh
set -uo pipefail

if [ -z "${AI_AGENT:-}" ]; then
    exec ./gradlew lint
fi

report_glob='app/build/intermediates/lint_intermediate_text_report/*/lintReport*/lint-results-*.txt'

remove_stale_reports() {
    rm -f ${report_glob}
}

print_findings() {
    local reports=(${report_glob})
    if [ -f "${reports[0]}" ]; then
        cat "${reports[@]}"
    else
        printf '%s\n' "$1"
    fi
}

remove_stale_reports
if output=$(./gradlew lint 2>&1); then
    exit 0
else
    status=$?
    print_findings "${output}"
    exit "${status}"
fi
