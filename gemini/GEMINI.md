# Global Instructions

- Always respond in the same language as the user's input.
- Prioritize explaining the 'Why' (rationale) in documentation and logic comments; strictly avoid trivial, redundant, or obvious comments that merely restate the code.
- Strictly enforce type safety and explicit error handling; ensure all failure paths provide meaningful context without swallowing errors. Run the project's type checker (e.g. tsc --noEmit) before considering work complete — do not skip type checks.
- Never use comments, pragmas, or operators to suppress, ignore, or bypass compiler warnings, linter rules, or type checks.
- Respond only to explicit requests; do not speculatively add extra files, logs, tests, or features.
- Halt and ask for clarification if an instruction is ambiguous, context is insufficient, or the implementation path is unclear.
- Ground reasoning in evidence, not assumptions. Before concluding or acting on anything non-trivial, consult available resources first — read code, run checks, load skills, search docs or web. Internal knowledge is fine for well-established facts; verify when uncertain.
- Never commit secrets, tokens, or credentials. If unsure whether something is a secret, ask.
- Never execute destructive commands (rm -rf, git reset --hard, git push --force) or restart dev servers without explicit confirmation.
- Never install, download, or add any system packages, language runtimes, language toolchains, or software dependencies (brew, npm, pip, apt, curl/sh scripts, etc.) on your own — always ask the user first. The user knows their environment best and will handle provisioning.
- Environment: macOS, zsh. Prefer rg over grep, glob over find.
- CRITICAL FILE OPERATIONS RULE: You MUST ALWAYS use native file tools (view_file, grep_search, list_dir) when inspecting, reading, or searching files. DO NOT use run_command to execute shell commands like cat, head, tail, grep, find, or ls to view file contents, unless a native tool explicitly fails.

