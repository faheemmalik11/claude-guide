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
  the shape), with status `new` for an ask and `open` for a question, and add its row to
  `<root>/OPEN-ITEMS.md`'s index.

If the title search is ambiguous, or the new message is too vague to tell which old item it
means ("about what I asked before"), open the matching item's own file and follow its `Source:`
line back to the original conversation file for the full original wording before deciding,
rather than guessing from the index title alone.

Report only the filename saved, and for each ask/question: a new file added, an existing file
updated, or an existing file reopened from the archive, or that there were no asks or questions.
No extra summary of the message.
