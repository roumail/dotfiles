---
name: publish-cv
description: Publish a new version of the user's public CV, on the markdown-cv page, its released PDF and the PDF on www.rohailtaimour.com, or build a CV PDF for one job application. Use when the user asks to push, publish, release or update their CV or resume, asks how to, or wants a CV built for an application. Not for website posts or a website release.
---

# Publish the CV

Put the CV in `cv-data` online everywhere it appears, or build a PDF for one
application, which stays on this machine.

## When to use

- "Publish my CV", "push the CV update": the steps below.
- "How do I update my CV?": answer from the steps below and change nothing.
- A CV for one application: only [that section](#a-cv-for-one-application).
- Not for changing the website itself: its README covers posts and releases.

The checkout is `~/home/2_AREAS/work/CV-APPLICATIONS/cv-data`; if it isn't
there, ask where it is. Its README, "Building and publishing the CV", is the
reference: where it or `cv -h` differs from this skill, follow them and say so.
The `cv` command comes from the [resume](https://github.com/roumail/resume)
repository's releases; its README says how to install it.

## Steps

1. **Check the start.** In `cv-data`, `git status -sb` and
   `git config --get agents.push`. The public CV is published from `main`,
   and publishing pushes `main`: stop and say so when `agents.push` isn't
   `main`. The templates are inside `cv`: if the sibling `resume` checkout
   has changes that aren't released (`git log $(cv version)..`, or
   uncommitted), say that they won't be in this CV.
2. **Look before it's public.** Show the user what changes, committed
   (`git log -p origin/main..main -- data`) and not (`git diff -- data`).
   Point out any phone number or home address. Build a preview and give its
   path:
   ```sh
   cv build preview
   ```
   Ask for a go-ahead, for the commit and the publish together.
3. **Commit** the changed files in `data/` by name. `cv` refuses to
   publish while anything is uncommitted: ask about other changes, don't
   commit them.
4. **Publish** everywhere, the website included:
   ```sh
   cv publish
   ```
   It can take over five minutes: it ends once www.rohailtaimour.com serves
   the new PDF. If it fails, report the error and which places already have
   the new CV; for the website's deploy, `cv` names the command that lists
   its runs. If it says that a newer `cv` exists, ask before running the
   install command it prints, then build the preview again: the design may
   have changed.
5. **Report** what was committed, and the links:
   https://www.rohailtaimour.com/uploads/resume.pdf and
   https://www.rohailtaimour.com/markdown-cv/ (takes a few minutes to update).

## A CV for one application

From the branch the user names, or the current one:

```sh
cv build <name>
```

Give the user the path it prints. Nothing goes online: don't push the branch
or publish.
