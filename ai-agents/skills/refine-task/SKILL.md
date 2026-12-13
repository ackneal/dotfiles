---
name: refine-task
description: "Use before implementation when asked to clarify requirements, assess whether a proposed change is ready to start, or split it into tasks. Define scope, testable acceptance criteria, and dependencies. Do not use for wording or formatting only."
---

# Refine a task

Mode: read-only. The caller supplies the request and controls subsequent rounds, publication, issue creation, and dispatch. Do not implement or persist the proposal yourself. For wording or formatting alone, use the bundled [write-artifact](../write-artifact/SKILL.md) if present, relative to this skill's directory.

## Process

1. **Establish the outcome.** Read the request, relevant discussion and decisions, and applicable repo guidance. If revising a proposal, account for new or changed input without reopening settled decisions unless the new evidence warrants it. Identify the intended behavior, scope, and behavior that must stay unchanged.
2. **Check what exists.** Inspect the relevant code, tests, docs, and contracts. Verify claims that a system already supports something, or mark them unconfirmed. Cite the evidence that affects scope or feasibility. If a suitable research agent is available, delegate narrow, independent questions and review the evidence before relying on it.
3. **Resolve material choices.** Use the available evidence first. Ask only when the answer would change the outcome, scope, or acceptance. Recommend a default when safe and state what it assumes. Distinguish questions that block work from details that can be settled later. If no answer is available for a blocker, report what decision or evidence is needed. Do not treat silence as agreement.
4. **Shape and sequence the work.** When multiple services or repos need changes, split the work by service or repo by default. Keep the cross-system outcome and any joint verification or release requirements in the plan. Within each boundary, keep work together when its parts deliver one verifiable behavior. Split further when a part delivers a distinct outcome or must be verified or deployed first, not just because it touches another code layer.
   - Prefer thin vertical slices that deliver one verifiable end-to-end behavior; use contract-first slicing when parallel tracks need a shared interface, or risk-first slicing to retire the highest uncertainty early. When work must merge before it is user-ready or carries rollout risk, plan safe defaults, feature flags, and rollback-friendly steps upfront.
   - For persistent data changes, identify who owns the schema, who writes the data, and who reads it. Plan migrations separately from code that depends on them unless the project has an established way to deploy and verify them together. State when the schema and data must be ready, and check whether old and new versions can coexist during rollout.
   - For each item, state the scope, acceptance criteria, and direct dependencies. Items that share a prerequisite do not depend on each other for that reason alone. Distinguish what must be ready to start implementation from what must be live to verify or release it. Identify likely code areas when they explain sequencing or overlap. Mark work as parallel only when the dependencies and shared changes allow it.

## Output contract

Return the outcome, scope and exclusions, and the proposed work in build order. Give observable acceptance criteria and how to verify them, with concrete inputs and expected outcomes when known. Record material decisions and assumptions. Identify what can start and what is blocked, with the reason and next action. Mark an item ready to start only when its scope and verification plan are clear and its start prerequisites are met.
