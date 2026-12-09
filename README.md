# Claude Guide

Baseline for how Claude works across projects: carrying state between sessions, keeping client
messages organized, and planning features before building them. Built here first, then copied
into each project.

## What this is

```
CLAUDE.md                   the baseline rules, project-specific context goes above it
.gitignore                  what stays local only
.claude/
  settings.json              the read-only permission allowlist
  skills/
    engineering-standards/   don't assume, no comments, B1 UI copy, cover edge cases
    session-start/           reads STATUS.md and open items before work begins
    save-client-message/     saves a pasted message and pulls out asks and questions
    new-ui-component/        checks for an existing pattern/library/theme before building UI
    database-migrations/     safe DDL on a live table, schema edge cases, indexing, RLS
    api-design/              when to add an endpoint, errors, pagination, idempotency, auth
.dev/
  conversation/             gitignored. one file per client message, assets alongside
  STATUS.md                 git tracked. what's true right now, overwritten each session, not appended
  status/                   git tracked. one dated file per session, the history STATUS.md no longer holds
    archive/                git tracked. old dated status files, swept here once status/ is large
  OPEN-ITEMS.md             git tracked. index of unresolved asks and questions, one file per item in open-items/
  OPEN-ITEMS-ARCHIVE.md     git tracked. index of resolved items, the file stays in open-items/, only the row moves
  open-items/               git tracked. one file per ask or question, see open-items/README.md
    archive/                git tracked. old resolved items, swept here once open-items/ is large
  DECISIONS.md              git tracked. index of decisions, one file per decision in decisions/
  decisions/                git tracked. one file per decision, D-NNN ids, see decisions/README.md
    archive/                git tracked. old superseded decisions, swept here once decisions/ is large
  plans/                    gitignored
    features/<name>.md      what one feature does, written before implementing it
    workflows/<name>.md     a user journey crossing more than one feature, written only when needed
    demos/<name>.md         a script for showing a feature or workflow to a client, written only when needed
  daily-reports/
    YYYY-MM-DD.md            gitignored. saved once the day's client report is finalized
  history/                  gitignored. point-in-time background material, see history/README.md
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

`decisions/`, `open-items/` and `status/` each get their own `archive/` subfolder once they're
holding a lot of old (superseded, long-resolved, or long-past) files: moved there, same
filename, any index link updated to the new path. A live decision's or an item's own file never
moves just because it's old, only once it's genuinely done with and the active folder is getting
large enough that the sweep is worth it.

`STATUS.md`, `status/`, `DECISIONS.md`, `decisions/`, `OPEN-ITEMS.md`, `OPEN-ITEMS-ARCHIVE.md`,
and `open-items/` all stay git tracked, unlike the rest of `.dev/`. A session trusts these files
instead of re-deriving everything from the code, so a wrong entry can poison later sessions.
Keeping them tracked means a bad write shows up as a normal diff instead of silently compounding,
and, now that each decision or item is its own file, two developers on two machines never collide
writing to the same one.

`conversation/` is one file per message, named by date and time, so checking the latest message
is one directory listing and one small file read, not a scan of a growing log.

## Starting a brand-new project

Use this repository as a template (clone it, or GitHub's "Use this template" button) and start
working. `CLAUDE.md`, `.gitignore`, `.claude/settings.json`, `.claude/skills/`, and `.dev/` all
arrive ready to use. Add project-specific context above the line in `CLAUDE.md`, nothing else to
set up.

## Adding to an existing project

1. Copy `.dev/` into the project root.
2. Append this repo's `CLAUDE.md` content to the project's own `CLAUDE.md`, below its
   project-specific context.
3. Append this repo's `.gitignore` content to the project's own `.gitignore`.
4. Copy `.claude/skills/engineering-standards`, `.claude/skills/session-start`,
   `.claude/skills/save-client-message`, `.claude/skills/new-ui-component`,
   `.claude/skills/database-migrations`, and
   `.claude/skills/api-design` into the project's `.claude/skills/`.
5. Merge this repo's `.claude/settings.json`'s `permissions.allow` entries into the project's
   own `.claude/settings.json` (create the file if it doesn't exist, don't overwrite other keys).
   These are read-only commands only (typecheck, lint-check, test-run, a couple of browser-read
   MCP tools), picked to stop permission prompts without approving anything that can mutate
   state. Deliberately left out: anything that runs arbitrary SQL (`psql`, `supabase db query`),
   since a glob pattern can't tell a `select` from a `delete`.
