---
name: spec-writing
description: "Use when writing Jira tickets, GitHub PR descriptions, developer specs, or API contracts. Produces clear, implementable requirements with explicit scope, pass/fail acceptance criteria, and separate Developer Notes. Triggers: 'write a ticket', 'create a jira', 'draft a pr', 'update PR', 'update ticket', 'update jira', 'spec this', 'write a spec', 'PR description', 'ticket writing'."
---

# Spec Writing

Write clear, implementable tickets and PR descriptions for developers. Focus on **what + why + acceptance**. Keep implementation details in a separate Developer Notes section — not in the requirements body.

## When to Use

- Writing Jira tickets (Story, Subtask, Task, Bug)
- Writing GitHub PR descriptions
- Drafting API specs for developer handoff
- Any time a developer needs to understand *what to build* and *how to know it's done*

## Before You Write

**GitHub PR:** Check if the repo has a `.github/pull_request_template.md`. If it exists, follow that format — it takes priority over the structures below.

**Jira:** Follow the project's ticket conventions. The universal structure below is the default fallback when no project convention is defined.

## Core Principles

1. **Requirements first, code later.** The reader must understand the problem and the desired outcome before seeing any technical direction.
2. **Hide codebase internals in Requirements.** No file paths, no class names, no method names. Use natural language. Save the technical references for Developer Notes.
3. **Shape over prose.** For API changes, show request/response examples. A JSON snippet is worth more than three paragraphs.
4. **AC is the contract.** Acceptance Criteria must be a checklist of verifiable, pass/fail outcomes. "Existing consumers see no breaking changes" is an AC. "Refactor the handler" is not.
5. **Developer Notes are hints, not instructions.** Provide direction in pseudo-code or bullet points. Do not write complete implementations.
6. **Backward compatibility is always explicit.** Every ticket must call out whether it's breaking or non-breaking. Put this in a blockquote warning at the top.

## Clarity Pass

Before finalizing, remove wording that sounds complete but does not define behavior:

1. **Make behavior observable.** Replace words such as "robust," "seamless," "improved," "supports," and "handles" with an actor, condition, and measurable result.
2. **Name the source or uncertainty.** Do not state that "users," "the team," or "industry standards" require something without evidence. Cite the decision or source; otherwise record it as an Assumption or Open Question.
3. **Prefer direct sentences.** Name the system or actor responsible for an outcome. Use passive voice only when the actor is genuinely irrelevant.
4. **Remove filler.** Omit promotional claims, meta-introductions, generic conclusions, and paragraphs that only restate their heading.
5. **Audit the contract.** Confirm every Acceptance Criterion is pass/fail; actors, conditions, and outcomes are explicit; and normal, empty, invalid, failure, and compatibility cases are covered when relevant.

Preserve technical terminology, API/schema contracts, compatibility statements, checklists, and required repository templates. Clarity must not make a requirement less precise.

## Universal Structure

```
⚠️  Warning (breaking change? backward compatible? what's kept, what's new?)

Requirements
  - Problem statement (one paragraph)
  - Goals (numbered list)

Spec
  - API: request/response JSON (use `+` line prefix for added fields in code blocks)
  - Backend: schema diff, data flow direction
  - Bug: reproduction steps, expected vs actual

Acceptance Criteria
  - Checklist of verifiable pass/fail outcomes

Developer Notes
  - Direction, not prescription
  - Pseudo-code level only
```

## References

- [`references/jira.md`](references/jira.md) — Jira ticket structure, section details, examples, anti-patterns
- [`references/github-pr.md`](references/github-pr.md) — PR description philosophy, structure, what to write vs skip
