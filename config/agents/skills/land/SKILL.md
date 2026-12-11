---
name: land
description: Merge one GitHub pull request once its CI checks pass, then clean up the local checkout. Use only when the user names this skill for a pull request ("land #79", "land this PR"). Never on your own initiative, and not to merge anything else: merging is otherwise the user's (the git rules).
---

# Land a pull request

Wait for a pull request's checks, merge it when every one passes, and bring
the local checkout up to date. Merge nothing that isn't green.

## When to use

- The user asks for `land` on a pull request: by number, by URL, or "this
  branch's".
- Not for opening the pull request (the git rules), and not for a pull
  request the user didn't name: one `land` is one merge.

## Steps

1. **The pull request.** Read it, in its repository (`--repo owner/name` when
   not in a checkout of it):
   ```sh
   gh pr view <pr> --json number,url,state,isDraft,baseRefName,headRefName,headRefOid
   ```
   Stop and say why when it isn't `OPEN`, is a draft, or its base isn't the
   default branch (`gh repo view --json defaultBranchRef`).
2. **Its checks.** List them:
   ```sh
   gh pr checks <pr> --json name,bucket,link
   ```
   No checks at all: stop, say so, and merge nothing; the user merges it.
   Otherwise wait until they finish:
   ```sh
   gh pr checks <pr> --watch --fail-fast
   ```
   then list them again. Green is every check's `bucket` being `pass` or
   `skipping`. Anything else (`fail`, `cancel`): stop, merge nothing, and
   report each failing check by name, with the error from its log: for a
   GitHub Actions check, `gh run view <run id> --log-failed`, the run id
   from its `link` (`.../actions/runs/<run id>/...`); for any other (a
   service's own page), its `link`.
3. **Merge**, as the repository's history does it (`git log --oneline -10`
   on the default branch: merge commits are `--merge`, a straight line
   `--squash` or `--rebase`), exactly the commit the checks ran on:
   ```sh
   gh pr merge <pr> --merge --delete-branch --match-head-commit <headRefOid>
   ```
   If the head moved since step 1, it refuses: start again from step 1.
4. **Clean up the local checkout**, when there is one for the repository:
   - Uncommitted changes in it: leave it as it is, and say so.
   - Otherwise switch to the default branch, `git pull --ff-only`, and
     delete the merged branch with `git branch -d <headRefName>`; `-d`
     refuses a branch that isn't merged, so never `-D`.
   - A Vim plugin's checkout (`~/home/2_AREAS/work/vim-plugins/<name>`):
     say that `:PlugUpdate` brings it into Vim.
5. **Report**: the merge commit, what was cleaned up, and anything left.

## Conventions

- One merge per `land`. Two pull requests that depend on each other are two
  `land` asks, in the order the user gives.
- Never `--admin` or `--auto`, and never re-run or skip a failing check to
  get to green.
