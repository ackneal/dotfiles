---
name: to-artifact
description: "Formats and writes formal documents: PR descriptions, Jira tickets, GitHub issues, technical specs, and any similar written artifact. Use whenever the user asks to create, draft, write, refine, rewrite, polish, reorganize, or format any of: pull request descriptions, PR summaries, Jira tickets, bug reports, GitHub issues, design docs, or technical specifications. Applies its anti-fluff, scannable writing style to future artifact types beyond this list."
---

# Writing & Technical Spec Guide

Writing principles for drafting crisp, human, ADHD-friendly specs, tickets, and PR descriptions without AI fluff.

## Writing Principles (Anti-Slop & ADHD-Friendly)

1. **Zero AI Fluff & Meta-Talk**: Never include conversational intros ("Here is your ticket:"), promotional filler words (`seamlessly`, `robustly`, `comprehensively`, `game-changing`), or redundant concluding summaries.
2. **Bold Lead-in Scanning**: Every bullet point must start with a **bold lead-in phrase** (2-4 words) so the document can be scanned in seconds.
3. **Short Paragraph Cap**: Keep paragraphs to 1-3 sentences maximum. Break long blocks into scannable lists or code blocks.
4. **Observable & Factual**: Describe system behavior using observable inputs, actors, and outcomes instead of vague adjectives (e.g., "Returns HTTP 400 when name is empty" instead of "Handles errors gracefully").
5. **Shape over Prose**: Express API, schema, or structural changes as concrete code blocks (JSON, diffs, or pseudo-code) rather than multi-paragraph text descriptions.
6. **Domain Language**: State requirement facts in domain language without leaking implementation internal names (keep file paths, class names, and code hints inside Developer Notes).

## Artifact Structure Routing

Apply the writing principles above, then follow the specific structure for your target artifact:

- **GitHub PR Description**: Refer to [`references/github-pr.md`](references/github-pr.md) (check project `.github/pull_request_template.md` first; focus on what was built, key diffs, and side effects).
- **Jira Ticket / Issue / Technical Spec**: Refer to [`references/jira.md`](references/jira.md) (focus on problem, solution, vertical slice steps, AC checklist, and developer notes).
