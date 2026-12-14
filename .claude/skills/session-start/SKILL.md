---
name: session-start
description: Read this project's current state before starting work. Use at the beginning of a new session, or when asked what is implemented, what is open, or to check status.
---

This repo's tracking root is `.dev/client/` if that folder exists in this checkout, otherwise
`.dev/`. A client branch/worktree in a shared template repo has its own `.dev/client/`; a normal
single-repo project just has `.dev/`. Use whichever exists for every path below.

Read `<root>/STATUS.md` in full, it is always short, the current snapshot only.

Read `<root>/DECISIONS.md` in full, it is an index, one row per file in `<root>/decisions/`, so
an earlier decision does not get re-litigated or contradicted. Open a specific decision's own
file only if the task needs its full reasoning, the index row is usually enough to know it
exists.

Read `<root>/OPEN-ITEMS.md` and note only the rows with status `new`, `planned`, or `deferred`,
the statuses `open-items/README.md` defines as not yet resolved. It is an index too, one row per
file in `<root>/open-items/`; open an item's own file only when its detail is actually needed.

For any claim in `STATUS.md` that matters to the current task, verify it against the actual code
or tests rather than trusting the file. The file can go stale between sessions.

Report back in a short list: what is implemented, what is in progress, what is still open from
the client. No extra explanation.
