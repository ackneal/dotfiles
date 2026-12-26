# Peer for Claude Code

Use the [shared installer](../README.md) with `--target claude`. It renders `CLAUDE.md` from `AGENTS.md` and `CLAUDE-ADDENDUM.md`. New installations use direct skill and agent discovery rather than requiring a plugin loader.

- Local mode links the six skills and generates `peer-developer`, `peer-verifier` and `peer-reviewer` from the role files, keeping their model settings.
- Remote mode copies the skills and references, rewrites skill names and sibling links with `peer-`, and renders the three agents with `model: inherit`. The remote service must allow subagents. The verifier can run Bash; its no-edit rule is an instruction, not a filesystem sandbox.
- Existing local `~/.claude/skills/peer` links to this checkout retain the `peer:` plugin layout. Do not enable both layouts in one session. Older rendered instructions without a matching `.peer-manifest` entry require manual reconciliation if they differ.

Start a fresh session after setup. Check skill and agent discovery separately from `setup.sh --check`. In particular, a link under `skills/` does not prove Claude loaded a plugin. If the legacy roles are missing, use the direct installation layout or load the plugin explicitly with `claude --plugin-dir /absolute/path/to/ai-agents/claude`.

## Selective Cloud installs

For callers that need only a subset, `install-cloud.sh` retains its project-only interface. It does not install instructions or change model settings. For example, from this directory:

```bash
bash install-cloud.sh "$TARGET_REPO" --skill code-review --agent reviewer
```

Pass the existing project directory alone for all components. Repeat `--skill` or `--agent` or list multiple names after each option. The script copies skills under `.claude/skills/peer-<name>/` and roles under `.claude/agents/peer-<name>.md`. It leaves identical components alone and stops on differing files. `implement-change` includes `code-review` for its structure checklist. Include `implement-change` for authorized `address-review` fixes. Select other dependencies explicitly when needed.

Use `bash render-claude-md.sh --cloud` to inspect the instructions for the flattened layout. Do not redirect the output over user-managed instructions.
