One file per session or day, the full history that `STATUS.md` no longer carries once it's no
longer current. Git-friendly for the same reason as `decisions/` and `open-items/`: each session
writes its own file, two developers working the same day never collide.

File shape, name it `YYYY-MM-DD.md`, or `YYYY-MM-DD-2.md` for a second session the same day:

```
# Status, YYYY-MM-DD

What changed this session, in the same shape STATUS.md's sections already use.
```

At the end of a session: write what changed here, then overwrite `STATUS.md` with the new
current snapshot. `STATUS.md` is never appended to, it always reflects right now.

Once this folder is holding a lot of old dated files, sweep the oldest ones into
`status/archive/` (same filename, just moved). Nothing else to update, this folder isn't indexed
by a table, a session just lists it and reads by date.
