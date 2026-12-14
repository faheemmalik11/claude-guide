# Database schema

## Tables
One entry per table, not a dump of every column, just what a session would otherwise have to
read the migrations to learn:

```
<table name>
What it holds, in plain terms.
Relationships: which tables it references, and which reference it.
Owned by: <this project> or <another system, read-only here>, if that's not obvious.
```

## Relationships that aren't obvious from column names
A foreign key named `parent_id` is self-explanatory, skip it. A join table, a soft reference
without a real foreign key, or a relationship that only holds because application code enforces
it, isn't, write those down.

## Who owns which migration
If more than one service or team can migrate this database, say which tables belong to which
owner, so a change doesn't collide with a migration someone else is about to run. See
`database-migrations` skill for the actual migration rules.

## Known constraints worth remembering
Anything a past incident or decision already settled, link the `decisions/D-NNN` file instead of
re-explaining it here, don't duplicate the reasoning.
