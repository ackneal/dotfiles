# Pull and merge request descriptions

## Establish the change

Look for a template in the project guidance, repo, or hosting service. If none is available, check recent change descriptions for the project's conventions.

Use the actual base and the proposed change. A stacked change may target another branch, and a draft may cover uncommitted edits if the user specified that scope. If the diff isn't available, use the supplied evidence and say what it doesn't establish. Don't assume the base or describe changes that existed only in intermediate commits.

## Write for the reviewer

Lead with the outcome and why it matters. Link the issue or spec if it supplies the requirements. Use the project template; if none exists, use only the sections that help:

- Summary: What changed and why. Surface any breaking change early.
- Reviewer focus: Non-obvious behavior, invariants, or decisions that need judgment. Don't list files the reviewer can see in the diff.
- Compatibility: Name affected contracts, removals, and any action consumers must take. Use the actual before and after when they clarify the impact.
- Verification: Relevant evidence and any consequential gaps. Distinguish a check that ran from one that is still planned. Link CI when it already shows the result.
