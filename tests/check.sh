#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/blocks.sh
source "$root/lib/blocks.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$*"
}

for script in "$root/install.sh" "$root/lib/blocks.sh" "$root/tests/check.sh"; do
  bash -n "$script"
done
pass "bash syntax"

grep -q 'history-search-backward' "$root/.inputrc" || fail "missing backward search"
grep -q 'history-search-forward' "$root/.inputrc" || fail "missing forward search"
grep -q 'reverse-search-history' "$root/.inputrc" || fail "missing reverse search"
pass "inputrc bindings"

validate_json "$root/config/defaults.json"
pass "defaults json"

"$root/install.sh" --dry-run --target "$tmp/inputrc" >"$tmp/out" 2>&1
grep -q 'would install' "$tmp/out" || fail "dry run did not report"
[[ ! -e "$tmp/inputrc" ]] || fail "dry run wrote inputrc"
pass "dry run"

printf 'old\n' > "$tmp/inputrc"
"$root/install.sh" --target "$tmp/inputrc" >/dev/null 2>&1
cmp -s "$root/.inputrc" "$tmp/inputrc" || fail "inputrc mismatch"
ls "$tmp"/inputrc.bak.* >/dev/null 2>&1 || fail "missing backup"
pass "install and backup"

printf 'all checks passed\n'
