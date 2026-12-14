Three templates, filled in once a project actually has enough shape to describe: what the
system is made of, what its data looks like, and what one subsystem's own `README.md` should
cover. Blank in this template repo on purpose, a real project's own content goes here, not here.

```
architecture/
  system-overview.md     what talks to what, filled in once there's more than one moving part
  database-schema.md     tables, relationships, who owns which migration
  module-template.md     copy this into a subsystem's own folder as its README.md
```

Write these once, update them when the shape they describe actually changes, not on every
feature. A feature plan in `plans/features/` is the day-to-day record, these three are the
slower-moving map underneath it. Once a project has these filled in, point to them from
`CLAUDE.md`'s "Documentation triggers" line instead of leaving it empty.
