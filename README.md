# Claude Guide

Baseline for how Claude works across projects: carrying state between sessions, keeping client
messages organized, and planning features before building them. Built here first, then copied
into each project.

## What this is

```
CLAUDE.md                   the baseline rules, project-specific context goes above it
.gitignore                  what stays local only
.claude/
  settings.json              the read-only permission allowlist and the hooks below
  hooks/
    session-init.sh          SessionStart, injects STATUS/DECISIONS/OPEN-ITEMS straight into context
    pre-commit-check.sh      PreToolUse, blocks git commit on failing tests or a long/bot-mentioning message
    block-dangerous.sh       PreToolUse, blocks rm -rf on / or home, and force-push over main/master
    format-after-edit.sh     PostToolUse, runs the project's own formatter on the file just touched
  rules/
    engineering-standards.md  don't assume, no comments, B1 UI copy, cover edge cases, loads at launch
  agents/
    code-reviewer.md         reviews a finished change against the code-review skill, doesn't edit
    security-reviewer.md     checks auth, injection, secrets, deserialization, doesn't edit
    test-engineer.md         writes and runs the test a logic change or review finding needs
  skills/
    session-start/           reads STATUS.md and open items before work begins
    merge-dev-folder/        merges another developer's .dev folder into yours and rebuilds the indexes
    save-client-message/     saves a pasted message, links it to earlier work, pulls out asks and questions
    new-ui-component/        checks for an existing pattern/library/theme before building UI
    database-migrations/     safe DDL on a live table, schema edge cases, indexing, RLS
    api-design/              when to add an endpoint, errors, pagination, idempotency, auth
    code-review/             trace to the requirement, edge cases, security, what was tested
.dev/
  conversation/             gitignored except its own README.md. one file per client message, assets alongside
  STATUS.md                 git tracked. one index table with a Status column (implemented, in progress, known issue), overwritten each session, not appended
  status/                   git tracked. one dated file per session, the history STATUS.md no longer holds
    archive/                git tracked. old dated status files, swept here once status/ is large
  OPEN-ITEMS.md             git tracked. index of unresolved asks and questions, one file per item in open-items/
  OPEN-ITEMS-ARCHIVE.md     git tracked. index of resolved items, the file stays in open-items/, only the row moves
  open-items/               git tracked. one file per ask or question, see open-items/README.md
    archive/                git tracked. old resolved items, swept here once open-items/ is large
  DECISIONS.md              git tracked. index of decisions, one file per decision in decisions/
  decisions/                git tracked. one file per decision, D-NNN ids, see decisions/README.md
    archive/                git tracked. old superseded decisions, swept here once decisions/ is large
  plans/                    gitignored except its own README.md, which sets the shape below
    features/<name>.md      what one feature does, written before implementing it
    workflows/<name>.md     a user journey crossing more than one feature, written only when needed
    demos/<name>.md         a script for showing a feature or workflow to a client, written only when needed
  daily-reports/
    README.md                git tracked. what a finished report looks like
    YYYY-MM-DD.md            gitignored. saved once the day's client report is finalized
  history/                  gitignored except its own README.md, see history/README.md
  architecture/             git tracked. system overview, DB schema, module doc templates
  reviews/                  git tracked. one file per code review, files/date/branch, see reviews/README.md
    archive/                git tracked. old dated reviews, swept here once reviews/ is large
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

`STATUS.md` stays short on purpose, because it's read in full at every session start. It is an
index, the same way `OPEN-ITEMS.md` is: one table, one row per piece of work with a Status
(`implemented`, `in progress`, `known issue`) and a link to the file holding the detail, overwritten
each session rather than grown. The detail itself is one dated file per session in `status/`, read
only when someone is actually looking for what happened on a given day.

`decisions/`, `open-items/` and `status/` each get their own `archive/` subfolder once they're
holding a lot of old (superseded, long-resolved, or long-past) files: moved there, same
filename, any index link updated to the new path. A live decision's or an item's own file never
moves just because it's old, only once it's genuinely done with and the active folder is getting
large enough that the sweep is worth it.

`STATUS.md`, `status/`, `DECISIONS.md`, `decisions/`, `OPEN-ITEMS.md`, `OPEN-ITEMS-ARCHIVE.md`,
`open-items/`, and `reviews/` all stay git tracked, unlike the rest of `.dev/`. A session trusts
these files instead of re-deriving everything from the code, so a wrong entry can poison later
sessions. Keeping them tracked means a bad write shows up as a normal diff instead of silently
compounding, and, now that each decision, item, or review is its own file, two developers on two
machines never collide writing to the same one.

`reviews/` follows `status/`'s shape exactly: one file per event (here, per review) instead of
one growing log, not indexed by a table since it's a historical record rather than tracked
open work, and archived the same way once it's holding a lot of old files. `code-reviewer` and
`security-reviewer` have no Write access on purpose, so they can't quietly skip saving their own
report, or fix the very code they're supposed to be judging through Bash, see
`.claude/hooks/deny-write-bash.sh`; the main session saves their report after reading it.

`conversation/` is one file per message, named by date and time, so checking the latest message
is one directory listing and one small file read, not a scan of a growing log.

## Starting a brand-new project

Use this repository as a template (clone it, or GitHub's "Use this template" button) and start
working. `CLAUDE.md`, `.gitignore`, `.claude/settings.json`, `.claude/rules/`, `.claude/hooks/`,
`.claude/agents/`, `.claude/skills/`, and `.dev/` all arrive ready to use. Add project-specific
context above the line in `CLAUDE.md`, nothing else to set up.

## Adding to an existing project

1. Copy `.dev/` into the project root, including the blank `.dev/architecture/` templates.
2. Append this repo's `CLAUDE.md` content to the project's own `CLAUDE.md`, below its
   project-specific context.
3. Append this repo's `.gitignore` content to the project's own `.gitignore`.
4. Copy `.claude/rules/engineering-standards.md` into the project's `.claude/rules/`.
5. Copy `.claude/skills/session-start`, `.claude/skills/save-client-message`,
   `.claude/skills/new-ui-component`, `.claude/skills/database-migrations`,
   `.claude/skills/code-review`, and `.claude/skills/api-design` into the project's
   `.claude/skills/`.
6. Copy everything in `.claude/hooks/` into the project's `.claude/hooks/` and `chmod +x` each
   script.
7. Copy `.claude/agents/` into the project's `.claude/agents/`.
8. Merge this repo's `.claude/settings.json`'s `permissions.allow` entries and its `hooks` key
   into the project's own `.claude/settings.json` (create the file if it doesn't exist, don't
   overwrite other keys). The allowlist is read-only commands only (typecheck, lint-check, a
   couple of browser-read MCP tools), picked to stop permission prompts without approving
   anything that can mutate state. Deliberately left out: a project's test command (it can hit a
   real API or database, not guaranteed read-only, which is why the hook runs it before a commit
   instead) and anything that runs arbitrary SQL (`psql`, `supabase db query`), since a glob
   pattern can't tell a `select` from a `delete`. `git commit`/`git push` are never allowlisted
   either, so approval is always required for those regardless of what the hook decides.
