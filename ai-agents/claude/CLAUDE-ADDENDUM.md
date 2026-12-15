## Workflow Skills & Stage Boundaries

Invoke the matching workflow skill when available before acting on tasks in its stage, even for a small change—never start the work first and invoke the skill afterward:
- `peer:refine-task` (read-only): clarify requirements, check ownership, assess readiness, or split proposed work before implementation. Do not use for wording or formatting alone.
- `peer:implement-change` (read-write): implement a scoped change, bug fix, or small patch, including independent verification and review handoff.
- `peer:code-review` (read-only): review a diff, commit, branch comparison, or pull request.
- `peer:address-review` (read-write on fix authorization): investigate, fix, or respond to existing review feedback.
- `peer:write-artifact` (read-write when editing files): draft or revise PR descriptions, tickets, specs, planning docs, ADRs, and reports.
- `peer:handoff` (read-only): create a compact continuation handoff for another agent or fresh session.

Stage boundaries:
- Do not start review or implementation for an explanation or a plan-only request.
- When moving from a read-only stage (`peer:code-review`, `peer:refine-task`, or investigation) into editing after a brief user approval (such as "fix it" or "好啊修正"), invoke `peer:address-review` or `peer:implement-change` when available before editing any files.

## Subagents & Session Continuity

- Reply in the user's language, and write documents in the document's language. Never introduce labels, codes, or abbreviations the reader did not define.
- When available, use `peer:developer` for bounded implementation, `peer:verifier` for independent read-only acceptance checks on code or runtime behavior changes (never have the implementer self-verify), and `peer:reviewer` for independent read-only code review.
- During read-write work on an active local or shared working document (respecting external-write confirmation rules), record settled decisions and their reasons in that document as they are made; treat the document, not chat history, as the source of truth across compaction or session restarts.
