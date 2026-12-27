# Install Peer

Use `setup.sh` beside this guide. Do not implement a second installer or execute a downloaded script through a pipe.

## Identify the environment

- Use the requested target. Otherwise identify the agent running this session: `claude`, `agy`, `codex`, `pi` or `opencode`. Do not install every CLI on `PATH` for a single-agent request.
- Use `remote` for a hosted setup script, a disposable checkout or a standalone copy. Use `local` for a persistent checkout with live links.
- For Agy Cloud, Claude Cloud or Codex Cloud, select the matching target in `remote` mode. Leave `PEER_PROJECT` unset for the hosted user layout. Do not copy skills or agents again after setup.
- For Agy and OpenCode user installs, default to `remote` to avoid linking personal settings. Confirm the runtime supports the [remote layout](README.md#remote-setup-script). Require an explicit request for local user settings and review them first. If they would change project trust or approval policy, stop.
- Use `--project` with the absolute project root for a project-only request. Otherwise use the intended session user's configuration. Do not escalate privileges or change scope to work around a denial.
- If the target, installation scope or trusted source is unclear and affects the result, ask before writing. A request to inspect or plan does not authorize installation.

## Obtain the source

- Prefer an existing trusted checkout. For a repository URL, obtain the complete directory containing this guide at the requested revision. Verify the repository and commit before execution. If access is unavailable, request a trusted checkout or archive. Never ask for credentials in the prompt.
- Inspect `setup.sh`, `check-skill.sh`, the selected `<target>/install.sh` and the files they deploy. Check [the layout and prerequisites](README.md). Do not install runtimes, packages or additional services.
- Keep a local-mode checkout in place. For remote setup, run as the session user. Do not assume that a temporary checkout or a running session's home directory persists across sessions.

## Cloud setup for future sessions

Use this section when the user asks for a persistent Cloud installation. For a one-session install, go directly to **Preview and install**.

1. Identify the current environment's supported startup script. Read its existing steps. Do not change the attached repository, local machine, account permissions or other environments.
2. Resolve the guide URL to the full commit ID you inspected. Prepare one Peer block that fetches and verifies that exact commit in a fresh temporary directory before agent discovery. Never embed credentials or a temporary path from the current session.
3. Set `PEER_DIR` to the checkout's `ai-agents/` directory. Use the requested target and `--mode remote` without `--project`. Preview, install and check as described below. Stop on the first failure. Clean up only the temporary checkout you created.
4. Test the Peer block in the current environment without rerunning unrelated setup steps. If authorized and supported, add or replace only the Peer block in the saved startup script. Preserve other setup steps. For Agy, remove the old Peer copy loop, not the installed skill directories.
5. If you cannot save the startup script, return one paste-ready Bash block. Tell the user which Peer steps to replace and which steps to keep. Report the current installation and saved setup separately. A successful `--check` does not confirm that setup was saved.

## Preview and install

Set `PEER_DIR` to the absolute directory containing this guide, `PEER_TARGET` to one target and `PEER_MODE` to `local` or `remote`. For project scope only, set `PEER_PROJECT` to the project root; otherwise leave it unset. Run these Bash stages in the same shell.

```bash
args=(--target "${PEER_TARGET:?}" --mode "${PEER_MODE:?}")
if [[ -n ${PEER_PROJECT:-} ]]; then args+=(--project "$PEER_PROJECT"); fi
bash "${PEER_DIR:?}/setup.sh" "${args[@]}" --dry-run
```

Check the destination paths. Stop on a conflict, a nonzero exit or an unexpected scope. Do not delete, rename or overwrite existing configuration to make setup succeed. For verification only, skip the write and run `--check`.

**Agy Cloud:** If the platform syncs only the shared `AGENTS.md` content to `GEMINI.md`, stop. Return the complete rendered `GEMINI.md` or this command to print it from the same revision:

```bash
bash "$PEER_DIR/agy/render-gemini-md.sh"
```

Ask the platform owner to configure Agy Cloud to sync the rendered output as `GEMINI.md` instead of syncing the shared `ai-agents/AGENTS.md` directly. Never edit the shared base, the synced destination, symlinks or ownership records. Do not install a separate global `AGENTS.md`.

If Agy cannot use a separate sync source, report setup as blocked. Otherwise wait for sync and rerun the preview at the same revision. Peer skips an identical unmanaged file.

After a successful preview, install:

```bash
bash "$PEER_DIR/setup.sh" "${args[@]}"
```

## Verify and report

```bash
bash "$PEER_DIR/setup.sh" "${args[@]}" --check
```

- Report the source revision when known, target, mode, scope, changed files or conflicts, and check result. Do not change project trust, publish files or commit the installation.
- Distinguish files installed from features loaded. Confirm discovery of all six skills in a fresh session when possible. For Claude and Agy Cloud, use the [fresh conversation prompt](README.md#verify-in-a-new-cloud-conversation). For other Claude and Agy installations, check the developer, verifier and reviewer roles in the selected scope. Otherwise state that activation remains unverified. Do not claim independent acceptance without an independent verifier.
