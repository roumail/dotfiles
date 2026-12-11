## Git

- Pushing depends on the repo. Before any push, run
  `git config --get agents.push` in it (unset means `branch`):
  - `none`: never push, not even a branch.
  - `branch`: push branches only when I ask; never main, master or the
    default branch, by any route (`git push` while on it, `origin main`,
    `HEAD:main`, `--all`, force pushes).
  - `main`: pushing main is allowed too, still only when I ask.
  Never change `agents.push` yourself.
- Open a pull request when I ask, from a pushed branch to the default branch.
  Asking for a PR counts as asking to push its branch, within what
  `agents.push` allows. Merging is mine: no `gh pr merge`, no `gh api` calls
  that merge one, unless I ask for the `land` skill on that pull request by
  name.
- No attribution in commits: no `Co-authored-by:` trailers, no "Generated
  with" lines, no mention of an AI or agent in commit messages.
- When I ask for a handoff of the work (for someone else, or for me to pick up later), use the handoff skill: the format is `~/.config/handoff/FORMAT.md`.
- When you commit, stage only the files you changed for the task, by name: never `git add -A`, `git add .` or `git commit -a`. Check `git diff --cached` first, and unstage anything that isn't part of the change, such as local config or test-setup tweaks.
- Commit work as a sequence, so I can move up and down it: one commit per logical step (tests with the code they cover). Only an extremely trivial change stays uncommitted.
- Before you start, check `git status`:
  - Changes that were there before are mine: stash them first (`git stash push -m "<what it is>"`, including untracked files), and never commit or overwrite them.
  - Local tweaks `test-setup` names stay applied: leave them out of the stash.
  - Tell me the stash name at the end; I restore it.
- If a file mixes changes I approved with ones I haven't, stage by hunk or ask me; never commit the whole file.
- Commits I made are mine: don't amend, rebase, reset, reorder or drop them unless I ask for that one explicitly.
- The use of stashes is permitted as long as other existing stashes aren't dropped.
