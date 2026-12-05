#!/bin/sh
# Usage: scripts/privacy-scan.sh [file]   (reads stdin without a file)
set -eu
. "$(git rev-parse --show-toplevel)/.githooks/lib.sh"

text=$(mktemp)
trap 'rm -f "$text"' EXIT
cat "${1:--}" >"$text"

check_text_for_secrets "$text" || fail "possible secret found."
check_blocklist "$text" "${1:-stdin}" || fail "blocklisted strings found."
printf 'privacy check: clean\n'
