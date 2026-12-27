# Ticket writing

## Scope

Describe the behavior to deliver, why it matters, the decisions that constrain it, and how to verify completion. Use the project's terms for work item types.

- **Epic.** State the business goal and problem. List child stories or tasks. Omit low-level API diffs and developer notes.
- **Story.** Identify who needs the behavior, why they need it, and how to tell when it works.
- **Task or subtask.** State the scoped outcome and acceptance criteria. Include contract examples or delivery constraints only when needed.
- **Bug.** Describe the failure and how to verify the fix.

## Format

Write the title and body in the project's ticket language. Use one format across the set. Adapt the template to the work item type. If the project has no template, use only the sections needed from this fallback:

```markdown
> ⚠️  [Optional warning: breaking changes, backward compatibility risks, removals]

## Requirements
### Problem
### Goals (numbered list)

## Spec
<!-- API diffs, schema changes, or bug reproduction -->

## Acceptance criteria
- [ ] ...

## Developer notes (optional)
<!-- Delivery constraints -->
```

- **Warning.** Include only for breaking changes, backward compatibility risks, or removals. State whether the change breaks compatibility. List additions, retained behavior, and planned removals.
- **Problem.** Explain current limitations in two or three sentences. Use familiar domain terms.
- **Goals.** Number the concrete, observable outcomes. When the plan changes, rewrite the goals and spec to match the new target.
- **Spec.** Match the content to the change.
  - For API changes, show the relevant request or response shape. Use a diff to compare old and new contracts.
  - For backend or schema changes, describe changes to data flow, new fields or tables, and how existing data maps to the new shape.
  - For bugs, give reproduction steps and compare expected and actual behavior. Include any known clues to the root cause.
- **Acceptance criteria.** Define observable pass or fail outcomes. Cover relevant success, error, boundary, and compatibility cases. Mark unresolved criteria as open instead of inventing requirements.

## Constraints

- Use API or schema examples and diffs only to explain required behavior. Omit implementation details from every section: file paths, implementation code, pseudocode, internal names and implementation steps.
- Keep delivery constraints separate from requirements. Use developer notes for compatibility, environment, migration, or rollout limits.
