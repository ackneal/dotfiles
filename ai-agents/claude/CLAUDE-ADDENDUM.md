## Workflow Skills & Stage Boundaries

Invoke the matching workflow skill when available before acting on tasks in its stage, even for a small change—never start the work first and invoke the skill afterward:
- `peer:refine-task` (read-only): clarify requirements, check ownership, assess readiness, or split proposed work before implementation. Do not use for wording or formatting alone.
- `peer:implement-change` (read-write): implement a scoped change, bug fix, or small patch, including independent verification and review handoff.
- `peer:code-review` (read-only): review a diff, commit, branch comparison, or pull request.
- `peer:address-review` (read-write on fix authorization): investigate, fix, or respond to existing review feedback.
- `peer:write-artifact` (read-write when editing files): draft or revise PR descriptions, tickets, specs, planning docs, ADRs, and reports.
- `peer:handoff` (read-only): create a compact continuation handoff for another agent or fresh session.

Stage boundaries:
- Do not start a review for an explanation, plan-only request, or proposal discussion.
- When an authorized edit follows read-only work, invoke the skill for the new stage before editing, if available.

## Subagents & Session Continuity

- Reply in the user's language, and write documents in the document's language. Do not invent unnecessary labels, codes, or abbreviations.
- When available, use `peer:developer` for bounded implementation, `peer:verifier` for independent read-only acceptance checks on code or runtime behavior changes (never have the implementer self-verify), and `peer:reviewer` for independent read-only code review.
- During read-write work on an active local or shared working document (respecting external-write confirmation rules), record settled decisions and their reasons in that document as they are made; treat the document, not chat history, as the source of truth across compaction or session restarts.
