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

  if [ -L "$target_skills_dir" ]; then
    echo "Notice: $target_skills_dir is a symlink; attempting to replace with a real directory."
    rm -f "$target_skills_dir" 2>/dev/null || true
  fi

  if [ -L "$target_skills_dir" ]; then
    echo "Error: $target_skills_dir is still a symlink (cannot remove due to permissions). Skipping to prevent self-referential linking." >&2
    return 1
  fi

  mkdir -p "$target_skills_dir"
  for skill_dir in "$DOTFILES_DIR/skills"/*; do
    [ -d "$skill_dir" ] || continue
    [ -f "$skill_dir/SKILL.md" ] || continue
    local name=$(basename "$skill_dir")
    ln -sfnv "$skill_dir" "$target_skills_dir/$name"
  done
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

  mkdir -p "$GEMINI_DIR/config/plugins" "$GEMINI_DIR/skills" "$GEMINI_DIR/antigravity-cli"

  if [ -f "$GEMINI_DIR/GEMINI.md" ] && [ ! -L "$GEMINI_DIR/GEMINI.md" ]; then
    cp "$GEMINI_DIR/GEMINI.md" "$GEMINI_DIR/GEMINI.md.bak"
  fi

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$GEMINI_DIR/GEMINI.md"
  ln -sfnv "$DOTFILES_DIR/agy/.geminiignore" "$GEMINI_DIR/.geminiignore"
  ln -sfnv "$DOTFILES_DIR/agy/settings.json" "$GEMINI_DIR/antigravity-cli/settings.json"

  agy plugin install "$DOTFILES_DIR/agy"

  link_skills "$GEMINI_DIR/skills"
else
  echo "agy CLI not found. Skipping Gemini setup."
fi

if command -v pi >/dev/null 2>&1; then
  PI_DIR="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
  echo "pi found. Setting up configurations in: $PI_DIR"

  mkdir -p "$PI_DIR/skills"

  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$PI_DIR/AGENTS.md"
  ln -sfnv "$DOTFILES_DIR/pi/SYSTEM.md" "$PI_DIR/SYSTEM.md"
  link_skills "$PI_DIR/skills"
else
  echo "pi CLI not found. Skipping pi setup."
fi

if command -v claude >/dev/null 2>&1; then
  CLAUDE_DIR="$HOME/.claude"
  echo "claude found. Setting up configurations in: $CLAUDE_DIR"

  mkdir -p "$CLAUDE_DIR"
  ln -sfnv "$DOTFILES_DIR/AGENTS.md" "$CLAUDE_DIR/CLAUDE.md"
  link_skills "$CLAUDE_DIR/skills"
else
  echo "claude CLI not found. Skipping Claude setup."
fi

echo "✓ Setup completed successfully!"
