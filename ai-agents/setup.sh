#!/bin/bash

DOTFILES_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

link_items() {
  local src_dir="$1"
  local dest_dir="$2"
  local pattern="${3:-*}"

  if [ ! -d "$src_dir" ]; then
    return 0
  fi

  mkdir -p "$dest_dir"
  for item in "$src_dir"/$pattern; do
    [ -e "$item" ] || continue
    ln -sfnv "$item" "$dest_dir/$(basename "$item")"
  done
}

link_skills() {
  local target_skills_dir="$1"
  link_items "$DOTFILES_DIR/skills" "$target_skills_dir"
}

if command -v opencode >/dev/null 2>&1; then
  OPENCODE_DIR=$(opencode debug paths | awk '$1 == "config" {print $2}')
  if [ -z "$OPENCODE_DIR" ]; then
    OPENCODE_DIR="$HOME/.config/opencode"
  fi

  echo "OpenCode found. Setting up configurations in: $OPENCODE_DIR"

  mkdir -p "$OPENCODE_DIR/skills"

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$OPENCODE_DIR/AGENTS.md"
  ln -sfnv "$DOTFILES_DIR/opencode/opencode.json" "$OPENCODE_DIR/opencode.json"
  ln -sfnv "$DOTFILES_DIR/opencode/oh-my-opencode-slim.json" "$OPENCODE_DIR/oh-my-opencode-slim.json"

  link_skills "$OPENCODE_DIR/skills"
else
  echo "opencode CLI not found. Skipping OpenCode setup."
fi

if command -v agy >/dev/null 2>&1; then
  GEMINI_DIR="${GEMINI_HOME:-$HOME/.gemini}"
  echo "agy found. Setting up configurations in: $GEMINI_DIR"

  mkdir -p "$GEMINI_DIR/config/agents" "$GEMINI_DIR/skills" "$GEMINI_DIR/antigravity-cli"

  if [ -f "$GEMINI_DIR/GEMINI.md" ]; then
    cp "$GEMINI_DIR/GEMINI.md" "$GEMINI_DIR/GEMINI.md.bak"
  fi

  TMP_GEMINI_MD=$(mktemp)
  if [ -f "$DOTFILES_DIR/agy/GEMINI.md" ]; then
    awk '
      /\{AGENTS\.md\}/ {
        while ((getline line < agents_file) > 0) {
          print line
        }
        close(agents_file)
        next
      }
      { print }
    ' agents_file="$DOTFILES_DIR/AGENTS.md" "$DOTFILES_DIR/agy/GEMINI.md" > "$TMP_GEMINI_MD"
  else
    cp "$DOTFILES_DIR/AGENTS.md" "$TMP_GEMINI_MD"
  fi

  if [ -s "$TMP_GEMINI_MD" ]; then
    mv "$TMP_GEMINI_MD" "$GEMINI_DIR/GEMINI.md"
    echo "✓ Generated $GEMINI_DIR/GEMINI.md from agy/GEMINI.md template"
  else
    echo "Error: Failed to generate non-empty GEMINI.md" >&2
    rm -f "$TMP_GEMINI_MD"
  fi

  ln -sfnv "$DOTFILES_DIR/agy/.geminiignore" "$GEMINI_DIR/.geminiignore"
  ln -sfnv "$DOTFILES_DIR/agy/mcp_config.json" "$GEMINI_DIR/config/mcp_config.json"
  ln -sfnv "$DOTFILES_DIR/agy/settings.json" "$GEMINI_DIR/antigravity-cli/settings.json"

  link_items "$DOTFILES_DIR/agy/agents" "$GEMINI_DIR/config/agents" "*.md"
  link_skills "$GEMINI_DIR/skills"
else
  echo "agy CLI not found. Skipping Gemini setup."
fi

if command -v pi >/dev/null 2>&1; then
  PI_DIR="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
  echo "pi found. Setting up configurations in: $PI_DIR"

  mkdir -p "$PI_DIR/skills"

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$PI_DIR/AGENTS.md"
  link_skills "$PI_DIR/skills"
else
  echo "pi CLI not found. Skipping pi setup."
fi

echo "✓ Setup completed successfully!"
