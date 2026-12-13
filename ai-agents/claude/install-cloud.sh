#!/usr/bin/env bash
set -eo pipefail

usage() {
  printf 'Usage: bash %s REPO [--skill NAME ...] [--agent NAME ...]\n' "$0"
  printf 'With no selectors, install all skills and agents. Selectors can be repeated.\n'
}

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

if [[ "${1:-}" == --help ]]; then
  usage
  exit 0
fi
if [[ $# -eq 0 ]]; then
  usage >&2
  exit 1
fi

plugin=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(CDPATH= cd -P -- "$1" && pwd -P)
shift
claude="$repo/.claude"
staging=$(mktemp -d)
pending=
trap 'rm -rf -- "$staging"; if [[ -n "$pending" ]]; then rm -rf -- "$pending"; fi' EXIT
components=()

rename_frontmatter() {
  local name=$1 src=$2
  awk -v name="$name" '
    NR == 1 && $0 == "---" { frontmatter = 1 }
    NR > 1 && $0 == "---" { frontmatter = 0 }
    frontmatter && $0 == "name: " name { $0 = "name: peer-" name; renamed++ }
    { print }
    END { if (renamed != 1) exit 1 }
  ' "$src"
}

stage_component() {
  local kind=$1 name=$2 component source unsupported staged
  [[ $name =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "Invalid component name: $name"

  case "$kind" in
    --skill)
      component="skills/peer-$name"
      [[ -d "$plugin/skills/$name" ]] || fail "Unknown skill: $name"
      source=$(CDPATH= cd -P -- "$plugin/skills/$name" && pwd -P)
      [[ -f "$source/SKILL.md" ]] || fail "Unknown skill: $name"
      case "$source/" in
        "$(dirname -- "$plugin")/"*) ;;
        *) fail "Skill resolves outside the source tree: $name" ;;
      esac
      unsupported=$(find "$source" ! -type d ! -type f -print)
      [[ -z $unsupported ]] || fail "Unsupported entries in skill $name: $unsupported"
      ;;
    --agent)
      source="$plugin/agents/$name.md"
      component="agents/peer-$name.md"
      [[ -f "$source" ]] || fail "Unknown agent: $name"
      [[ ! -L "$plugin/agents" && ! -L "$source" ]] || fail "Agent source must be a regular file: $name"
      ;;
    *) fail "Unknown option: $kind" ;;
  esac

  staged="$staging/$component"
  if [[ ! -e "$staged" ]]; then
    mkdir -p -- "$(dirname -- "$staged")"
    if [[ "$kind" == --skill ]]; then
      cp -R -- "$source" "$staged"
      rename_frontmatter "$name" "$source/SKILL.md" |
        sed 's@](\.\./\([a-z0-9][a-z0-9-]*\)/SKILL\.md)@](../peer-\1/SKILL.md)@g' > "$staged/SKILL.md" ||
        fail "Could not flatten skill: $name (expected name: $name in frontmatter)"
    elif [[ "$kind" == --agent ]]; then
      rename_frontmatter "$name" "$source" > "$staged" ||
        fail "Could not flatten agent: $name (expected name: $name in frontmatter)"
    fi
    components+=("$component")
  fi
}

if [[ $# -eq 0 ]]; then
  for skill in "$plugin"/skills/*; do
    [[ -f "$skill/SKILL.md" ]] || continue
    stage_component --skill "${skill##*/}"
  done
  for agent in "$plugin"/agents/*.md; do
    [[ -f "$agent" ]] || continue
    name=${agent##*/}
    stage_component --agent "${name%.md}"
  done
  [[ ${#components[@]} -gt 0 ]] || fail 'No skills or agents found'
else
  while [[ $# -gt 0 ]]; do
    kind=$1
    case "$kind" in
      --skill|--agent) ;;
      *) fail "Unknown option: $kind" ;;
    esac
    shift
    [[ $# -gt 0 && "$1" != -* ]] || fail "Missing name for: $kind"
    while [[ $# -gt 0 && "$1" != -* ]]; do
      stage_component "$kind" "$1"
      shift
    done
  done
fi

for component in "${components[@]}"; do
  destination="$claude/$component"
  parent=$(dirname -- "$destination")
  for directory in "$claude" "$parent"; do
    if [[ -L "$directory" || ( -e "$directory" && ! -d "$directory" ) ]]; then
      fail "Cannot install into: $directory"
    fi
  done

  if [[ -e "$destination" || -L "$destination" ]]; then
    staged="$staging/$component"
    if [[ -L "$destination" || ( -d "$staged" && ! -d "$destination" ) || ( -f "$staged" && ! -f "$destination" ) ]]; then
      fail "Conflict: $destination (existing entry left unchanged)"
    fi
    if [[ -d "$destination" && -n $(find "$destination" -type l -print) ]]; then
      fail "Conflict: $destination contains symlinks"
    fi
    diff -qr -- "$staged" "$destination" >/dev/null || fail "Conflict: $destination (existing entry left unchanged)"
  fi
done

for component in "${components[@]}"; do
  destination="$claude/$component"
  if [[ ! -e "$destination" ]]; then
    parent=$(dirname -- "$destination")
    mkdir -p -- "$parent"
    pending=$(mktemp -d "$parent/.peer-install.XXXXXX")
    cp -R -- "$staging/$component" "$pending/component"
    mv -- "$pending/component" "$destination"
    rmdir -- "$pending"
    pending=
  fi
  printf '%s\n' "$destination"
done
