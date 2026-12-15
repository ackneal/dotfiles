# Peer

## Local Claude Code

Run `bash ~/.dotfiles/ai-agents/setup.sh` once, then start a new Claude Code session. Setup renders `~/.claude/CLAUDE.md` from the shared `AGENTS.md` plus `claude/CLAUDE-ADDENDUM.md`, and links the whole plugin at `~/.claude/skills/peer`, so you can run `claude` without passing `--plugin-dir`. Re-run `setup.sh` after editing `AGENTS.md` or `CLAUDE-ADDENDUM.md` to refresh `~/.claude/CLAUDE.md`.

The plugin loads the shared [`skills/`](../skills/) directory through a symlink. If packaging the plugin outside this checkout, follow the symlink and include the actual files. Remove any old standalone links to the same skills to avoid loading them twice.

To override a model during shell installation, replace the `model:` value in the installed copy of `agents/<name>.md` (or `.claude/agents/peer-<name>.md` for Cloud installs) with a Claude model alias or a full model ID. Write a literal value, not an environment variable placeholder. Older Claude Code versions can let `CLAUDE_CODE_SUBAGENT_MODEL` override agent settings. Leave it unset when relying on the installed `model:` values across versions.

## Claude Cloud

Call the standalone installer from your Cloud setup script. The Peer checkout must be available during setup. To install the global `CLAUDE.md` with flattened `peer-` references and a review-only session:

```sh
mkdir -p "${HOME:-/root}/.claude"
bash "$PEER_CHECKOUT/ai-agents/claude/render-claude-md.sh" --cloud > "${HOME:-/root}/.claude/CLAUDE.md"
bash "$PEER_CHECKOUT/ai-agents/claude/install-cloud.sh" "$TARGET_REPO" \
  --skill code-review --agent reviewer
```

Pass only the target repo path to install every skill and agent. To install a subset, list one or more names after `--skill` or `--agent`. You can also repeat either option. The installer copies the selected files, follows the shared skills directory link within the source tree, and writes skills under `.claude/skills/peer-<name>/` (including references) and agents at `.claude/agents/peer-<name>.md` with `peer-` frontmatter names. It rewrites sibling skill links to match the `peer-` directories. It leaves identical copies in place and stops rather than overwriting different files. If a workflow delegates or invokes another skill, select those components too, or configure the caller to handle the handoff.

Run setup before Claude loads its skills and agents. If setup cannot run that early, commit the generated files to the branch the Cloud session uses. Do not load both layouts in the same session.
