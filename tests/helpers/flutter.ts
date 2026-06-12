import { ConsoleMessage, Page, expect } from '@playwright/test';

export const BASE_URL =
  process.env.RELOOP_BASE_URL ?? 'http://localhost:57067';

export const FAKE = {
  consumer: {
    name: 'Test Consumer',
    email: `consumer.e2e.${Date.now()}@fake.reloop.test`,
    password: 'TestPass123!',
  },
  provider: {
    name: 'Test Provider',
    email: `provider.e2e.${Date.now()}@fake.reloop.test`,
    password: 'TestPass123!',
  },
  admin: {
    email: 'greenscom@reloop.com',
    password: 'greenscom11',
  },
  food: {
    title: 'E2E Sourdough Bundle',
    description: 'Fresh bakery surplus for automated testing only.',
    originalPrice: '25.00',
    discountedPrice: '10.00',
    quantity: '3',
  },
  payment: {
    cardHolder: 'FAKE TEST USER',
    cardNumber: '4111111111111111',
    expiry: '12/28',
    cvv: '123',
  },
};

export type ConsoleCapture = {
  errors: string[];
  warnings: string[];
  all: string[];
};

export function attachConsoleCapture(page: Page): ConsoleCapture {
  const capture: ConsoleCapture = { errors: [], warnings: [], all: [] };

  page.on('console', (msg: ConsoleMessage) => {
    const text = msg.text();
    capture.all.push(`[${msg.type()}] ${text}`);
    if (msg.type() === 'error') capture.errors.push(text);
    if (msg.type() === 'warning') capture.warnings.push(text);
  });

  page.on('pageerror', (error) => {
    capture.errors.push(`PAGE ERROR: ${error.message}`);
    capture.all.push(`[pageerror] ${error.message}`);
  });

  return capture;
}

export async function waitForFlutterApp(
  page: Page,
  options: { timeoutMs?: number } = {},
): Promise<void> {
  const timeoutMs = options.timeoutMs ?? 120_000;

  await page.goto(`${BASE_URL}/#/auth`, {
    waitUntil: 'domcontentloaded',
    timeout: timeoutMs,
  });

  await page.waitForFunction(
    () => {
      const glass = document.querySelector('flt-glass-pane');
      const canvas = document.querySelector('canvas');
      const semantics = document.querySelectorAll('flt-semantics').length;
      return !!(glass || canvas) || semantics > 0;
    },
    undefined,
    { timeout: timeoutMs },
  );

  await enableFlutterAccessibility(page);
  await page.waitForTimeout(1500);
}

/** Flutter web hides semantics until the accessibility button is activated. */
export async function enableFlutterAccessibility(page: Page): Promise<void> {
  const placeholder = page.locator(
    'flt-semantics-placeholder[aria-label="Enable accessibility"]',
  );

  if (await placeholder.count()) {
    await placeholder.evaluate((el) => (el as HTMLElement).click());
    await page.waitForTimeout(800);
  }

  await page
    .waitForFunction(
      () =>
        document.querySelectorAll(
          'flt-semantics,[role="textbox"],input,[aria-label="Email"]',
        ).length > 0,
      undefined,
      { timeout: 30_000 },
    )
    .catch(() => {
      // Some builds may already expose semantics without the button.
    });
}

export async function assertNoWhiteScreen(
  page: Page,
  consoleCapture: ConsoleCapture,
  context: string,
): Promise<void> {
  const diagnostics = await page.evaluate(() => {
    const glass = document.querySelector('flt-glass-pane');
    const canvas = document.querySelector('canvas');
    const semantics = document.querySelectorAll('flt-semantics').length;
    const bodyText = (document.body?.innerText ?? '').trim();
    return {
      hasGlass: !!glass,
      hasCanvas: !!canvas,
      semanticsCount: semantics,
      bodyTextLength: bodyText.length,
      url: location.href,
    };
  });

  const blank =
    !diagnostics.hasGlass &&
    !diagnostics.hasCanvas &&
    diagnostics.semanticsCount === 0;

  if (blank) {
    const errorSummary =
      consoleCapture.errors.slice(0, 5).join('\n') || 'No console errors captured';
    throw new Error(
      `[${context}] Blank screen detected at ${diagnostics.url}.\nConsole errors:\n${errorSummary}`,
    );
  }
}

export async function clickFlutterText(
  page: Page,
  text: string | RegExp,
): Promise<void> {
  const asString = typeof text === 'string' ? text : undefined;
  const button = page.getByRole('button', {
    name: text,
    exact: asString ? false : undefined,
  });

  if (await button.count()) {
    await button.first().click({ force: true });
  } else {
    const semantic = page.locator('flt-semantics[role="button"]').filter({ hasText: text }).first();
    await expect(semantic).toBeVisible({ timeout: 30_000 });
    await semantic.click({ force: true });
  }

  await page.waitForTimeout(800);
}

export async function fillFlutterInputByLabel(
  page: Page,
  label: string | RegExp,
  value: string,
): Promise<void> {
  const input = page.getByRole('textbox', { name: label }).first();
  await expect(input).toBeVisible({ timeout: 30_000 });
  await input.click({ force: true });
  await input.fill(value);
  await page.waitForTimeout(400);
}

export async function switchToRegisterMode(page: Page): Promise<void> {
  const toggle = page.getByRole('button', {
    name: "Don't have an account? Register here!",
  });
  await expect(toggle).toBeVisible({ timeout: 15_000 });
  await toggle.evaluate((el) => (el as HTMLElement).click());
  await page.waitForTimeout(1200);

  const onRegister = await page
    .getByText('Create your ReLoop account.')
    .isVisible()
    .catch(() => false);

  if (!onRegister) {
    await toggle.click({ force: true });
    await page.waitForTimeout(1200);
  }

  await expect(page.getByText('Sign up')).toBeVisible({ timeout: 15_000 });
}

export async function registerUser(
  page: Page,
  role: 'consumer' | 'provider',
  user = role === 'consumer' ? FAKE.consumer : FAKE.provider,
): Promise<void> {
  await switchToRegisterMode(page);
  await fillFlutterInputByLabel(page, 'Name', user.name);
  await fillFlutterInputByLabel(page, 'Email', user.email);
  await fillFlutterInputByLabel(page, 'Password', user.password);
  await clickFlutterText(page, role === 'consumer' ? 'Consumer' : 'Provider');
  await clickFlutterText(page, /^Sign up$/);
  await page.waitForTimeout(1500);
}

export async function loginUser(
  page: Page,
  email: string,
  password: string,
): Promise<void> {
  await fillFlutterInputByLabel(page, 'Email', email);
  await fillFlutterInputByLabel(page, 'Password', password);
  await clickFlutterText(page, /^Log in$/);
  await page.waitForTimeout(2000);
}
