# Agent guidelines

- Keep `main` stable; work through focused branches and pull requests.
- Flutter presentation must depend on domain repositories, not Drift or HTTP
  directly.
- Preserve local-first behavior and the three-priority domain rule.
- Never log or send task titles and notes to analytics.
- Do not add Firebase, AdMob or API credentials to the repository.
- Run format, analyze, tests and an Android build before handoff.
- Update the GitHub Project when an issue changes state.
