import { test, expect } from '@playwright/test';
import {
  attachConsoleCapture,
  assertNoWhiteScreen,
  enableFlutterAccessibility,
  waitForFlutterApp,
} from './helpers/flutter';

async function openProviderRoute(page: import('@playwright/test').Page, hash: string) {
  await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:8080'}/#${hash}`);
  await page.waitForFunction(
    () => !!document.querySelector('flt-glass-pane') || !!document.querySelector('canvas'),
    undefined,
    { timeout: 60_000 },
  );
  await enableFlutterAccessibility(page);
  await page.waitForTimeout(1500);
}

test.describe('Provider flows', () => {
  test('provider dashboard loads or redirects to auth', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openProviderRoute(page, '/provider-dashboard');

    const onDashboard = await page
      .getByText(/Dashboard|Provider|Listings|Earnings/i)
      .first()
      .isVisible()
      .catch(() => false);
    const onAuth = await page
      .getByRole('button', { name: 'Log in', exact: true })
      .isVisible()
      .catch(() => false);

    if (!onDashboard && onAuth) {
      test.info().annotations.push({
        type: 'note',
        description: 'Provider dashboard requires authentication; unauthenticated users see auth screen.',
      });
    }

    expect(onDashboard || onAuth).toBeTruthy();
    await assertNoWhiteScreen(page, consoleCapture, 'provider dashboard');
  });

  test('add food page loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openProviderRoute(page, '/add-food');
    await expect(page.getByText(/Add Food|Title|Category|Listing/i).first()).toBeVisible({
      timeout: 30_000,
    });
    await assertNoWhiteScreen(page, consoleCapture, 'add food page');
  });

  test('manage listings page loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openProviderRoute(page, '/manage-listings');
    await expect(page.getByText(/Listings|Manage|Food/i).first()).toBeVisible({
      timeout: 30_000,
    });
    await assertNoWhiteScreen(page, consoleCapture, 'manage listings');
  });
});
