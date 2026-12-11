# vim-prompts cheat sheet

How I use vim-prompts with these dotfiles, by what I want done. Start here,
then read on only as far as you need:

1. This page: what to type for each kind of task.
2. vim-prompts' [getting started](https://github.com/vimoured/vim-prompts/blob/main/docs/getting-started.md):
   the plugin one step at a time, from a first ask to rules for every ask.
3. [The agents README](README.md): where my rules, personas and skills come
   from, how a machine is set up, and the push policy.
4. [Stacks](../vim-prompts/stacks/README.md): how the layers (base, stack,
   local, group, repo) fit, and adding a stack.
5. vim-prompts' [reference](https://github.com/vimoured/vim-prompts/tree/main/docs):
   every command, source, setting and persona key, when something above
   isn't enough.

## Starting

| From | Type | Gets |
| --- | --- | --- |
| The shell | `ai why is the build slow` | Vim, and the agent with my rules and the question |
| The shell | `aid`, or a bare `claude` | the ask as a draft to write first; `:wq` sends it |
| Vim | `<leader>aa` (`:Ai`), `<leader>ad` (`:AiDraft`) | the command typed, to finish; from visual mode, with the selection |
| Vim | `:Ai` alone | back to the session |

Add `!` for a one-off: the answer comes into a buffer below while I keep
working. Sessions start in `auto` mode here; `=ask`, `=plan` or `=agent` in
the ask changes that. In a draft, `<C-x><C-a>` picks personas, sources and
rules, `<C-x><C-g>` commits.

## What I want done

| I want to | Ask |
| --- | --- |
| Understand some code | `:'<,'>Ai why is this reversed`, or `:'<,'>Ai! ...` for a quick answer |
| Implement a spec | `:Ai /draft @spec.md`, or select the spec: tests first, a commit per step, ends with "Not built" and "For me" |
| Question whether it should be built at all | `:'<,'>Ai /challenge`: numbered challenges and a verdict, no edits |
| Review my branch | `:Ai! /review:pr`: the diffs I have open, else the whole branch; `#changes:staged` for what is staged |
| Review some code | `:'<,'>Ai /review`, or `/review @path` |
| Have my review comments answered | `:Comment` on lines (`<leader>cc`), then `:Ai /review:pr #comments` |
| Run the tests for a file | `:Ai /tests` from the file, or a selection |
| Have it investigate and point at lines | add `+marks`: `:Ai! +marks why does the retry fire twice` |
| Ask about a search's hits or a build's errors | `:Ai #quickfix which of these ...` |
| Read an issue, PR or page | `:Ai #url:<link> ...`, `#repo:owner/name` for a whole repository |
| Python only: find code only tests reach | `:Ai /dead-code` on a package or file (the python stack) |
| Python only: audit models against the data | `:Ai /schema` from the models (the python stack; asks before connecting) |

`/draft`, `/review` and `/tests` bring my task rules (style, comments,
testing, running tests); a repository adds its `+test-setup`, and the python
stack its `python-*` rules. Add another with `+name`: `+guide`, `+readme`,
`+iterate`, `+marks`. `/migrations` needs `+migrations` and `+database` from
the repository.

## The agent's review comments

After `:Ai! /review:pr`, `:AiComments` opens its comments as a quickfix list.

| Key / command | Does |
| --- | --- |
| `:cnext`, `:cprev` | Step through them on their lines |
| `dd` | Mark one done; `u` puts it back |
| `<leader>cc`, `<leader>cd` | Reply on it as a one-off into its thread, on the command line or in a draft |
| `<leader>cC`, `<leader>cD` | The same, in a session, for "fix it" |
| `=` | Show its thread |
| `:AiCommentsLoad` | Make them my comments, to edit and post |
| `:AiReviews` | The reviews kept here, to open or clear |

## Review marks

`TODO(review[:topic])` comments in the code, for work at a line.

| I want to | Do |
| --- | --- |
| Leave work for the agent | `<leader>cm` on a line, then in any session: "resolve the `<topic>` marks" |
| See what the agent marked | `]r`, `[r`; `<leader>cM` lists them |
| Send marks as a list | `:ReviewMarks <topic>`, then `:Ai #quickfix resolve these` |

The pre-push hook refuses code that still has marks.

## Checking what is sent

| Command | Shows |
| --- | --- |
| `:AiPreview` + the ask | The whole prompt, rules included, without sending it |
| `:AiRules` | The rules that apply here, and where each is set |
| `:AiPersonas` | The personas here, and what each needs |
| `:AiSources` | The sources, and which have something here |
