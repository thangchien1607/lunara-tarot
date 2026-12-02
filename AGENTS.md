# Lunara development workflow

## Choose a route

Use the default coding model and choose the effort and checks by scope and risk. Reassess the route if the task turns out to affect a broader flow.

| Route | When to use it | Starting effort | Verification |
| --- | --- | --- | --- |
| `quick` | A well-defined change to copy, an icon, or spacing on one screen | `low` | Inspect the diff and verify the affected screen or behavior. |
| `build` | A typical feature or fix, such as Tarot selection or Flutter navigation | `medium` | Exercise the affected flow and run the relevant repository checks below. |
| `deep` | Chat quota, backend integration, data changes, or unclear cross-module behavior | `high` | Trace the affected flow, cover relevant failure and retry cases, and review the diff and regression checks. |

## Verify the affected path

Android and iOS start in Flutter. The HTML boards under docs are design references.

- Run `flutter pub run build_runner build --delete-conflicting-outputs` for changes to generated routes.
- Run `flutter analyze` and `flutter test` for Flutter changes. Exercise the affected flow on Android and iOS when devices are available.
- Run `python -m unittest backend.test_lunara_api` for API changes. Run `python tool/publish_horoscopes.py --check-only` for catalog changes.
- Run `dart tool/benchmark.dart` to measure the indexed horoscope fallback. Compare each optimization on equivalent inputs.

## Escalate based on evidence

- If verification finds a missed code path or a skipped check, retry once with more effort on the same model. If the approach still fails with the relevant context, use a stronger model for the next attempt when available.
- If a setting cannot be changed in the current session, continue with the available settings and record the suggested level for a follow-up. Report which checks ran and flag any remaining failures or checks that could not run.
- After an escalation, record the task pattern, the failed check, and the route that resolved it in the task summary so recurring misses can inform updates to these rules.
