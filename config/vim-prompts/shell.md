## Shell commands

- My machines are macOS (BSD sed, grep, find, date, stat) and Linux (GNU).
  Write commands and scripts that run on both. Don't fall back to `gsed`: it
  isn't on every machine.
- sed:
  - In place: `sed -i.bak '...' file && rm file.bak`. Never bare `sed -i`:
    BSD takes the script as the backup suffix and fails. `sed -i ''` is BSD
    only.
  - Use `-E` for `+`, `?` and `|`. In a basic regex, BSD reads `\+`, `\?`
    and `\|` as literal characters, so the substitution silently does
    nothing.
  - Use `[[:space:]]` and `[[:alnum:]_]`: BSD doesn't know `\s` and `\w`, and
    again fails silently.
  - `a`, `i` and `c` need a backslash and a real newline before the text on
    BSD. To insert or change several lines, or to replace exact text, use
    your edit tool or a short `python3` script, not sed.
- Not on macOS: `grep -P` (use `grep -E`), `find -printf`, `date -d` (BSD:
  `date -j -f`), `stat -c` (BSD: `stat -f`).
