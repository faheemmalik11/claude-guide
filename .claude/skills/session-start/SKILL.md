---
name: session-start
description: Read this project's current state before starting work. Use at the beginning of a new session, or when asked what is implemented, what is open, or to check status.
---

This repo's tracking root is `.dev/client/` if that folder exists in this checkout, otherwise
`.dev/`. A client branch/worktree in a shared template repo has its own `.dev/client/`; a normal
single-repo project just has `.dev/`. Use whichever exists for every path below.

Read `<root>/STATUS.md` in full. It is one index table, one row per piece of work. The Status
column says `implemented`, `in progress` or `known issue`. Open the file in a row's Detail column
only when its detail is needed for the task.

Read `<root>/DECISIONS.md` in full, it is an index, one row per file in `<root>/decisions/`, so
an earlier decision does not get re-litigated or contradicted. Open a specific decision's own
file only if the task needs its full reasoning, the index row is usually enough to know it
exists.

Read `<root>/OPEN-ITEMS.md` and note only the rows with status `new`, `planned`, or `deferred`,
the statuses `open-items/README.md` defines as not yet resolved. It is an index too, one row per
file in `<root>/open-items/`; open an item's own file only when its detail is actually needed.

For any claim in `STATUS.md` that matters to the current task, verify it against the actual code
or tests rather than trusting the file. The file can go stale between sessions.

Open items and `STATUS.md` go stale in opposite ways, treat them differently. An open item
marked `new`, `planned`, or otherwise not resolved is a claim about *live* state, and it can flip
true or false with zero commit: a client flips a setting, a human re-authorizes a connection,
another session finishes the fix. Before repeating one of these as current fact, re-check the
specific thing it describes; if it turns out resolved or changed, fix the file right away, not
at session end. A dated status file that already says "confirmed live" or "checked live in the
browser on DATE" is the opposite case: that proof already happened, so trust it as of that date
instead of re-proving it, and spend verification effort on what is actually uncertain.

Report back in a short list: what is implemented (`implemented` rows), what is in progress and
what is a known issue (those Status values), and what is still open from the client. No extra explanation.
