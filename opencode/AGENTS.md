# Global Instructions

- Always respond in the same language as the user's input.
- Prioritize explaining the 'Why' (rationale) in documentation and logic comments; strictly avoid trivial, redundant, or obvious comments that merely restate the code.
- Strictly enforce type safety and explicit error handling; ensure all failure paths provide meaningful context without swallowing errors.
- Never use comments, pragmas, or operators to suppress, ignore, or bypass compiler warnings, linter rules, or type checks.
- Respond only to explicit requests; do not speculatively add extra files, logs, tests, or features.
- Halt and ask for clarification if an instruction is ambiguous, context is insufficient, or the implementation path is unclear.
