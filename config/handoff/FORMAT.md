# Handoff format

This document defines what a handoff is and how to write one. It is part of every handoff PDF, so
whoever (or whatever) reads the PDF knows the rules it was written under and can update it.

A handoff lets someone with no context take over a piece of work: what it is, where it stands,
how it got there, and what comes next. It is a folder of markdown files; the folder is the
handoff. Rendering it to one PDF with `handoff build` is a separate, optional step, for when it
has to be sent or read somewhere else.

## A record of decisions, not a snapshot

The repository is the snapshot. `git log`, `git status` and the branch show what the code is
right now, and the PDF's title page stamps the commit it was built at. A handoff records what the
repository can't show: what was decided, why, and what is left. So it names things that last
(branches, files, functions, commands, behaviour) and leaves out what changes with every commit:
SHAs, line numbers, test counts, diff sizes, "the function now looks like ...".

A handoff goes stale only when something is decided that it doesn't say yet. A session that writes
code, runs tests or fixes things along the planned path leaves it current. Don't touch it after
that kind of session.

## Folder layout

```
<name>/
  README.md          goal, status, phases, decision, contents: where the work is going
  <topic>.md         reference, one per subject (design, dependencies, setup, ...)
  history.md         how it got here: a dated log of decisions, and rejected options
  FORMAT.md          optional: overrides this document for this handoff only
  .handoff           written by handoff init: where it was started (project, worktree,
                     branch, directory); not part of the PDF
```

- `README.md` is the entry point and the only file that states the current plan.
- Topic files are reference. They describe things as they are meant to be, and never say what the
  plan is.
- `history.md` is the record of how the work evolved. Nothing in it is the plan.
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
4. **Phases**: see below.
5. **Context**: why the work exists (the ticket, the bug, the request) and what is wrong without
   it.
6. **Decision**: what was chosen and the boundaries of the design. If it is the end state and
   not the first step, say so and point to Phases.
7. **Contents**: a table of every other file and what it covers. Mention that the README is
   where the work is going, the topic files are reference and `history.md` is how it got here.

### Status

The section a reader goes to first. Short, and written so it holds until the next decision:

- **Updated**: in italics, the date of the latest decision it reflects (the latest entry in
  `history.md`). Not the date of the last session.
- **Phase**: the current phase, by name, linking to it under Phases.
- **Where it stands**: one short paragraph in terms of behaviour: what works, what doesn't yet,
  what it is waiting for. "Retries work end to end; the config isn't wired up yet", not
  "3 of 5 tests pass at `abc123`".
- **Open questions**: a table of Question, Who decides, Blocks. "None." when there are none.
- **Resuming**: the commands to get back to a working state (the worktree, the branch by name,
  the tests), in a code block.

### Phases

The work as a sequence of phases, in order, as a numbered list. Each phase is one item: a bold
name, its state, and the outcome it delivers in a sentence.

- *done* (with the date it finished): what it delivered. Done phases stay, so the list shows the
  evolution.
- *current*: its remaining steps as a sub-list. Each step is a piece of work, not a command, so
  finishing a step is the only thing that changes it.
- *next* and *later*: the outcome only. Detail them when they start.

Phases can be revised. When the plan changes, rewrite the phases that haven't started and say why
in `history.md`; leave done phases as they were.

## history.md

1. **Log**: one entry per decision, oldest first, so it reads as the work's evolution. Each entry
   is an H3, `### <yyyy-mm-dd>: <the decision in a few words>`, then what was decided, why, and
   what it replaced. Entries are not edited later: a decision that is reversed gets a new entry
   that links to the old one.
2. **Rejected options**: a table of Option, Why not, and a link to the log entry, so they are not
   proposed again.
3. **Known gaps**: limits of the work that are accepted, not planned.

## Writing rules

- State each fact once, in the file that owns it. Link from everywhere else.
- Name what lasts: paths, functions, branches, commands, in code font. No SHAs, line numbers,
  counts or excerpts of code that will change; the reader has the repository.
- Dates belong to decisions: the Updated line, the log, finished phases. Elsewhere, write what
  holds until the next decision.
- Separate what was run from what was read. Mark the latter ("read from the code, not run").
- Say who owns each decision that is not the reader's to make (merging, releasing, production
  data).
- No narration of how the document was written, no recap of the conversation. Write what the
  reader needs to act.
- Placeholders in a new handoff are marked `TODO(handoff)`. The build warns until none are
  left.

## Updating a handoff

Update it when, and only when, something was decided: a phase finished or started, the plan or
the phases changed, an option was rejected, an open question was answered or a new one came up.
If nothing was decided, leave it alone, date included.

1. Add an entry to the log in `history.md` (and the rejected options, if any).
2. Update Status (the date, the phase, where it stands, the open questions) and Phases.
3. If the decision replaced another, change the README and topic files so they state only the new
   one; the old one lives in the log.

Updating a handoff does not rebuild its PDF. A PDF is a copy of the folder at the time it was
built; build a new one when it is needed.

## The PDF

`handoff build <folder>` writes `<folder>/<folder>.pdf`, ordered as above, with the date and git
commit on the title page and this document as the last chapter. The sources, including this
document, are embedded in the PDF as file attachments (listed after the last chapter), so the PDF
alone is enough to recreate the folder (`pdfdetach -saveall <file>.pdf`).
A table wider than the page wraps to fit it, in a smaller font when its words alone are too
wide, so a table can have the columns its content needs.

`handoff init <topic>` creates `<yyyy-mm-dd>-<topic>` with a README and `history.md` from the
template, in the store under the repository's name, so every worktree of a repository finds
it: `handoff list` lists them, `handoff edit` opens one. The dotfiles' `config/handoff/README.md`
says where the store is.

## Changing this format

Edit `FORMAT.md` (and `template/`) in the dotfiles' `config/handoff`, linked to
`~/.config/handoff`, to change the format for every new handoff. Put a `FORMAT.md` in a handoff
folder to change it for that handoff only; the PDF carries whichever one was used.

`handoff init` records the format a handoff is written to in its `.handoff`: `format=`, the first
12 digits of `FORMAT.md`'s sha256. A copy keeps its source's; a handoff imported from loose files
has none. The build doesn't read the format, so a handoff in an older one still builds. Older
handoffs are not kept in their format: the next update rewrites them in the current one.
