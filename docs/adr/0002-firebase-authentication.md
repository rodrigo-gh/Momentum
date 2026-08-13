# ADR 0002: Firebase Authentication with backend verification

- Status: Accepted for the cloud phase
- Date: 2026-08-12

## Decision

Firebase Authentication will handle Google and email sign-in. Flutter will send
the short-lived ID token to the API, which validates it and derives ownership.
Until Firebase is provisioned, `LocalAuthRepository` provides an honest
device-only profile instead of simulating cloud authentication.

## Consequences

No password handling is added to the custom backend. Firebase configuration and
API availability are external prerequisites for cloud accounts.
