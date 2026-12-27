#!/usr/bin/env bash
set -eo pipefail

usage() {
  cat <<'EOF'
Usage: bash setup.sh [--target NAME ...] [--mode local|remote] [--project DIR]
                     [--dry-run | --check]
  --target NAME  claude, agy, codex, pi or opencode. Repeat for multiple targets.
                 Default: detect installed CLIs. Required for remote setup.
  --mode local   Link to a persistent checkout where possible (default).
  --mode remote  Install standalone copies without personal settings or CLI probes.
  --project DIR  Install in this existing project instead of the user's config.
  --dry-run      Preview changes and report conflicts without installing.
  --check        Exit nonzero if files are missing, different or unsafe.
EOF
}

fail() {
  printf 'Peer: %s\n' "$*" >&2
  exit 1
}

add_target() {
  case "$1" in
    claude|agy|codex|pi|opencode) ;;
    *) fail "Unknown target: $1" ;;
  esac
  case " ${targets[*]} " in
    *" $1 "*) return ;;
  esac
  targets+=("$1")
}

mode=local
action=install
project=
targets=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --dry-run|--check)
      [[ $action == install ]] || fail 'Choose either --dry-run or --check.'
      action=${1#--}
      ;;
    --mode|--target|--project)
      [[ -n ${2:-} && $2 != -* ]] || fail "Missing value for $1"
      case "$1" in
        --target) add_target "$2" ;;
        --mode) mode=$2 ;;
        --project) project=$(CDPATH= cd -P -- "$2" && pwd -P) || fail "Invalid project: $2" ;;
      esac
      shift ;;
    *) fail "Unknown option: $1" ;;
  esac
  shift
done

[[ $mode == local || $mode == remote ]] || fail "Invalid mode: $mode"
if [[ ${#targets[@]} == 0 ]]; then
  [[ $mode == local ]] || fail 'Remote setup requires --target.'
  for cli in claude agy codex pi opencode; do
    if command -v "$cli" >/dev/null 2>&1; then add_target "$cli"; fi
  done
  [[ ${#targets[@]} -gt 0 ]] || fail 'No supported CLI detected. Specify --target.'
fi

if [[ -z $project ]]; then
  [[ ${HOME:-} == /* && $HOME != / ]] || fail 'Set HOME to an absolute user directory.'
fi
peer=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
stage=$(mktemp -d "${TMPDIR:-/tmp}/peer.XXXXXXXX")
pending=()
cleanup() {
  local file
  for file in "${pending[@]}"; do rm -f -- "$file"; done
  rm -rf -- "$stage"
}
trap cleanup EXIT

# Build one plan across all targets before touching any destination.
sources=()
destinations=()
kinds=()
roots=()
sync_checks=()
add_file() {
  local src=$1 dst=$2 kind=${3:-$mode} sync_check=${4:-} i
  [[ ! -L $src && ( -f $src || ( $kind == local && -d $src ) ) ]] || fail "Invalid source: $src"
  [[ $root == /* && $root != / && $root != */../* && $root != */.. && $dst == "$root/"* ]] || fail "Invalid installation root: $root"

  for i in "${!destinations[@]}"; do
    if [[ ${destinations[i]} == "$dst" ]]; then
      [[ ${sources[i]} == "$src" && ${kinds[i]} == "$kind" && ${sync_checks[i]} == "$sync_check" ]] || fail "Conflicting targets: $dst"
      return
    fi
  done
  sources+=("$src")
  destinations+=("$dst")
  kinds+=("$kind")
  roots+=("$root")
  sync_checks+=("$sync_check")
}

skills=(address-review code-review handoff implement-change refine-task write-artifact)
add_skills() {
  local dir=$1 src=${2:-$peer/skills} prefix=${3:-} name file
  for name in "${skills[@]}"; do
    name=$prefix$name
    if [[ $mode == local ]]; then
      add_file "$src/$name" "$dir/$name"
      continue
    fi
    add_file "$src/$name/SKILL.md" "$dir/$name/SKILL.md"
    for file in "$src/$name"/references/*.md; do
      [[ -f $file ]] || continue
      add_file "$file" "$dir/$name/references/${file##*/}"
    done
  done
}

source "$peer/check-skill.sh"
[[ ! -L $peer/skills ]] || fail 'Expected a standalone skills directory.'
for name in "${skills[@]}"; do
  check_skill "$peer/skills/$name" "$name"
done

printf 'Peer %s: %s (%s)\n' "$action" "$mode" "${project:-user}"
for target in "${targets[@]}"; do
  printf 'Target: %s\n' "$target"
  source "$peer/$target/install.sh"
  plan_install
done

# Compare current bytes with a trusted installation or platform sync record.
digest() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum < "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 < "$1" | cut -d ' ' -f 1
  fi
}

check_parents() {
  local dir=${1%/*}
  while [[ -n $dir ]]; do
    if [[ -L $dir || ( -e $dir && ! -d $dir ) ]]; then fail "Unsafe directory: $dir"; fi
    dir=${dir%/*}
  done
}

records=()
previous=()
record_copy() {
  local manifest=$root/.peer-manifest key=${dst#"$root/"} index=0 old hash current
  # Different configuration roots can name the same directory before it exists.
  while [[ $manifest == *//* || $manifest == */./* ]]; do
    manifest=${manifest//\/\//\/}
    manifest=${manifest//\/.\//\/}
  done
  while [[ $index -lt ${#records[@]} && ${records[index]} != "$manifest" ]]; do
    index=$((index + 1))
  done
  local draft=$stage/manifest.$index
  if [[ ! -f $draft ]]; then
    records+=("$manifest")
    if [[ -L $manifest || ( -e $manifest && ! -f $manifest ) ]]; then fail "Unsafe manifest: $manifest"; fi
    if [[ -f $manifest ]]; then
      [[ $(head -n 1 "$manifest") == 'Peer v1' ]] || fail "Unknown manifest: $manifest"
      cat "$manifest" > "$draft"
      cp "$draft" "$stage/original.$index"
    else
      printf 'Peer v1\n' > "$draft"
    fi
  fi

  old=$(awk -v key="$key" 'substr($0, 66) == key {print $1}' "$draft")
  if [[ -e $dst ]]; then
    current=$(digest "$dst")
    if [[ -n $old && $current == "$old" ]]; then
      sync_checks[i]=
    elif [[ -n ${sync_checks[i]} ]] && "${sync_checks[i]}" "$dst" "$current"; then
      if [[ $action != check ]]; then
        printf 'Peer: Warning: replacing platform-synced %s with Peer rules.\n' "$dst" >&2
      fi
    else
      fail "Conflict: $dst (unmanaged or edited)"
    fi
    previous[i]=$current
  fi
  if [[ -n $old ]]; then
    awk -v key="$key" 'substr($0, 66) != key' "$draft" > "$draft.new"
    mv "$draft.new" "$draft"
  fi
  hash=$(digest "$src")
  printf '%s %s\n' "$hash" "$key" >> "$draft"
}

changes=()
for i in "${!destinations[@]}"; do
  dst=${destinations[i]}
  src=${sources[i]}
  root=${roots[i]}
  check_parents "$dst"
  if [[ ${kinds[i]} == local ]]; then
    if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then continue; fi
    [[ ! -L $dst && ! -e $dst ]] || fail "Conflict: $dst (expected a link to $src)"
    op=link
  else
    [[ ! -L $dst && ( ! -e $dst || -f $dst ) ]] || fail "Conflict: $dst (expected a file)"
    if [[ -f $dst ]] && cmp -s "$src" "$dst"; then continue; fi
    record_copy
    op=copy
  fi
  changes+=("$i")
  printf '  %s %s\n' "$op" "$dst"
done

if [[ ${#changes[@]} == 0 ]]; then
  printf 'Peer files match. Session loading was not checked.\n'
  exit 0
fi
case "$action" in
  check) fail 'Installation is missing or out of date.' ;;
  dry-run) exit 0 ;;
esac

# Stage in each destination directory so a write denial precedes publication.
for i in "${!records[@]}"; do
  index=${#destinations[@]}
  changes+=("$index")
  destinations+=("${records[i]}")
  sources+=("$stage/manifest.$i")
  kinds+=(copy)
  if [[ -f $stage/original.$i ]]; then previous[index]=$(digest "$stage/original.$i"); fi
done
for i in "${changes[@]}"; do
  dst=${destinations[i]}
  mkdir -p -- "${dst%/*}"
  if [[ ${kinds[i]} != local ]]; then
    pending[i]=$(mktemp "${dst%/*}/.peer.XXXXXXXX")
    cat "${sources[i]}" > "${pending[i]}"
  fi
done

for i in "${changes[@]}"; do
  dst=${destinations[i]}
  check_parents "$dst"
  if [[ -n ${previous[i]} ]]; then
    if [[ -n ${sync_checks[i]} ]]; then
      "${sync_checks[i]}" "$dst" "${previous[i]}" || fail "Sync record changed during setup: $dst"
    fi
    [[ ! -L $dst && -f $dst && $(digest "$dst") == "${previous[i]}" ]] || fail "Changed during setup: $dst"
    mv -f "${pending[i]}" "$dst"
  else
    [[ ! -e $dst && ! -L $dst ]] || fail "Appeared during setup: $dst"
    if [[ ${kinds[i]} == local ]]; then
      ln -s "${sources[i]}" "$dst"
    else
      ln "${pending[i]}" "$dst"
    fi
  fi
done
printf 'Peer installed. Start a new session to load it.\n'
