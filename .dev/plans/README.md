Three kinds of plan, each in its own subfolder:

```
.dev/plans/
  features/<feature-name>.md    what one feature does, written before implementation starts
  workflows/<workflow-name>.md  a user journey that crosses more than one feature, step by step
  demos/<demo-name>.md          a script for showing a feature or workflow to a client
```

Most plans are features. Write a workflow only when a real user journey crosses more than one
feature and needs its own walkthrough. Write a demo only when there is a real recurring need to
show this to a client or stakeholder. Don't create `workflows/` or `demos/` content speculatively,
a feature plan alone covers most work.

A substantial change inside an existing big or complex feature needs a plan first too, not only
a brand-new feature, the risk of breaking what already works is exactly the same either way.
Update that feature's existing plan file rather than starting a new one for the same feature.

Before implementing, double check the plan against the real current code, not just against what
was assumed while writing it: re-read the actual files the plan says it will touch, confirm the
behaviour it describes as "already there" genuinely is, and confirm nothing it plans to change
is relied on elsewhere in a way the plan didn't account for. A plan is a hypothesis about the
code until it's been checked against the code itself.

## Delegating independent work

While writing the Approach, check whether parts of it don't depend on each other's output. A
piece that's genuinely independent can run as its own agent instead of waiting in line behind
the rest, so the main session keeps going instead of blocking on it.

Ask the user before running more than one agent at once, every single time, an earlier yes
doesn't carry over to the next feature or the next batch. If the user doesn't answer, run at
most 2 agents at once, never more, since usage limits are shared across everything running.

## Feature shape

```
# <feature>

## Goal
What the feature does, in one or two lines.

## Approach
How it gets built.

## Success criteria
What has to be true for this to count as done. Specific and checkable, not "it works".

## Testing
Filled in after implementation, not before.
Tested by: <what was actually run, manual check in browser, a specific command, a test file>
Result: <date, pass or fail, what was seen>
```

A feature only gets marked done in `.dev/STATUS.md` once its plan file has `Success criteria` and
`Testing` filled in. `STATUS.md` then just gets an `implemented` row linking to `plans/features/<feature-name>.md`,
the detail stays here.

## Workflow shape

Shorter than a feature plan: what the user is trying to do, the exact screens and steps in order,
and which features it depends on. Link to each feature's own plan for its detail, don't repeat it.

## Demo shape

Shorter still: the scenario, the exact click path to show, and what to say at each step. Not
implementation detail, that belongs in the feature plan.
