#!/bin/bash

DOTFILES_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# Color and style definitions
if [ -t 1 ] && [ -z "$NO_COLOR" ]; then
  GREEN="\033[1;32m"
  RED="\033[1;31m"
  GRAY_BG="\033[48;5;240;97m"
  DIM="\033[2;90m"
  BOLD="\033[1m"
  RESET="\033[0m"
else
  GREEN=""
  RED=""
  GRAY_BG=""
  DIM=""
  BOLD=""
  RESET=""
fi

TOTAL_ERRORS=0

safe_link() {
  local src="$1"
  local dst="$2"
  local label="$3"

  local err
  if err=$(ln -sfn "$src" "$dst" 2>&1); then
    echo -e "    ${GREEN}✓${RESET} $label"
    return 0
  else
    echo -e "    ${RED}✖${RESET} $label ${RED}(Error: $err)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
}

link_skills() {
  local target_skills_dir="$1"

  if [ -L "$target_skills_dir" ]; then
    if ! rm -f "$target_skills_dir" 2>&1; then
      echo -e "    ${RED}✖${RESET} skills ${RED}(Error: $target_skills_dir is a symlink and cannot be replaced)${RESET}"
      TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
      return 1
    fi
  fi

  if ! mkdir -p "$target_skills_dir" 2>&1; then
    echo -e "    ${RED}✖${RESET} skills ${RED}(Error: cannot create $target_skills_dir)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi

  local count=0
  local fail=0
  for skill_dir in "$DOTFILES_DIR/skills"/*; do
    [ -d "$skill_dir" ] || continue
    [ -f "$skill_dir/SKILL.md" ] || continue
    local name=$(basename "$skill_dir")
    if ln -sfn "$skill_dir" "$target_skills_dir/$name" 2>/dev/null; then
      count=$((count + 1))
    else
      fail=$((fail + 1))
    fi
  done

  if [ "$fail" -eq 0 ]; then
    echo -e "    ${GREEN}✓${RESET} $count skills linked"
    return 0
  else
    echo -e "    ${RED}✖${RESET} skills ${RED}(Error: failed to link $fail of $((count + fail)) skills)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
    return 1
  fi
}

log_skip() {
  local name="$1"
  local cmd="$2"
  printf "  ${DIM}-${RESET} %-12b ${GRAY_BG} NOT INSTALLED ${RESET} ${DIM}CLI \"%s\" not found, skipped${RESET}\n" "${DIM}$name${RESET}" "$cmd"
}

echo -e "${BOLD}Setting up AI Agent configurations...${RESET}\n"

# 1. OpenCode
if command -v opencode >/dev/null 2>&1; then
  OPENCODE_DIR=$(opencode debug paths 2>/dev/null | awk '$1 == "config" {print $2}')
  [ -z "$OPENCODE_DIR" ] && OPENCODE_DIR="$HOME/.config/opencode"

  echo -e "  ${BOLD}OpenCode${RESET}"
  mkdir -p "$OPENCODE_DIR"
  safe_link "$DOTFILES_DIR/AGENTS.md" "$OPENCODE_DIR/AGENTS.md" "AGENTS.md"
  safe_link "$DOTFILES_DIR/opencode/opencode.json" "$OPENCODE_DIR/opencode.json" "opencode.json"
  safe_link "$DOTFILES_DIR/opencode/oh-my-opencode-slim.json" "$OPENCODE_DIR/oh-my-opencode-slim.json" "oh-my-opencode-slim.json"
  link_skills "$OPENCODE_DIR/skills"
else
  log_skip "OpenCode" "opencode"
fi

# 2. Gemini (Agy)
if command -v agy >/dev/null 2>&1; then
  GEMINI_DIR="${GEMINI_HOME:-$HOME/.gemini}"

  echo -e "  ${BOLD}Gemini (agy)${RESET}"
  mkdir -p "$GEMINI_DIR/config/plugins" "$GEMINI_DIR/antigravity-cli"

  if [ -f "$GEMINI_DIR/GEMINI.md" ] && [ ! -L "$GEMINI_DIR/GEMINI.md" ]; then
    cp "$GEMINI_DIR/GEMINI.md" "$GEMINI_DIR/GEMINI.md.bak"
  fi

  safe_link "$DOTFILES_DIR/AGENTS.md" "$GEMINI_DIR/GEMINI.md" "GEMINI.md"
  safe_link "$DOTFILES_DIR/agy/.geminiignore" "$GEMINI_DIR/.geminiignore" ".geminiignore"
  safe_link "$DOTFILES_DIR/agy/settings.json" "$GEMINI_DIR/antigravity-cli/settings.json" "settings.json"
  safe_link "$DOTFILES_DIR/agy" "$GEMINI_DIR/config/plugins/context" "plugin: context (agents, skills, mcp)"
else
  log_skip "Gemini (agy)" "agy"
fi

# 3. Pi Agent
if command -v pi >/dev/null 2>&1; then
  PI_DIR="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"

  echo -e "  ${BOLD}Pi Agent${RESET}"
  mkdir -p "$PI_DIR"
  safe_link "$DOTFILES_DIR/AGENTS.md" "$PI_DIR/AGENTS.md" "AGENTS.md"
  safe_link "$DOTFILES_DIR/pi/SYSTEM.md" "$PI_DIR/SYSTEM.md" "SYSTEM.md"
  link_skills "$PI_DIR/skills"
else
  log_skip "Pi Agent" "pi"
fi

# 4. Claude Code
if command -v claude >/dev/null 2>&1; then
  CLAUDE_DIR="$HOME/.claude"

  echo -e "  ${BOLD}Claude Code${RESET}"
  mkdir -p "$CLAUDE_DIR/skills"
  if [ -d "$CLAUDE_DIR/CLAUDE.md" ]; then
    echo -e "    ${RED}✖${RESET} CLAUDE.md ${RED}(Error: $CLAUDE_DIR/CLAUDE.md is a directory)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
  elif ! CLAUDE_MD_TMP=$(mktemp "$CLAUDE_DIR/.CLAUDE.md.XXXXXX" 2>&1); then
    echo -e "    ${RED}✖${RESET} CLAUDE.md ${RED}(Error: $CLAUDE_MD_TMP)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
  elif ! CLAUDE_MD_ERR=$(bash "$DOTFILES_DIR/claude/render-claude-md.sh" 2>&1 > "$CLAUDE_MD_TMP"); then
    rm -f "$CLAUDE_MD_TMP"
    echo -e "    ${RED}✖${RESET} CLAUDE.md ${RED}(Error: $CLAUDE_MD_ERR)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
  elif ! CLAUDE_MD_ERR=$(mv -f "$CLAUDE_MD_TMP" "$CLAUDE_DIR/CLAUDE.md" 2>&1); then
    rm -f "$CLAUDE_MD_TMP"
    echo -e "    ${RED}✖${RESET} CLAUDE.md ${RED}(Error: $CLAUDE_MD_ERR)${RESET}"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
  else
    echo -e "    ${GREEN}✓${RESET} CLAUDE.md (rendered from AGENTS.md + claude/CLAUDE-ADDENDUM.md)"
  fi

  PEER_LINK="$CLAUDE_DIR/skills/peer"
  if [ -L "$PEER_LINK" ] && [ "$(readlink "$PEER_LINK")" = "$DOTFILES_DIR/claude" ]; then
    echo -e "    ${GREEN}✓${RESET} plugin: peer"
  elif [ -e "$PEER_LINK" ] || [ -L "$PEER_LINK" ]; then
    echo -e "    ${RED}✖${RESET} plugin: peer ($PEER_LINK already exists)"
    TOTAL_ERRORS=$((TOTAL_ERRORS + 1))
  else
    safe_link "$DOTFILES_DIR/claude" "$PEER_LINK" "plugin: peer"
  fi
else
  log_skip "Claude Code" "claude"
fi

echo ""
if [ "$TOTAL_ERRORS" -eq 0 ]; then
  echo -e "${GREEN}✔${RESET} ${BOLD}Setup completed successfully!${RESET}"
else
  echo -e "${RED}✖${RESET} ${BOLD}Setup completed with $TOTAL_ERRORS error(s). See details above.${RESET}"
  exit 1
fi
