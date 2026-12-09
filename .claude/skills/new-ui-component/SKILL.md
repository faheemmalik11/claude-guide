---
name: new-ui-component
description: Use before building any new UI component, screen element, or visual feature. Checks for an existing pattern first, decides whether it belongs in the shared component library, and makes sure theming stays configurable instead of hardcoded.
---

Before writing a single line of a new component, answer these in order. Skipping straight to
writing the component is how a project ends up with three slightly different buttons.

## 1. Does something like this already exist

Search the codebase for a component that already does this job, or close to it: by name, by the
visual shape (search for similar prop names, similar class names), and by the screen it would
sit next to (another screen in the same area probably already solved this).

- **An exact or near match exists** → use it, or extend it with a new prop. Do not fork it into a
  second copy that will drift from the first the next time either one is fixed.
- **A similar shape exists but for a different purpose** → look at how it is built before
  inventing a new pattern. A new component that reinvents an existing one's structure for no
  reason is the next person's confusion.
- **Nothing close exists** → continue below.

## 2. Where it belongs

Most projects already have a shared component layer (`src/components/ui/`, `src/kit/`,
`components/common/`, or equivalent, check the project's own CLAUDE.md or skills for the real
path). A component belongs there, not inside one feature's folder, the moment a second feature
could plausibly reuse it, even if only one feature needs it today. A component that is
genuinely one feature's own business logic, not a reusable building block, stays with that
feature.

Getting this wrong in either direction has a real cost: a one-off component dropped into the
shared library becomes dead weight nobody can safely change; a genuinely reusable piece left
buried in one feature's folder gets copy-pasted into a second feature instead of imported,
starting the drift this step exists to prevent.

## 3. Build it to the pattern already in use, not a new one

- **Composition over duplication.** Smaller pieces combined, not one large component with a
  dozen boolean props switching its behaviour.
- **One clear responsibility.** If describing what it does needs "and", it is probably two
  components.
- **Typed, explicit props.** No implicit behaviour inferred from a string value where a proper
  prop or variant would say it directly.
- **Accessible by default**, not bolted on after: keyboard reachable, a visible focus state, a
  real label or `aria-label` on anything interactive, correct semantic element (a clickable thing
  that does not look or act like a button to a screen reader is not accessible because it looks
  right).
- **No copy-pasted markup.** If the same JSX/markup block appears in two places, it is a
  component, not a snippet to paste again.

## 4. Theme and styling stay configurable, never hardcoded

- **No literal colors, fonts, spacing values, or radii** written directly into a component. Use
  the project's existing theme tokens/variables (a Tailwind config, CSS custom properties, a
  design-token file, whatever the project already has). If a token for what's needed does not
  exist yet, add one to the theme source, do not invent a one-off value inline.
- **A component takes a variant or a token reference, not a raw style.** `variant="danger"`,
  not a hardcoded red hex code repeated in every component that needs a danger state.
- **Brand-specific values (a client's own colors, logo, name) never live inside a shared
  component.** They come from the project's own theme/brand config and flow in as the token's
  resolved value, so the same component looks right for every brand/theme the project supports
  without being edited per brand.
- Before finishing, check the component renders correctly against more than one theme/brand if
  the project supports more than one, not just whichever is currently active locally.

## 5. Record what was checked

In the feature's plan file (`.dev/plans/features/<feature>.md`, see its own `Approach` section),
note briefly which existing component or pattern was checked, and why a new one was still built
or an existing one was extended instead of reused outright. Two sentences is enough, the point is
that the next session does not have to redo this search from zero.
