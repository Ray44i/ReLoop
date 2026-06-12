import { test, expect } from '@playwright/test';
import {
  attachConsoleCapture,
  assertNoWhiteScreen,
  clickFlutterText,
  enableFlutterAccessibility,
  waitForFlutterApp,
} from './helpers/flutter';

async function openConsumerTab(page: import('@playwright/test').Page, tab: string) {
  await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:8080'}/#/consumer-nav`);
  await page.waitForFunction(
    () => !!document.querySelector('flt-glass-pane') || !!document.querySelector('canvas'),
    undefined,
    { timeout: 60_000 },
  );
  await enableFlutterAccessibility(page);
  await clickFlutterText(page, tab);
}

test.describe('Consumer flows', () => {
  test('browse home tab', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openConsumerTab(page, 'Home');
    await expect(page.getByText('Home').first()).toBeVisible();
    await assertNoWhiteScreen(page, consoleCapture, 'consumer home');
  });

  test('favorites tab loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openConsumerTab(page, 'Favorites');
    await expect(page.getByText('Favorites').first()).toBeVisible();
    await assertNoWhiteScreen(page, consoleCapture, 'favorites');
  });

  test('orders tab loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openConsumerTab(page, 'Orders');
    await expect(page.getByText('Orders').first()).toBeVisible();
    await assertNoWhiteScreen(page, consoleCapture, 'orders');
  });

  test('map tab loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openConsumerTab(page, 'Map');
    await page.waitForTimeout(2000);
    await assertNoWhiteScreen(page, consoleCapture, 'map');
  });

  test('profile tab loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await openConsumerTab(page, 'Profile');
    await page.waitForTimeout(1500);
    await assertNoWhiteScreen(page, consoleCapture, 'profile');
  });
});
