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

for script in "$root/install.sh" "$root/lib/blocks.sh" "$root/tests/check.sh" "$root/tests/test_dry_run.sh"; do
  bash -n "$script"
done
pass "bash syntax"

grep -q 'history-search-backward' "$root/.inputrc" || fail "missing backward search"
grep -q 'history-search-forward' "$root/.inputrc" || fail "missing forward search"
grep -q 'reverse-search-history' "$root/.inputrc" || fail "missing reverse search"
grep -q 'set history-size 10000' "$root/.inputrc" || fail "missing history size"
pass "inputrc bindings"

validate_json "$root/config/defaults.json"
python3 - "$root/config/defaults.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

assert data["inputrc"]["history_size"] == 10000
assert data["install"]["backup_suffix"] == ".bak"
PY
pass "defaults json"

"$root/install.sh" --dry-run --target "$tmp/inputrc" --config-target "$tmp/settings.json" >"$tmp/out" 2>&1
grep -q 'would install' "$tmp/out" || fail "dry run did not report"
[[ ! -e "$tmp/inputrc" ]] || fail "dry run wrote inputrc"
[[ ! -e "$tmp/settings.json" ]] || fail "dry run wrote settings"
pass "dry run"

printf 'old\n' > "$tmp/inputrc"
"$root/install.sh" --target "$tmp/inputrc" --config-target "$tmp/settings.json" >/dev/null 2>&1
cmp -s "$root/.inputrc" "$tmp/inputrc" || fail "inputrc mismatch"
cmp -s "$root/config/defaults.json" "$tmp/settings.json" || fail "settings mismatch"
ls "$tmp"/inputrc.bak.* >/dev/null 2>&1 || fail "missing inputrc backup"
pass "install and backup"

"$root/install.sh" --target "$tmp/inputrc" --config-target "$tmp/settings.json" >/dev/null 2>&1
cmp -s "$root/.inputrc" "$tmp/inputrc" || fail "second install changed inputrc"
pass "idempotent install"

"$root/tests/test_dry_run.sh" >/dev/null
pass "dry run regression"

printf 'all checks passed\n'
