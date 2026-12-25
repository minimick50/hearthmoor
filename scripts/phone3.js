// phone3.js OUT : the browser version on a phone that lies on its side: start, a new game, a tap to walk, a drag to turn, a pinch, and a long press. Pictures in OUT.
const { chromium, devices } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', out = process.argv[2], T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const d = devices[process.env.PHONE || 'Pixel 7 landscape']; const c = await b.newContext({ ...d, deviceScaleFactor: 1, ignoreHTTPSErrors: true }); const p = await c.newPage(); const errs = [];
  await c.route(PAGE + '**', r => { const u = new URL(r.request().url()); const f = path.join(ROOT, u.pathname.replace('/hearthmoor/', '') || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); r.fulfill({ body: fs.readFileSync(f), contentType: T[f.split('.').pop()] || 'application/octet-stream' }); });
  p.on('console', m => { if (/ERROR|error/i.test(m.text())) errs.push(m.text().slice(0, 300)); });
  await p.goto(PAGE); const W = d.viewport.width, H = d.viewport.height; const cdp = await c.newCDPSession(p);
  const ev = (type, pts) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts.map(([x, y], i) => ({ x, y, id: i })) });
  const tap = async (x, y, ms = 70) => { await ev('touchStart', [[x, y]]); await p.waitForTimeout(ms); await ev('touchEnd', []); };
  const shot = n => p.screenshot({ path: out + '/' + n + '.png' });
  await p.waitForTimeout(+(process.env.LOAD || 25) * 1000); await shot('1_title');
  const S = JSON.parse(process.env.STEPS || '[]');
  for (const s of S) { if (s[0] == 'tap') await tap(s[1] * W, s[2] * H, s[3]); if (s[0] == 'type') await p.keyboard.type(s[1], { delay: 60 }); if (s[0] == 'wait') await p.waitForTimeout(s[1]); if (s[0] == 'shot') await shot(s[1]); if (s[0] == 'key') await p.keyboard.press(s[1]);
    if (s[0] == 'drag') { await ev('touchStart', [[s[1] * W, s[2] * H]]); for (let i = 1; i <= 12; i++) { await ev('touchMove', [[(s[1] + (s[3] - s[1]) * i / 12) * W, (s[2] + (s[4] - s[2]) * i / 12) * H]]); await p.waitForTimeout(40); } await ev('touchEnd', []); }
    if (s[0] == 'pinch') { const q = k => [[W * (.5 - k), H * .5], [W * (.5 + k), H * .5]]; await ev('touchStart', q(s[1])); for (let i = 1; i <= 12; i++) { await ev('touchMove', q(s[1] + (s[2] - s[1]) * i / 12)); await p.waitForTimeout(40); } await ev('touchEnd', []); } }
  console.log('size', W, H, 'errors', errs.length, [...new Set(errs)].slice(0, 3)); await b.close(); process.exit(0);
})();
