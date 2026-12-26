plan_install() {
  root=${project:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}
  local config=$root
  if [[ -n $project ]]; then
    config=$project/.opencode
  elif [[ $mode == local ]]; then
    if command -v opencode >/dev/null 2>&1; then
      local detected
      detected=$(opencode debug paths 2>/dev/null | awk '$1 == "config" {sub(/^config[[:space:]]+/, ""); print; exit}') || detected=
      root=${detected:-$root}
      config=$root
    fi
    add_file "$peer/opencode/opencode.json" "$root/opencode.json"
    add_file "$peer/opencode/oh-my-opencode-slim.json" "$root/oh-my-opencode-slim.json"
  fi
  add_file "$peer/AGENTS.md" "$root/AGENTS.md"
  add_skills "$config/skills"
}
