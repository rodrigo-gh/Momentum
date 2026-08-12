# Contributing to Momentum

Momentum uses a lightweight Git Flow designed for a small public project.

## Workflow

1. Pick or create an issue with acceptance criteria.
2. Branch from `main`.
3. Keep the change focused and covered by tests.
4. Open a pull request and link the issue with `Closes #<number>`.
5. Merge only after CI is green. Prefer squash merge.

Branch names:

```text
feature/12-daily-priorities
fix/37-offline-conflict
chore/4-flutter-ci
docs/2-architecture-decisions
```

Agent-created branches use the required `codex/` prefix followed by the same
intent, for example `codex/feature-3-flutter-app`.

Commit messages follow Conventional Commits:

```text
feat(tasks): add task editor
fix(planning): preserve priority order
test(database): cover local task deletion
docs: record authentication decision
```

## Quality checklist

Run before opening a pull request:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Do not commit generated build directories, user data, logs containing task
content, Firebase service accounts, Android signing keys or environment files.
