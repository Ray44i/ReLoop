import { test, expect } from '@playwright/test';
import { attachConsoleCapture, assertNoWhiteScreen } from './helpers/flutter';

/**
 * Validates the user's dev server (flutter run -d chrome).
 * DDC debug mode loads 900+ scripts and often never renders in headless automation.
 */
test.describe('Dev server smoke (port 57067)', () => {
  test('documents dev-mode bootstrap behavior', async ({ page }) => {
    test.setTimeout(180_000);

    const consoleCapture = attachConsoleCapture(page);
    const devUrl = process.env.RELOOP_DEV_URL ?? 'http://localhost:57067';

    await page.goto(`${devUrl}/#/auth`, { waitUntil: 'domcontentloaded' });

    let rendered = false;
    for (let i = 0; i < 24; i++) {
      await page.waitForTimeout(5000);
      rendered = await page.evaluate(
        () =>
          !!document.querySelector('flt-glass-pane') ||
          !!document.querySelector('canvas') ||
          document.querySelectorAll('flt-semantics').length > 0,
      );
      if (rendered) break;
    }

    if (!rendered) {
      test.info().annotations.push({
        type: 'bug',
        description:
          'Dev server (#/auth) did not render Flutter UI within 120s. DDC loaded ~950 scripts but no canvas/glass pane. Use release build for E2E.',
      });
    }

    await assertNoWhiteScreen(page, consoleCapture, 'dev server bootstrap');
    expect(rendered).toBeTruthy();
  });
});
