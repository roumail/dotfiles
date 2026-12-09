---
name: handoff-pdf
description: Build the PDF of a handoff that already exists, with the handoff command (pandoc and xelatex), and fix the errors the build reports. Use when the user asks for a handoff's PDF, to render, build or export a handoff, or to send one. Not for writing or updating the handoff itself: that is the handoff skill.
---

# Build a handoff's PDF

Render a handoff folder, as the `handoff` skill writes it, to one PDF. This
skill doesn't change what the handoff says.

## When to use

- The user asks for the PDF of a handoff, or to build, render, export or send
  one.
- Not to write or update a handoff: use the `handoff` skill. Updating a
  handoff doesn't call for a new PDF.

## Steps

1. Find the handoff: `handoff list` (this repository's) or `handoff list -a`
   (every repository's). With several candidates and no name from the user,
   ask which.
2. Build it:
   ```sh
   handoff build <name>
   ```
   It writes `<folder>/<folder>.pdf`.
3. Fix what it reports, in the markdown:
   - a link to a missing file or heading: fix the link, or the heading it
     meant. Don't delete a link to make the build pass.
   - placeholders left (`TODO(handoff)`): the handoff isn't finished. Tell the
     user which, and fill them only from facts you can check; otherwise leave
     them and say so.
   Then build again.
4. Tell the user the PDF's path.

## Conventions

- `handoff` needs pandoc and xelatex (`~/.config/handoff/README.md` says how
  to install them). If either is missing, say so and stop; don't render
  another way.
- Fixes stay within the folder's markdown; the format is
  `~/.config/handoff/FORMAT.md`, and its "Updating a handoff" still applies if
  a fix changes what the handoff says.
- Don't commit or push the PDF unless asked.
