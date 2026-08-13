# Future API contract

The backend is intentionally deferred. This document defines the boundary the
Flutter repositories are prepared to consume.

## Authentication

Every protected request sends a Firebase ID token:

```http
Authorization: Bearer <firebase-id-token>
```

The API validates signature, issuer, audience and expiration. It derives the
user ID from the verified token and never trusts a user ID in the body.

## Endpoints

```text
GET    /v1/me
DELETE /v1/me

GET    /v1/tasks?cursor=&updated_after=
POST   /v1/tasks
PATCH  /v1/tasks/:id
DELETE /v1/tasks/:id

GET    /v1/daily-plans/:date
PUT    /v1/daily-plans/:date
POST   /v1/daily-plans/:date/close

GET    /v1/stats/summary
POST   /v1/sync
GET    /health
```

## Task shape

```json
{
  "id": "uuid",
  "title": "Prepare the release",
  "notes": null,
  "status": "open",
  "scheduledDate": "2026-08-12",
  "scheduledTimeMinutes": 540,
  "priorityPosition": 1,
  "version": 3,
  "createdAt": "2026-08-12T10:00:00Z",
  "updatedAt": "2026-08-12T11:00:00Z"
}
```

Dates use the user's local calendar date (`YYYY-MM-DD`). Timestamps use UTC.
Mutations carry a client-generated UUID and an expected version so retries are
idempotent and conflicts can return HTTP `409` with the current server entity.

## Error envelope

```json
{
  "error": {
    "code": "task_conflict",
    "message": "The task changed on another device.",
    "requestId": "uuid",
    "details": {}
  }
}
```

The API must never echo tokens or unrelated user data in errors.
