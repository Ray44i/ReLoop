import { test, expect } from '@playwright/test';
import {
  attachConsoleCapture,
  assertNoWhiteScreen,
  enableFlutterAccessibility,
  waitForFlutterApp,
} from './helpers/flutter';

test.describe('Payment flow', () => {
  test('payment page route renders or redirects to auth when unauthenticated', async ({
    page,
  }) => {
    const consoleCapture = attachConsoleCapture(page);

    await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:8080'}/#/payment`);
    await page.waitForFunction(
      () => !!document.querySelector('flt-glass-pane') || !!document.querySelector('canvas'),
      undefined,
      { timeout: 60_000 },
    );
    await enableFlutterAccessibility(page);
    await page.waitForTimeout(2000);

    await assertNoWhiteScreen(page, consoleCapture, 'payment page');

    const onPayment = await page
      .getByText(/Payment|Pay|Card|Cash|Wallet/i)
      .first()
      .isVisible()
      .catch(() => false);
    const onAuth = await page
      .getByRole('button', { name: 'Log in', exact: true })
      .isVisible()
      .catch(() => false);

    if (!onPayment && onAuth) {
      test.info().annotations.push({
        type: 'bug',
        description:
          'BUG-007: Direct #/payment navigation shows auth screen without explaining missing order context.',
      });
    }

    expect(onPayment || onAuth).toBeTruthy();
  });
});

test.describe('Smoke — all major routes', () => {
  const routes = [
    { path: '/#/auth', label: 'Auth' },
    { path: '/#/consumer-nav', label: 'Consumer Nav' },
    { path: '/#/home', label: 'Home' },
    { path: '/#/favorites', label: 'Favorites' },
    { path: '/#/orders', label: 'Orders' },
    { path: '/#/map-view', label: 'Map' },
    { path: '/#/profile', label: 'Profile' },
    { path: '/#/provider-dashboard', label: 'Provider Dashboard' },
    { path: '/#/add-food', label: 'Add Food' },
    { path: '/#/manage-listings', label: 'Manage Listings' },
    { path: '/#/admin-dashboard', label: 'Admin Dashboard' },
    { path: '/#/management', label: 'Management' },
    { path: '/#/admin-orders', label: 'Admin Orders' },
    { path: '/#/payment', label: 'Payment' },
  ];

  for (const route of routes) {
    test(`route ${route.label} (${route.path}) renders without blank screen`, async ({
      page,
    }) => {
      const consoleCapture = attachConsoleCapture(page);

      await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:57067'}${route.path}`, {
        waitUntil: 'domcontentloaded',
      });

      try {
        await page.waitForFunction(
          () =>
            !!document.querySelector('flt-glass-pane') ||
            !!document.querySelector('canvas') ||
            document.querySelectorAll('flt-semantics').length > 0,
          undefined,
          { timeout: 120_000 },
        );
        await enableFlutterAccessibility(page);
      } catch {
        // Capture blank screen with console errors for bug report.
      }

      await page.waitForTimeout(1500);
      await assertNoWhiteScreen(page, consoleCapture, route.label);
    });
  }
});
