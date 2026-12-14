One file per review, same reason as `status/`: git-friendly, two reviews landing the same day
never collide, and `git log` on one file is that review's own history.

Written the moment a review finishes, by whoever ran it, with the exact files reviewed, the date
and time, and the branch it ran on, not reconstructed later from memory. `code-reviewer` and
`security-reviewer` don't have Write access and don't save anything themselves, same as they
don't fix anything themselves: they report back, and the main session (or whichever skill called
them) saves the record right after reading that report.

File shape, name it `YYYY-MM-DD-HHMM-short-title.md`:

```
# Review, YYYY-MM-DD HH:MM

Branch: <branch name, or the commit SHA if HEAD is detached>
Reviewer: <code-review skill | code-reviewer agent | security-reviewer agent>
Files:
- path/to/file.ts
- path/to/other-file.ts

## Traced to
The plan's Success criteria, the open item, or the ask this change was checked against.

## Findings
What was actually checked and what was found, in the reviewer's own words, not a bare pass/fail.

## Verified by
What was actually run: the real test suite, a manual check against the running app, or the
specific command whose output was read.
```

Not indexed by a table, same reason as `status/`: this is a historical record of what was
reviewed and when, not a list of still-open work a session needs loaded at every start. Read one
by date or branch when it's actually relevant, for example "what did the last review on this file
find."

Once this folder is holding a lot of old files, sweep the oldest ones into `reviews/archive/`
(same filename, just moved), the same way `status/` does.
