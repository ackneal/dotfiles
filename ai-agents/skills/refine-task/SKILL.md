---
name: refine-task
description: "Use before implementation to clarify requirements, assess readiness or split proposed work into verifiable tasks. Use write-artifact for wording or formatting alone."
---

# Refine a task

Mode: Read-only. Return the proposal to the caller. Do not implement, save, publish, create issues or dispatch implementation work.

## Process

### 1. Define the outcome

- Read the request, discussion, decisions and applicable repository guidance. Identify the intended behavior, scope, exclusions and behavior to preserve.
- For revisions, incorporate new input without reopening settled decisions unless new evidence warrants it.
- For wording or formatting alone, use the bundled [write-artifact](../write-artifact/SKILL.md) if available.

### 2. Inspect existing work

- Inspect relevant code, tests, documents and contracts. Check accessible tickets, existing projects and work in progress to establish ownership and avoid duplicate efforts.
- If a research agent is available, delegate narrow, independent questions. Check the evidence before relying on the results.
- Verify claims about existing capabilities or mark them unconfirmed. Cite evidence that affects scope or feasibility.

### 3. Resolve decisions

- Follow relevant product precedents within scope. Prefer the option that changes the least existing behavior. State assumptions and trade-offs.
- Resolve material decisions about architecture, contracts and behavior with the owner. Leave reversible implementation details to the implementer. Ask only when the answer affects the outcome, scope, design constraints or acceptance. Recommend one safe default when possible.
- If a blocker remains, name the decision or evidence needed. Do not treat silence as agreement. Before deferring requested work, explain the cost and wait for the owner's decision.

### 4. Structure the work

- Show the final flow, call path, responsibilities and unchanged behavior before listing items. Identify what this stage excludes.
- Account for every producer and consumer. Split by service or repository by default. Preserve the cross-system outcome and joint verification and release requirements.
- Within each boundary, group work by independently observable capability, not layer or file. Keep each decision's effects on existing features together. Include wiring, validation and tests with the behavior they support.
- Unless directed otherwise, map one ticket to one change and one commit. Split only for distinct capabilities, deployment or repository boundaries, separate rollout risks or standalone prerequisites.
- Reserve the shared foundation for work every later item needs unchanged. Keep independent items parallel even if they share a small amount of code. A common prerequisite does not make them depend on each other.
- For a standalone foundation, schema migration, shared contract for parallel work or early investigation of a major risk, name the dependent work and how to verify the prerequisite now. Otherwise merge work without an independent outcome into its first use.

### 5. Check readiness

- Identify scope, observable acceptance criteria, verification and direct dependencies for each item. Separate prerequisites to start from those to verify or release. Mention code areas only to explain dependencies, sequencing or overlapping edits.
- Before marking work parallel, check dependencies and shared edits. Mark an item ready only when scope and verification are clear and all start prerequisites are met.
- If delivery timing is unclear and affects the plan, ask how the work ships. For early merges, separate deployments or rollout risks, specify safe defaults, compatibility and rollback. Add flags, staged rollout or release ordering only for a concrete risk or dependency.
- For trust boundaries or new controls, identify the caller's next steps, sensitive data leaving the system and recipients. Tie each proposed control to a specific threat. Omit speculative controls.
- For persistent data, identify the schema owner, readers, writers, readiness deadlines and coexistence of old and new versions. Plan migrations separately unless the project deploys and verifies them with the dependent code.

## Output

Return the complete current plan in build order after each revision. Include the outcome, flow, scope and exclusions. Distinguish agreed decisions, assumptions, implementation choices and unresolved blockers. For each item, give its dependencies, readiness, acceptance criteria, verification method and concrete inputs and expected results when known. For blocked work, state the reason and next action.
