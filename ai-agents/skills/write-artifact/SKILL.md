---
name: write-artifact
description: "Draft or revise pull or merge request descriptions, tickets, bug reports, design docs, decision records, technical specs, and reports. Adapt the draft to the audience and project format. Use for documents and wording, not for code changes."
---

# Write an artifact

Mode: read-write when editing files; draft-only otherwise. Follow the caller's delivery target and do not publish external artifacts without authorization.

## Establish context

Use the reader named in the request or discussion. Otherwise infer the audience from the destination, document type, and topic. A change description usually goes to a reviewer who can read the diff; a ticket or report may also reach people outside engineering. Before drafting or restructuring a document, identify its intended audience and purpose. Ask only if missing audience or purpose would materially change the draft.

Check the applicable project guidance, template, and nearby examples. Follow the project's format, terminology, and language when specified. Use the guidance below where the project has no convention. For mixed audiences, lead with the outcome or decision in plain language, then give technical detail where readers can find it.

## Draft or revise

1. Lead with what the reader needs to understand, decide, or do. Use plain language and make the link between ideas explicit. Cut generic prose and details the reader can already get from a linked source.
2. Ground claims in the supplied materials and the work itself: observed inputs and outputs, measurements, decisions, and trade-offs. Verify uncertain facts from available sources. If they cannot be verified, state the gap without presenting a guess as fact or a decision as settled.
3. Match depth and citations to the document's stage and reader: requirements state needs; planning names items by user-observable capability with behavior-level acceptance and cites docs or tickets; implementation details (files, modules, libraries, `file:line`) belong only in engineering specs or tickets unless part of the requirement. Use a form that makes the information easy to check: prose for reasoning, a checklist for acceptance, or an example for a changed contract.
4. Describe the change that matters to the reader. For a change description, compare with the actual base and disclose real removals and compatibility changes. For a ticket or spec, state the intended outcome. For a decision record, preserve the constraints, alternatives, and trade-offs that explain the decision. Omit work history unless it helps the reader act or understand a decision.
5. When revising, fix the order before polishing, and move the main point forward while preserving the evidence and decisions it depends on. When a decision changes, sweep the entire document in the same pass to update or remove contradicting or dependent content. When the existing structure no longer supports the document's purpose, rebuild the outline and rewrite the affected sections instead of applying further local patches.

## Use the relevant guidance

- Pull or merge request description: see [`references/change-description.md`](references/change-description.md) for comparing against the base and writing for reviewers.
- Ticket, issue, or implementation spec: see [`references/ticket.md`](references/ticket.md) for requirements and testable outcomes.
- Design doc or decision record: distinguish accepted decisions, proposals, and open questions. Include consequences and alternatives when they explain the choice.
- Report: lead with the finding or decision needed, then give evidence, limits, and next steps as relevant.
