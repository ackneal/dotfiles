plan_install() {
  root=${project:-${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}}
  local config=${project:+$project/.pi}
  config=${config:-$root}
  add_file "$peer/AGENTS.md" "$root/AGENTS.md"
  add_file "$peer/pi/SYSTEM.md" "$config/SYSTEM.md"
  add_skills "$config/skills"
}
