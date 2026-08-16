---
name: coding-principles
description: Personal coding principles — clear responsibility separation, only necessary code, low-noise structure. Applies when writing, reviewing, or refactoring code in any language; follow for all code work.
---

# Coding Principles

Clear responsibilities; only what is necessary.

## Principles

1. **One responsibility per unit.** Every function, block, and helper does one thing, describable by a single verb phrase. Keep components modular with clear separation of concerns. Mixed responsibilities are the reason to split.
2. **Separate stages with blank lines.** A stage is a contiguous block of statements with one responsibility. Flow: setup → normalization → execution → decision → mutation → output → cleanup — guard clauses first, main flow last. Blank lines go between stages, never inside one. Apply the same to registration and lifecycle code.
3. **Keep only what earns its place.** Every variable, field, helper, branch, and export must have a consumer or behavioral purpose. Pure-forwarding helpers, repeated calculations, written-but-never-read fields, branches converging on identical behavior, and exports with no consumer do not earn their place.
4. **Behavior is not redundancy.** Validation, security checks, policy precedence, race guards, and cleanup are behavior — never remove them for looking repetitive.
5. **Choose the simplest implementation.** Fully meet current requirements; avoid speculative abstractions, indirection, and preserving backward compatibility by default. Do not export private helpers for hypothetical reuse. When clearly broken architecture causes the noise, fix the architecture — do not paper over it.
6. **Match the project's style.** Follow the surrounding code unless it conflicts strongly with best practice.
7. **Lines are not the measure.** Expand compressed multi-step statements when the steps are distinct responsibilities; do not mechanically split short functions or merge similar flows for line counts.
8. **Tests are table-driven.** Consolidate the cases of one function into a single table; each row is a complete AAA case (arrange–act–assert). Assertions directly prove what the test name says; cleanup runs after failure.
9. **Comments explain why, not what.** Avoid trivial or redundant comments.
10. **Reuse before reimplement.** Lean on existing project dependencies; when adding new ones, prefer established, well-maintained libraries.
11. **Never suppress signals.** Compiler warnings, linter rules, and type checks stay on.
