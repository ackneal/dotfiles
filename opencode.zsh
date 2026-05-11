#!/usr/bin/env zsh

# opencode-switch: Switch oh-my-openagent provider between github-copilot and anthropic
# Usage: opencode-switch [github-copilot|anthropic]
opencode-switch() {
  local script_dir="${${(%):-%x}:A:h}"
  local template="${script_dir}/opencode/oh-my-openagent.template.json"
  local target="${HOME}/.config/opencode/oh-my-openagent.json"
  local provider="$1"

  if [[ -z "$provider" ]]; then
    echo "Usage: opencode-switch [github-copilot|anthropic]"
    echo "  Config will be written to: $target"
    return 1
  fi

  if [[ "$provider" != "github-copilot" && "$provider" != "anthropic" ]]; then
    echo "Error: provider must be 'github-copilot' or 'anthropic'"
    return 1
  fi

  if [[ ! -f "$template" ]]; then
    echo "Error: template not found at $template"
    return 1
  fi

  # Ensure target directory exists
  mkdir -p "$(dirname "$target")"

  # Replace __PROVIDER__ in template and handle visual-engineering model
  if [[ "$provider" == "github-copilot" ]]; then
    sed 's/__PROVIDER__/github-copilot/g' "$template" > "$target"
  else
    # anthropic: replace __PROVIDER__, swap gemini → claude-sonnet-4-6,
    # then convert dot-notation versions (4.6) to dash-notation (4-6)
    sed 's/__PROVIDER__/anthropic/g' "$template" \
      | sed 's|anthropic/gemini-3\.1-pro-preview|anthropic/claude-sonnet-4-6|g' \
      | sed 's|\([0-9]\)\.\([0-9]\)|\1-\2|g' \
      > "$target"
  fi

  echo "✓ Switched to provider: $provider"
  echo "  Config written to: $target"
}

# Tab completion for opencode-switch
_opencode-switch() {
  local providers=(github-copilot anthropic)
  compadd -a providers
}
compdef _opencode-switch opencode-switch
