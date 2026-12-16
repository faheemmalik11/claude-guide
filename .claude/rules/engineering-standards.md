# Engineering standards

Standing rules for every task in this repo, loaded at the start of every session, not just when
a task happens to mention them.

Don't make assumptions. Read the real code and data before changing anything, and keep what
already works working, a change must not disturb functionality that already works.

Never state a status, a count, or that a fix is live from memory or from a `.dev` note. Check it
fresh first: query the real data, load the deployed page, or compare the deployed commit to what
is being claimed. If it cannot be checked right now, say so plainly instead of asserting it.

When an instruction could apply to more than one file, snippet, or scope, name the exact target
before changing anything. If it is unclear which one is meant, ask rather than guessing the
broadest match.

No comments. Names and structure carry the meaning, a function, variable, or type name should
make a comment unnecessary. If removing a comment wouldn't confuse a future reader, don't write
it.

UI labels and descriptions are B1 level: plain, simple sentences, in whichever language the
screen uses. No idioms, no double meanings, nothing a reader has to puzzle over.

Never show a raw engine, HTTP, or SDK error string, or a developer identifier, on screen. Every
user-facing error goes through the app's themed, language-aware error component with a plain,
human-readable message.

Cover the edge cases: the happy path plus what breaks it, not just what the task literally asked
for.

Don't add what wasn't asked for. No speculative abstraction, no "while I'm here" cleanup, no
feature flags or compatibility shims for a case that doesn't exist yet. Three similar lines beat
a premature helper function built for a fourth case that may never come.

Fail fast, don't fail silent. Validate input at the boundary and raise a clear error immediately;
don't let a bad value travel deep into the code before something breaks confusingly far from the
real cause. A caught error that's swallowed with no log and no rethrow is worse than no try/catch
at all.

No dead code. Delete code that's no longer used instead of commenting it out "just in case" —
that's what git history is for. An unreachable branch, an unused parameter, a function nothing
calls anymore: remove it in the same pass you notice it, don't leave it for later.

Small, verifiable changes. One focused change at a time, reviewable and revertible on its own,
not a drive-by rewrite of everything nearby. Prove it actually works the way the task said it
would (run it, read the real output) rather than asserting it does.

Match the codebase's own idiom. A new function follows the naming, structure and patterns
already used nearby, not a different style introduced because it's the one just used elsewhere.
Consistency inside one codebase matters more than any individual preference.

Shared kit or template code is changed only on its own dev branch, never directly inside a
client worktree or branch that consumes it. A client checkout gets the change by propagation,
not a direct edit. Before running `git stash`, say what is being stashed, and restore it before
the session ends.

Don't mark a task, plan item, or open item done on a read-through alone. Before calling it
complete, run it through `code-review` (or the `code-reviewer` subagent for anything beyond a
trivial change) and confirm it was actually verified, a real test run, a manual check against the
running app, or the specific command whose output was read, not "I read it and it looks right."
If a reviewer flags something, fix it or record why not before closing the item out. Save every
review's result to `.dev/reviews/` per `.dev/reviews/README.md`, the files reviewed, the date and
time, and the branch it ran on, don't let it live only in the conversation.

Never write a secret, API key, or credential into a comment, a log line, a commit, or a response
back to the user, even as an example or for debugging. Reference where it lives, never its
value.

Replies default to a few short lines: the finding or the change, nothing else. No process
narration, no restating the task, no summary at the end of a response. Write a longer report
only when one is asked for. A reply meant for a client is written in plain language for that
audience, with no engineering terms, and drafted in the chat, not a new file, unless told
otherwise.
