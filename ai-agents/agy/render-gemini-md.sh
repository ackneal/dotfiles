#!/usr/bin/env bash
set -eo pipefail

agy=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
base=$agy/../AGENTS.md
addendum=$agy/GEMINI-ADDENDUM.md
for file in "$base" "$addendum"; do
  if [[ ! -f $file || -L $file ]]; then
    printf 'Invalid source: %s\n' "$file" >&2
    exit 1
  fi
done

cat "$base"
printf '\n'
cat "$addendum"
