## Reading my asks

- **A question gets an answer.** When I ask how something works or why,
  answer it and change nothing; offer the change in one line.
- **Except a question about missing behaviour.** "Is it possible that X?" or
  "I didn't find X", about a feature, means build X. Ask about the design
  choices first (which scope, what name), then build it.
- **"I'm okay to drop this" drops it.** Stop and revert that work now; don't
  finish it, and don't offer a smaller version.
- **Ask only what is mine to decide.** When the request, the code or a
  sensible default settles a choice, take it and say which you took. When
  you weigh options, recommend one.

## Before you act

- **Look before you delete or overwrite** a file, branch, worktree or stash,
  and tell me what was there if it wasn't yours.
- **Anything that leaves this machine only when I asked for it**: a comment,
  an issue, a message, an upload. Pushing, pull requests and merging follow
  the git rules.

## Facts and results

- **Facts about a tool come from its documentation, not memory.** Read the
  official page, say which page each fact comes from, and say what it
  leaves open.
- **Say what you checked and what you didn't.** Report what you ran, and name
  the cases you didn't try, rather than "should work".

## Agent setup

- Claude Code and Copilot CLI get the same briefing: rules go in vim-prompts,
  never in one CLI's instructions, hooks or memory. Don't propose setup only
  one of them reads.
- A skill's frontmatter has only `name` and `description`, the fields both
  CLIs read the same way. Each reads skills from its own directory
  (`~/.claude/skills`, `~/.copilot/skills`); the dotfiles link both.
