# Security policy

## Supported versions

Momentum is pre-release software. Security fixes are applied to the latest
commit on `main`.

## Reporting a vulnerability

Please use GitHub's private vulnerability reporting for this repository. Do
not open a public issue containing credentials, personal task content, tokens
or reproducible details for an unpatched vulnerability.

## Repository safety

- No service-account credentials or signing material belong in Git.
- Firebase client configuration is not an authorization mechanism.
- The future API must derive ownership from a verified Firebase ID token.
- Analytics events must never contain task titles, notes, email addresses or
  access tokens.
- A leaked secret must be revoked and rotated; deleting it in a later commit is
  not sufficient because Git history is permanent.
