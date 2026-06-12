import { test, expect } from '@playwright/test';
import {
  attachConsoleCapture,
  assertNoWhiteScreen,
  clickFlutterText,
  FAKE,
  loginUser,
  waitForFlutterApp,
} from './helpers/flutter';

test.describe('Admin flows', () => {
  test.beforeEach(async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);
    await waitForFlutterApp(page);
    await loginUser(page, FAKE.admin.email, FAKE.admin.password);
    await page.waitForTimeout(2000);
    await assertNoWhiteScreen(page, consoleCapture, 'admin dashboard');
  });

  test('admin dashboard loads with stats', async ({ page }) => {
    await expect(
      page.getByText(/Admin|Dashboard|Users|Orders|Management/i).first(),
    ).toBeVisible({ timeout: 30_000 });
  });

  test('management page loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);

    const managementLink = page
      .getByText(/Management|Manage Users|User Management/i)
      .first();

    if (await managementLink.isVisible().catch(() => false)) {
      await managementLink.click();
      await page.waitForTimeout(1500);
      await assertNoWhiteScreen(page, consoleCapture, 'management page');
    } else {
      await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:57067'}/#/management`);
      await page.waitForTimeout(2000);
      await assertNoWhiteScreen(page, consoleCapture, 'management direct route');
    }
  });

  test('admin orders page loads', async ({ page }) => {
    const consoleCapture = attachConsoleCapture(page);

    const ordersLink = page.getByText(/Orders|All Orders/i).first();
    if (await ordersLink.isVisible().catch(() => false)) {
      await ordersLink.click();
      await page.waitForTimeout(1500);
    } else {
      await page.goto(`${process.env.RELOOP_BASE_URL ?? 'http://localhost:57067'}/#/admin-orders`);
      await page.waitForTimeout(2000);
    }

    await assertNoWhiteScreen(page, consoleCapture, 'admin orders');
    await expect(page.getByText(/Orders/i).first()).toBeVisible({ timeout: 15_000 });
  });
});
