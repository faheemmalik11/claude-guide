# Claude Guide

Baseline for how Claude works across projects: carrying state between sessions, keeping client
messages organized, and planning features before building them. Built here first, then copied
into each project (alba-homes first).

## What this is

```
.dev/
  conversation/             gitignored. one file per client message, assets alongside
  STATUS.md                 git tracked. what's true right now, overwritten each session, not appended
  status/                   git tracked. one dated file per session, the history STATUS.md no longer holds
  OPEN-ITEMS.md             git tracked. index of unresolved asks and questions, one file per item in open-items/
  OPEN-ITEMS-ARCHIVE.md     git tracked. index of resolved items, the file stays in open-items/, only the row moves
  open-items/               git tracked. one file per ask or question, see open-items/README.md
  DECISIONS.md              git tracked. index of decisions, one file per decision in decisions/
  decisions/                git tracked. one file per decision, D-NNN ids, see decisions/README.md
  plans/                    gitignored
    features/<name>.md      what one feature does, written before implementing it
    workflows/<name>.md     a user journey crossing more than one feature, written only when needed
    demos/<name>.md         a script for showing a feature or workflow to a client, written only when needed
  daily-reports/
    YYYY-MM-DD.md            gitignored. saved once the day's client report is finalized

CLAUDE.md.snippet           paste into the project's CLAUDE.md
gitignore.snippet           paste into the project's .gitignore
skills/
  session-start/            reads STATUS.md and open items before work begins
  save-client-message/      saves a pasted message and pulls out asks and questions
```

## Why it is shaped this way

`CLAUDE.md` loads on every single message, so it only holds a short pointer to this system, not
the content itself. The actual logic lives in skills, which load only when triggered.

`DECISIONS.md`, `OPEN-ITEMS.md` and `OPEN-ITEMS-ARCHIVE.md` are indexes, not the content, one
row per file in `decisions/` or `open-items/`. One file per decision or item is what a Git-synced,
multi-developer setup actually wants: a clean diff per item, no merge conflict between two people
filing different things the same day, and `git log` on one file is that item's own history. A
single growing log file is the opposite of all three, which is what this replaces. The index
exists only so a session (or a person) can find the right file without opening every one of them;
if it ever drifts from the files, rebuild it by reading them, it is derived, not the source.

`STATUS.md` stays short on purpose, because it's read in full at every session start: it holds
only what's true right now, overwritten each session rather than grown. The history that used to
accumulate in one archive file instead becomes one dated file per session in `status/`, read only
when someone is actually looking for what happened on a given day.

`STATUS.md`, `status/`, `DECISIONS.md`, `decisions/`, `OPEN-ITEMS.md`, `OPEN-ITEMS-ARCHIVE.md`,
and `open-items/` all stay git tracked, unlike the rest of `.dev/`. A session trusts these files
instead of re-deriving everything from the code, so a wrong entry can poison later sessions.
Keeping them tracked means a bad write shows up as a normal diff instead of silently compounding,
and, now that each decision or item is its own file, two developers on two machines never collide
writing to the same one.

`conversation/` is one file per message, named by date and time, so checking the latest message
is one directory listing and one small file read, not a scan of a growing log.

## How to integrate into a project

1. Copy `.dev/` into the project root.
2. Append the contents of `CLAUDE.md.snippet` to the project's `CLAUDE.md`.
3. Append the contents of `gitignore.snippet` to the project's `.gitignore`.
4. Copy `skills/session-start` and `skills/save-client-message` into the project's
   `.claude/skills/`.
5. Merge `settings.json.snippet`'s `permissions.allow` entries into the project's
   `.claude/settings.json` (create the file if it doesn't exist, don't overwrite other keys).
   These are read-only commands only (typecheck, lint-check, test-run, a couple of browser-read
   MCP tools), picked to stop permission prompts without approving anything that can mutate
   state. Deliberately left out: anything that runs arbitrary SQL (`psql`, `supabase db query`),
   since a glob pattern can't tell a `select` from a `delete`.
