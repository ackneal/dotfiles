# Document check

## Outline

- Identify the reader and the one question the document answers for them.
- Give each section one line. State what the reader will know after reading it.
- List material that belongs elsewhere and where to find it. Follow the guidance under **Artifact types**.

## Criteria

- **Main point.** Make the outcome or next action clear on first reading. Replace a table that conveys only one idea with a sentence.
- **Necessary sections.** Remove sections that do not help the reader understand, decide or act. Check for unrequested rollout steps, acceptance lists, verification notes, and risk sections.
- **One source per fact.** Keep one authoritative source. Link to it instead of repeating details the reader can find there.
- **Relevant history.** Incorporate feedback directly instead of logging edits or replies. State the current rule on current-state pages. Preserve actual changes, migration actions, incident timelines and evidence, and reasons for recorded decisions.
- **Reader focus.** Remove instructions and reminders to the author and commentary on how the document was written.
- **Decision status.** Put each undecided item in a note where it applies. Do not present it as fact. Remove resolved items from lists of open questions.
- **Evidence.** Check claims about the system against code, observed inputs and outputs, measurements, or supplied evidence. Mark claims you cannot verify. Copy exact values, URLs, and names from the source.
- **Terminology.** Use the reader's term for each concept across the title, body, diagrams, and linked pages. Spell out the full name on first use. Distinguish overlapping names such as “AI platform” and “platform”.
- **Consistency.** Compare the document with linked tickets, pages, PRs, and code. Distinguish proposed changes from contradictions.
- **Template.** If a template applies, use only its headings. Use each heading as intended.
- **Brevity.** Prefer replacing or deleting text to adding it. Make each new paragraph replace existing text or answer a new question. Keep the evidence and decisions the reader needs. Rewrite from the outline if much of the draft misses the reader's question.

## Artifact types

- **Requirement.** State the problem, the benefit to the user, then the limits of this stage and when they end. Merge cases that differ by one condition. Leave protocol, authorization steps, API, and storage details to design unless they are requirements.
- **Plan.** Name each item by its observable capability. Define acceptance criteria in terms of behavior. Cite the relevant documents or tickets.
- **Product design.** Show who calls whom, then describe the data, flows, rules, and API. Separate responsibilities. Design only what this team owns, not its consumer.
  - State each API's purpose, supported cases, and request and response shapes. Give the column and exact value for each stored fact.
  - Put developer remarks in a note. Omit code locations, rollout steps, and investigation logs.
  - Describe this stage in full. Give the purpose and feasibility of the next stage. List unscheduled work.
  - Compare complete options while deciding. After the decision, show only the chosen design and link to the decision record if one exists.
- **Engineering spec.** State the intended outcome and how to implement it. Put relevant module, library, file, and `file:line` details here, not in product designs or tickets.
- **Decision record.** Distinguish proposals from accepted decisions. Preserve the constraints, alternatives, trade-offs, and consequences that explain the choice.
- **Report.** Lead with the finding or decision needed. Give the evidence, limits, and relevant next steps.
- **Ticket or issue.** Follow the [ticket guide](ticket.md).
- **Pull or merge request description.** Follow the [change description guide](change-description.md).
- **Message to a person.** Start with why the message concerns the recipient. Group required actions by task. Give exact, copy-ready values. State what already works.
  - Omit steps the recipient already knows and explanations of your own choices. Cut unnecessary words, not values.
  - Preserve the sender's voice when polishing a draft. Do not add requests or reasons the sender did not ask for.
  - Put commands in one paste-ready block. Verify the values against code. Identify read-only commands and commands that write. Mark every placeholder.
- **Open questions.** Group related questions. Remove any that existing policy, terms, or code already answer. Recommend one answer per remaining question.
- **Owner edits.** Treat the owner's direct edits as final. Adapt surrounding sections to match. Use examples for direction and improve on them rather than copying them verbatim.

## Report

Quote failing sentences. Identify missing information, contradictions and gaps in evidence. Omit passing criteria.

## Examples

Use these examples to guide judgment, not as fixed rules.

| Before | Change to | Why |
| --- | --- | --- |
| PR description listing a dozen edge cases and decisions | One-sentence result, a flow diagram or table of differences, where to start reading, and at most three reviewer decisions | Reviewers need what changed first; details belong in the diff and ticket |
| Requirement page detailing consent screens, tokens, and login steps | User needs only (single identity, member continuity, no re-registration) | Authorization flow is design, not user requirement |
| Pasting review feedback into the doc as update history or notes | Rewrite directly as the current design | Documents serve readers who were not in the discussion |
