# ReLoop Playwright E2E Tests

Hand-written Playwright tests for the Flutter web app (not codegen).

## Prerequisites

1. Flutter app built for web: `flutter build web --release`
2. Static server on `build/web` (e.g. `npx http-server -p 8080 -c-1`)
3. `npm install` in project root

## Run

```powershell
$env:RELOOP_BASE_URL='http://localhost:8080'
npx playwright test
npx playwright show-report
```

## Notes

- Flutter web requires activating semantics via the hidden **Enable accessibility** placeholder; helpers do this automatically.
- Tests use **slowMo: 500ms** and waits after each action.
- Dev server (`localhost:57067`) is documented in `dev-server.spec.ts` — prefer release build for CI.
- See `BUG_REPORT.md` for findings.
