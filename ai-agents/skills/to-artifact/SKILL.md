---
name: to-artifact
description: "Formats and writes formal documents: PR descriptions, Jira tickets, GitHub issues, technical specs, and any similar written artifact. Use whenever the user asks to create, draft, write, refine, rewrite, polish, reorganize, or format any of: pull request descriptions, PR summaries, Jira tickets, bug reports, GitHub issues, design docs, or technical specifications. Applies its anti-fluff, flat writing style to future artifact types beyond this list."
---

# Writing & Technical Spec Guide

Writing principles for drafting crisp, human, readable specs, tickets, and PR descriptions without AI fluff.

## Writing Principles

1. **Zero AI Fluff & Meta-Talk**: Never include conversational intros ("Here is your ticket:"), promotional filler words (`seamlessly`, `robustly`, `comprehensively`, `game-changing`, `crucial`, `pivotal`), or redundant concluding summaries. Cut any paragraph that would still fit unchanged in someone else's document on the same topic.
2. **Flat Structure**: Write prose paragraphs. Use a list only for things that are a list (scope items, checklists), and do not start bullets with bold lead-ins. Keep one layout per section: if a section mixes three or more structures (paragraphs, bullets, numbered lists, nested notes), turn the bullets back into paragraphs. Put a side note in its own sentence after the list, not in parentheses inside an item.
3. **Short Paragraph Cap**: Keep paragraphs to 1-3 sentences maximum. Split long blocks into more paragraphs or code blocks.
4. **Observable & Factual**: Describe system behavior using observable inputs, actors, and outcomes instead of vague adjectives (e.g., "Returns HTTP 400 when name is empty" instead of "Handles errors gracefully").
5. **Shape over Prose**: Express API, schema, or structural changes as concrete code blocks (JSON, diffs, or pseudo-code) rather than multi-paragraph text descriptions.
6. **Domain Language**: State requirement facts in domain language without leaking implementation internal names (keep file paths, class names, and code hints inside Developer Notes).
7. **Current State Only**: Describe the target state, not how you got there. A PR or ticket states the net result relative to its base; a design doc states the decisions in force. Never write "originally X, now Y", "replaced", "no longer", "removed", rejected options, or anything added and removed inside the same branch. When a decision changes, rewrite the affected section instead of annotating it.

## Artifact Structure Routing

Apply the writing principles above, then follow the specific structure for your target artifact:

- **GitHub PR Description**: Refer to [`references/github-pr.md`](references/github-pr.md) (check project `.github/pull_request_template.md` first; focus on what was built, key diffs, and side effects).
- **Design Doc / Living Spec**: Keep only the decisions in force. Mark unbuilt parts as planned and list only their decided points and open evaluation items. The open-questions list holds only undecided items; delete a question once it is decided and write the answer into its section.
- **Jira Ticket / Issue / Technical Spec**: Refer to [`references/jira.md`](references/jira.md) (focus on problem, solution, AC checklist, and developer notes).
