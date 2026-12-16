---
name: merge-dev-folder
description: Merge another developer's `.dev` folder into this project's `.dev` folder and rebuild the indexes. Use when the user hands over a `.dev` folder (a path or a copy) from someone else's work on the same project and wants their own `.dev` brought up to date, or says merge, sync, update, or refresh `.dev` from another copy.
---

Input: the path to the handed-over `.dev` folder, called `incoming` here. The user's own folder is
`mine`: `.dev/client/` if that folder exists in this checkout, otherwise `.dev/`. If no path was
given, or the path has no `STATUS.md` in it, stop and ask. Never guess which folder is meant.

`incoming` is read only. Never edit or delete anything inside it.

Never touch `mine/conversation/`. It is private and not shared, so it is not merged in either
direction.

## 1. Compare before changing anything

List what is only in `incoming`, what is only in `mine`, and what has the same path but different
content. Do this per folder: `decisions/`, `open-items/`, `status/`, `plans/`, `reviews/`,
`architecture/`, `history/`, `daily-reports/`, and each `archive/` inside them. Count the files in
each group and show the user the counts and the conflicts before copying. Then continue, unless the
conflicts need an answer from the user (see step 3).

## 2. Copy what is new

Copy every file that is only in `incoming` into the same path in `mine`. Do not overwrite a file
that already exists in `mine`. Decisions are the exception: match them by ID, not by path (see
step 3), because two people who took the same ID have different filenames. If `incoming` holds a file in `archive/` that `mine` holds outside
the archive (or the other way round), keep the file where `mine` has it, the index link decides
the final place in step 4.

## 3. Same path, different content

- `decisions/`: compare by ID `D-NNN`, not by filename. If an ID exists on both sides in files with
  different content (the filenames will usually differ too), two people took the same number.
  Keep `mine` as it is. Copy the incoming file under the next free ID (highest ID across both
  sides plus one), change the ID in its heading and filename, and fix any `D-NNN` reference to it
  inside the incoming files you copied. Report the old and new ID.
- `reviews/`: files are never edited once written, so a same-name difference is a real clash. Keep
  `mine`, save the incoming one under a new name with a `-2` suffix, and report it.
- `open-items/` and `plans/`: these are updated over time. Keep the file that has the newer
  dated `Update YYYY-MM-DD:` section or the later status. If one side is plainly a superset of
  the other (same text plus extra lines), take the superset. If both sides changed, do not merge
  by guessing, ask the user which to keep, or write both under the same name with the incoming
  one as `<name>.incoming.md` and say so.
- `status/`: dated files from two people on the same day would already have different names. A
  same-name difference is a clash, treat it like `open-items/`.

## 4. Rebuild the indexes from the files

The indexes are derived from the files. Read the files, do not trust the incoming index rows.

- `DECISIONS.md`: one row per file in `decisions/` and `decisions/archive/`, with ID, title,
  status, date, area, and a link to the file's real location. Sort by ID. Mark a decision
  `superseded` if a later file says `Supersedes:` it.
- `OPEN-ITEMS.md`: one row per open-item file whose status is `new`, `planned` or `deferred`.
  `OPEN-ITEMS-ARCHIVE.md`: one row per file whose status is `answered` or `done`. An item resolved
  on either side must end up in the archive table, not in both.
- `STATUS.md`: one table, see `status/README.md` for the shape and rules. Take the union of the
  rows in both `STATUS.md` files, matched by the Detail link. If the same link is in both, keep the
  row with the later date. Then apply the rules from `status/README.md`: delete a `known issue` row
  whose open item is now `done` or `answered`, drop `implemented` rows older than about three
  weeks, keep the file near 80 lines. Set `Last updated:` to today.

If a row's link points to a file that is in neither folder, keep the row, and list it in the report
as a broken link. Do not delete it silently.

## 5. Check it worked

- Every file in `decisions/`, `open-items/` and `plans/features/` appears in its index, and every
  index link opens a real file.
- No duplicate decision ID.
- No open item listed in both the live and the archive table.

Run the check with real commands (list the files, grep the IDs, test the links) and read the
output. Fix what fails before reporting.

## 6. Report

Short list only:

- files copied, per folder
- clashes and how each was settled, including any renumbered decision (old ID to new ID)
- files the user still has to decide on
- items that changed status, and broken links found

Do not commit. The user reviews the result first.
