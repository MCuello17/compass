# Shared by the git hooks and scripts/privacy-scan.sh. Sourced, not run.

repo_root=$(git rev-parse --show-toplevel)
blocklist="$repo_root/private/blocklist.txt"

fail() {
  printf 'privacy check: %b\n' "$1" >&2
  printf 'Remove the data, not the check. Never use --no-verify.\n' >&2
  exit 1
}

require_gitleaks() {
  command -v gitleaks >/dev/null 2>&1 || fail "gitleaks is not installed (brew install gitleaks)."
}

# Prints "<label>: matches blocklist line N" for each hit; returns 1 on any hit.
check_blocklist() {
  text_file=$1
  label=$2
  if [ ! -f "$blocklist" ]; then
    printf 'privacy check: %s is missing, skipping the blocklist check.\n' "$blocklist" >&2
    return 0
  fi
  hits=0
  line_no=0
  while IFS= read -r entry || [ -n "$entry" ]; do
    line_no=$((line_no + 1))
    entry=$(printf '%s' "$entry" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    case "$entry" in '' | '#'*) continue ;; esac
    if grep -qiF -- "$entry" "$text_file"; then
      printf '%s: matches blocklist line %s\n' "$label" "$line_no" >&2
      hits=1
    fi
  done <"$blocklist"
  return $hits
}

check_text_for_secrets() {
  require_gitleaks
  gitleaks stdin --no-banner --redact --log-level error <"$1" >&2
}
