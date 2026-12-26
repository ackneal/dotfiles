# Peer

Install shared instructions and six coding skills for Claude Code, Antigravity (Agy), Codex, Pi or OpenCode. Use `setup.sh` from this directory. It configures an existing agent; it does not install a CLI, authenticate or start a session.

## Ask an agent to install Peer

Give the agent access to a trusted checkout and paste this prompt:

> Follow `ai-agents/INSTALL.md` to install Peer for the current coding agent only. Preview the changes, preserve my existing configuration, then verify the installation.

For a project-only copy, add “Use remote mode with this project as the scope. Do not change my global configuration.” For a hosted checkout, provide the [install guide](INSTALL.md) URL at the approved commit and access to the same repository revision. A link to the guide alone is not an installer.

## Local checkout

Keep the checkout in place. **Local user setup links personal configuration for Agy and OpenCode.** Agy's `settings.json` can grant workspace trust and skip command or artifact approval. Review it before running setup. For skills and rules without personal settings, use `--mode remote --target agy` or `--mode remote --target opencode` instead.

From `ai-agents/`, run:

```bash
bash setup.sh --dry-run
bash setup.sh
bash setup.sh --check
```

With no target, local setup detects the supported CLIs on `PATH`. To limit the installation, repeat `--target`, for example `bash setup.sh --target pi --target claude`. Local mode links skills to this checkout. Rerun setup after changes to generated Claude files.

Existing Agy context and Claude Peer plugin links to this checkout keep their previous layout. Reconcile any existing Claude skill layouts before switching modes. Setup does not remove the old installation for you.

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

Remote mode does not probe the CLI or require a persistent checkout. You can discard the source after verification. To check or update later, supply the source again. If the service does not preserve the setup user's home directory, use an existing project directory that persists into the agent session:

```bash
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --project "$PWD"
bash "$PEER_DIR/setup.sh" --mode remote --target "$PEER_TARGET" --project "$PWD" --check
```

`--project` is independent of mode. It writes inside the selected directory, not the user's configuration. These are working-tree changes. Do not commit them unless intended. Some agents discover the same project rules or skills as other agents.

## Installed files

| Target | User defaults | Project scope |
| --- | --- | --- |
| `claude` | `~/.claude/{CLAUDE.md,skills/,agents/}` | `CLAUDE.md`, `.claude/{skills/,agents/}` |
| `agy` | `~/.gemini/GEMINI.md`, `~/.gemini/config/{skills/,plugins/context/}` | `GEMINI.md`, `.agents/{skills/,plugins/context/}` |
| `codex` | `~/.codex/{AGENTS.md,skills/}` | `AGENTS.md`, `.agents/skills/` |
| `pi` | `~/.pi/agent/{AGENTS.md,SYSTEM.md,skills/}` | `AGENTS.md`, `.pi/{SYSTEM.md,skills/}` |
| `opencode` | `~/.config/opencode/{AGENTS.md,skills/}` | `AGENTS.md`, `.opencode/skills/` |

User paths respect `CLAUDE_CONFIG_DIR`, `GEMINI_HOME`, `CODEX_HOME`, `PI_CODING_AGENT_DIR` and `XDG_CONFIG_HOME`, respectively. Local OpenCode uses its reported config path when available. Pi's `SYSTEM.md` replaces the default system prompt. See [Claude layouts](claude/README.md) for selective installs.

## Claude and Agy roles

Both platforms use the same skills but keep separate native profiles. The main session handles planning, integration and delivery. Delegate independent edits to `developer`, acceptance of the integrated change to a fresh `verifier`, and code or document checks to `reviewer`. The verifier can run commands; its no-edit instruction is not a filesystem sandbox.

Agy's `context` plugin supplies three roles and their routing rule. Project installs copy the plugin even in local mode because Agy ignores workspace manifests linked outside the project. Rerun setup after changing the roles. New installations keep skills outside the plugin and do not bundle MCP servers. The previous local plugin link still exposes the checkout's skills and MCP settings. Check `agy plugin list --json` for user-level discovery. For a project install, confirm availability inside the intended workspace. If a hosted runner does not load workspace plugins, install in the runner's persistent user configuration instead, with permission.

## Updates and conflicts

Rerun the same command from the desired revision. Peer checks every requested target before installing. It skips matching copies without taking ownership of unmanaged files. `.peer-manifest` records hashes of installed copies in each user config root or the project root. Keep it with the installation. Peer only replaces a differing file when its current contents still match the record. It does not remove obsolete files or replace conflicting links.

On conflict, inspect the reported path and reconcile it yourself. This includes old generated `CLAUDE.md` files without an ownership record. No force option is provided. Setup stages copies before publishing; an interrupted installation is not a transaction. Run `--check` after any failure.

`--check` compares files and links with this checkout, not the running model's capabilities. Start a fresh session and confirm the agent discovers the skills and any required roles. If the host cannot provide independent verification, report acceptance as blocked.

Requires Bash 3.2 or later, standard Unix tools and `sha256sum` or `shasum` for copies. Run `bash tests/setup.sh` to exercise the installer in temporary directories.
