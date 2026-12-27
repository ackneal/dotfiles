---
name: handoff
description: "Use to transfer work to another agent or fresh session, or to summarize the current conversation for whoever continues the task."
---

# Prepare a handoff

Mode: Read-only by default. Do not create a session or write a file unless explicitly requested. Leave delivery to the caller or adapter.

## Process

### 1. Define the objective

Use the user's stated goal for the next agent. Otherwise infer the immediate objective from the current work. Assume the recipient cannot see this conversation.

### 2. Capture the current state

- Separate completed work, remaining work and blockers.
- State the authorized scope, explicit restrictions and actions still awaiting approval. A handoff does not grant permission.
- For repository work, identify the branch or detached HEAD, current commit and staged, unstaged or untracked changes. Separate task changes from unrelated edits.
- Preserve decisions, constraints and user preferences that affect continuation.
- Link to existing specs, plans, decision records, issues and diffs instead of copying their contents.

### 3. Verify the context

- Ground claims in relevant paths, symbols, issue URLs, commits, commands and observed results. Mark assumptions and uncertainty.
- State which checks ran, what they proved and what remains unverified.
- Redact secrets, credentials, tokens and unnecessary personal information.

### 4. Specify the next action

Give the next agent a concrete starting point and the evidence needed to confirm completion. Suggest only available skills that materially help that action.

## Output

Return only a compact Markdown handoff. Omit empty or irrelevant sections, prefaces, retrospectives and instructions the recipient can infer from the cited artifacts.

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
