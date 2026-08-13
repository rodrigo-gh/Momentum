# ADR 0003: Defer the backend behind stable contracts

- Status: Accepted
- Date: 2026-08-12

## Decision

The future backend will use TypeScript, Hono, Cloudflare Workers and D1. The
Flutter application exposes `ApiClient`, auth, feature flag and repository
interfaces but does not contain a fake successful network implementation.

## Consequences

The mobile product can be tested now without hiding missing server behavior.
HTTP repositories and the sync engine can be built collaboratively later with
minimal presentation changes.
