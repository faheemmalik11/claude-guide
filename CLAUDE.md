# CLAUDE.md

Project-specific context (what this project is, its stack, its conventions) goes above this
line, written once the project actually has some. Everything below is the shared baseline from
`claude-guide`, carried over as-is.

## Engineering standards
Don't make assumptions. Read the real code and data before changing anything, and keep what
already works working, a change must not disturb functionality that already works.

No comments. Names and structure carry the meaning, a function, variable, or type name should
make a comment unnecessary. If removing a comment wouldn't confuse a future reader, don't write
it.

UI labels and descriptions are B1 level: plain, simple sentences, in whichever language the
screen uses. No idioms, no double meanings, nothing a reader has to puzzle over.

Cover the edge cases. Write and review code the way a principal engineer and a product engineer
would, the happy path plus what breaks it, not just what the task literally asked for.

## Session start
Read `.dev/STATUS.md` and `.dev/DECISIONS.md` (its index, one row per file in `.dev/decisions/`)
in full, and the `new`/`open`/`deferred` rows in `.dev/OPEN-ITEMS.md`'s index before starting
work. Open a specific `.dev/decisions/D-NNN-*.md` or `.dev/open-items/*.md` file only when its
full detail is actually needed, the index rows are enough to orient. Verify claims against the
actual code, do not trust these files blindly.

## Decisions
Before making an architectural or product choice that is not obvious from the code, check
`.dev/DECISIONS.md`'s index first, it may already be settled. After making one, write a new file
in `.dev/decisions/` (see `.dev/decisions/README.md` for the shape) and add its row to the index.
Never edit an existing decision file, a changed decision supersedes it with a new one.

## Client messages
New client messages live in `.dev/conversation/`, one file per message, named by date and time,
with any assets saved alongside. To check the latest message, list the folder and read only the
newest file.

Any feature ask or question found in a message becomes its own file in `.dev/open-items/` (see
`.dev/open-items/README.md` for the shape), with a row added to `.dev/OPEN-ITEMS.md`'s index. It
does not stay buried in `.dev/conversation/`.

## New features
Write a plan to `.dev/plans/features/<feature>.md` first, including success criteria. Implement
only after the plan is written. A user journey that crosses more than one feature gets its own
`.dev/plans/workflows/<name>.md` instead, once it genuinely needs a walkthrough of its own, not
by default. A recurring need to show something to a client gets `.dev/plans/demos/<name>.md`.
See `.dev/plans/README.md` for the shape of each.

A feature is not done until its plan file's `Testing` section is filled in: what was actually
run to check it, and the result. Do not mark a feature done in `STATUS.md` without that.

## Documentation triggers
Once this project has a few distinct subsystems, keep a short table here mapping which code area
triggers an update to which plan: e.g. "touching `supabase/functions/` → update
`plans/features/api-integrations.md`". A change without a matching plan update is incomplete,
the same discipline as the rule above, just made concrete per area instead of left general.

## End of session
Write what changed this session to `.dev/status/YYYY-MM-DD.md` (a second session the same day
gets `-2`, `-3`, and so on), then overwrite `.dev/STATUS.md` with the new current snapshot, it
is never appended to. For anything just finished, confirm its plan file has `Testing` filled in
before marking it done. Move the row of anything resolved in `.dev/OPEN-ITEMS.md` to
`.dev/OPEN-ITEMS-ARCHIVE.md`, the item's own file stays in `.dev/open-items/`, only the row
moves.
