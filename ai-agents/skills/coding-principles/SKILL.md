---
name: coding-principles
description: Personal coding principles — clear responsibility separation, only necessary code, low-noise structure. Applies when writing, reviewing, or refactoring code in any language; follow for all code work.
---

# Coding Principles

Clear responsibilities; only what is necessary.

## Principles

1. **One responsibility per unit.** Every function, block, and helper does one thing, describable by a single verb phrase. Keep components modular with clear separation of concerns. Mixed responsibilities are the reason to split.
2. **Separate stages with blank lines.** A stage is a contiguous block of statements with one responsibility. Flow: setup → normalization → execution → decision → mutation → output → cleanup — guard clauses first, main flow last. Blank lines go between stages, never inside one. Apply the same to registration and lifecycle code.
3. **Keep only what earns its place.** Every variable, field, helper, branch, and export must have a consumer or behavioral purpose. Reuse existing errors, statuses, resource identities, collections, or data instead of adding flags, counters, or copies of the same fact; introduce state only for an independent fact that cannot be safely derived. Keep local variables that clarify responsibility, avoid repeated work, or capture timing snapshots. Never keep otherwise-unused production state solely for tests or compatibility. Pure-forwarding helpers and exports without consumers do not earn their place.
4. **Behavior is not redundancy.** Validation, security checks, policy precedence, race guards, and cleanup are behavior — never remove them for looking repetitive.
5. **Choose the simplest implementation.** Fully meet current requirements; avoid speculative abstractions, indirection, and backward compatibility by default. Combine conditions with the same responsibility and outcome, using existing types and representations. Preserve distinct lifecycle and ownership boundaries and side-effect ordering; fewer `if` statements are not the goal. Fix broken architecture rather than papering over it, and do not export private helpers for hypothetical reuse.
6. **Match the project's style.** Follow the surrounding code unless it conflicts strongly with best practice.
7. **Lines are not the measure.** Expand compressed multi-step statements when the steps are distinct responsibilities; do not mechanically split short functions or merge similar flows for line counts.
8. **Tests are table-driven.** Consolidate the cases of one function into a single table; each row is a complete AAA case (arrange–act–assert). Assertions directly prove the named behavior and intended path; unrelated shared errors must not make cases pass. Fixtures and mocks respect real types and contracts; invalid inputs are explicit test targets, not fixture shortcuts. When production state is removed, verify behavior rather than maintaining replacement bookkeeping. Cleanup runs after failure.
9. **Comments explain why, not what.** Avoid trivial or redundant comments.
10. **Reuse before reimplement.** Lean on existing project dependencies; when adding new ones, prefer established, well-maintained libraries.
11. **Never suppress signals.** Compiler warnings, linter rules, and type checks stay on.
