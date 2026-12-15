# CLAUDE.md

Project-specific context goes above this line, written once the project actually has some: name
the doc, skill, or schema file that describes it, don't describe it here. Everything below is
the shared baseline from `claude-guide`.

## Engineering standards — always loaded from `.claude/rules/engineering-standards.md`.

## Session start — read `.dev/STATUS.md`, `.dev/DECISIONS.md`, `.dev/OPEN-ITEMS.md` (all three

are short indexes, open a specific file under them only when needed).

Run `session-start` again whenever the user asks for status, pending items, open items, or what is
done. Do not answer from the start-up text alone, it can be cut short or lost after compaction.

## Decisions — check `.dev/DECISIONS.md` before deciding, add a new file per

`.dev/decisions/README.md` after.

## Client messages — save to `.dev/conversation/`, asks/questions to `.dev/open-items/` per

`.dev/open-items/README.md`.

## New features — plan first in `.dev/plans/`, shape and rules in `.dev/plans/README.md`.

## Code review — never mark a change done without one, save every result (files, date/time,

branch) to `.dev/reviews/` per `.dev/reviews/README.md`.

## Documentation triggers — list this project's own code-area-to-plan mappings here once it has

a few distinct subsystems.

## Architecture — system overview, DB schema, and module doc templates in `.dev/architecture/`,

filled in once a project has enough shape to describe.

## End of session — write today's `.dev/status/YYYY-MM-DD.md`, overwrite `.dev/STATUS.md`,

archive resolved rows in `.dev/OPEN-ITEMS.md`.
