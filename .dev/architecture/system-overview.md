# System overview

## What this system does
One or two lines, in plain terms, not a feature list.

## Major components
Each piece that runs independently (a service, a frontend, a worker, a scheduled job) and what
it's responsible for. Not every file or folder, the pieces that could be deployed or fail on
their own.

## What talks to what
For each pair of components that communicate: how (HTTP, a queue, a shared database, a webhook),
and who initiates it. If this gets hard to follow in prose, a short list of edges is enough,
this doesn't need a diagram unless the project already keeps one elsewhere.

## External services
Anything this system depends on that it doesn't own: a payment provider, an email service, a
third-party API. What breaks if each one is down.

## Where to look first
For someone new to this codebase, the handful of files or folders that explain the rest, not an
exhaustive map.
