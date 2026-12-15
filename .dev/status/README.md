One file per session or day, the full detail of what was done. `STATUS.md` is only the index and
the current snapshot, so it stays short and the detail never lives in both places. Git-friendly for
the same reason as `decisions/` and `open-items/`: each session writes its own file, two developers
working the same day never collide.

## End of a session

1. Write the full detail here: what changed, the root cause, commits, how it was checked, what is
   still open.
2. Overwrite `STATUS.md`, do not append to it. It is one table, the same way `OPEN-ITEMS.md` is:
   date, one plain sentence, status, and a link to the file that holds the detail. No paragraphs,
   if a row needs a second sentence, that sentence belongs in the linked file.
   - `implemented`: links to the dated file here, or to the feature's plan.
   - `in progress`: only what is unfinished right now, links to its open item or plan.
   - `known issue`: only what is still unresolved, links to its open item or decision. When it is
     fixed, delete the row, the record stays in the linked file.
3. Drop `implemented` rows older than about three weeks from `STATUS.md`. They stay findable by
   listing this folder.
4. Keep `STATUS.md` near 80 lines. If it goes past about 120, trim it before the session ends.

File shape, name it `YYYY-MM-DD.md`, or `YYYY-MM-DD-2.md` for a second session the same day:

```
# Status, YYYY-MM-DD

What changed this session: the root cause, commits, how it was checked, what is still open. Full
detail belongs here, not in STATUS.md.
```

Once this folder is holding a lot of old dated files, sweep the oldest ones into
`status/archive/` (same filename, just moved). Nothing else to update, this folder isn't indexed
by a table, a session just lists it and reads by date.
