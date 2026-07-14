# Jira Ticket Writing

## Goal

A Jira ticket must clearly describe **what** needs to be done, **why**, and **how to verify completion**. The person picking it up should not need to reverse-engineer intent from code suggestions.

Language: English. Tone: factual, concise.

## Structure

```markdown
> ⚠️  [backward compat callout — what's new, what's kept, what's removed]

## Requirements
### Problem
### Goals (numbered)

## Spec
<!-- Content varies by ticket type — see below -->

## Acceptance Criteria
- [ ] ...
- [ ] ...

## Developer Notes
- Direction in bullet points
- Pseudo-code level only
- No file paths, no full implementations
```

## Section Details

### ⚠️ Warning Block

Always the first thing in the ticket. State explicitly:
- Is this breaking? (yes / no)
- What's being added?
- What's being kept (for backward compat)?
- What will be removed in the future (if applicable)?

Example:
```
> ⚠️ This version only adds `items` array. Old flat fields (item_name, price) are kept, sourced from `items[0]`. No breaking changes.
```

### Requirements

**Problem:** One paragraph. What's the current limitation? Why does it need to change? For API tickets, describe the user/consumer impact. For backend tickets, describe the system behavior gap.

**Goals:** Numbered list. Concrete outcomes, not implementation steps.

Good: "Add `category` filter to the query" / "Return all items under an order in one response"
Bad: "Refactor the filter layer" / "Change if/elif to if/if"

Background knowledge that helps understand the ticket should be stated as natural language facts, not codebase references:
- Good: "Currently the response only includes the first item from the order."
- Bad: "`format_order_response` only reads `order.items[0]`."

### Spec

The Spec section is the concrete contract — what the final result looks like. Content depends on ticket type (see [Ticket Type Variations](#ticket-type-variations) for details):

- **API:** request/response JSON
- **Backend:** schema diff, data flow direction
- **Bug:** reproduction steps, expected vs actual

**`+` notation for API changes:** Prefix added lines with `+` at the start of the line within the code block. The `+` is outside the JSON, at the line prefix level:

```json
{
  "existing": "...",
+ "new_field": "..."
}
```

Do NOT put `+` inside JSON string values — that produces invalid JSON:

```json
// ❌ Wrong
{ "+ field": "value" }

// ✅ Right
+ "field": "value"
```

When showing multiple request variants for the same endpoint, use separate code blocks rather than mixing `+` lines in one block.

### Acceptance Criteria

Checklist of verifiable outcomes. Each item must be pass/fail.

Good:
- `- [ ] Response includes `items` array alongside existing flat fields`
- `- [ ] `category` filter alone → returns all items in that category`
- `- [ ] Existing consumers see no breaking changes`

Bad:
- `- [ ] Implement the handler`
- `- [ ] Add tests`

AC should cover:
- Happy path (normal case works)
- Edge cases (0 results, missing data, boundary values)
- Backward compatibility (old consumers unaffected)
- Validation (required fields, constraints)

### Developer Notes

Direction only. Keep at pseudo-code level. Do not paste complete implementations or file paths.

Good:
- "Pass `category` through the query chain down to the data layer"
- "At the data layer, change `category` and `tag` from mutually exclusive to independent for intersection behavior"

Bad:
- "Edit `src/services/search.py` line 135, change `elif` to `if`"

## Ticket Type Variations — What Goes in Spec

### API Enhancement

The Spec section shows the exact request/response contract. Every field change must be visible.

- Use inline `+` diff for small changes within a single code block
- Use separate before/after code blocks for larger changes or multiple request variants
- If the response schema is unchanged, state it explicitly and show the existing shape

```json
// ✅ Small change — inline diff
{
  "name": "...",
+ "category": "electronics"
}

// ✅ Multiple variants — separate blocks
// Variant A: existing
{ "tag": "electronics" }

// Variant B: new optional filter
{ "tag": "electronics", "category": "laptops" }
```

### Backend / Schema Change

The Spec section describes the data flow change or schema diff direction. Not full code — use natural language or pseudo-schema.

- What data moves where?
- What new fields/table/column is introduced?
- How does existing data map to the new shape?

### Bug Fix

The Spec section documents the bug itself — this is the contract for "this is what's broken."

- **Reproduction:** exact steps to trigger the bug
- **Expected:** what should happen
- **Actual:** what currently happens
- **Root cause direction:** if known, where to look (e.g., "the query layer applies the timezone offset twice")

## Anti-Patterns

- ❌ Pasting full file paths and code snippets in Requirements
- ❌ Writing AC as implementation steps ("Refactor X", "Add Y")
- ❌ Not stating whether a change is breaking
- ❌ Developer Notes that are complete implementations
- ❌ Mixing "what" and "how" in the same section
- ❌ Leaving edge cases unspecified (what happens with 0 results?)
- ❌ Using internal class names in Requirements
