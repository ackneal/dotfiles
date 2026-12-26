#!/usr/bin/env bash
set -eo pipefail

repo=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
sandbox=$(mktemp -d "${TMPDIR:-/tmp}/peer-test.XXXXXXXX")
trap 'rm -rf -- "$sandbox"' EXIT
sandbox=$(cd "$sandbox" && pwd -P)
export TMPDIR=$sandbox HOME=$sandbox/home PATH=/usr/bin:/bin
unset CLAUDE_CONFIG_DIR CODEX_HOME GEMINI_HOME PI_CODING_AGENT_DIR XDG_CONFIG_HOME
src=$sandbox/source
cp -R "$repo" "$src"

setup() {
  bash "$src/setup.sh" "$@" > "$sandbox/output" || { cat "$sandbox/output"; return 1; }
}

reject() {
  local reason=$1
  shift
  if bash "$src/setup.sh" "$@" > "$sandbox/output" 2>&1 || ! grep -Fq "$reason" "$sandbox/output"; then
    cat "$sandbox/output"
    echo "Expected failure: $reason" >&2
    exit 1
  fi
}

reject 'requires --target' --mode remote
reject 'Unknown target' --target unknown
reject 'Invalid mode' --mode invalid
reject 'either --dry-run or --check' --check --dry-run
reject 'Missing value' --project --target pi
reject 'missing or out of date' --mode remote --target codex --check
[[ ! -e $HOME ]]

# The same three roles have platform-specific tools and independent prompts.
for role in developer verifier reviewer; do
  for platform in agy claude; do
    profile=$src/$platform/agents/$role.md
    grep -Fxq "name: $role" "$profile"
    for section in Role Boundaries Output; do grep -Fxq "## $section" "$profile"; done
  done
  grep -Fxq 'subagent: true' "$src/agy/agents/$role.md"
  grep -Fxq 'mainAgent: false' "$src/agy/agents/$role.md"
  grep -Fq "\`$role\`" "$src/agy/rules/AGENTS.md"
  grep -Fq "\`peer:$role\`" "$src/claude/CLAUDE-ADDENDUM.md"
done
grep -Fxq 'tools: [read_file]' "$src/agy/agents/reviewer.md"
grep -Fxq 'tools: [read_file, run_command, manage_task]' "$src/agy/agents/verifier.md"
grep -Fxq 'tools: Read, Grep, Glob' "$src/claude/agents/reviewer.md"
grep -Fxq 'tools: Read, Grep, Glob, Bash' "$src/claude/agents/verifier.md"

# Test both layouts without relying on an installed CLI or real configuration.
for mode in local remote; do
  export HOME="$sandbox/user $mode"
  project="$sandbox/project $mode"
  mkdir "$project"
  args=(--mode "$mode" --target codex --target agy --target opencode --target pi --target pi)
  setup "${args[@]}" --project "$project" --dry-run
  [[ -z $(ls -A "$project") && ! -e $HOME ]]
  setup "${args[@]}" --project "$project"
  setup "${args[@]}" --project "$project" --check
  [[ ! -e $HOME && ! -e $project/.geminiignore && ! -e $project/.opencode/opencode.json ]]
  cmp "$src/AGENTS.md" "$project/AGENTS.md"
  cmp "$src/AGENTS.md" "$project/GEMINI.md"
  cmp "$src/pi/SYSTEM.md" "$project/.pi/SYSTEM.md"

  setup "${args[@]}"
  setup "${args[@]}"
  grep -q 'files match' "$sandbox/output"
  setup "${args[@]}" --check
  for dir in "$HOME/.codex" "$HOME/.gemini/config" "$HOME/.pi/agent" "$HOME/.config/opencode" "$project/.agents" "$project/.pi" "$project/.opencode"; do
    for file in "$src"/skills/*/SKILL.md "$src"/skills/*/references/*.md; do
      cmp "$file" "$dir/${file#"$src/"}"
    done
  done
  for plugin in "$HOME/.gemini/config/plugins/context" "$project/.agents/plugins/context"; do
    for file in plugin.json rules/AGENTS.md agents/{developer,verifier,reviewer}.md; do
      cmp "$src/agy/$file" "$plugin/$file"
      if [[ $plugin == "$project/"* ]]; then [[ ! -L $plugin/$file ]]; fi
    done
    [[ ! -e $plugin/mcp_config.json && ! -e $plugin/settings.json && ! -e $plugin/skills ]]
  done
  if [[ $mode == local ]]; then
    [[ -L $HOME/.pi/agent/skills/handoff && -L $HOME/.gemini/GEMINI.md ]]
    [[ -L $HOME/.gemini/antigravity-cli/settings.json && -L $HOME/.config/opencode/opencode.json ]]
  else
    [[ -z $(find "$HOME" "$project" -type l -print) ]]
    [[ ! -e $HOME/.gemini/antigravity-cli && ! -e $HOME/.config/opencode/opencode.json ]]
  fi
  echo "PASS $mode: project and user layouts, repeated setup, checks, scope and references"
done

# Test source removal, managed updates, recovery and user edits.
mv "$src" "$sandbox/offline"
file=$HOME/.codex/AGENTS.md
cmp "$sandbox/offline/AGENTS.md" "$file"
[[ -s $project/.agents/skills/code-review/references/github-review.md ]]
[[ -s $project/.agents/plugins/context/agents/verifier.md ]]
mv "$sandbox/offline" "$src"
args=(--target codex --mode remote)
rm "$file"
setup "${args[@]}"
printf '\nNew rules.\n' >> "$src/AGENTS.md"
reject 'out of date' "${args[@]}" --check
setup "${args[@]}" --dry-run
cmp "$repo/AGENTS.md" "$file"
setup "${args[@]}"
cmp "$src/AGENTS.md" "$file"
printf 'user changes\n' >> "$file"
reject 'Conflict:' "${args[@]}" --check
reject 'Conflict:' "${args[@]}"
grep -q 'user changes' "$file"
echo 'PASS managed updates, missing file repair and manual edit protection'

export HOME=$sandbox/isolated
mkdir -p "$HOME/.gemini" "$sandbox/outside"
printf 'mine\n' > "$HOME/.gemini/GEMINI.md"
reject 'Conflict:' --mode remote --target codex --target agy
[[ ! -e $HOME/.codex && $(cat "$HOME/.gemini/GEMINI.md") == mine ]]
ln -s "$sandbox/outside" "$HOME/.codex"
reject 'Unsafe directory' "${args[@]}"
[[ -z $(ls -A "$sandbox/outside") ]]
mkdir "$sandbox/bin"
printf '#!/bin/sh\nexit 1\n' > "$sandbox/bin/pi"
chmod +x "$sandbox/bin/pi"
PATH=$sandbox/bin:$PATH PI_CODING_AGENT_DIR=$sandbox/custom setup --dry-run
grep -Fq "$sandbox/custom/AGENTS.md" "$sandbox/output"
[[ ! -e $sandbox/custom ]]
echo 'PASS cross-target preflight, symlink protection and local detection'

# Creating a plugin must not enable pre-existing workspace customizations.
for mode in local remote; do
  work=$sandbox/orphan-$mode
  plugin=$work/.agents/plugins/context
  mkdir -p "$plugin"
  printf '{}\n' > "$plugin/hooks.json"
  reject 'unexpected files' --target agy --mode "$mode" --project "$work"
  [[ ! -e $plugin/plugin.json && ! -e $work/GEMINI.md && $(cat "$plugin/hooks.json") == '{}' ]]
done

# Existing plugins must reach the shared skills, and Claude layouts must not mix.
legacy=$sandbox/legacy
mkdir -p "$legacy/.claude/skills" "$legacy/.gemini/config/plugins"
ln -s "$sandbox/outside" "$legacy/.claude/skills/peer"
HOME=$legacy reject 'reconcile the Claude plugin' --target claude --dry-run
rm "$legacy/.claude/skills/peer"
for layout in local remote; do
  name=handoff
  if [[ $layout == local ]]; then name=peer-handoff; fi
  ln -s "$src/skills/handoff" "$legacy/.claude/skills/$name"
  HOME=$legacy reject 'existing Claude layout' --target claude --mode "$layout" --dry-run
  rm "$legacy/.claude/skills/$name"
done
for adapter in agy claude; do
  plugin=$legacy/.claude/skills/peer
  if [[ $adapter == agy ]]; then plugin=$legacy/.gemini/config/plugins/context; fi
  ln -s "$src/$adapter" "$plugin"
  HOME=$legacy setup --target "$adapter" --dry-run
  mv "$src/$adapter/skills" "$src/$adapter/saved-link"
  HOME=$legacy reject 'Broken plugin skills' --target "$adapter" --check
  mv "$src/$adapter/saved-link" "$src/$adapter/skills"
done
mv "$src/agy/agents/verifier.md" "$sandbox/verifier.md"
HOME=$legacy reject 'Missing Agy component' --target agy --check
mv "$sandbox/verifier.md" "$src/agy/agents/verifier.md"
echo 'PASS legacy plugin integrity and conflicting Claude layouts'

# A late staging failure must not publish earlier files or change a manifest.
printf '#!/bin/sh\ncase "$1" in */skills/handoff/*) echo "write denied" >&2; exit 1;; esac\nexec /usr/bin/mktemp "$@"\n' > "$sandbox/bin/mktemp"
chmod +x "$sandbox/bin/mktemp"
PATH=$sandbox/bin:$PATH reject 'write denied' --mode remote --target pi
[[ -z $(find "$HOME/.pi" -type f -print) ]]
rm "$src/skills/code-review/references/github-review.md"
reject 'Broken link' --target pi --dry-run
if bash "$src/claude/install-cloud.sh" "$project" --skill implement-change > "$sandbox/output" 2>&1; then
  echo 'Selective install accepted an incomplete skill' >&2
  exit 1
fi
grep -q 'Broken link' "$sandbox/output"
[[ ! -e $project/.claude ]]
cp "$repo/skills/code-review/references/github-review.md" "$src/skills/code-review/references/"
echo 'PASS failed staging and incomplete source protection'

args=(--target claude --mode remote --project "$project")
setup "${args[@]}" --dry-run
grep -Fq "$project/.claude/agents/peer-verifier.md" "$sandbox/output"
[[ ! -e $project/.claude ]]
bash "$src/claude/install-cloud.sh" "$project" --skill implement-change > "$sandbox/output"
grep -Fq '../peer-code-review/references/structure-check.md' "$project/.claude/skills/peer-implement-change/SKILL.md"
echo 'PASS Claude preview and selective Cloud skill dependency'

if [[ ${1:-} == --skip-claude-writes ]]; then
  echo 'SKIP Claude agent directory writes'
  exit 0
fi
setup "${args[@]}"
setup "${args[@]}" --check
for role in reviewer verifier developer; do
  grep -Fxq "name: peer-$role" "$project/.claude/agents/peer-$role.md"
  grep -Fxq 'model: inherit' "$project/.claude/agents/peer-$role.md"
  grep -Fq "peer-$role" "$project/CLAUDE.md"
done
grep -Fq '../peer-code-review/references/github-review.md' "$project/.claude/skills/peer-address-review/SKILL.md"
setup --target claude
setup --target claude --check
[[ -L $HOME/.claude/skills/handoff && -f $HOME/.claude/agents/peer-reviewer.md ]]
echo 'PASS Claude local and remote roles and references'
