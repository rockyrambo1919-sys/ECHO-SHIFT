const { chromium } = require('playwright');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve('dist');
const server = http.createServer((req, res) => {
  const pathname = new URL(req.url || '/', 'http://127.0.0.1').pathname;
  const target = pathname === '/' ? path.join(root, 'index.html') : path.resolve(root, '.' + pathname);
  if (!target.startsWith(root + path.sep)) { res.writeHead(403).end(); return; }
  fs.readFile(target, (err, data) => {
    if (err) { res.writeHead(404).end(); return; }
    const ext = path.extname(target).toLowerCase();
    const mime = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.json': 'application/json', '.glb': 'model/gltf-binary', '.gltf': 'model/gltf+json', '.webp': 'image/webp', '.png': 'image/png' };
    res.setHeader('Content-Type', mime[ext] || 'application/octet-stream');
    res.end(data);
  });
});

(async () => {
  await new Promise(resolve => server.listen(4173, '127.0.0.1', resolve));
  fs.mkdirSync('artifacts', { recursive: true });
  const browser = await chromium.launch({ headless: true, args: ['--no-sandbox'] });
  const context = await browser.newContext({
    viewport: { width: 720, height: 1280 },
    deviceScaleFactor: 1,
    isMobile: true,
    hasTouch: true,
    recordVideo: { dir: 'artifacts', size: { width: 720, height: 1280 } }
  });
  const page = await context.newPage();
  page.on('pageerror', error => console.error('PAGE_ERROR:', error.stack || error.message));
  page.on('console', message => { if (message.type() === 'error') console.error('BROWSER_ERROR:', message.text()); });
  page.on('requestfailed', request => console.error('REQUEST_FAILED:', request.url(), request.failure()?.errorText));
  const response = await page.goto('http://127.0.0.1:4173/', { waitUntil: 'domcontentloaded' });
  if (!response || !response.ok()) throw new Error('Game page did not load');
  await page.locator('#start').waitFor({ state: 'visible', timeout: 10000 });
  await page.waitForFunction(() => window.__ECHO_3D_READY === true, { timeout: 15000 });
  await page.screenshot({ path: 'artifacts/ECHO-SHIFT-3D-preview.png' });
  await page.evaluate(() => document.getElementById('start').click());
  await page.waitForFunction(() => document.getElementById('menu').classList.contains('hidden'), { timeout: 5000 });
  await page.waitForTimeout(1500);
  const moves = [
    ['ArrowLeft', 700], ['ArrowRight', 900], [' ', 1000],
    ['ArrowUp', 900], [' ', 1000], ['ArrowRight', 900],
    ['ArrowDown', 900], [' ', 1000], ['ArrowLeft', 900],
    ['ArrowUp', 900], [' ', 1000]
  ];
  for (const [key, delay] of moves) {
    await page.keyboard.press(key);
    await page.waitForTimeout(delay);
  }
  await page.waitForTimeout(1000);
  const video = page.video();
  if (!video) throw new Error('No gameplay recording was created');
  await page.close();
  await video.saveAs('artifacts/ECHO-SHIFT-gameplay.webm');
  await context.close();
  await browser.close();
  server.close();
  console.log('Created artifacts/ECHO-SHIFT-gameplay.webm');
})().catch(err => { console.error(err); server.close(); process.exit(1); });
