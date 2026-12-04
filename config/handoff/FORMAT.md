# Handoff format

This document defines what a handoff is and how to write one. It is part of every handoff PDF, so
whoever (or whatever) reads the PDF knows the rules it was written under and can update it.

A handoff lets someone with no context take over a piece of work: what it is, where it stands,
what to do next, and why it is the way it is. It is a folder of markdown files, rendered to one
PDF by `handoff build`.

## Folder layout

```
<name>/
  README.md          current truth: goal, status, next actions, decision, contents
  <topic>.md         reference, one per subject (implementation, dependencies, branches, ...)
  history.md         rationale: rejected options, earlier attempts, known gaps
  FORMAT.md          optional: overrides this document for this handoff only
  .handoff           written by handoff init: where it was started (project, worktree,
                     branch, directory); not part of the PDF
```

- `README.md` is the entry point and the only file that states the current plan.
- Topic files are reference. They describe things as they are, or as they are meant to be, and
  never say what the plan is.
- `history.md` is rationale only. Nothing in it is the plan.
- Every file starts with one H1. Files link to each other with relative links
  (`[text](topic.md)`, `[text](topic.md#heading)`, `[text](#heading)` within a file), with
  heading anchors as GitHub makes them. Anchors belong to their file, so two files can both
  have a `## Status`. The PDF turns these into internal links, and the build fails on a link
  to a file outside the folder or to a heading that does not exist.
- Chapter order in the PDF follows the order the README first links to each file. List every
  file in the README's Contents table.

## README.md

In this order:

1. **H1**: what the work is, as a sentence a stranger understands. It is the PDF title.
2. **Goal**: a short block quote. The outcome, not the steps.
3. **Status**: see below.
4. **Context**: why the work exists (the ticket, the bug, the request) and what is observably
   wrong today.
5. **Decision**: what was chosen and the boundaries of the design. If it is the end state and
   not the first step, say so and point to Status.
6. **Contents**: a table of every other file and what it covers. Mention that the README is
   the current truth, the topic files are reference and `history.md` is rationale.

### Status

The section a reader goes to first. Put in it, and nowhere else:

- **As of**: the date, in italics. "Update this section, and only this section, when the plan
  changes."
- **Current plan**: one short paragraph. If the plan differs from the Decision, say which is
  which, and point to the reason in `history.md`.
- **Not decided**: anything the plan depends on that is still open.
- **Next actions**: a numbered list, in the order to do them, each small enough to start.
- **Open questions**: a table of Question, Who decides, Blocks.
- **Pinned versions**: dependencies and versions the work relies on.
- **Resuming**: the exact commands to get back to a working state (worktrees, tests,
  rebuilding the PDF), in a code block.
- **Branch heads** (or the equivalent for the work): a table of branch and short SHA at the
  time of writing.

## Writing rules

- State each fact once, in the file that owns it. Link from everywhere else.
- Date what can go stale, and say what is stale. Prefer "as of 2026-12-04" to "currently".
- Separate what was run from what was read. Mark the latter ("read from the code, not run").
- Name things exactly: paths, functions, branches, commands, in code font.
- Keep rejected options and earlier attempts in `history.md`, with the reason, so they are not
  proposed again.
- Say who owns each decision that is not the reader's to make (merging, releasing, production
  data).
- No narration of how the document was written, no recap of the conversation. Write what the
  reader needs to act.
- Placeholders in a new handoff are marked `TODO(handoff)`. The build warns until none are
  left.

## Updating a handoff

1. Change the facts in the topic files.
2. Update Status: the date, the plan, the next actions, the open questions, the heads.
3. If a decision changed, move the old reasoning to `history.md`; do not leave the two
   contradicting each other.
4. Rebuild the PDF.

## The PDF

`handoff build <folder>` writes `<folder>/<folder>.pdf`, ordered as above, with the date and git
commit on the title page and this document as the last chapter. The sources, including this
document, are embedded in the PDF as file attachments (listed after the last chapter), so the PDF alone is enough to recreate
the folder (`pdfdetach -saveall <file>.pdf`).

`handoff init <topic>` creates `<yyyy-mm-dd>-<topic>` with a README and `history.md` from the
template, in the store under the repository's name, so every worktree of a repository finds
it: `handoff list` lists them, `handoff edit` opens one. The dotfiles' `config/handoff/README.md`
says where the store is.

## Changing this format

Edit `FORMAT.md` (and `template/`) in the dotfiles' `config/handoff`, linked to
`~/.config/handoff`, to change the format for every new handoff. Put a `FORMAT.md` in a handoff folder to change it for that handoff only; the PDF
carries whichever one was used.
