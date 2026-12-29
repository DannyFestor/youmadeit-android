#!/usr/bin/env bash
# Usage: scripts/gate.sh <gate name> <command> [args...]
set -uo pipefail

name="$1"
shift

drop_gradle_boilerplate() {
    grep -Eiv '^> Task |^\* Try:$|^> Run with --|^> Get more help|^BUILD FAILED|actionable task|configuration cache|^\[Incubating\]|^Successfully generated |^FAILURE: |^\* What went wrong:|^Execution failed for task|^[0-9]+: Task failed|^> Analysis failed with|^-{5,}$|^=+$'
}

drop_repeated_findings() {
    awk '!/^([ewi]: |See )/ || !seen[$0]++' | cat -s
}

if [ -z "${AI_AGENT:-}" ]; then
    "$@"
    exit $?
fi

if output=$("$@" 2>&1); then
    echo "${name}: passed"
else
    status=$?
    printf '%s\n' "${output}" | drop_gradle_boilerplate | drop_repeated_findings
    echo "${name}: FAILED"
    exit "${status}"
fi
