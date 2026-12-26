# Install Peer

Use `setup.sh` beside this guide. Do not implement a second installer or execute a downloaded script through a pipe.

## Identify the environment

- Use the requested target. Otherwise identify the agent running this session: `claude`, `agy`, `codex`, `pi` or `opencode`. Do not install every CLI on `PATH` for a single-agent request.
- Use `remote` for a hosted setup script, a disposable checkout or a standalone copy. Use `local` for a persistent checkout with live links.
- For Agy and OpenCode user installs, default to `remote` even on a local machine. Local user setup links personal settings. Require an explicit request and review those settings first. If they would change project trust or approval policy, stop and recommend remote mode instead.
- Use `--project` with the absolute project root for a project-only request. Otherwise use the intended session user's configuration. Do not escalate privileges or change scope to work around a denial.
- If the target, installation scope or trusted source is unclear and affects the result, ask before writing. A request to inspect or plan does not authorize installation.

## Obtain the source

- Prefer an existing trusted checkout. For a repository URL, obtain the complete directory containing this guide at the requested revision. Verify the repository and commit before execution. If access is unavailable, request a trusted checkout or archive. Never ask for credentials in the prompt.
- Inspect `setup.sh`, `check-skill.sh`, the selected `<target>/install.sh` and the files they deploy. Check [the layout and prerequisites](README.md). Do not install runtimes, packages or additional services.
- For remote setup, run before agent discovery and confirm that the selected destination persists into the session. Keep a local-mode checkout in place.

## Preview and install

Set `PEER_DIR` to the absolute directory containing this guide, `PEER_TARGET` to one target and `PEER_MODE` to `local` or `remote`. For project scope only, set `PEER_PROJECT` to the project root; otherwise leave it unset. Run these Bash stages in the same shell.

```bash
args=(--target "${PEER_TARGET:?}" --mode "${PEER_MODE:?}")
if [[ -n ${PEER_PROJECT:-} ]]; then args+=(--project "$PEER_PROJECT"); fi
bash "${PEER_DIR:?}/setup.sh" "${args[@]}" --dry-run
```

Check the destination paths. Stop on a conflict, a nonzero exit or an unexpected scope. Do not delete, rename or overwrite existing configuration to make setup succeed. For verification only, skip the write and run `--check`.

```bash
bash "$PEER_DIR/setup.sh" "${args[@]}"
```

## Verify and report

```bash
bash "$PEER_DIR/setup.sh" "${args[@]}" --check
```

- Report the source revision when known, target, mode, scope, changed files or conflicts, and check result. Do not change project trust, publish files or commit the installation.
- Distinguish files installed from features loaded. Confirm discovery of all six skills in a fresh session when possible. For Claude and Agy, also check the developer, verifier and reviewer roles in the selected scope. Otherwise state that activation remains unverified. Do not claim independent acceptance without an independent verifier.
