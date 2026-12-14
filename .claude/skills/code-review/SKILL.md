---
name: code-review
description: Use before marking any change done, before opening a PR, or whenever asked to review code. Traces the change back to the actual client requirement, covers the edge cases that actually break software in production (network, boundary values, concurrency, state), checks the security-sensitive paths, and makes sure something was really run, not just read.
---

A review that only reads the diff top to bottom and says "looks good" misses almost everything
that matters. Work through this in order, every time, not just when something feels risky.

## 1. Trace it back to the actual requirement first

Before judging the code, state what it was supposed to do, in the client's own terms, not a
paraphrase of the diff. If there's a plan file (`.dev/plans/features/<feature>.md`) or an open
item (`.dev/open-items/`), read its `Success criteria` or the original ask, then walk through
each criterion and point at exactly where the code satisfies it and how that was checked. If a
criterion can't be traced to a specific place in the change, that's a gap, not something to
assume covered. A change that does more than was asked, or quietly does less, is still wrong
even if the code itself is clean.

## 2. Read the logic for correctness, not just for shape

Does the code actually do what it claims, for the real data this project has, not an idealized
version of it. Read the deletions with the same attention as the additions, removed code is
often a defensive check or an edge-case handler that nobody meant to drop, and this is one of
the most common things a review misses, specifically because additions get all the attention.

## 3. Cover the edge cases that actually break software in production

Go through each of these for the specific change, not as a generic checklist to skim past:

- **Boundary and invalid values**: zero, negative, exactly at a limit, one below and one above
  it, empty string, null, undefined, `NaN`, `Infinity`, a number larger than the type can hold.
  Not just "does it work for a normal value."
- **Network and external calls**: a timeout (connection timeout and read timeout are different
  failures), the service being down, a slow response versus no response, each 4xx and 5xx
  handled on its own rather than one generic catch-all, and what happens on retry (does retrying
  double-write something that already succeeded once).
- **Concurrency**: two requests for the same resource at the same time, a shared mutable value
  read and written from more than one place, an async operation whose result is awaited
  somewhere and silently ignored somewhere else. These look like perfectly normal code to a
  reviewer who isn't specifically looking for them.
- **State and authorization**: the action attempted from a state it shouldn't be possible from
  (cancelling something already completed, editing something already deleted), and done by
  someone who shouldn't be allowed to reach it at all, not just someone who shouldn't see a
  button for it.
- **Duplicates and idempotency**: the same request submitted twice (a double click, a retried
  webhook), and what that produces.
- **Dependency failure**: what happens to this code specifically when the thing it calls is
  unavailable, not just "it probably errors somewhere."

## 4. Security, on the paths that matter most

Spend the real attention on authentication, authorization, payments, file handling, and anything
that parses input from outside the system, that's where the damage is if something's wrong.
Check for: broken access control (can this user reach another user's data by changing an ID),
injection (is any input concatenated into a query, command, or template instead of
parameterized), hardcoded secrets or keys anywhere in the diff, and insecure deserialization of
anything that came from outside. A change that doesn't touch any of these paths doesn't need a
deep security pass, but check that it genuinely doesn't before deciding that.

## 5. Performance, where it's likely to actually matter

A loop that makes one query per item instead of one query for all of them (N+1), a value
recomputed on every render that didn't need to be, something held in memory that's never
released. Not a search for micro-optimizations, a check for the patterns that get slow at real
scale, which this project has already run into before and documented why (see
`database-migrations`'s indexing section if the change touches a query).

## 6. Formatting, naming, and lint are not what a reviewer spends attention on

Those are a linter's job, already enforced by this project's own tooling. Flagging them in a
review burns the attention budget that should go to logic, security, and the edge cases above.
If the lint/format tooling already passed, don't re-litigate style in the review.

## 7. What "reviewed" actually has to mean

Never approve something without having genuinely read it, "looks fine" after skimming a large
diff is the single most common way a real bug reaches production. If the change is too large to
review properly in one pass, say so rather than rubber-stamping it. A review's own report should
say what was actually checked (which requirement, which edge cases, what was run), not just a
bare pass/fail, the same discipline a plan file's own `Testing` section already requires for the
feature itself.

## 8. If there's no test for this, write one, don't just note it's missing

Checking "is this tested" and stopping there isn't enough. If the project has an automated test
suite and the change is real logic (not a one-line copy fix), it needs a test that fails without
the change and passes with it, written as part of the change, not flagged as a follow-up nobody
gets back to. For a bug fix specifically, write the test so it reproduces the bug first, confirm
it actually fails against the old code, then confirm the fix makes it pass, that's what proves
the fix addresses the real failure rather than something coincidental. A project with no test
infrastructure for that area falls back to a concrete, repeatable manual check, not a vague "I
tried it," but automated coverage is the default whenever the project already has the tooling
for it.

## 9. Confirm something was actually run

A review that only reads code hasn't verified anything, it's checked that the code looks like it
should work. Before calling a change reviewed, confirm what was actually executed against it:
the real test suite, a manual check against the running app, or the specific command whose
output was read, the same `Tested by:` / `Result:` shape a feature's own plan file uses. "I read
it and it looks correct" is not a substitute for "I ran it and this is what happened."

## 10. Save the result

Save every review, clean or not, to `.dev/reviews/` the moment it finishes, per
`.dev/reviews/README.md`: the exact files reviewed, the date and time, the current branch
(`git branch --show-current`), what it was traced to, the findings, and what was actually run to
verify it. `code-reviewer` and `security-reviewer` don't have Write access, so when either one
reports back, save their report on their behalf right after reading it, don't rely on them to do
it and don't skip it because the report already appeared in the conversation, a conversation
isn't a durable record.

Sources: [Code Review Best Practices - The Complete Guide for Engineering Teams](https://dev.to/rahulxsingh/code-review-best-practices-the-complete-guide-for-engineering-teams-2026-52a4), [The Edge Cases Your Tests Are Missing: A Pattern Library](https://dev.to/ryu0705/the-edge-cases-your-tests-are-missing-a-pattern-library-5gf3), [Requirements Traceability for Agentic Dev Teams](https://testquality.com/requirements-traceability-agentic-teams/), [Ultimate Security Code Review Checklist for Dev Teams](https://www.softwaresecured.com/post/the-ultimate-security-code-review-checklist), [12 Common Code Review Mistakes (and How to Fix Each One)](https://aicodereview.cc/blog/common-code-review-mistakes/).
