# Jira Ticket & Technical Spec Writing

## Goal

A Jira ticket must clearly describe **what** needs to be done, **why**, and **how to verify completion**. The reader should not need to reverse-engineer intent from code suggestions.

Language: Match the user's language (default to English). Tone: factual, concise.

## Ticket Hierarchy Guidance

Adapt the template structure based on the issue type:

- Epic: High-level business goal, problem statement, and list of child Stories/Tasks. Skip low-level API diffs and Dev Notes.
- Story: User-centric behavior (`As a... I want... So that...`), User Problem, Goals, and pass/fail Acceptance Criteria.
- Task / Subtask: Technical execution contract. Includes API Diffs/Schemas, pass/fail Acceptance Criteria, and Developer Notes.
- Bug: Reproduction steps, Expected vs Actual behavior, Acceptance Criteria, and Root Cause Direction.

## Universal Structure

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

## Section Guidelines & Examples

### ⚠️ Warning Block (Optional)
Include ONLY if there are breaking changes, backward compatibility risks, or removals. Omit if not applicable.
- State: Is it breaking? What's added? What's kept? What will be removed?

### Requirements
Problem: One paragraph explaining current limitations in natural domain language. Do not leak codebase internal file/class names into Requirements.

Goals: Numbered list of concrete observable outcomes of this change, NOT implementation steps. When the plan changes, rewrite the Goals and Spec to the new target.
- Good: "1. Add `category` filter to the search query"
- Bad: "1. Refactor the filter layer"

### Spec (by Ticket Type)

For API enhancements, show request/response contracts using standard `diff` code blocks or clear JSON shapes:
```diff
 {
   "id": "123",
+  "category": "electronics"
 }
```

For backend or schema changes, describe data flow changes, new fields/tables, and how existing data maps to the new shape.

For bug fixes, document reproduction steps, expected behavior, actual behavior, and root cause direction if known.

### Acceptance Criteria
Checklist of verifiable, binary pass/fail outcomes. Must cover happy path, edge cases, backward compatibility, and validation.
- Good: `- [ ] Response includes category filter results`
- Bad: `- [ ] Add unit tests for handler`

### Developer Notes
Direction, relevant file paths, and pseudo-code hints only.
- Good: "Pass category filter through the query chain down to the data layer."
- Bad: "Edit `src/services/search.py` line 135, change `elif` to `if`."

## Anti-Patterns

- ❌ Pasting full file paths and complete code snippets in Requirements
- ❌ Writing Acceptance Criteria as implementation tasks ("Refactor X", "Add Y")
- ❌ Hiding breaking changes or missing backward compatibility notes
- ❌ Writing complete code implementations in Developer Notes
- ❌ Mixing "what" (Requirements) and "how" (Developer Notes) in the same section
- ❌ Leaving edge cases unspecified (0 results, null values, boundaries)
- ❌ Leaking internal class or variable names into user Requirements
- ❌ Narrating the ticket's history ("originally X, changed to Y", "replaces the old approach") instead of stating the current target
