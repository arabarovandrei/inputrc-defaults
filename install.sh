#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/blocks.sh
source "$script_dir/lib/blocks.sh"

usage() {
  cat <<'USAGE'
Usage: ./install.sh [options]

Options:
  --dry-run       show what would change
  --target PATH   inputrc destination (default: ~/.inputrc)
  -h, --help      show this help
USAGE
}

main() {
  local dry_run=0
  local target="$HOME/.inputrc"

  while (($# > 0)); do
    case "$1" in
      --dry-run)
        dry_run=1
        ;;
      --target)
        shift
        target="${1:?--target needs a path}"
        ;;
      -h|--help)
        usage
        return 0
        ;;
      *)
        log "unknown option: $1"
        usage >&2
        return 2
        ;;
    esac
    shift
  done

  target="$(expand_path "$target")"
  validate_json "$script_dir/config/defaults.json"
  install_file "$script_dir/.inputrc" "$target" ".bak" "$dry_run"

  if [[ "$dry_run" == "1" ]]; then
    printf 'dry run complete\n'
  else
    printf 'open a new shell or run: bind -f %s\n' "$target"
  fi
}

main "$@"
