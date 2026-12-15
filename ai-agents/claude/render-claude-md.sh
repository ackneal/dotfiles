#!/usr/bin/env bash
set -eo pipefail

usage() {
  printf 'Usage: bash %s [--cloud]\n' "$0"
  printf 'Render CLAUDE.md from shared AGENTS.md and Claude-specific addendum to stdout.\n'
  printf 'Pass --cloud to rewrite peer: skill/agent references to flattened peer- names.\n'
}

cloud=0
if [[ $# -gt 1 ]]; then
  printf 'Too many arguments\n' >&2
  usage >&2
  exit 1
fi
if [[ $# -eq 1 ]]; then
  case "$1" in
    --cloud) cloud=1 ;;
    --help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
fi

claude_dir=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
agents_md="$(dirname -- "$claude_dir")/AGENTS.md"
addendum="$claude_dir/CLAUDE-ADDENDUM.md"

[[ -f "$agents_md" ]] || { printf 'Missing %s\n' "$agents_md" >&2; exit 1; }
[[ -f "$addendum" ]] || { printf 'Missing %s\n' "$addendum" >&2; exit 1; }

cat -- "$agents_md"
printf '\n'
if [[ $cloud -eq 1 ]]; then
  sed 's/`peer:\([a-z0-9][a-z0-9-]*\)`/`peer-\1`/g' "$addendum"
else
  cat -- "$addendum"
fi
