#!/usr/bin/env bash
# PostToolUse hook: formats the Kotlin file an agent just edited. Reads the tool call as JSON on stdin.
set -Eeuo pipefail

trap 'echo "format-kotlin.sh: could not run ktlint" >&2; exit 2' ERR

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

file="$(sed -n 's/.*"file_path" *: *"\([^"]*\)".*/\1/p' | head -n 1)"
relative="${file#"${repo}"/}"

case "${relative}" in
    /*) exit 0 ;;
    build/* | */build/* | generated/* | */generated/*) exit 0 ;;
    *.kt | *.kts) ;;
    *) exit 0 ;;
esac

[ -f "${file}" ] || exit 0

version="$(sed -n 's/^ktlint = "\(.*\)"/\1/p' "${repo}/gradle/libs.versions.toml")"
expected_sha256="$(sed -n 's/^ktlintCliSha256 = "\(.*\)"/\1/p' "${repo}/gradle/libs.versions.toml")"
[ -n "${version}" ] && [ -n "${expected_sha256}" ]
jar="${repo}/.gradle/ktlint/ktlint-cli-${version}-all.jar"

download_ktlint() {
    local url="https://repo1.maven.org/maven2/com/pinterest/ktlint/ktlint-cli/${version}/ktlint-cli-${version}-all.jar"
    local partial
    mkdir -p "$(dirname "${jar}")"
    partial="$(mktemp "${jar}.XXXXXX")"
    if ! curl --fail --silent --show-error --location --output "${partial}" "${url}" ||
        ! printf '%s  %s\n' "${expected_sha256}" "${partial}" | shasum -a 256 --check --status; then
        rm -f "${partial}"
        return 1
    fi
    mv "${partial}" "${jar}"
}

[ -f "${jar}" ] || download_ktlint

if ! java -jar "${jar}" --format "${file}" > /dev/null 2>&1; then
    java -jar "${jar}" "${file}" >&2 || true
    exit 2
fi
