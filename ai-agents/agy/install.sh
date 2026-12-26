plan_install() {
  root=${project:-${GEMINI_HOME:-$HOME/.gemini}}
  local config=$root/config file
  if [[ -n $project ]]; then config=$root/.agents; fi
  local plugin=$config/plugins/context
  local files=(rules/AGENTS.md agents/developer.md agents/verifier.md agents/reviewer.md plugin.json)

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
