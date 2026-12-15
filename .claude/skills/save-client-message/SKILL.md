---
name: save-client-message
description: Save a client message that was just pasted into the chat. Use whenever the user says save this, save it, or save this message, right after pasting text, a file, or a link from a client.
---

This repo's tracking root is `.dev/client/` if that folder exists in this checkout, otherwise
`.dev/`. A client branch/worktree in a shared template repo has its own `.dev/client/`; a normal
single-repo project just has `.dev/`. Use whichever exists for every path below.

Take the message just pasted into the chat, not anything from before it.

Write it to `<root>/conversation/YYYY-MM-DD-HHMM-client.md` using the current date and time.

If a file was attached (PDF, image, Word doc), save it next to that file as
`<root>/conversation/YYYY-MM-DD-HHMM-client-<name>.<ext>`.

If a link to a living doc was shared instead (Google Doc, Figma, Notion), do not copy its
content. Record only the link and the date in the conversation file, since the content can
change after it is shared.

If the message or doc describes a new feature, the plan for it goes in
`<root>/plans/features/<feature>.md`, written by Claude and referencing the client's doc or
message as the source, not a raw copy of it.

Before filing anything, find out whether the message is about earlier work. Search these for the
subject of the message, not only for matching titles:

- `<root>/conversation/`, the earlier client messages and the points in them
- `<root>/STATUS.md` and `<root>/status/`, the work already done
- `<root>/plans/features/`
- `<root>/DECISIONS.md` and `<root>/decisions/`, so a link to a decision is not missed and a
  decision is not contradicted
- both open-item indexes, as described below

If one earlier message and point clearly match, add this line near the top of the new
conversation file: `Relates to: conversation/<older file>, point <number>`. If more than one
could match, or none clearly does, or the message has too little content to tell, do not guess.
Save the message, then ask the user which earlier message and point it belongs to, and add the
`Relates to:` line after they answer.

If more than one open item fits the message, link the item for the newest earlier ask, and
mention the other items in the update section so none is lost. If the items are for different
asks and the message could mean either, do not pick, ask the user.

If the link is to work that is already done, also:

- append an `**Update YYYY-MM-DD:**` section to that work's file in `<root>/status/` with what
  the new message says
- if the message suggests the earlier fix is wrong, incomplete or broken, add a row to
  `<root>/STATUS.md` with status `known issue`, linking to that file, and say in the report that
  this may be a regression of earlier work
- check the linked decision, if there is one, before proposing anything that goes against it

Then check the message for any feature ask or open question. For each one found, search both
`<root>/OPEN-ITEMS.md`'s and `<root>/OPEN-ITEMS-ARCHIVE.md`'s index tables for a title that
already covers it, this is a quick scan, both are short index tables, before assuming it's new:

- **A match in `OPEN-ITEMS.md` (still unresolved)** → don't create a new file. Append an
  `**Update YYYY-MM-DD:**` section to the existing one in `<root>/open-items/` with what the new
  message adds, same file, same row, nothing else to change.
- **A match in `OPEN-ITEMS-ARCHIVE.md` (already answered or done)** → the client is reopening
  something already closed. Append the same `**Update YYYY-MM-DD:**` section to the existing
  file, then move its row back from `OPEN-ITEMS-ARCHIVE.md` to `OPEN-ITEMS.md` with a status that
  reflects it's open again, don't leave it sitting in the archive index while the file says
  otherwise.
- **No match** → write a new file in `<root>/open-items/` (see `<root>/open-items/README.md` for
  the shape), with status `new`, whether it's an ask or a question, and add its row to
  `<root>/OPEN-ITEMS.md`'s index.

If the title search is ambiguous, or the new message is too vague to tell which old item it
means ("about what I asked before"), open the matching item's own file and follow its `Source:`
line back to the original conversation file for the full original wording before deciding,
rather than guessing from the index title alone.

Report only the filename saved, the `Relates to:` link (or that the link is unclear and a question
is open), and for each ask/question: a new file added, an existing file updated, or an existing
file reopened from the archive, or that there were no asks or questions. Say if earlier work may
be a regression. No extra summary of the message.
