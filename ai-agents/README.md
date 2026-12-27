# Peer

Install shared instructions and six coding skills for Claude Code, Antigravity (Agy), Codex, Pi or OpenCode. Use `setup.sh` from this directory. It configures an existing agent; it does not install a CLI, authenticate or start a session.

## Cloud installation

Paste this prompt into the **Cloud agent's chat**, not the setup script editor. The agent needs read access to `ackneal/dotfiles`.

```text
Install Peer for the current Cloud agent only. Follow this guide:
https://github.com/ackneal/dotfiles/blob/master/ai-agents/INSTALL.md

Configure this environment for future sessions and verify the installation.
Preserve unrelated settings and leave the attached repository unchanged.
If you can't save the setup script, return a paste-ready Bash block.
```

If Agy Cloud syncs only the shared instructions to `GEMINI.md`, follow the [sync instructions](INSTALL.md#preview-and-install) first. The renderer prints the complete rules, not a setup script.

### Verify in a new Cloud conversation

If the agent returns a Peer setup block, add it to the Cloud environment's setup script. Replace any existing Peer block and the old Agy Peer copy loop. Keep unrelated steps. Save the script, then open a new conversation and paste:

```text
Without changing anything, list the Peer skills available in this session.
On Claude, check peer-developer, peer-verifier and peer-reviewer.
On Agy, check developer, verifier and reviewer.
Use native discovery, not just files on disk. Report anything unconfirmed.
```

## Local checkout

Keep the checkout in place. To install from a trusted checkout, paste this prompt:

> Follow `ai-agents/INSTALL.md` to install Peer for the current coding agent only. Preview the changes, preserve my existing configuration, then verify the installation.

For a project-only copy, add “Use remote mode with this project as the scope. Do not change my global configuration.”

**Local user setup links personal configuration for Agy and OpenCode.** Agy's `settings.json` can grant workspace trust and skip command or artifact approval. Review it before running setup. To avoid personal settings, use project scope or a remote layout supported by your runtime.

From `ai-agents/`, run:

```bash
bash setup.sh --dry-run
bash setup.sh
bash setup.sh --check
```

With no target, local setup detects the supported CLIs on `PATH`. To limit the installation, repeat `--target`, for example `bash setup.sh --target pi --target claude`. Local mode links skills to this checkout. Rerun setup to refresh generated Claude and Agy files.

Claude local user setup links the whole plugin at `~/.claude/skills/peer`. Do not mix Claude's direct and plugin layouts in one configuration. Setup reports conflicts rather than removing an earlier installation.

## Remote setup script

Run setup **before the agent starts**, as the user that runs the session. Make the complete `ai-agents/` directory from a trusted revision available as `PEER_DIR`. Set `PEER_TARGET` to `claude`, `agy`, `codex`, `pi` or `opencode`.

```bash
set -eu
: "${PEER_DIR:?Set PEER_DIR to the ai-agents directory}"
: "${PEER_TARGET:?Set PEER_TARGET to one supported agent}"
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --dry-run
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET"
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --check
```

Remote mode does not probe the CLI or require a persistent checkout. Discard the source after verification and supply it again for updates. For a hosted user install, omit `--project`:

- **Agy Cloud:** Set `PEER_TARGET=agy`. Peer combines shared instructions and Agy delegation rules in `~/.gemini/GEMINI.md`. It skips an identical file without taking ownership. It copies the six skills with their references to `~/.agents/skills/` and the three profiles to `~/.agents/agents/`. Remove any second copy step from the setup script. Do not pass `$HOME` as a project.
- **Claude Cloud:** Set `PEER_TARGET=claude`. Peer writes `CLAUDE.md`, `skills/peer-*/` and `agents/peer-*.md` under the Claude config directory. No plugin loader is required.

Use `--project` only for an installation inside an existing project. Agy uses a workspace plugin in this scope, not the hosted user layout:

```bash
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --project "$PWD"
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --project "$PWD" --check
```

`--project` is independent of mode. It writes inside the selected directory, not the user's configuration. These are working-tree changes. Do not commit them unless intended. Some agents discover the same project rules or skills as other agents.

## Installed files

| Target | User defaults | Project scope |
| --- | --- | --- |
| `claude` | `~/.claude/CLAUDE.md`, `~/.claude/skills/peer` (local) or the Cloud layout above | `CLAUDE.md`, `.claude/{skills/,agents/}` |
| `agy` | `~/.gemini/GEMINI.md`, `~/.gemini/config/{skills/,plugins/context/}` (local) or the Cloud layout above | `GEMINI.md`, `.agents/{skills/,plugins/context/}` |
| `codex` | `~/.codex/{AGENTS.md,skills/}` | `AGENTS.md`, `.agents/skills/` |
| `pi` | `~/.pi/agent/{AGENTS.md,SYSTEM.md,skills/}` | `AGENTS.md`, `.pi/{SYSTEM.md,skills/}` |
| `opencode` | `~/.config/opencode/{AGENTS.md,skills/}` | `AGENTS.md`, `.opencode/skills/` |

User paths respect `CLAUDE_CONFIG_DIR`, `GEMINI_HOME`, `CODEX_HOME`, `PI_CODING_AGENT_DIR` and `XDG_CONFIG_HOME`, respectively. `GEMINI_HOME` changes the Gemini config root, not `$HOME/.agents`. Local OpenCode uses its reported config path when available. Pi's `SYSTEM.md` replaces the default system prompt. See [Claude layouts](claude/README.md) for selective installs.

## Claude and Agy roles

Both platforms use the same skills but keep separate native profiles. The main session handles planning, integration and delivery. Delegate independent edits to `developer`, acceptance of the integrated change to a fresh `verifier`, and code or document checks to `reviewer`. The verifier can run commands; its no-edit instruction is not a filesystem sandbox.

For new Agy installs, Peer renders `GEMINI.md` from `AGENTS.md`, a blank line and `agy/GEMINI-ADDENDUM.md`. If a local or project `context` plugin already supplies the delegation rules, Peer keeps them there and uses only the shared instructions in `GEMINI.md`.

Agy local user and project installs use the `context` plugin. Project installs copy it even in local mode because Agy ignores workspace manifests linked outside the project. Rerun setup after changing copied profiles. An existing local plugin link exposes the checkout's skills and MCP settings. Agy Cloud setup copies the skills and profiles without installing the plugin or MCP settings. Check the available skills and subagents in a fresh Cloud conversation, not the local plugin list.

## Updates and conflicts

Rerun the same command from the desired revision. Peer checks every requested target before installing. It skips matching copies without taking ownership of unmanaged files. `.peer-manifest` records hashes of installed copies in each user config root or the project root. Keep it with the installation. Peer only replaces a differing file when its current contents still match the record. It does not remove obsolete files or replace conflicting links.

On conflict, inspect the reported path and reconcile it yourself. This includes old generated `CLAUDE.md` files without an ownership record. No force option is provided. Setup stages copies before publishing; an interrupted installation is not a transaction. Run `--check` after any failure.

`--check` compares files and links with this checkout, not the running model's capabilities. Start a fresh session and confirm the agent discovers the skills and any required roles. If the host cannot provide independent verification, report acceptance as blocked.

Requires Bash 3.2 or later, standard Unix tools and `sha256sum` or `shasum` for copies. Run `bash tests/setup.sh` to exercise the installer in temporary directories.
