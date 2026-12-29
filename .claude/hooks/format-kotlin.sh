#!/usr/bin/env bash
# PostToolUse hook: formats the one Kotlin file an agent just edited, with the
# ktlint CLI. It reads the tool call as JSON on stdin and never starts Gradle.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

file="$(sed -n 's/.*"file_path" *: *"\([^"]*\)".*/\1/p' | head -n 1)"

case "${file}" in
    */build/* | */generated/*) exit 0 ;;
    *.kt | *.kts) ;;
    *) exit 0 ;;
esac

[ -f "${file}" ] || exit 0

version="$(sed -n 's/^ktlint = "\(.*\)"/\1/p' "${repo}/gradle/libs.versions.toml")"
jar="${repo}/.gradle/ktlint/ktlint-cli-${version}-all.jar"

download_ktlint() {
    local url="https://repo1.maven.org/maven2/com/pinterest/ktlint/ktlint-cli/${version}/ktlint-cli-${version}-all.jar"
    local partial="${jar}.partial"
    mkdir -p "$(dirname "${jar}")"
    curl --fail --silent --show-error --location --output "${partial}" "${url}"
    echo "$(curl --fail --silent --location "${url}.sha256")  ${partial}" | shasum -a 256 --check --status
    mv "${partial}" "${jar}"
}

[ -f "${jar}" ] || download_ktlint

cd "${repo}"
if ! findings="$(java -jar "${jar}" --format "${file}" 2>&1)"; then
    printf '%s\n' "${findings}" >&2
    exit 2
fi
