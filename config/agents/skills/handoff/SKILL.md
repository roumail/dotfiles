---
name: handoff
description: Write or update a handoff, a folder of markdown files in the handoff store, so someone with no context can take over a piece of work. Use when the user asks for a handoff, a handover, or to write up where some work stands for someone else to pick up. Writes the markdown only; rendering it to a PDF is the handoff-pdf skill. Not for a PR description or a commit message.
---

# Write a handoff

This skill writes the markdown and stops there. It does not build a PDF: that
is the `handoff-pdf` skill, used only when the user asks for one.

The format is defined in `~/.config/handoff/FORMAT.md`: read it in full before
writing anything, and follow it over anything you remember about it. A
`FORMAT.md` in the handoff folder itself replaces it for that handoff.

## Steps

1. Look for a handoff on the same work first: `handoff list` lists this
   repository's, from every worktree, with the branch each was started on
   and its title (`handoff list -a`: every repository's; `handoff list all`
   adds the archived ones, marked `A`). An entry `<repo>/<folder>` is
   the folder `${HANDOFF_DIR:-~/.local/share/handoffs}/<repo>/<folder>`.
2. To refresh a handoff, after `handoff import` or `handoff scope`: do it
   yourself, as below. `handoff refresh` is the user's way to start an agent
   for this; don't run it from a session.
   Rewrite the handoff to match the code as it is now, in FORMAT.md's format
   (an imported handoff may predate it, and have no `history.md`: add it).
   If it has a `.scope`, each dated block there is an instruction, its note
   saying what to check and its paths, relative to the repository, where:
   read those paths. Without one, check everything the handoff says about
   the code; outside a repository there is no code to check, only the format.
   Always add a log entry to `history.md`, even when nothing else had to
   change: that it was refreshed, which `.scope` blocks you applied and what
   changed. `handoff refresh` takes a run without an entry as failed, and a
   later refresh applies only the blocks after those. Then set `format=` as
   below, and continue at step 5.
   To update a handoff that exists, first check that something was decided
   since its latest log entry in `history.md` (FORMAT.md's "Updating a
   handoff" says what counts). If nothing was, tell the user it is current
   and stop: don't rewrite it, don't change its date. Otherwise follow
   "Updating a handoff" and skip to step 5.
   In a refresh or an update, check the `format=` line in the handoff's
   `.handoff` against
   `shasum -a 256 ~/.config/handoff/FORMAT.md | cut -c1-12`. If it is
   missing or different, the handoff was written to an older format: rewrite
   it in the current one, say so in the log entry, and set `format=` to the
   current value. Older formats are not kept. A folder with its own
   `FORMAT.md` follows that one, and its stamp is left as it is.
   To start one, create it with a short topic (`auth-retry`):
   ```sh
   handoff init <topic>
   ```
   It goes in the store as `<repo>/<yyyy-mm-dd>-<topic>` and prints the
   path. Only if the user names a folder, pass that path instead (with a
   `/`, such as `./notes/x`); don't put it among a repository's tracked
   files unless the user says to.
3. Gather the facts before writing: what was decided and why, and the
   phases the work falls into. Use `git log` and the branches to reconstruct
   how it evolved and the commands that run the tests, but don't copy
   snapshot details (SHAs, line numbers, test counts) into the handoff: the
   repository has them. Check what you state; don't write from memory what a
   command can tell you.
4. Replace every `TODO(handoff)`, and add topic files as FORMAT.md describes.
   Mark what you read but did not run.
5. Check it: no `TODO(handoff)` left (`grep -rn 'TODO(handoff)' <folder>`),
   every file listed in the README's Contents, and every relative link
   pointing at a file in the folder and a heading that exists.
6. Tell the user the folder's path, and list anything you could not establish
   (an owner, a decision) so they can fill it in. Don't build the PDF unless
   they ask; if they do, follow the `handoff-pdf` skill.

## Conventions

- Don't commit or push the handoff unless asked; the git rules apply as usual.
- Don't edit `~/.config/handoff` to change the format: it is the dotfiles'
  `config/handoff`. For one handoff, put a `FORMAT.md` in its folder.
