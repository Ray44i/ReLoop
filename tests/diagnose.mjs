import { chromium } from '@playwright/test';

async function diagnose() {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  const errors = [];
  const logs = [];

  page.on('console', (msg) => {
    const line = `[${msg.type()}] ${msg.text()}`;
    logs.push(line);
    if (msg.type() === 'error') errors.push(msg.text());
  });
  page.on('pageerror', (err) => errors.push(`PAGEERROR: ${err.message}`));

  console.log('Navigating to http://localhost:57067/#/auth ...');
  await page.goto('http://localhost:57067/#/auth', {
    waitUntil: 'domcontentloaded',
    timeout: 60000,
  });

  for (let i = 1; i <= 24; i++) {
    await page.waitForTimeout(5000);
    const state = await page.evaluate(() => ({
      url: location.href,
      title: document.title,
      glass: !!document.querySelector('flt-glass-pane'),
      canvas: !!document.querySelector('canvas'),
      semantics: document.querySelectorAll('flt-semantics').length,
      scripts: document.scripts.length,
      bodyText: (document.body?.innerText ?? '').slice(0, 200),
    }));
    console.log(`T+${i * 5}s`, JSON.stringify(state));
    if (state.glass || state.canvas || state.semantics > 0) break;
  }

  console.log('\n--- Console errors ---');
  console.log(errors.length ? errors.join('\n') : '(none captured)');
  console.log('\n--- Last 20 console lines ---');
  console.log(logs.slice(-20).join('\n'));

  await page.screenshot({ path: 'tests/diagnostics-blank-screen.png', fullPage: true });
  await browser.close();
}

diagnose().catch((e) => {
  console.error('Diagnose failed:', e);
  process.exit(1);
});
