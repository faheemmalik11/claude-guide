One file per ask or question, same reason as `decisions/`: git-friendly, no conflicts between two
developers filing different items on the same day, each item's own history with `git log`.

The file stays here while it's active or recently resolved. What moves immediately is a row:
from `OPEN-ITEMS.md`'s table (not yet resolved) to `OPEN-ITEMS-ARCHIVE.md`'s table (answered or
done), the moment its status changes. The file itself doesn't move yet, resolving something
isn't a reason to move its file on its own.

Once this folder is holding a lot of old, resolved files, sweep the oldest resolved ones into
`open-items/archive/` (same filename, just moved), and update that row's link in
`OPEN-ITEMS-ARCHIVE.md` to point at the new path. This is a periodic size-driven cleanup, not
something that happens on every single resolution, don't move a file the same day it's
resolved.

File shape, name it `YYYY-MM-DD-short-title.md`:

```
# YYYY-MM-DD, ASK, short title
Source: conversation/<file>
Status: new

<the ask or question itself, and any context>
```

Status is one of: new, planned, answered, done, deferred. `deferred` means known but
deliberately not being worked on yet, add a `Why deferred:` line with the reason and what would
make it relevant again, so it doesn't get mistaken for something still awaiting an answer, and it
stays in the live `OPEN-ITEMS.md` index, not the archive, since it isn't resolved.

## When a new message is actually about an existing item

Before writing a new file, check whether this is really the same ask or question coming back,
in `OPEN-ITEMS.md` and `OPEN-ITEMS-ARCHIVE.md` both, not just the live one. If it is, don't
create a second file for it. Append a dated update section to the existing one instead:

```
**Update YYYY-MM-DD:** what the new message adds, in context of what was already here.
```

If the match was sitting in `OPEN-ITEMS-ARCHIVE.md` (already answered or done), move its row
back to `OPEN-ITEMS.md` with a status that reflects it's open again, the file and its history
stay exactly where they are, only the row moves back.
