# Agents: skills and instructions

Rules and skills for coding agent CLIs (Copilot CLI, Claude Code), set up by
`install.sh`. The rules reach an agent only through vim-prompts' `:Ai`
([Rules](#rules)).

| Path | What it is | Installed as |
| --- | --- | --- |
| `AGENTS.md` | Empty: rules are in `../vim-prompts/` | Written, with `local/AGENTS.md` after it, to `~/.copilot/copilot-instructions.md` and `~/.claude/CLAUDE.md` |
| `skills/<name>/SKILL.md` | Skills, loaded when a task matches their description | Linked into `~/.copilot/skills/` and `~/.claude/skills/` |
| `SKILL.template.md` | Start for a new skill | Not installed |
| `local/AGENTS.md` | Empty, like `AGENTS.md` (gitignored) | Appended to the instructions above |
| `local/skills/` | This machine's own skills (gitignored) | Linked with the shared ones |
| `../vim-prompts/` | The rules, for vim-prompts | Linked into `~/.config/vim-prompts/` |
| `../claude/examples/guard-git.py` | Example hook for Claude Code: blocks pushes `agents.push` doesn't allow, and PRs | Not installed; its docstring says how |

## On a fresh machine

1. Install the tools `install.sh` checks for (fzf uv bat starship wezterm git
   vim curl fd rg delta gh, and brew on macOS), plus Copilot CLI and its
   login (`copilot`, then `/login`).
2. Clone the dotfiles and run the install:
   ```sh
   git clone git@github.com:roumail/dotfiles.git
   cd dotfiles && ./install.sh
   ```
   This links the skills and the rules, and writes the CLIs' (empty)
   instructions. Run again, it updates a local file still unedited from an
   older example. It refuses while the dotfiles have uncommitted changes;
   `./install.sh --dirty` installs them anyway, to try a change out.
3. Name the task rules and the personas in `~/.gitconfig.local`
   ([Rules](#rules)).
4. Choose how far agents may push (see [Push policy](#push-policy)). For a
   machine where they shouldn't push at all:
   ```sh
   git config --file ~/.gitconfig.local agents.push none
   ```
5. Check vim-prompts picked the rules up: `:AiRules` in Vim lists them,
   with where each is set, and `:AiPersonas` the personas.
6. Clear leftovers when you're happy: `trim-dots` lists the files install.sh
   backed up (e.g. a `copilot-instructions.md` you'd written yourself) and
   deletes the ones you pick.

## Push policy

`agents.push` is git config, so it can be set per repo, for the machine, or
not at all:

| Value | Agents may push |
| --- | --- |
| `none` | Nothing, not even a branch |
| `branch` (when unset) | Branches, when asked; never main or master |
| `main` | Anything, when asked |

```sh
git config agents.push main                                 # this repo only (.git/config)
git config --file ~/.gitconfig.local agents.push branch     # this machine's default
```

Use `~/.gitconfig.local`, not `git config --global`: `~/.gitconfig` is the
dotfiles' shared copy (a symlink, which `--global` would also replace with a
plain file). A repo's own setting wins over the machine's.

Pull requests are opened only when asked, from a pushed branch, within what
`agents.push` allows; merging is never the agent's. Commits carry no
attribution.

**What enforces it.** Nothing: asked through `:Ai`, an agent is told to
check `agents.push` before pushing ([Rules](#rules)); started any other way,
it isn't told. `../claude/examples/guard-git.py` is a Claude Code hook that
blocks what the policy doesn't allow, whatever the agent was told; it isn't
installed. Claude Code's attribution is off in `settings.json` either way.

## Rules

The rules are vim-prompts rules: git config's `vim-prompts.rules` names them,
and [vim-prompts](https://github.com/vimoured/vim-prompts) puts them in the
prompt of every `:Ai` ask. The CLIs' own instructions (`AGENTS.md`) are
empty, so a rule is never given twice. A bare `claude` in the shell opens
`aid`, a draft ask with the rules (`.config/shell/common/functions.sh`). The
cost: a session started any other way (`claude` with arguments, `copilot`,
Copilot in VS Code) gets none of them.

They are kept in `config/vim-prompts/`, which `install.sh` links into
`~/.config/vim-prompts/`. A file at the top goes with every ask; those in
`task-rules/` go when an ask names them (`:Ai +comments ...`), on
machines that name the directory as `vim-prompts.task-rules`:

| File | Rules | Applied by |
| --- | --- | --- |
| `git.md` | Pushing, PRs, attribution, landing a branch | `~/.gitconfig` (the dotfiles'), for every repo |
| `shell.md` | Commands that run on macOS and Linux alike: BSD and GNU sed, grep, date | as above |
| `asks.md` | Reading my asks, looking before acting, facts from the docs, the same setup for both CLIs | as above |
| `task-rules/comments.md` | When a comment earns its place | `~/.gitconfig.local`, on each machine that wants it; a persona names it (`/draft`, `/review`, `/tests`, `/migrations`) |
| `task-rules/testing.md` | How tests are written, in any language | as above |
| `task-rules/running-tests.md` | The policy for running tests anywhere | as above |
| `task-rules/style.md` | How code is structured; library code versus application code | as above |
| `task-rules/review.md` | What I look for in a review and how I word comments | as above |
| `task-rules/guide.md` | Writing a guide another agent follows on another machine | as above; `+guide` |
| `task-rules/iterate.md` | Working through a backlog one step at a time, a commit per approved step | as above; `/draft` names it |
| `task-rules/readme.md` | What a README says: behaviour, not the implementation | as above; `+readme` |
| `task-rules/marks.md` | Findings and places to look deeper left as review marks in the code (the `mark` skill), uncommitted | as above; `+marks`, with any persona (`:Ai /draft +marks ...`) |
| `personas/` | `/draft`, `/review`, `/challenge`, `/tests`, `/migrations` | `~/.gitconfig.local`, as above |
| `stacks/python/` | pytest, the virtualenv, and `/dead-code` and `/schema`; `/draft`, `/review` and `/tests` with them | each Python repo's config ([stacks](../vim-prompts/stacks/README.md)) |
| `local/` | My own setup for a stack (`python-local.md`), unpacked from the stack's example, never committed | the stack's `stack.gitconfig` |
| `groups/vim-plugins.md` | Working on my Vim plugins: their checkouts, not vim-plug's clones | `~/.gitconfig.local`, by an `includeIf` for the plugins' folder ([stacks](../vim-prompts/stacks/README.md)) |

Nothing in `task-rules/` or `personas/` is named in the dotfiles' `.gitconfig`,
so neither follows you to every machine. A machine names them in
`~/.gitconfig.local`:

```sh
git config -f ~/.gitconfig.local --add vim-prompts.task-rules '~/.config/vim-prompts/task-rules'
git config -f ~/.gitconfig.local --add vim-prompts.personas '~/.config/vim-prompts/personas'
```

Name the directory rather than copying its files into another one, so there
is one copy to edit. A team's task rules keep a `comments.md` of their own
only if it is meant to differ from this one.

Only `git.md`, `shell.md` and `asks.md` go with every ask: they hold wherever
the agent is, whatever the task. How code is written (`style`, `comments`,
`testing`) stays in the task rules, sent by the personas that write or review
code and by `+name`, so a plain `:Ai` question gets none of them and a
persona gets each once.

`~/.gitconfig.local` is included last, so its rules come after `git.md`, as
vim-prompts wants the more specific ones. Check what applies in a repo:

```sh
git config --show-origin --get-regexp '^vim-prompts\.'
```

`:AiRules` in Vim shows the same. A named file that is missing refuses
every ask, so run `install.sh` before naming it.

## Feedback on lines

Three ways to say something about a line, each with a `path:line: text`
entry you step through in the quickfix list:

| | Who writes it | Where it lives | Use it for |
| --- | --- | --- | --- |
| Review marks (`TODO(review[:topic])`) | You (`<leader>cm`) or the agent (`+marks`) | In the file, as a comment: it moves with the code, and the pre-push hook refuses it | Something to do in the code as it is: a fix, a question, a place to look |
| `:Comment` (fugitive-extras) | You | Beside the code, in the `Review` list, saved per branch | A review of a diff, a PR's included: the files stay as they are |
| `#agent_comments` (vim-prompts) | The agent | Beside the code, one file per ask, `:AiComments` | The agent's review, kept apart from yours |

**You mark, the agent does.** Mark lines as you read (`<leader>cm`, one
topic for the sitting), then ask in any session: "resolve the `<topic>`
marks". The `mark` skill fixes each one and deletes it, and answers a
question on a `↳` line below it. `:ReviewMarks <topic>` shows what is left.
To start from Vim instead: `:ReviewMarks <topic>`, then
`:Ai #quickfix resolve these`.

**The agent marks, you look.** Add `+marks` to an ask that investigates:
`:Ai! +marks why does X happen`, `:Ai /draft +marks ...`. Findings and
places to check land as marks on their lines, uncommitted; the chat says
only the topic and how many. Step through them with `]r` / `[r`, delete
what is settled, and turn the rest into instructions for the first loop.

**You don't know the line yet** (you saw it in the running app): search for
what is on screen, a label or a test id, with `:Grep`, and mark the hit; or
let the agent find it with `+marks`.

**Comments on a diff:** `:Comment` on its lines, then
`:Ai /review:pr #comments`. The agent's own review, `:Ai! /review:pr`,
puts its comments in `:AiComments`; `:AiCommentsLoad` makes its comments yours,
to edit and post.

## Adding a skill

```sh
mkdir -p config/agents/skills/my-skill        # or local/skills/ for this machine only
cp config/agents/SKILL.template.md config/agents/skills/my-skill/SKILL.md
./install.sh
```

`name` in the frontmatter must match the directory. In Copilot, `/skills
reload` loads a new skill without restarting.
