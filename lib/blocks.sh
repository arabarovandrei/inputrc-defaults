#!/usr/bin/env bash
# Shared helpers for the inputrc installer. Source this file; do not run it.

repo_root() {
  local here
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  printf '%s\n' "$here"
}

log() {
  printf '%s\n' "$*" >&2
}

expand_path() {
  local value="$1"
  case "$value" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${value#~/}" ;;
    *) printf '%s\n' "$value" ;;
  esac
}

backup_file() {
  local target="$1"
  local suffix="${2:-.bak}"
  local stamp backup
  if [[ ! -e "$target" ]]; then
    return 0
  fi
  stamp="$(date +%Y%m%d%H%M%S)"
  backup="${target}${suffix}.${stamp}"
  cp -p "$target" "$backup"
  printf '%s\n' "$backup"
}

install_file() {
  local source="$1"
  local target="$2"
  local suffix="${3:-.bak}"
  local dry_run="${4:-0}"
  local backup
  if [[ ! -f "$source" ]]; then
    log "missing source: $source"
    return 1
  fi
  if [[ "$dry_run" == "1" ]]; then
    printf 'would install %s -> %s\n' "$source" "$target"
    return 0
  fi
  mkdir -p "$(dirname "$target")"
  if [[ -e "$target" ]]; then
    backup="$(backup_file "$target" "$suffix")" || return 1
    log "backup: $backup"
  fi
  cp "$source" "$target"
  log "installed: $target"
}

validate_json() {
  local file="$1"
  python3 -m json.tool "$file" >/dev/null
}
