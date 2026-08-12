# ADR 0001: Local-first Flutter architecture

- Status: Accepted
- Date: 2026-08-12

## Decision

Flutter widgets depend on domain repositories. Drift is the current source of
truth and all visible mutations are persisted locally before any future network
work.

## Consequences

The app remains useful offline and can be completed before the Node.js API.
Sync needs explicit idempotency, conflict handling and migration tests later.
