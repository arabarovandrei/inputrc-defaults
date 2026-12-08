#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

out="$tmp/out.txt"
"$root/install.sh" --dry-run --target "$tmp/inputrc" --config-target "$tmp/settings.json" >"$out" 2>&1
grep -q 'would install' "$out"
[[ ! -e "$tmp/inputrc" ]]
[[ ! -e "$tmp/settings.json" ]]
printf 'dry run leaves targets untouched\n'
