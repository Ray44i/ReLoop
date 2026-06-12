import { chromium } from '@playwright/test';

async function diagnoseLong() {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  const errors = [];
  const logs = [];
  const failedRequests = [];

  page.on('console', (msg) => {
    const line = `[${msg.type()}] ${msg.text()}`;
    logs.push(line);
    if (msg.type() === 'error') errors.push(msg.text());
  });
  page.on('pageerror', (err) => errors.push(`PAGEERROR: ${err.message}\n${err.stack ?? ''}`));
  page.on('requestfailed', (req) => {
    failedRequests.push(`${req.method()} ${req.url()} -> ${req.failure()?.errorText}`);
  });
  page.on('response', (resp) => {
    if (resp.status() >= 400) {
      failedRequests.push(`${resp.status()} ${resp.url()}`);
    }
  });

  await page.goto('http://localhost:57067/#/auth', {
    waitUntil: 'networkidle',
    timeout: 300000,
  }).catch(() => {});

  for (let i = 1; i <= 36; i++) {
    await page.waitForTimeout(5000);
    const state = await page.evaluate(() => ({
      url: location.href,
      glass: !!document.querySelector('flt-glass-pane'),
      canvas: !!document.querySelector('canvas'),
      semantics: document.querySelectorAll('flt-semantics').length,
      scripts: document.scripts.length,
      dartDefined: typeof globalThis.dart !== 'undefined',
      flutterDefined: typeof globalThis._flutter !== 'undefined',
      loaderState: globalThis._flutter?.loader?.loadEntrypoint ? 'loader-present' : 'no-loader',
    }));
    console.log(`T+${i * 5}s`, JSON.stringify(state));
    if (state.glass || state.canvas || state.semantics > 0) break;
  }

  console.log('\n--- Failed requests ---');
  console.log(failedRequests.length ? failedRequests.slice(0, 20).join('\n') : '(none)');
  console.log('\n--- Console errors ---');
  console.log(errors.length ? errors.join('\n\n') : '(none)');
  console.log('\n--- All error/warning logs ---');
  console.log(logs.filter((l) => /error|exception|fail|unsupported/i.test(l)).join('\n') || '(none)');

  await browser.close();
}

diagnoseLong().catch(console.error);
