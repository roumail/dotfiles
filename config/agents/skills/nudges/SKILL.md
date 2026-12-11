---
name: nudges
description: Build, rebuild or change calendar nudges, short recurring events that block time and pop up a reminder, written as .ics files by the nudges command from local nudge sets. Use when the user asks to rebuild their nudges, move or add a nudge, change a nudge set's days, times or length, or start a new set. Not for one-off events or reminders.
---

# Calendar nudges

A nudge set is a JSON file in `~/.config/nudges/` (or `$XDG_CONFIG_HOME/nudges/`),
one per routine. `nudges` (from roumail/worktools) turns each into
`~/.local/share/nudges/<set>.ics` (or `$XDG_DATA_HOME/nudges/`): one weekly
event per slot, with a reminder at its start. `nudges -h` gives the set's
fields.

Sets hold the user's own hours and routines. They live only on this machine:
never copy a set's values (times, titles, links, paths) into a repository, a
commit, an issue or a message.

## Steps

1. List the sets: `ls ~/.config/nudges/`. Read the one the user means; if
   it isn't clear which, ask.
2. To change a set, edit its JSON: a slot's `start` (HH:MM), `minutes`,
   `title` or `note`; the set's `days`, or its `days_cmd` (a shell command
   that prints the days as a JSON array, for days kept somewhere else). A
   slot's `id` names its event, with the build time: every build is a new
   set of events. A new set starts from `nudges -h`'s example; ask for the
   time zone, the days and the slots.
3. Run `nudges` (every set) or `nudges ~/.config/nudges/<set>.json`. If it
   reports an error, fix the set and run it again.
4. Tell the user each set's file, its days and its slots, as `nudges`
   printed them.
5. Tell the user how to get it into their calendar:
   - The file goes to the calendar's machine by hand (AirDrop, a USB stick).
     Don't send it anywhere yourself, and don't propose hosting it: a
     subscribed URL would publish the user's hours.
   - Outlook: drag the file onto the calendar, or File, Import.
   - Rebuilt file: first delete the last build's events (each whole
     series) in the calendar, then import the new file. Its events have new
     UIDs, so they import as new events next to any that are left. Never
     re-import a file whose events were deleted: Outlook with an Exchange
     account showed them, then removed them again at the next sync (seen
     once; Microsoft documents no rule for it). Rebuild instead.
