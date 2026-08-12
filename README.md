# Momentum

![Momentum app icon](assets/branding/momentum_icon.png)

Momentum is a calm, local-first daily planner built with Flutter. Instead of
turning life into an infinite backlog, it helps people choose three meaningful
priorities, complete them, and close the day without punitive streaks.

The Flutter application already works end to end with local persistence. A
public Node.js API will be implemented in a later phase without coupling the UI
to a specific backend.

[Product board](https://github.com/users/rodrigo-gh/projects/2) ·
[Architecture](docs/architecture.md) ·
[Future API contract](docs/api-contract.md) ·
[Contributing](CONTRIBUTING.md)

## Current product slice

- Three ordered priorities per day
- Full task inventory with search, filters and friendly date groups
- Local-first persistence with Drift
- Day-closing ritual that organizes every pending task
- Positive weekly rhythm and day history
- Light, dark and system themes
- Reduced-motion and haptic preferences
- Offline state, empty states and recoverable errors
- Local profile while Firebase Auth and the API are deferred
- Safe Remote Config, analytics, sync and API seams with local defaults

The app currently stores data only on the device. Cloud authentication and
cross-device sync are intentionally not presented as complete features.

## Technology

- Flutter 3.44.2 / Dart 3.12.2
- Material 3
- Riverpod
- go_router
- Drift / SQLite
- shared_preferences
- Android API 24+

## Run locally

```bash
flutter pub get
dart run build_runner build
flutter run
```

Validation commands:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

No secret is required for local mode. See [`.env.example`](.env.example) for
the future service configuration. Never commit Firebase service accounts,
keystores, `key.properties`, tokens or production environment files.

## Repository structure

```text
lib/
├── app/                 # root providers, routing and themes
├── core/                # database, API seams, preferences and shared widgets
└── features/            # auth, tasks, today, planning, rhythm and settings
docs/
├── adr/                 # architecture decision records
├── api-contract.md
├── architecture.md
└── product.md
```

## Backend direction

The planned backend is a TypeScript API running on Cloudflare Workers with Hono
and D1. Firebase Authentication will issue ID tokens; the API will validate
them before accessing user-owned data. Widgets depend only on domain
repositories, so the local implementations can be replaced by HTTP-backed
repositories without rewriting presentation code.

## Status

Momentum is pre-release software. The Android app is suitable for development
and product testing, but cloud auth, production sync, consent-aware telemetry,
ads and Play signing remain disabled until their external services are ready.

## License

[MIT](LICENSE)
