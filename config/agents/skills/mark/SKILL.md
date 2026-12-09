---
name: mark
description: Work with review marks, TODO(review[:topic]) comments in the code. Use when the user asks to resolve, address, do or answer marks (all of them, or a topic's), to list them, or to mark places in the code for the user to look at. Not for review comments on a diff (fugitive-extras' :Comment, an :Ai ask's #comments), nor for TODOs of other kinds.
---

# Review marks

A review mark is a comment in the code that starts with the marker
`TODO(review[:topic])`: `TODO(review` and `)`, with `:` and a topic between
them to group it with others, or nothing. A topic is letters, digits, `_` and
`-`. The user leaves marks for you with Vim
(vimoured/review-marks), and you leave them for the user. A mark is something
to do: it is done when the code is changed and the mark deleted. Marks may
be committed, but the user's git hook refuses a push whose code still has
any.

## Find them

From the repository's root, every mark, committed or not:

```sh
git grep -nE --untracked 'TODO\(review(:[A-Za-z0-9_-]+)?\)'
```

A topic's alone: `'TODO\(review:<topic>\)'`. Outside a repository, add
`--no-index`. A mark's text is what follows the marker and `: `; a mark
can go on in the comment lines just below it.

## Resolve marks

When the user asks to resolve, address or do marks (all of them, or a
topic's):

1. Find them, and say how many and where before you change anything.
2. For each, read the code around it, enough to know what it means, then
   do what it asks.
3. Delete the mark, the whole comment and its lines that go on, once it is
   done. Don't leave a note that it's done: the change is the record.
4. A mark that asks a question, or that you can't or shouldn't do (it is
   unclear, or the user has to decide), stays. Answer on a new comment line
   just below it, starting with `↳ ` (in the file's comment syntax), so the
   user finds the answer next to the question.
5. Find them again: only the marks you answered are left. Tell the user
   what you changed, by mark, and which you answered and why.

Run the tests the repository has for the code you changed, as you would for
any change. Don't commit unless the user asks; the git rules apply as usual.

## Mark for the user

When the user asks you to mark what they should look at (or to leave marks
instead of a list in the chat):

- Put each mark on the line above the code it is about, in the file's
  comment syntax, indented like that line. One mark, one thing to look at.
- Give them all one topic, short and named for the work (`retry`, the
  branch's subject), unless the user names one: they list a topic's with
  `:ReviewMarks <topic>` and step through a file's with `]r`.
- Say what to look at and why in the mark itself; the user reads it in the
  code, not in the chat. Then tell the user the topic and how many you left.
- Change nothing else in those files, unless the user asked for that too.

## Conventions

- Never push code with marks, and don't get around the hook (`--no-verify`,
  `hook.review-marks.enabled`). If a push is refused for marks, tell the user
  which, and resolve or delete them only if they ask.
- A file or doc that has to name the marker itself (like this one) writes it
  so the hook's pattern doesn't match: `TODO(review[:topic])`, or the
  marker put together from parts in a test.
