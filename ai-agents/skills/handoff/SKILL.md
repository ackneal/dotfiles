---
name: handoff
description: Creates a compact handoff from the current conversation so another agent or a fresh session can continue the work. Use when the user asks to hand off, transfer, continue in another session, let another agent take over, or summarize the work for whoever comes next.
---

# Handoff

Mode: read-only. Create a self-contained handoff for a fresh agent with no access to the current conversation.

## Process

1. **Set the focus.** If the user states what the next agent or session should do, make that the handoff objective. Otherwise infer the immediate objective from the current work.
2. **Capture current state.** Separate completed work, remaining work, and blockers. Preserve important decisions, constraints, and user preferences that affect what happens next.
3. **Ground every claim.** Include relevant paths, symbols, issue URLs, commits, commands, and results when known. Mark uncertainty explicitly; never present an assumption as verified fact.
4. **Reference durable artifacts.** Point to existing specs, plans, ADRs, issues, commits, and diffs instead of copying their contents.
5. **Make continuation concrete.** State the next action and the evidence needed to consider the work complete.
6. **Protect sensitive data.** Redact secrets, credentials, tokens, and unnecessary personal information.

## Output contract

Output only the Markdown handoff. Do not create a session or write a file unless the caller explicitly requests it; commands and adapters control delivery.

Keep it concise and include only relevant sections from this structure:

```markdown
# Handoff

## Objective

## Current state

## Decisions and constraints

## Relevant context

## Verification

## Next action

## Suggested skills
```

- **Current state:** Distinguish completed, remaining, and blocked work.
- **Relevant context:** Prefer precise references over copied content.
- **Verification:** Record checks already run and their outcomes. Say what was not verified when that matters.
- **Next action:** Give the next agent a specific starting point, not a broad recommendation.
- **Suggested skills:** Name only available skills that materially help the next step. Omit the section when none apply; never invent skill names.

Remove empty sections. Avoid conversational prefaces, retrospectives, repeated background, and instructions the next agent can derive directly from referenced artifacts.
