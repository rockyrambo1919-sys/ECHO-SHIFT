const { chromium } = require('playwright');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve('dist');
const server = http.createServer((req, res) => {
  const file = path.join(root, decodeURIComponent((req.url || '/').split('?')[0]));
  const target = file === root ? path.join(root, 'index.html') : file;
  if (!target.startsWith(root)) { res.writeHead(403).end(); return; }
  fs.readFile(target, (err, data) => {
    if (err) { res.writeHead(404).end(); return; }
    res.setHeader('Content-Type', target.endsWith('.html') ? 'text/html; charset=utf-8' : 'application/octet-stream');
    res.end(data);
  });
});
server.listen(4173, '127.0.0.1');

(async () => {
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
  await page.goto('http://127.0.0.1:4173', { waitUntil: 'networkidle' });
  await page.waitForTimeout(1200);
  await page.locator('#start').click();
  await page.waitForTimeout(1800);
  const moves = [
    ['ArrowLeft', 700], ['ArrowRight', 900], [' ', 1100],
    ['ArrowUp', 900], [' ', 1200], ['ArrowRight', 900],
    ['ArrowDown', 900], [' ', 1100], ['ArrowLeft', 900],
    ['ArrowUp', 900], [' ', 1100]
  ];
  for (const [key, delay] of moves) {
    await page.keyboard.press(key);
    await page.waitForTimeout(delay);
  }
  await page.waitForTimeout(1200);
  await context.close();
  await browser.close();
  server.close();
  const videos = fs.readdirSync('artifacts').filter(f => f.endsWith('.webm'));
  if (!videos.length) throw new Error('No gameplay recording was created');
  fs.renameSync(path.join('artifacts', videos[0]), 'artifacts/ECHO-SHIFT-gameplay.webm');
  console.log('Created artifacts/ECHO-SHIFT-gameplay.webm');
})().catch(err => { console.error(err); process.exit(1); });
