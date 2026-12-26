# Pull and merge request descriptions

## Scope

- Compare the proposed change with its actual base. Check the target branch for each change in a stack. Do not assume the base.
- Include uncommitted edits in a draft only if the user specified that scope.
- Exclude changes that existed only in intermediate commits.
- If the diff is unavailable, use the supplied evidence. State what it does not establish.

## Format

- Lead with one sentence describing the difference users or callers will see. Include any breaking change in that sentence.
- Explain why the change matters. Link to the issue or spec instead of repeating it.
- Limit unchanged behavior to one sentence. Show differences between cases in a table or small flow diagram.
- Point reviewers to the entry file or a key diff anchor where relevant. Do not list files or walk through the implementation.
- Highlight at most three non-obvious decisions, invariants, or trade-offs that need reviewer judgment. Leave other details in the ticket.

## Constraints

- Name affected contracts, removals, and required consumer actions where relevant. Show the actual contract shapes before and after the change.
- State pre-merge conditions and environment requirements only on the PR that needs them. Name the exact environment. Do not repeat prerequisites across a stack of PRs.
- Give relevant verification evidence and flag consequential gaps. Distinguish checks that ran from planned checks. Link to CI when it already shows the result.
