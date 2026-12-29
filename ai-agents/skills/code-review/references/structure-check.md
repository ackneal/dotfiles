# Structure check

## Map

- State the goal and what must stay unchanged. Show the resulting file layout and trace the call path from entry to storage, output or side effect.
- List affected units only. Group units with the same responsibility and consumers.

| Unit | One job (verb phrase) | Current consumer or purpose | Existing option and reason to reuse or differ |
| --- | --- | --- | --- |

- Search the owning module, nearest sibling and shared packages. Name relevant matches or what you searched for.
- When adapting a flow, show old and proposed steps side by side in short pseudocode. Mark each step retained, deliberately different or unnecessary.

## Criteria

Apply the same criteria when writing and reviewing. Use the project's architecture and language. Skip inapplicable checks. Investigate deviations before treating them as findings.

### Need and reuse

- Identify a consumer or observable purpose. Count existing callers, public contracts, framework registration and external integrations even without a call site in the diff.
- For an agreed standalone prerequisite, name the dependent work and how to verify the prerequisite now. Defer speculative additions to first use.
- For each new layer, wrapper, registry, export, type, setting, switch, endpoint or storage change, explain what the existing design cannot express. Require a real boundary or policy for forwarding layers. Keep private helpers private until a consumer needs them.
- Compare behavior, adoption and risk, not names alone. Flag unexplained duplication only when an existing option fits safely. Adapt moved code to its destination.
- If extraction would destabilize a working flow, preserve it. Match its rules in the new flow without forcing reuse.
- Identify the failure each guard prevents and compare sibling safeguards. Preserve contractual checks and mechanisms that declare participation. Investigate unknown safeguards rather than removing them. Avoid new controls for hypothetical mistakes.

### Responsibilities and flow

- Place behavior with the owner of its rules, not the caller or URL prefix. Trace what each layer must know.
- In a layered service, for example, let routes select a use case, business rules determine outcomes, storage handle persistence and adapters translate external terms. Do not introduce layers to match the example.
- State each job in one verb phrase. Separate rules that change independently, even when they write the same data. Combine units that share all data and change together. Avoid stacking units for one responsibility.
- For identical rules with different inputs, prefer one operation with input-specific conversion. Make step order and differences visible. Keep caller-specific details at the edge or in the step that owns them.
- If branches repeat on the same data shape, check for a missing model or dispatcher. Combine equivalent conditions using existing types without crossing lifecycle boundaries or reordering effects.
- Prefer a direct branch to speculative polymorphism. Unless an existing contract requires abstraction, wait for a third concrete use before generalizing a pattern.
- Put guards first and the main path last. Separate stages with blank lines, never within one responsibility. Group setup, normalization, execution, decisions, mutation, output and cleanup where present, including registration and lifecycle code.
- Expand compressed statements when they mix jobs. Never split or merge for line count alone.
- Derive state unless it represents an independent fact. Reuse errors, statuses, identities, collections and named sets. Keep locals that clarify intent, avoid repeated work or capture a point in time. Avoid unused production state for tests or hypothetical compatibility.
- Prefer existing dependencies. If a new one is authorized, favor a maintained, established library.

### Contracts and effects

- Start with the caller's decision. Match sibling API responses for equivalent cases. Prefer stable resource terms to consumer names.
- Combine opposite choices or related data only when they belong to one decision with the same permissions and lifecycle. Justify each new field, especially personal data. Never infer that an existing public field is unused from a local search alone.
- For persistence changes, identify readers, writers, stored values and locations. Distinguish inherited values from those that must be regenerated or reset.
- Compare indexed or batched reads with repeated queries when results are equivalent. If updating on next use is safe, identify records that remain unfilled and for how long.
- Identify writes that must succeed or fail together. Check transaction ownership, recovery and the consequences of partial failure. Keep external calls outside database transactions unless the project has a justified protocol.
- Reuse validated inputs within the same trust boundary. Preserve checks across boundaries.
- Compare events and side effects with sibling flows. Preserve events with the same meaning. Justify differences from producer obligations and consumer behavior, not analogy alone.

### Names and placement

- Name the result or effect, not timing or mechanism. If a qualifier cannot clarify the job, revisit the responsibility. Recommend one name and explain why. Give distinct alternatives only when requested.
- Check project enums, constants and sibling methods first. For competing terms, compare baseline usage across files, aliases, types, methods, logs, tests and comments.
- Give different concepts distinct words. Match sibling verbs and word order. Let context supply obvious qualifiers. Name parameters when they clarify ambiguous types.
- Follow local file conventions. Keep small related helpers near their caller. Flag misleading file names, not files merely because their contents changed.

### Preservation and tests

- Check every changed line against the goal, including shared code, comments and import aliases. Preserve unrelated edits by others. Use comments for non-obvious reasons, not code summaries or task history.
- Compare existing callers and old clients before and after. Outside the feature, require identical results unless a change was agreed.
- Identify the rule and failure path each test proves. Treat defaults, constants, constructors and framework integrations as potential contracts. Account for distinct failures at different layers.
- Recommend removing tests only when they prove no distinct behavior, boundary or regression. Identify affected behavior that lacks coverage, including added conditions, error paths, configuration or wiring whose removal or inversion no test assertion would catch.
- Use one table per function with a complete arrange–act–assert case per row. Distinguish the intended path from unrelated errors. Use realistic mocks and fixtures, exercise invalid inputs explicitly and clean up after failures. Test observable effects rather than replacing removed bookkeeping.

## Report

Cite the unit, `file:line` and supporting contract, caller or precedent. Explain the impact and recommend one concrete correction. Include a revised tree or call path only when it clarifies a structural change. Report material gaps, not a transcript of checks, passing categories or a line inventory. Do not edit during review.

## Examples

| Situation | Judgment |
| --- | --- |
| Renaming a lookup that duplicates an existing safe query | Use the existing query instead of naming another wrapper. |
| Two inputs reach the same write | Share the operation if the rules match; share only the write if eligibility differs. |
| `afterRegistration` only sends a notice | Use `notifyRegistered` to name the effect rather than the timing. |
| `source` means both an account category and a login service | Use the project's distinct terms for account type and provider. |
