# Flutter architecture

Momentum is organized by feature with a small set of shared infrastructure
modules. Presentation reads Riverpod providers; business actions operate on
domain entities and repository interfaces; Drift is one implementation of
those interfaces.

```text
Widgets / routes
       │
Riverpod providers and application actions
       │
Domain repository interfaces
       │
Local Drift repositories now ── HTTP repositories later
```

## Source of truth

The local database is the UI source of truth. A future sync engine will write
remote results back to Drift and keep an outbox of idempotent mutations. The UI
must not block on network requests after local hydration.

## External service seams

- `AuthRepository`: local profile now, Firebase adapter later.
- `TaskRepository`: Drift now, synchronized repository later.
- `ApiClient`: deliberately unavailable until the backend contract exists.
- `FeatureFlagRepository`: safe local defaults now, Remote Config later.
- `ProductAnalytics`: no-op now, consent-aware Firebase adapter later.

## Privacy

Task titles and notes are personal content. They must never appear in analytics,
crash metadata, logs or issue attachments. Android backup is disabled while the
application is device-only.
