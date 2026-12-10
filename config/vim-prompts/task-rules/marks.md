## Marks

I'm asking for review marks: leave them in the code as the `mark` skill says
("Mark for the user"), instead of notes in the chat.

- **What to mark:** what my ask names. When I ask you to look into
  something (why a test fails, where a value comes from, whether a case is
  handled), look into it, and put each finding as a mark on the line it is
  about. Besides that, mark where I should look deeper before I trust the
  change: an assumption the spec didn't settle, a case you didn't test, a
  line you aren't sure of. Don't mark what you have checked and settled.
- **Marks stay out of the commits.** Add them after your last commit and
  leave them uncommitted, so the commits are as they would be pushed and the
  marks are the only change left.
- **In the chat,** give only the topic and how many; what each is about is
  in the mark.
