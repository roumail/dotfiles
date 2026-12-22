# handoff

Handoffs: a folder of markdown files, rendered to one PDF, so someone with no
context can take over a piece of work. [FORMAT.md](FORMAT.md) defines what
goes in one; every PDF carries it.

- `FORMAT.md`, `template/`: the format, and what `handoff init` copies into a
  new handoff. install.sh links this folder to `~/.config/handoff`
  (`$HANDOFF_TEMPLATE_DIR` points `handoff` elsewhere).
- `handoff` (from roumail/worktools, which `install.sh` installs): `init`, `import`, `list`, `edit`,
  `scope`, `refresh`, `archive`, `unarchive`, `build`. On its own, `handoff` goes to the
  store (a shell function, `.config/shell/common/functions.sh`). `handoff help` says more; zsh completes the commands with their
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
handoff                          # cd to the store ($HANDOFF_DIR); `handoff help` for the commands
handoff init auth-retry          # ~/.local/share/handoffs/<repo>/2026-12-05-auth-retry
handoff list                     # this repository's, newest first: entry, A or -, branch, title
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

## Refreshing a handoff against the code

A handoff written elsewhere, or a while ago, can be made specific to a
repository as it is now: `import` it, or `scope` it, or both, then `refresh` it:

```sh
handoff import ~/notes/handoff_retry.md ~/notes/patches/   # loose files or folders: this repository's, dated today
handoff import misc/2026-12-05-auth other/2026-11-30-cache  # other projects' handoffs, copied
handoff scope                                              # pick the handoff, then the paths, then a note
fd -e py retry | handoff scope -t retry -p 'Is the retry still there?'
handoff refresh retry                                      # the agent rewrites it to match the code
```

`import` and `scope` leave the handoff's text as it was, and print the
`handoff refresh` to run next. `refresh` runs an agent, `claude` or else
`copilot`, with the `handoff` skill, at the repository's top, and waits for it,
which can take minutes. Nobody is asked anything during the run: the agent
approves its own tool calls, `claude` in auto mode, `copilot` with every tool
and path allowed. It fails when the agent does, or when the agent adds no entry
to `history.md`; run it again. It takes this project's handoffs only. Asking
the agent in a session to refresh the handoff does the same.

`import` copies each file to `<repo>/<today>-<topic>/README.md` (a folder
whole, its one `.md` as the README), the topic from the name without its date
and `handoff`/`handover`, and records `from=` in `.handoff`. Another project's
handoff (`<project>/<folder>`) is copied the same way, without its `.scope`
and PDF, keeping the `format=` it was written to; this project's own are
refused. Every source is checked before anything is copied.

`scope` checks the paths (they must exist, inside this repository) before it
touches anything, then adds a dated block to the handoff's `.scope`: the note,
and the paths relative to the repository. `.scope` stays out of the PDF. With
no `-t` it picks the handoff (ALT-P: every project's), and with no paths it
picks them, then asks for the note. Picking another project's handoff copies it
into this one as `<today>-<topic>`, as `import` does; the original stays as it is, so one source
can serve several repositories. Archiving it is yours to decide.

A name with a `/` is a path: `handoff init ./notes/x` makes the folder there,
outside the store, as before.
