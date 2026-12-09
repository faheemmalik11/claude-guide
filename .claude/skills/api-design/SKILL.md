---
name: api-design
description: Use before adding a new API endpoint, Edge Function, or server route, or before changing what an existing one accepts or returns. Covers when a new endpoint is actually warranted, naming, versioning, error shape, pagination, idempotency, auth, input validation, and rate limiting.
---

"API" here means any boundary a client calls over the network: a REST endpoint, a Supabase Edge
Function, a TanStack Start server route, an RPC. The same discipline applies to all of them.

## 1. New endpoint, or extend an existing one

- **A genuinely new kind of resource or operation** → a new endpoint. Don't force it onto an
  existing one just to avoid adding a route.
- **The same resource, narrower, wider, or in a different shape** (a filter, a different sort,
  an extra optional field) → extend the existing endpoint with a query parameter or an optional
  request field, don't fork a near-duplicate endpoint for one variant.
- **A new required field or a changed response shape on something already shipped** → add the
  new field as optional and additive, never remove or repurpose a field a client already reads.
  Most breaking changes are avoidable this way; reach for a new version only when the change
  genuinely cannot be additive.

## 2. Naming and shape

- Resource-based paths, plural nouns: `/invoices`, `/invoices/{id}`, not a verb in the path
  (`/getInvoices`). The HTTP method is the verb.
- Nesting reflects real ownership, not every possible filter: `/companies/{id}/invoices` if an
  invoice only exists under one company; a plain `/invoices?company_id=` if it's a filter on an
  otherwise independent resource.
- Path-based versioning (`/api/v1/...`) over a header or query param, it's visible in a log line,
  cacheable by a CDN, and shows up directly in generated API docs.

## 3. Errors

- One consistent error shape across every endpoint, not a different JSON structure per route.
  Each error has a stable, machine-checkable type/code, a human-readable message, and nothing
  else sensitive.
- **Never return a stack trace, a raw database error, or any internal detail in the response.**
  Log the real error server-side with enough context to debug it; the client gets the stable
  type and message only.
- Use the status code that actually matches: `400` for a malformed or invalid request, `401` not
  authenticated, `403` authenticated but not allowed, `404` the resource doesn't exist (or the
  caller isn't allowed to know it exists), `409` a conflict with current state, `422` valid
  request shape but semantically invalid, `429` rate limited, `5xx` only for the server's own
  fault, never for a client mistake.

## 4. Pagination

- **Cursor-based (keyset) pagination on any list endpoint that can grow large**, not
  offset/limit. Offset pagination gets slower the deeper a client pages, and silently skips or
  duplicates rows when rows are inserted or deleted between pages. A cursor doesn't have either
  problem and stays fast at any depth.
- Enforce a server-side maximum page size regardless of what the client asks for, never trust a
  client-supplied limit unbounded.
- The last page returns a clear signal there's nothing more (a null/absent cursor), so a client
  doesn't have to guess from an empty array alone whether that was really the end.

## 5. Idempotency

- Any `POST`/`PUT`/`PATCH` that writes and that a client might retry (a flaky connection, a
  double-click, an automated agent retrying on timeout) should accept a client-supplied
  idempotency key. The same key with the same body returns the original result again instead of
  writing twice; the same key with a different body is a client error, not a second write.
- `GET`/`PUT`/`DELETE` by a stable identifier are naturally idempotent already (calling them
  twice with the same input has the same effect as once); `POST` creating a new resource is the
  one that needs this deliberately, since by default it is not.

## 6. Auth and authorization

- Authenticate every endpoint explicitly; there's no such thing as an endpoint that "doesn't
  need" auth just because nothing sensitive seemed to be in it when it was written. The check
  belongs in the endpoint itself (or a middleware every endpoint passes through), never left
  implicit.
- Short-lived access tokens, refreshed via a separate, longer-lived refresh flow, not one
  long-lived token used for everything.
- Authentication (who is this) and authorization (is this person allowed to do this specific
  thing) are two separate checks. A valid, authenticated caller is not automatically authorized
  for every action; check the specific permission for the specific resource being touched, not
  just that a token exists.

## 7. Input validation

- **Validate everything the request carries**: body, query params, path params, and headers,
  all of it, treated as untrusted regardless of who the caller claims to be.
- **Allowlist what's valid, don't blocklist what isn't.** Define the exact accepted shape
  (types, ranges, enum values, required vs optional) and reject anything outside it, rather than
  trying to block every bad pattern by name.
- Reject a request with an unexpected `Content-Type` rather than trying to parse it anyway.
- Never build a query by concatenating request input into it; use parameterized queries
  exclusively, this is the one rule with zero exceptions regardless of how trusted the caller
  seems.

## 8. Rate limiting

- Apply a limit at the gateway/edge level (per IP, per API key) and again at the specific
  sensitive endpoint (per user, per action), not only one or the other.
- Authentication and password-reset endpoints need a tighter limit than general read traffic,
  they're the ones brute-forced.
- Any endpoint that triggers a real downstream cost (an external API call, an AI call, an email
  send) needs its own limit independent of the general one, so a retry loop elsewhere in the
  system can't quietly run up a large bill.

## 9. Deprecating an endpoint

Never delete or silently repurpose a shipped endpoint. Mark it deprecated (a `Deprecation`
header, and a documented `Sunset` date giving real notice, not same-day), keep it fully
functional through that window, and remove it only after the window passes with confirmed zero
real traffic, not an assumption that nothing uses it anymore.

Sources: [REST API Best Practices in 2026](https://dev.to/jamilxt/rest-api-best-practices-in-2026-what-actually-changed-with-spring-boot-code-3651), [API Design Best Practices (2026): REST, Status Codes & More](https://xcodx.io/blog/best-practices/api-design-best-practices), [API Security Best Practices: 11 Essential Strategies](https://www.stackhawk.com/blog/api-security-best-practices-ultimate-guide/), [API Security 101: Best Practices, How-to Guides, Checklist](https://getknit.webflow.io/blog/api-security-101-best-practices-how-to-guides-code-snippets-examples), [When to Version an API and When Not To](https://milanjovanovic.tech/blog/api-versioning-should-be-your-last-resort).
