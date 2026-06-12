# ReLoop Web — Playwright E2E Bug Report

**Date:** 2026-05-30  
**App:** ReLoop Flutter web (`Reloop-final-project/reLoop`)  
**Test runner:** Playwright (hand-written, not codegen)  
**Target URL tested:** `http://localhost:57067/#/auth` (dev) and `http://localhost:8080` (release build)

---

## Executive summary

| Area | Result |
|------|--------|
| Release build UI (all routes) | **Pass** — 14/14 route smoke tests |
| Admin login (hardcoded credentials) | **Pass** |
| Auth screen render | **Pass** |
| Dev server (`flutter run` / port 57067) | **Fail** — blank/white screen in automation |
| Consumer/provider DB login & register | **Fail** — SQLite (`sqflite`) not supported on web |
| Register mode toggle (automation) | **Fail** — UI does not switch reliably from Playwright |
| Snackbar error messages | **Fail** — not exposed in accessibility tree |
| `dart:io` usage across UI | **Risk** — breaks file/image features on web |

**Playwright result (release build, port 8080):** 19 passed / 13 failed on first full run; tests were revised to separate route smoke from DB-dependent flows.

---

## Critical bugs

### BUG-001 — Dev server never finishes rendering (white/black screen)

**Severity:** Critical  
**URL:** `http://localhost:57067/#/auth`  
**Reproduction:** Open in headless Chrome / Playwright; wait 120s+.

**Observed:**
- Page title: `reloop`
- ~950 DDC scripts load (`DDC is about to load 944/944 scripts`)
- No `flt-glass-pane`, no `canvas`, no semantics
- Playwright screenshot: solid white screen
- Cursor browser: solid black screen
- **No console errors captured** (failure is silent)

**Impact:** Automated testing against `flutter run` dev server is blocked. Manual testing in a normal browser may work after a very long wait, but CI/automation cannot rely on port 57067.

**Recommendation:**
- Use `flutter build web --release` and serve `build/web` for E2E.
- Or reduce DDC payload / use `--wasm` / profile dev startup.

---

### BUG-002 — `sqflite` used without web implementation

**Severity:** Critical (web platform)  
**Files:** `lib/data/database/app_database.dart`, all `lib/data/dao/*.dart`

**Observed:**
- Entire data layer uses `package:sqflite`, which targets mobile/desktop native DB APIs.
- **Admin login works** because credentials are hardcoded in `auth_repository.dart` (no DB).
- **Consumer/provider register & login** require `UserDao` → `AppDatabase` → fails on web.

**Impact on flows:**
| Flow | Web status |
|------|------------|
| Admin login | Works |
| Consumer register/login | Broken |
| Provider register/login | Broken |
| Favorites, orders, payments, food CRUD | Broken (all DAO-backed) |

**Recommendation:**
- Add `sqflite_common_ffi_web` + `databaseFactory` setup for web, **or**
- Use `shared_preferences` / IndexedDB / `drift` with web support, **or**
- Document web as demo-only with in-memory fake repository.

---

### BUG-003 — Widespread `dart:io` (`File`) usage on web

**Severity:** High  
**Examples:** `payment_page.dart`, `food_card.dart`, `add_food_page.dart`, `map_view_page.dart`, and 12+ widgets.

**Observed:** `File(path).existsSync()` and `dart:io` imports compile in release web build but fail at runtime when exercised.

**Impact:** Payment images, food thumbnails, map cards, and provider image upload paths may throw on web.

**Recommendation:** Use `kIsWeb` guards and `NetworkImage` / `Image.memory` / `XFile` from `cross_file`.

---

## High bugs

### BUG-004 — Register / login toggle not actionable via accessibility automation

**Severity:** High (testing + a11y)  
**Screen:** Auth (`#/auth`)

**Observed:**
- Button appears in tree: `Don't have an account? Register here!`
- Playwright `click({ force: true })` and DOM `.click()` do **not** switch to sign-up mode (`Sign up` / `Name` field never appear).
- `flutter-view` intercepts pointer events on inner labels.

**Impact:** Keyboard/screen-reader users and E2E tools may be unable to reach registration.

**Recommendation:** Wrap toggle in `Semantics(button: true)` or use `TextButton` instead of `GestureDetector` + `Text`.

---

### BUG-005 — Snackbars not in accessibility tree

**Severity:** Medium  
**Example:** `Invalid email or password` after failed login

**Observed:** After login attempt, loading state hides submit button; error snackbar text never appears in Playwright snapshot.

**Impact:** Errors are invisible to assistive tech and automated assertions.

**Recommendation:** Use `Semantics(liveRegion: true)` or announce via `ScaffoldMessenger` with `aria-live` friendly wrapper.

---

### BUG-006 — Login submit enters loading state without recovery (invalid credentials)

**Severity:** Medium  
**Reproduction:** Enter fake email/password → tap Log in (release build).

**Observed:**
- `Log in` button disappears from semantics (loading spinner)
- No error message in tree
- Email/password fields remain filled
- User may be stuck without feedback (likely BUG-002 async failure)

---

### BUG-007 — Protected routes show auth UI without clear redirect messaging

**Severity:** Low  
**Routes:** `#/payment`, `#/provider-dashboard` (when not logged in)

**Observed:** URL hash may target a protected screen, but semantics tree shows the auth/login form with no explanation.

**Recommendation:** Add route guards that navigate explicitly to `#/auth` or show an inline “Please log in” message.

---

## Passed automated coverage (release build)

With `RELOOP_BASE_URL=http://localhost:8080` after `flutter build web --release`:

- Auth form visible (email, password, log in button)
- Admin login → admin dashboard
- Admin management & admin orders pages
- All hash routes render without blank screen: auth, consumer-nav, home, favorites, orders, map, profile, provider-dashboard, add-food, manage-listings, admin-dashboard, management, admin-orders, payment
- Consumer bottom-nav tabs (direct navigation)
- Provider pages (direct navigation)

---

## How to run tests

```powershell
cd C:\Users\hakim\Downloads\ReLoop.project\Reloop-final-project\reLoop

# Terminal 1 — serve release build (recommended)
flutter build web --release
cd build\web
npx http-server -p 8080 -c-1

# Terminal 2 — run tests
$env:RELOOP_BASE_URL='http://localhost:8080'
npm install
npx playwright test

# Optional: dev server regression (documents BUG-001)
$env:RELOOP_DEV_URL='http://localhost:57067'
npx playwright test tests/dev-server.spec.ts
```

---

## Test data used (fake only)

| Role | Email | Password |
|------|-------|----------|
| Admin (demo) | `greenscom@reloop.com` | `greenscom11` |
| Consumer E2E | `consumer.e2e.<timestamp>@fake.reloop.test` | `TestPass123!` |
| Provider E2E | `provider.e2e.<timestamp>@fake.reloop.test` | `TestPass123!` |

Payment card: `4111111111111111`, expiry `12/28`, CVV `123` (fake).

---

## Files added

```
tests/
  helpers/flutter.ts      # Flutter web helpers (a11y, waits, fake data)
  auth.spec.ts
  consumer.spec.ts
  provider.spec.ts
  admin.spec.ts
  payment-and-routes.spec.ts
  dev-server.spec.ts
  diagnose.mjs
  BUG_REPORT.md
playwright.config.ts
package.json
```
