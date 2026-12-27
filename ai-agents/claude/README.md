# Peer for Claude Code

Use the [shared installer](../README.md) with `--target claude`. It renders `CLAUDE.md` from `AGENTS.md` and `CLAUDE-ADDENDUM.md`. The verifier can run Bash; its no-edit rule is an instruction, not a filesystem sandbox.

- Local user setup links the plugin at `~/.claude/skills/peer`. Skills and agents use the `peer:` namespace and keep their model settings.
- Local project setup links individual skills and generates `peer-` agent files under `.claude/` in the project.
- Remote setup copies standalone `skills/peer-<name>/` and `agents/peer-<name>.md` files, rewrites sibling links and renders all three agents with `model: inherit`. The remote service must allow subagents.

Do not enable both layouts in one session. If a previous local user installation contains standalone skills or agents, reconcile the reported paths before switching. Setup never removes those files for you.

Start a fresh session after setup. Check skill and agent discovery separately from `setup.sh --check`. In particular, a link under `skills/` does not prove Claude loaded a plugin. If the local roles are missing, load the plugin explicitly with `claude --plugin-dir /absolute/path/to/ai-agents/claude`.

## Selective Cloud installs

For callers that need only a subset, `install-cloud.sh` retains its project-only interface. It does not install instructions or change model settings. For example, from this directory:

```bash
bash install-cloud.sh "$TARGET_REPO" --skill code-review --agent reviewer
```

Pass the existing project directory alone for all components. Repeat `--skill` or `--agent` or list multiple names after each option. The script copies skills under `.claude/skills/peer-<name>/` and roles under `.claude/agents/peer-<name>.md`. It leaves identical components alone and stops on differing files. `implement-change` includes `code-review` for its structure checklist. Include `implement-change` for authorized `address-review` fixes. Select other dependencies explicitly when needed.

Use `bash render-claude-md.sh --cloud` to inspect the instructions for the flattened layout. Do not redirect the output over user-managed instructions.
