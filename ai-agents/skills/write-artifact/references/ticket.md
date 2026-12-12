# Ticket & Technical Spec Writing

## Goal

A ticket must clearly describe **what** needs to be done, **why**, and **how to verify completion**. The reader should not need to reverse-engineer intent from code suggestions.

## Ticket Hierarchy Guidance

Adapt the template to the type of work. Use the project's own terminology for work item types:

- Epic: High-level business goal, problem statement, and list of child Stories/Tasks. Skip low-level API diffs and Dev Notes.
- Story: Describe who needs the behavior, why, and how to tell when it works.
- Task / Subtask: State the scoped outcome and acceptance criteria. Add contract examples or implementation notes only when the work needs them.
- Bug: Reproduction steps, Expected vs Actual behavior, Acceptance Criteria, and Root Cause Direction.

## Fallback structure

Use only the sections that the work needs.

```markdown
> ⚠️  [Optional Warning: breaking changes, backward compat, removals]

## Requirements
### Problem
### Goals (numbered list)

## Spec
<!-- Content varies by ticket type: API diffs, Schema changes, or Bug reproduction -->

## Acceptance Criteria
- [ ] ...

## Developer Notes
- Direction in bullet points, file paths, or pseudo-code hints only
- No full code implementations
```

## Section Guidelines

### ⚠️ Warning Block (Optional)
Include ONLY if there are breaking changes, backward compatibility risks, or removals. Omit if not applicable.
- State: Is it breaking? What's added? What's kept? What will be removed?

### Requirements
Problem: One paragraph explaining current limitations in natural domain language. Do not leak codebase internal file/class names into Requirements.

Goals: Numbered list of concrete observable outcomes of this change, NOT implementation steps. When the plan changes, rewrite the Goals and Spec to the new target.

### Spec (by Ticket Type)

For API changes, show the relevant request or response shape. Use a diff when comparing old and new contracts.

For backend or schema changes, describe data flow changes, new fields/tables, and how existing data maps to the new shape.

For bug fixes, document reproduction steps, expected behavior, actual behavior, and root cause direction if known.

### Acceptance Criteria
Use observable pass/fail outcomes. Cover relevant success, error, boundary, and compatibility cases. Mark any unresolved criterion as open instead of inventing a requirement.

### Developer Notes
Direction, relevant file paths, and pseudo-code hints only.

## Anti-Patterns

- ❌ Pasting full file paths and complete code snippets in Requirements
- ❌ Writing Acceptance Criteria as implementation tasks
- ❌ Hiding breaking changes or missing backward compatibility notes
- ❌ Writing complete code implementations in Developer Notes
- ❌ Mixing "what" (Requirements) and "how" (Developer Notes) in the same section
- ❌ Leaving relevant edge cases unspecified
- ❌ Leaking internal class or variable names into user Requirements
- ❌ Narrating draft history instead of stating the current target and any migration or compatibility requirement
