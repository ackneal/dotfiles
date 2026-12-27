plan_install() {
  root=${project:-${GEMINI_HOME:-$HOME/.gemini}}
  local file roles=(agents/developer.md agents/verifier.md agents/reviewer.md)
  if [[ $mode == remote && -z $project ]]; then
    # Keep delegation in the global instructions instead of relying on a Cloud plugin.
    for file in AGENTS.md agy/rules/AGENTS.md; do
      [[ -f $peer/$file && ! -L $peer/$file ]] || fail "Invalid source: $peer/$file"
    done
    {
      cat "$peer/AGENTS.md"
      printf '\n'
      cat "$peer/agy/rules/AGENTS.md"
    } > "$stage/GEMINI.md"
    add_file "$stage/GEMINI.md" "$root/GEMINI.md"

    root=$HOME/.agents
    add_skills "$root/skills"
    for file in "${roles[@]}"; do
      add_file "$peer/agy/$file" "$root/$file"
    done
    return
  fi

  local config=$root/config
  if [[ -n $project ]]; then config=$root/.agents; fi
  local plugin=$config/plugins/context
  local files=(rules/AGENTS.md "${roles[@]}" plugin.json)

  add_file "$peer/AGENTS.md" "$root/GEMINI.md"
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
