agy_synced_rules() {
  local manifest=${1%/*}/.skills-sync-manifest.json
  [[ -f $manifest && ! -L $manifest ]] || return 1
  command -v python3 >/dev/null || return 1
  # Only an unambiguous entry for this exact file can authorize replacement.
  python3 -I -S - "$manifest" "$2" <<'PY'
import json
import sys


def unique_keys(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError('duplicate key')
    return result


def reject_constant(value):
    raise ValueError(value)


try:
    with open(sys.argv[1], encoding='utf-8') as stream:
        manifest = json.load(stream, object_pairs_hook=unique_keys, parse_constant=reject_constant)
except (OSError, ValueError, RecursionError):
    sys.exit(1)

if not isinstance(manifest, dict) or ('files' in manifest and 'GEMINI.md' in manifest):
    sys.exit(1)
files = manifest.get('files', manifest)
if not isinstance(files, dict):
    sys.exit(1)
entry = files.get('GEMINI.md')
if isinstance(entry, dict):
    digests = [entry[key] for key in ('sha256', 'hash') if key in entry]
    sys.exit(0 if digests == [sys.argv[2]] else 1)
sys.exit(0 if entry == sys.argv[2] else 1)
PY
}

render_agy_cloud_role() {
  [[ -f $1 && ! -L $1 ]] || fail "Invalid source: $1"
  sed -E '1,/^---$/ {
    /^tools: / {
      s/(\[|, )read_file(,|\])/\1view_file\2/
      s/(\[|, )edit_file(,|\])/\1replace_file_content\2/
      s/(\[|, )write_file(,|\])/\1write_to_file\2/
    }
  }' "$1"
}

plan_install() {
  root=${project:-${GEMINI_HOME:-$HOME/.gemini}}
  local file roles=(agents/developer.md agents/verifier.md agents/reviewer.md)
  local config=$root/config
  if [[ -n $project ]]; then config=$root/.agents; fi
  local plugin=$config/plugins/context
  local rule=$plugin/rules/AGENTS.md addendum=$peer/agy/GEMINI-ADDENDUM.md

  # Existing plugins already supply the addendum. Do not load it twice.
  if [[ ( $mode == local || -n $project ) && -f $plugin/plugin.json && ( -e $rule || -L $rule ) ]]; then
    add_file "$peer/AGENTS.md" "$root/GEMINI.md"
    if [[ $mode == local && -z $project ]]; then
      [[ -f $addendum && ! -L $addendum ]] || fail "Invalid source: $addendum"
      local original=$peer/agy/rules/AGENTS.md
      [[ ! -L $peer/agy/rules && -L $original && $(readlink "$original") == ../GEMINI-ADDENDUM.md ]] || fail "Invalid source: $original"
      if [[ ! -L $plugin ]]; then
        [[ ! -L $plugin/rules && -L $rule && $(readlink "$rule") == "$original" ]] || fail "Conflict: $rule"
      fi
    else
      add_file "$addendum" "$rule" copy
    fi
  else
    bash "$peer/agy/render-gemini-md.sh" > "$stage/GEMINI.md"
    if [[ $mode == remote && -z $project ]]; then
      add_file "$stage/GEMINI.md" "$root/GEMINI.md" copy agy_synced_rules
      root=$HOME/.agents
      add_skills "$root/skills"
      for file in "${roles[@]}"; do
        render_agy_cloud_role "$peer/agy/$file" > "$stage/agy-${file##*/}"
        add_file "$stage/agy-${file##*/}" "$root/$file"
      done
      return
    fi
    add_file "$stage/GEMINI.md" "$root/GEMINI.md" copy
  fi

  local files=("${roles[@]}" plugin.json)

  if [[ $mode == local && -z $project ]]; then
    add_file "$peer/agy/.geminiignore" "$root/.geminiignore"
    add_file "$peer/agy/settings.json" "$root/antigravity-cli/settings.json"
    # The existing plugin link already exposes both the roles and the skills.
    if [[ -L $plugin && $(readlink "$plugin") == "$peer/agy" ]]; then
      [[ $plugin/skills -ef $peer/skills ]] || fail "Broken plugin skills: $plugin/skills"
      for file in "${files[@]}"; do
        [[ -f $plugin/$file ]] || fail "Missing Agy component: $file"
      done
      add_file "$peer/agy" "$plugin"
      return
    fi
  fi

  # Adding a manifest must not activate unrelated hooks, servers or roles.
  if [[ -d $plugin && ! -e $plugin/plugin.json ]]; then
    local unexpected exclude=()
    for file in "${files[@]}"; do exclude+=('!' -path "./$file"); done
    unexpected=$(cd "$plugin" && find . ! -type d "${exclude[@]}" -print)
    [[ -z $unexpected ]] || fail "Conflict: unexpected files in $plugin"
  fi

  # Agy ignores workspace manifests linked outside the project.
  local kind=$mode
  if [[ -n $project ]]; then kind=copy; fi
  for file in "${files[@]}"; do
    add_file "$peer/agy/$file" "$plugin/$file" "$kind"
  done
  add_skills "$config/skills"
}
