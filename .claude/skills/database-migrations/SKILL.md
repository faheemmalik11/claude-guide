---
name: database-migrations
description: Use before writing or applying any database migration — a new table, a column change, a constraint, an index, or an RLS policy. Covers safe DDL on a live table, which edge cases a schema has to cover, when and how to index, and writing RLS that is both correct and fast. Postgres-specific, matches Supabase's migration model.
---

A migration is not done when it runs clean on an empty local database. It's done when it runs
clean against the live table, at its real size, with real traffic, and the resulting schema
rejects the invalid rows a person will eventually try to write.

## 1. Before writing the migration

Know these about the table before touching it, not after something breaks:

- Its row count and write rate. A pattern that's instant on 10,000 rows can lock a 10-million-row
  table for minutes.
- Whether anything already queries it heavily, and when (a maintenance window matters on a live
  table, not on a brand-new one).
- Which existing constraints and indexes already exist — read the actual current schema, don't
  assume from a model name what columns or indexes it has.

## 2. Safe DDL on a table that already has rows and traffic

Four operations are instant metadata changes in Postgres; everything else needs care:

- **Adding a column with no default, or a constant default** (Postgres 11+) is safe, instant.
- **Adding a column with a volatile default** (`now()`, a sequence, anything not constant)
  forces a full table rewrite. Add the column nullable with no default, backfill in batches,
  then set the default if one is needed going forward.
- **Adding a `NOT NULL` constraint directly** (`ALTER COLUMN ... SET NOT NULL`) scans and locks
  the entire table. Add a `CHECK (col IS NOT NULL) NOT VALID` first (instant), `VALIDATE
  CONSTRAINT` separately (scans the table but takes only a lighter lock, concurrent writes
  continue), then convert to a real `NOT NULL` once validated.
- **Adding a foreign key or any other constraint** the same way: `NOT VALID` first, `VALIDATE
  CONSTRAINT` in a separate statement. Splits the heavy scan from the lock that blocks writers.
- **Adding an index**: always `CREATE INDEX CONCURRENTLY`, never a plain `CREATE INDEX` on a
  table that gets written to. Plain `CREATE INDEX` takes a lock that blocks writes for the whole
  build; `CONCURRENTLY` takes longer but never blocks a writer. It cannot run inside a
  transaction block, migration tooling that wraps every migration in one transaction needs a
  way to opt a single statement out.
- **Changing a column's type, or renaming a column** a live application still reads: never in
  one step. Expand first (add the new column/type alongside the old, backfill, point new code at
  it), deploy, confirm nothing still reads the old one, then contract (drop the old column) in a
  later migration. Collapsing both into one migration guarantees a moment where old code and new
  schema disagree.
- **Dropping a column or table** only after confirming, from the real running application and
  its logs, that nothing reads it anymore, not from reading the code once and assuming.

Set a short `lock_timeout` before DDL on a live table (`SET lock_timeout = '2s'`) so a migration
that would block on an existing lock fails fast and loud instead of queuing behind it and
stacking up every other connection waiting on the same table.

## 3. Edge cases the schema itself should reject, not just the application

A constraint that could reject an invalid row at write time and doesn't is a bug waiting for the
day the application's own check has a gap.

- **Every nullable column needs a reason.** NULL should mean something specific ("not yet
  known", "genuinely optional"), not "didn't think about it." A column that's nullable only
  because the migration was easier to write that way is a future row with no real default.
- **Every foreign key needs an explicit delete rule**, chosen on purpose, not left at the
  default:
  - `CASCADE` — the child row is part of the parent, deleting the parent should take it with it
    (an order's line items).
  - `RESTRICT` — the child is a reference, not a piece of the parent; deleting the parent while
    this reference still exists should fail loudly (don't let a category disappear while
    products still point at it).
  - `SET NULL` / `SET DEFAULT` — the relationship is optional once the parent is gone.
- **Soft deletes break cascade silently.** `ON DELETE CASCADE` only fires on a real `DELETE`. A
  soft-deleted parent row (`deleted_at` set) is still physically there, so nothing cascades, and
  every query against the child table now has to decide by hand whether a child of a
  soft-deleted parent should still show up. Decide this explicitly (hide it, show it flagged as
  orphaned, or genuinely delete it) rather than letting it become whatever the first query
  happens to do.
- **Every `CHECK` constraint should match a real invalid state the application can actually
  produce**, not just the happy-path shape. A quantity column needs `> 0` if zero or negative is
  nonsensical; a status enum via `CHECK (status IN (...))` needs every real value the
  application writes, checked against the actual code, not assumed from memory.
- **Unique constraints should match what "the same row" actually means**, including when that
  spans more than one column (a unique constraint on `(tenant_id, email)`, not just `email`, in
  a multi-tenant table).

## 4. Indexing

An index is not free: every write to the table updates every index on it, and an unused index is
pure write-cost with no read benefit. Add one only when a real query needs it.

- **Index for the actual queries that run**, not for every column that looks important. A
  column nobody filters, sorts, or joins on doesn't need an index just because it exists.
- **Every foreign key should have an index on it.** Postgres does not create one automatically,
  and a `DELETE`/`UPDATE` on the parent table has to scan the whole child table to check the
  constraint without one.
- **Composite indexes, when a query filters on more than one column together**, beat several
  single-column indexes on the same query. Order the columns: equality conditions first (`col =
  x`), then a sort column (`ORDER BY`), then a range condition last (`col > x`, `BETWEEN`, `IN`
  with many values). The leftmost columns of a composite index also serve queries that only
  filter on those columns alone (the leftmost-prefix rule), so a well-ordered composite index can
  retire some single-column ones.
- **A partial index** (`WHERE deleted_at IS NULL`, `WHERE status = 'active'`) is often smaller
  and faster than a full index when most queries only ever care about a subset of rows, common
  on a soft-delete or status column where most reads only want the live rows.
- Check an index actually gets used (`EXPLAIN ANALYZE` the real query, or the database's own
  index-usage statistics) before assuming it helps. An index that never gets chosen by the
  planner is still paying its write cost for nothing.

## 5. Row Level Security

Every table a migration creates needs an explicit RLS decision, not a default. Postgres ships
RLS disabled on a new table; Supabase's own linter flags a `public` table with RLS off as a
real finding, not noise, treat it as one.

- **Enable RLS on every table in the same migration that creates it.** `ALTER TABLE ... ENABLE
  ROW LEVEL SECURITY` belongs right next to the `CREATE TABLE`, not added later once someone
  notices the gap.
- **RLS is default-deny, and that is the trap in both directions.** Enabling it with zero
  policies locks the table completely, every query returns empty with no error, easy to mistake
  for "it's just empty" rather than "nothing can read this." The opposite mistake is a lazy
  `USING (true)` policy, which quietly unlocks the table for everyone and defeats the point of
  turning RLS on at all.
- **Write a separate policy per operation** (`SELECT`, `INSERT`, `UPDATE`, `DELETE`), not one
  combined policy covering everything. Read and write access tend to diverge (a user can often
  see more rows than they're allowed to edit), and a missing `INSERT`/`UPDATE`/`DELETE` policy
  is the specific, easy-to-miss way a table ends up readable-only-by-owner but writable by
  anyone.
- **Wrap `auth.uid()`/`auth.jwt()` in a `select`** inside the policy expression —
  `(select auth.uid())`, not a bare `auth.uid()`. A bare call gets evaluated once per row scanned;
  wrapped in `select`, Postgres can treat it as a constant for the whole query. This is the
  single most common cause of an RLS policy that works correctly but times out once the table
  has real data in it.
- **Index every column an RLS policy filters on.** A policy comparing `user_id = auth.uid()`
  needs an index on `user_id` exactly as much as an application query with the same `WHERE`
  clause would, the planner doesn't treat a policy's implicit filter any differently from one
  written by hand, except that it's easy to forget it's there at all.
- **Pull a policy's join/subquery logic into a `SECURITY DEFINER` function marked `STABLE`**
  once it needs to check a related table, rather than writing the join inline in the policy
  itself. Set `search_path = public` (or the specific schema, never leave it unset) on that
  function, an unset search path on a `SECURITY DEFINER` function is a real privilege-escalation
  vector, not a style preference.
- **A related table needs its own correct policy too.** A user who can't read `orders` directly
  but can read `order_items` with a join back to `orders` has found a bypass, not used a
  feature. Every table reachable from a sensitive one needs a policy that the same access rule
  actually survives, checked by trying the bypass, not assumed from the main table's policy
  alone.
- **Test as the actual role that will run the query** (the anonymous/authenticated client role,
  not a superuser connection), since a policy that looks right read from the migration file can
  still behave differently under the role it actually runs as.

## 6. Before calling it done

- Run the migration against a copy of the real schema at something close to real size, not an
  empty database, if the table is large enough for that to matter.
- `EXPLAIN ANALYZE` the query the migration was for, confirm the plan actually uses any new
  index as expected.
- Record the decision and why in `.dev/DECISIONS.md` if the choice (a cascade rule, an index
  order, an expand-contract split across more than one deploy) isn't obvious from the migration
  file alone to someone reading it later.

Sources: [Zero-Downtime Schema Migrations in PostgreSQL](https://medium.com/@antoniodipinto/zero-downtime-schema-migrations-in-postgresql-c138017e7f90), [PostgreSQL Zero-Downtime Schema Changes: Locks, Indexes, Constraints, and Safe Backfills](https://www.casetrue.com/en/articles/postgresql-zero-downtime-schema-changes-locks-indexes-constraints), [Zero-Downtime Schema Migrations: The Expand-Contract Pattern for PostgreSQL](https://talkingschema.ai/blog/zero-downtime-schema-migrations-complete-guide), [Composite Index Column Order Explained](https://databasesample.com/blog/composite-index-column-order-explained), [Designing for Soft Deletes: Patterns, Performance, and Queries](https://dev.to/alex_aslam/designing-for-soft-deletes-patterns-performance-and-queries-20li), [Foreign key — cascade behavior](https://en.wikipedia.org/wiki/Foreign_key), [Supabase RLS Best Practices Checklist](https://axonbuild.com/blog/supabase-rls-best-practices/), [Why Your Supabase RLS Policies Are Slow (and 7 Fixes)](https://dev.to/hugo_rus_630dd942fcf7cc62/why-your-supabase-rls-policies-are-slow-and-7-fixes-that-actually-work-34i6), [Row-Level Security Policy: Prevent RLS Bypass and Enforce Tenant Isolation](https://atlasgo.io/guides/rls-policy).
