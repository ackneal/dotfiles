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
  grep -Fq "\`$role\`" "$src/agy/GEMINI-ADDENDUM.md"
  grep -Fq "\`peer:$role\`" "$src/claude/CLAUDE-ADDENDUM.md"
done
grep -Fxq 'tools: [read_file]' "$src/agy/agents/reviewer.md"
grep -Fxq 'tools: [read_file, run_command, manage_task]' "$src/agy/agents/verifier.md"
grep -Fxq 'tools: Read, Grep, Glob' "$src/claude/agents/reviewer.md"
grep -Fxq 'tools: Read, Grep, Glob, Bash' "$src/claude/agents/verifier.md"

# Without sync evidence, protect differing rules and do not claim an identical copy.
export HOME="$sandbox/agy synced"
args=(--mode remote --target agy)
mkdir -p "$HOME/.gemini"
gemini=$HOME/.gemini/GEMINI.md
cp "$src/AGENTS.md" "$gemini"
reject "Conflict: $gemini" "${args[@]}" --dry-run
reject "Conflict: $gemini" "${args[@]}"
cmp "$src/AGENTS.md" "$gemini"
[[ ! -e $HOME/.agents && ! -e $HOME/.gemini/.peer-manifest ]]
bash "$src/agy/render-gemini-md.sh" > "$sandbox/rendered.md"
{ cat "$src/AGENTS.md"; printf '\n'; cat "$src/agy/GEMINI-ADDENDUM.md"; } | cmp - "$sandbox/rendered.md"
cp "$sandbox/rendered.md" "$gemini"
setup "${args[@]}" --dry-run
setup "${args[@]}"
setup "${args[@]}" --check
cmp "$sandbox/rendered.md" "$gemini"
[[ ! -e $HOME/.gemini/AGENTS.md && ! -e $HOME/.gemini/.peer-manifest ]]
[[ -s $HOME/.agents/skills/handoff/SKILL.md && -s $HOME/.agents/agents/developer.md ]]
echo 'PASS Agy Cloud protects unmanaged instructions'

# Only the flat Cloud layout translates file tools. Keep the prompt and other grants intact.
cloud_roles=$HOME/.agents/agents
grep -Fxq 'tools: [view_file]' "$cloud_roles/reviewer.md"
grep -Fxq 'tools: [view_file, run_command, manage_task]' "$cloud_roles/verifier.md"
grep -Fxq 'tools: [view_file, replace_file_content, write_to_file, run_command, manage_task]' "$cloud_roles/developer.md"
for role in developer verifier reviewer; do
  sed '/^tools: /d' "$src/agy/agents/$role.md" > "$sandbox/expected"
  sed '/^tools: /d' "$cloud_roles/$role.md" | cmp - "$sandbox/expected"
done
echo 'PASS Agy Cloud translates only profile tool lists'

# Simulate platform sync before the first install and again after a managed install.
export HOME="$sandbox/agy cache"
mkdir -p "$HOME/.gemini"
gemini=$HOME/.gemini/GEMINI.md
sync_file=$HOME/.gemini/.skills-sync-manifest.json
cp "$src/AGENTS.md" "$gemini"
if command -v sha256sum >/dev/null; then
  cache_hash=$(sha256sum < "$gemini" | cut -d ' ' -f 1)
else
  cache_hash=$(shasum -a 256 < "$gemini" | cut -d ' ' -f 1)
fi
printf '{"GEMINI.md":"%s"}\n' "$cache_hash" > "$sandbox/sync.json"
ln -s "$sandbox/sync.json" "$sync_file"
reject "Conflict: $gemini" "${args[@]}"
rm "$sync_file"
while IFS= read -r invalid; do
  printf '%s\n' "$invalid" > "$sync_file"
  reject "Conflict: $gemini" "${args[@]}"
done <<EOF
{
{"other/GEMINI.md":"$cache_hash"}
{"GEMINI.md":"$cache_hash","bad":NaN}
{"GEMINI.md":"$cache_hash","GEMINI.md":"$cache_hash"}
{"GEMINI.md":"$cache_hash","files":{"GEMINI.md":"$cache_hash"}}
{"GEMINI.md":{"sha256":"$cache_hash","hash":"different"}}
EOF
cp "$sandbox/sync.json" "$sync_file"
reject "Conflict: $gemini" --target agy --mode local
reject "Conflict: $gemini" "${args[@]}" --project "$HOME/.gemini"
reject 'out of date' "${args[@]}" --check
setup "${args[@]}" --dry-run 2> "$sandbox/warning"
grep -Fq "Warning: replacing platform-synced $gemini" "$sandbox/warning"
cmp "$src/AGENTS.md" "$gemini"
[[ ! -e $HOME/.agents && ! -e $HOME/.gemini/.peer-manifest ]]
while IFS= read -r record; do
  printf '%s\n' "$record" > "$sandbox/sync.json"
  cp "$sandbox/sync.json" "$sync_file"
  cp "$src/AGENTS.md" "$gemini"
  setup "${args[@]}" 2> "$sandbox/warning"
  grep -Fq "Warning: replacing platform-synced $gemini" "$sandbox/warning"
  cmp "$sandbox/rendered.md" "$gemini"
  cmp "$sandbox/sync.json" "$sync_file"
  setup "${args[@]}" --check
  [[ -f $HOME/.agents/skills/handoff/SKILL.md && -f $HOME/.agents/agents/reviewer.md ]]
  [[ $(grep -c ' GEMINI.md$' "$HOME/.gemini/.peer-manifest") == 1 ]]
done <<EOF
{"GEMINI.md":"$cache_hash"}
{"files":{"GEMINI.md":{"hash":"$cache_hash"}}}
{"GEMINI.md":{"sha256":"$cache_hash"}}
EOF

# Change only the sync record after preflight. No cached file may be replaced.
cp "$src/AGENTS.md" "$gemini"
mkdir "$sandbox/sync-race"
cat > "$sandbox/sync-race/mktemp" <<'EOF'
#!/bin/sh
case "$1" in */.gemini/.peer.*) printf '{}\n' > "$HOME/.gemini/.skills-sync-manifest.json";; esac
exec /usr/bin/mktemp "$@"
EOF
chmod +x "$sandbox/sync-race/mktemp"
PATH=$sandbox/sync-race:$PATH reject 'Sync record changed during setup' "${args[@]}"
cmp "$src/AGENTS.md" "$gemini"
cp "$sandbox/sync.json" "$sync_file"
printf 'manual\n' >> "$gemini"
reject "Conflict: $gemini" "${args[@]}"
grep -Fxq manual "$gemini"
echo 'PASS Agy Cloud replaces verified caches without changing the sync record'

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
  cmp "$sandbox/rendered.md" "$project/GEMINI.md"
  cmp "$src/pi/SYSTEM.md" "$project/.pi/SYSTEM.md"

  setup --mode "$mode" --target codex
  cmp "$src/AGENTS.md" "$HOME/.codex/AGENTS.md"
  [[ ! -e $HOME/.codex/skills ]]
  for file in "$src"/skills/*/SKILL.md; do
    cmp "$file" "$HOME/.agents/${file#"$src/"}"
  done

  setup "${args[@]}"
  setup "${args[@]}"
  grep -q 'files match' "$sandbox/output"
  setup "${args[@]}" --check
  agy_config=$HOME/.agents
  plugins=("$project/.agents/plugins/context")
  if [[ $mode == local ]]; then
    agy_config=$HOME/.gemini/config
    plugins+=("$agy_config/plugins/context")
  fi
  for dir in "$HOME/.agents" "$agy_config" "$HOME/.pi/agent" "$HOME/.config/opencode" "$project/.agents" "$project/.pi" "$project/.opencode"; do
    for file in "$src"/skills/*/SKILL.md "$src"/skills/*/references/*.md; do
      cmp "$file" "$dir/${file#"$src/"}"
    done
  done
  for plugin in "${plugins[@]}"; do
    [[ ! -e $plugin/rules ]]
    for file in plugin.json agents/{developer,verifier,reviewer}.md; do
      cmp "$src/agy/$file" "$plugin/$file"
      if [[ $plugin == "$project/"* ]]; then [[ ! -L $plugin/$file ]]; fi
    done
    [[ ! -e $plugin/mcp_config.json && ! -e $plugin/settings.json && ! -e $plugin/skills ]]
  done
  if [[ $mode == local ]]; then
    [[ -L $HOME/.pi/agent/skills/handoff ]]
    [[ -L $HOME/.gemini/antigravity-cli/settings.json && -L $HOME/.config/opencode/opencode.json ]]
  else
    [[ -z $(find "$HOME" "$project" -type l -print) ]]
    [[ ! -e $HOME/.gemini/antigravity-cli && ! -e $HOME/.config/opencode/opencode.json ]]
    [[ ! -e $HOME/.gemini/config && ! -e $agy_config/plugins && ! -e $agy_config/rules ]]
    for role in developer verifier reviewer; do
      cmp "$cloud_roles/$role.md" "$agy_config/agents/$role.md"
    done
  fi
  cmp "$sandbox/rendered.md" "$HOME/.gemini/GEMINI.md"
  [[ ! -L $HOME/.gemini/GEMINI.md && ! -e $HOME/.gemini/AGENTS.md ]]
  echo "PASS $mode: project and user layouts, repeated setup, checks, scope and references"
done

# Test source removal, managed updates, recovery and user edits.
mv "$src" "$sandbox/offline"
file=$HOME/.codex/AGENTS.md
cmp "$sandbox/offline/AGENTS.md" "$file"
[[ -s $project/.agents/skills/code-review/references/github-review.md ]]
[[ -s $project/.agents/plugins/context/agents/verifier.md ]]
[[ -s $HOME/.agents/agents/verifier.md && -s $HOME/.agents/skills/write-artifact/references/ticket.md ]]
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

# Cloud rules and profiles have separate roots but share a single preflight.
export HOME="$sandbox/agy cloud"
args=(--mode remote --target agy)
mkdir -p "$HOME/.agents/skills/other" "$HOME/.agents/agents"
printf 'keep\n' > "$HOME/.agents/skills/other/SKILL.md"
printf 'manual\n' > "$HOME/.agents/agents/reviewer.md"
export GEMINI_HOME="$sandbox/custom gemini"
reject 'Conflict:' "${args[@]}"
[[ ! -e $GEMINI_HOME && ! -e $HOME/.agents/skills/handoff ]]
[[ $(cat "$HOME/.agents/agents/reviewer.md") == manual ]]
rm "$HOME/.agents/agents/reviewer.md"
setup "${args[@]}" --dry-run
[[ ! -e $GEMINI_HOME && ! -e $HOME/.agents/agents/verifier.md ]]
setup "${args[@]}"
setup "${args[@]}" --check
[[ -s $GEMINI_HOME/GEMINI.md && ! -e $HOME/.gemini ]]
{ cat "$src/AGENTS.md"; printf '\n'; cat "$src/agy/GEMINI-ADDENDUM.md"; } | cmp - "$GEMINI_HOME/GEMINI.md"
[[ ! -e $GEMINI_HOME/AGENTS.md ]]
unset GEMINI_HOME
[[ $(cat "$HOME/.agents/skills/other/SKILL.md") == keep ]]
# Both roots can resolve to the same manifest even on a fresh installation.
export HOME="$sandbox/shared root"
GEMINI_HOME="$HOME/.agents/" setup "${args[@]}"
printf '\nUpdated profile.\n' >> "$src/agy/agents/reviewer.md"
GEMINI_HOME="$HOME/.agents/." setup "${args[@]}"
{ cat "$cloud_roles/reviewer.md"; printf '\nUpdated profile.\n'; } | cmp - "$HOME/.agents/agents/reviewer.md"
GEMINI_HOME="$HOME/.agents" setup "${args[@]}" --check
cp "$repo/agy/agents/reviewer.md" "$src/agy/agents/reviewer.md"
echo 'PASS Agy Cloud roots, conflicts and unrelated skills'

export HOME=$sandbox/isolated
mkdir -p "$HOME/.gemini" "$sandbox/outside"
printf 'mine\n' > "$HOME/.gemini/GEMINI.md"
reject 'Conflict:' --mode remote --target codex --target agy
[[ ! -e $HOME/.codex && $(cat "$HOME/.gemini/GEMINI.md") == mine ]]
ln -s "$sandbox/outside" "$HOME/.codex"
reject 'Unsafe directory' --mode remote --target codex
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

# Preserve the addendum in an existing plugin instead of loading it twice.
for layout in linked copied; do
  export HOME="$sandbox/old-$layout"
  root=$HOME/.gemini
  plugin=$root/config/plugins/context
  args=(--target agy)
  if [[ $layout == copied ]]; then
    root=$HOME/project
    plugin=$root/.agents/plugins/context
    args+=(--mode remote --project "$root")
  fi
  mkdir -p "$plugin/rules"
  if [[ $layout == linked ]]; then
    ln -s "$src/AGENTS.md" "$root/GEMINI.md"
    ln -s "$src/agy/plugin.json" "$plugin/plugin.json"
    ln -s "$src/agy/rules/AGENTS.md" "$plugin/rules/AGENTS.md"
  else
    cp "$src/AGENTS.md" "$root/GEMINI.md"
    cp "$src/agy/plugin.json" "$plugin/plugin.json"
    cp "$src/agy/GEMINI-ADDENDUM.md" "$plugin/rules/AGENTS.md"
  fi
  setup "${args[@]}"
  setup "${args[@]}" --check
  cmp "$src/AGENTS.md" "$root/GEMINI.md"
  cmp "$src/agy/GEMINI-ADDENDUM.md" "$plugin/rules/AGENTS.md"
  if [[ $layout == linked ]]; then
    ln -s "$src/agy/GEMINI-ADDENDUM.md" "$sandbox/alias"
    ln -sf "$sandbox/alias" "$plugin/rules/AGENTS.md"
    reject "Conflict: $plugin/rules/AGENTS.md" "${args[@]}" --check
  fi
done
export HOME=$sandbox/isolated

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

# A new local Claude home must discover the same plugin as an existing link.
setup --target claude
setup --target claude --check
[[ -L $HOME/.claude/skills/peer && $HOME/.claude/skills/peer -ef $src/claude ]]
[[ ! -e $HOME/.claude/agents ]]
for role in developer verifier reviewer; do
  grep -Fq "peer:$role" "$HOME/.claude/CLAUDE.md"
  cmp "$src/claude/agents/$role.md" "$HOME/.claude/skills/peer/agents/$role.md"
done
mv "$src/claude/agents/reviewer.md" "$sandbox/reviewer.md"
reject 'Missing Claude agent: reviewer' --target claude --check
mv "$sandbox/reviewer.md" "$src/claude/agents/reviewer.md"
reject 'reconcile the Claude plugin' --mode remote --target claude --dry-run
HOME=$sandbox/cloud-claude setup --mode remote --target claude --dry-run
for path in CLAUDE.md agents/peer-{developer,verifier,reviewer}.md skills/peer-implement-change/SKILL.md; do
  grep -Fqx "  copy $sandbox/cloud-claude/.claude/$path" "$sandbox/output"
done
[[ ! -e $sandbox/cloud-claude ]]
echo 'PASS Claude local plugin and flattened Cloud preview'

args=(--target claude --mode remote --project "$project")
setup "${args[@]}" --dry-run
grep -Fq "$project/.claude/agents/peer-verifier.md" "$sandbox/output"
[[ ! -e $project/.claude ]]
bash "$src/claude/install-cloud.sh" "$project" --skill implement-change > "$sandbox/output"
grep -Fq '../peer-code-review/references/structure-check.md' "$project/.claude/skills/peer-implement-change/SKILL.md"
echo 'PASS Claude preview and selective Cloud skill dependency'

# Descriptions route to the flattened skill, not a built-in with the same name.
bash "$src/claude/install-cloud.sh" "$project" --skill address-review handoff refine-task write-artifact > "$sandbox/output"
cloud=$project/.claude/skills
grep -Fq 'Use peer-code-review for' "$cloud/peer-address-review/SKILL.md"
grep -Fq 'Use peer-address-review to' "$cloud/peer-code-review/SKILL.md"
grep -Fq 'Use peer-address-review for existing feedback and peer-refine-task for' "$cloud/peer-implement-change/SKILL.md"
grep -Fq 'Use peer-write-artifact for' "$cloud/peer-refine-task/SKILL.md"
grep -Fq 'Use peer-refine-task for' "$cloud/peer-write-artifact/SKILL.md"
grep -Fq '[peer-implement-change](../peer-implement-change/SKILL.md)' "$cloud/peer-address-review/SKILL.md"
grep -Fq '[peer-code-review](../peer-code-review/SKILL.md)' "$cloud/peer-implement-change/SKILL.md"
grep -Fq '[peer-write-artifact](../peer-write-artifact/SKILL.md)' "$cloud/peer-refine-task/SKILL.md"
sed 's/^name: handoff$/name: peer-handoff/' "$src/skills/handoff/SKILL.md" | cmp - "$cloud/peer-handoff/SKILL.md"
echo 'PASS Claude Cloud skill descriptions, link labels and handoff prose'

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
echo 'PASS Claude remote roles and references'
