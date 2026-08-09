#!/bin/bash

DOTFILES_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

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

  for skill_dir in "$DOTFILES_DIR/skills"/*; do
    if [ -d "$skill_dir" ]; then
      ln -sfnv "$skill_dir" "$OPENCODE_DIR/skills/$(basename "$skill_dir")"
    fi
  done
else
  echo "opencode CLI not found. Skipping OpenCode setup."
fi

if command -v agy >/dev/null 2>&1; then
  GEMINI_DIR="${GEMINI_HOME:-$HOME/.gemini}"
  echo "agy found. Setting up configurations in: $GEMINI_DIR"

  mkdir -p "$GEMINI_DIR/config/agents" "$GEMINI_DIR/skills" "$GEMINI_DIR/antigravity-cli"

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$GEMINI_DIR/GEMINI.md"
  ln -sfnv "$DOTFILES_DIR/agy/.geminiignore" "$GEMINI_DIR/.geminiignore"
  ln -sfnv "$DOTFILES_DIR/agy/mcp_config.json" "$GEMINI_DIR/config/mcp_config.json"
  ln -sfnv "$DOTFILES_DIR/agy/settings.json" "$GEMINI_DIR/antigravity-cli/settings.json"

  for agent_file in "$DOTFILES_DIR/agy/agents"/*.md; do
    if [ -f "$agent_file" ]; then
      ln -sfnv "$agent_file" "$GEMINI_DIR/config/agents/$(basename "$agent_file")"
    fi
  done

  for skill_dir in "$DOTFILES_DIR/skills"/*; do
    if [ -d "$skill_dir" ]; then
      ln -sfnv "$skill_dir" "$GEMINI_DIR/skills/$(basename "$skill_dir")"
    fi
  done
else
  echo "agy CLI not found. Skipping Gemini setup."
fi

if command -v pi >/dev/null 2>&1; then
  PI_DIR="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
  echo "pi found. Setting up configurations in: $PI_DIR"

  mkdir -p "$PI_DIR/skills"

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$PI_DIR/AGENTS.md"

  for skill_dir in "$DOTFILES_DIR/skills"/*; do
    if [ -d "$skill_dir" ]; then
      ln -sfnv "$skill_dir" "$PI_DIR/skills/$(basename "$skill_dir")"
    fi
  done
else
  echo "pi CLI not found. Skipping pi setup."
fi

echo "✓ Setup completed successfully!"
