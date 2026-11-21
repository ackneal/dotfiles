# GitHub PR Description Writing

## Check Project Template First

**Always check `.github/` for project PR templates before writing.**

Before drafting, check for templates under `.github/`:

terminal(command="git ls-files .github/ | grep -i 'template'")

Valid template names & structures under `.github/`:
- `.github/pull_request_template.md` (or `.txt`, uppercase `PULL_REQUEST_TEMPLATE`)
- `.github/PULL_REQUEST_TEMPLATE/` (directory containing multiple `*.md` / `*.txt` templates, e.g., `feature.md`, `bug_fix.md`)

If any template is found:
- Read and follow its exact section structure and required checklist.
- If multiple templates exist in `.github/PULL_REQUEST_TEMPLATE/`, pick the one matching the PR type.
- Project templates take 100% priority over the fallback structure below.


## Philosophy

A Jira ticket describes **what to build**. A PR description explains **what was built and how**. The PR internalizes the ticket requirements into concrete changes and helps the reviewer understand the code quickly.

Do not copy-paste the Jira ticket. The PR description is a different artifact with a different audience.

Write from the net diff, not from memory or the commit log:

```bash
git diff $(git merge-base origin/<base> HEAD) HEAD
```

Use the PR's base branch, which is not `main` for a stacked PR. Only what appears in this diff belongs in the description. A change added and removed inside the branch never reached the base, so it is not mentioned anywhere.

## Structure

```markdown
## Summary
<!-- Concise summary. What does this PR do? -->

## Final Shape (if applicable)
<!-- API / schema changes only. Show before/after or the final result. -->

## Key Changes
<!-- Only list changes that need reviewer attention. Skip trivial ones. -->

## Side Effects
<!-- Potential impact on other systems. "None" if confident. -->
```

## Section Details

### Summary

Concise. A paragraph at most. What changed, not why. The "why" is understood by linking the ticket.

Good: "Add `items` array to order response with per-item availability."
Bad: "Because the client needs all items in one call, we changed the handler to iterate..."

### Final Shape

**Only include when there are API or schema changes.** Not needed for pure refactors, bug fixes without API impact, or internal logic changes.

Use `diff` code blocks for API changes — GitHub renders these with green/red highlighting:

````diff
 {
   "id": "order_123",
   "item_name": "Widget",
-  "price": 29.99
+  "price": 29.99,
+  "items": [
+    { "name": "Widget", "price": 29.99, "qty": 2 },
+    { "name": "Gadget", "price": 14.50, "qty": 1 }
+  ]
 }
````

For new endpoints or features without a before state, show the final result as plain JSON.

If there are no API/schema changes, omit this section entirely.

### Key Changes

**Only list what needs reviewer attention.** Do not enumerate every file touched. A reviewer can see the diff.

Include:
- Complex business logic (e.g., "when both `category` and `tag` filters are provided, they intersect instead of union")
- Non-obvious design decisions (e.g., "chose database-level intersection over in-memory filtering to keep pagination consistent")
- Performance-sensitive paths
- New error handling that affects behavior

Skip:
- Trivial renames, formatting, import changes
- Boilerplate (new model class, standard CRUD)
- "Added tests" (unless the test strategy is non-obvious)

A good PR has 2-5 key changes. If you have 15, you're listing too much.

### Side Effects

Be honest. Reviewer trust is built on acknowledging what could break.

Good:
- "None." (when confident)
- "The `discount` field is now sourced from the first item — verify this is correct for multi-item orders."
- "The query filter change from mutually exclusive to independent affects all search endpoints, not just this one."

Bad:
- "Should be fine."
- Omitting known risks.

## Designing Project Templates

When creating a `.github/pull_request_template.md` for a new project, keep it minimal. The template should prompt the author to think, not force them to fill boilerplate:

```markdown
## Summary
<!-- Concise summary of what this PR does -->

## Final Shape
<!-- API/schema changes only. Use ```diff blocks — GitHub renders them with highlighting. Delete section if none. -->

## Key Changes
<!-- What should the reviewer focus on? Skip trivial changes. -->

## Side Effects
<!-- What else could break? "None" if confident. -->
```

## What Not to Write

- ❌ **Don't repeat the Jira ticket.** Link it. The PR is about the implementation.
- ❌ **Don't list every file.** The diff already shows this.
- ❌ **Don't explain obvious code.** If the reviewer can read the code and understand, no description needed.
- ❌ **Don't narrate the branch history.** "Changed X to Y in a later commit" or "first tried A" describes the path, not the result.
- ❌ **Don't write prose where a snippet works.** A JSON diff in Final Shape beats a paragraph of "we added field X which contains Y".
