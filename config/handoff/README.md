# handoff

Handoffs: a folder of markdown files, rendered to one PDF, so someone with no
context can take over a piece of work. [FORMAT.md](FORMAT.md) defines what
goes in one; every PDF carries it.

- `FORMAT.md`, `template/`: the format, and what `handoff init` copies into a
  new handoff. install.sh links this folder to `~/.config/handoff`
  (`$HANDOFF_TEMPLATE_DIR` points `handoff` elsewhere).
- `handoff` (`.config/shell/bin/handoff`): `init`, `list`, `edit`, `archive`,
  `unarchive`, `build`. `handoff help` says more; zsh completes the commands with their
  help, and handoff names with their titles
  (`.config/shell/zsh/functions/_handoff`).
- The agents' skills: `handoff` (`config/agents/skills/handoff`) writes or
  updates the markdown, and `handoff-pdf`
  (`config/agents/skills/handoff-pdf`) builds the PDF from it, only when
  asked.

Needs pandoc and xelatex to build: `brew install pandoc && brew install --cask
basictex`, then `sudo tlmgr install attachfile2`.

## Where handoffs go

One store, `$HANDOFF_DIR` (default `~/.local/share/handoffs`), a folder per
repository:

```
~/.local/share/handoffs/
  dotfiles/
    2026-12-05-handoff-store/     README.md, history.md, ..., .handoff, the PDF
    2026-11-30-tmux-restore/
  misc/                           started outside any repository
```

`handoff init <topic>` puts the handoff under the repository it runs in,
named after `origin` (`dotfiles` for `git@github.com:roumail/dotfiles.git`),
or after the repository's folder when there is no `origin`. Every worktree and
subdirectory of a repository gives the same name, so a handoff started in one
worktree is found from all the others. `.handoff` records where it was started
(worktree, branch, directory).

A repository's name changes if `origin` is added or renamed later: its
handoffs stay under the old name (`handoff list -a`, `handoff edit
<old>/<folder>`).

```sh
handoff init auth-retry          # ~/.local/share/handoffs/<repo>/2026-12-05-auth-retry
handoff list                     # this repository's, newest first: entry, branch, title
handoff edit auth-retry          # by topic, folder, or <repo>/<folder>; no name: fzf
                                 # (Vim starts in the folder: :e setup.md adds a topic)
handoff build auth-retry         # writes <folder>/<folder>.pdf
handoff archive auth-retry done  # hidden from list, edit's picker and completion
handoff list archived            # archived only; all: both
handoff unarchive auth-retry
```

Archiving works as it does for worktrees and branches (`git wt-archive`,
`git br-archive`): it records a dated reason, `archived=<yyyy-mm-dd>: <reason>`
in `.handoff`, and the folder stays where it is, so a name still finds it. In
`handoff edit`'s picker, as in CTRL-G CTRL-W and CTRL-G CTRL-B, ALT-A switches
between active, archived and all, and ALT-S archives or unarchives.

A name with a `/` is a path: `handoff init ./notes/x` makes the folder there,
outside the store, as before.
