## Guides for another agent

A guide is a step-by-step file that an agent on another machine follows
without me, such as a migration of the work PC's setup. It can't ask what I
meant, so nothing in it is left to judgment.

- **Every check runs in a shell:** `git config --show-origin`, `test -f`,
  `test -d`, a grep of the plugin's code. A check only Vim can do is marked
  as one for me.
- **Name exactly what moves where.** No "move what is only about X". Cover
  every file that holds the content, not only the obvious one.
- **Say how to replace an existing file:** `git mv` then edit, or delete and
  recreate.
- **End with a grep** for references to the moved paths and old names. After
  replacing a section, grep the rest of the document for references to it
  ("setup step 3").
- **README edits list every paragraph to delete**, not only the one to
  replace.
- **Say the commit style** and whether a trailer goes in.
- **A plugin's version is checked by its code:** grep for a line the feature
  added, not for a commit. vim-plug's clones are shallow, so a commit check
  fails on an up-to-date plugin. A failed check means "outdated", not
  "broken".
- **List what the agent may change** (a `git pull --ff-only` of a plugin)
  next to what it may not.
- **Expected output includes every layer I really have:** my own rules
  (`git.md`, `code-comments.md`) as well as the group's.
- **Say what an earlier guide already did**, so the agent skips those steps.
- **Word each claim as the check proves it:** "includes", not "ends with".
- **Never ask the agent to delete the guide** when it may live outside the
  repository; I remove it.
- **Bare repositories with worktrees** keep their local config in
  `.bare/config` and also have a `.git` pointer file: `ls .bare .git`
  showing both is normal.
