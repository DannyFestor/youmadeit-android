#!/usr/bin/env bash
# Runs one quality gate. With AI_AGENT set, a passing gate prints one summary line
# and a failing gate prints its findings and then one summary line. Without it,
# the gate prints everything its tool reports.
#
# Usage: scripts/gate.sh <gate name> <command> [args...]
set -uo pipefail

name="$1"
shift

if [ -z "${AI_AGENT:-}" ]; then
    "$@"
    exit $?
fi

gradle_boilerplate='^\* Try:$|^> Run with --|^> Get more help|^BUILD FAILED|actionable task|^Configuration cache|^=+$'

if output=$("$@" 2>&1); then
    echo "${name}: passed"
else
    status=$?
    printf '%s\n' "${output}" | grep -Ev "${gradle_boilerplate}" | awk '!seen[$0]++ || /^$/'
    echo "${name}: FAILED"
    exit "${status}"
fi
