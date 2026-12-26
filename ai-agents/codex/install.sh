plan_install() {
  root=${project:-${CODEX_HOME:-$HOME/.codex}}
  add_file "$peer/AGENTS.md" "$root/AGENTS.md"
  if [[ -n $project ]]; then
    add_skills "$project/.agents/skills"
  else
    add_skills "$root/skills"
  fi
}
