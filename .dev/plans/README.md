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
`Testing` filled in. `STATUS.md` then just says `<feature>: done, see plans/features/<feature-name>.md`,
the detail stays here.

## Workflow shape

Shorter than a feature plan: what the user is trying to do, the exact screens and steps in order,
and which features it depends on. Link to each feature's own plan for its detail, don't repeat it.

## Demo shape

Shorter still: the scenario, the exact click path to show, and what to say at each step. Not
implementation detail, that belongs in the feature plan.
