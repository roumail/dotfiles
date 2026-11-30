## Iterating on changes

How we work through a backlog of changes or review feedback, one step at a time.

- Take one item at a time, or several together when they fit naturally.
- After each step, stop and wait for my feedback.
- Each approved step is its own commit, so I can review it as a diff against the changes still unstaged. Commit only what I've signed off on.
- If a change fails (a removed thing that is still used, a test that can't pass), tell me and don't force it.
- Leave no stray files: remove backups and scratch files you created, such as `-e` from `sed -i`.
