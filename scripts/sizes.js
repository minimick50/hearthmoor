// Opens the browser version the way small or late panes do. node sizes.js KIND OUT : narrow | sharp | nothing (0 by 0 at first) | hidden (display none at first) | tiny
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
const K = process.argv[2], OUT = process.argv[3]; const V = { narrow: [420, 760, 1], sharp: [420, 760, 2], nothing: [1000, 640, 1], hidden: [1000, 640, 1], tiny: [1000, 640, 1] }[K];
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await (await b.newContext({ viewport: { width: V[0], height: V[1] }, deviceScaleFactor: V[2], ignoreHTTPSErrors: true })).newPage(); const L = [];
  p.on('console', m => { if (/error/i.test(m.text())) L.push(m.text().slice(0, 200)); });
  const frame = { nothing: 'width:0;height:0', hidden: 'display:none;width:1000px;height:640px', tiny: 'width:60px;height:40px' }[K];
  await p.context().route(PAGE + '**', r => { const u = new URL(r.request().url()); const n = u.pathname.replace('/hearthmoor/', ''); if (n === 'pane') return r.fulfill({ status: 200, contentType: 'text/html', body: `<body style="margin:0"><iframe id=f style="border:0;${frame}" src="index.html"></iframe>` }); const f = path.join(ROOT, n || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); r.fulfill({ status: 200, contentType: T[f.split('.').pop()] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  const t0 = Date.now(); await p.goto(PAGE + (frame ? 'pane' : '')); const at = async n => { await p.waitForTimeout(Math.max(0, n * 1000 - (Date.now() - t0))); await p.screenshot({ path: `${OUT}_${String(n).padStart(3, '0')}.png` }); };
  if (frame) { await p.waitForTimeout(16000); await p.evaluate(() => { document.getElementById('f').style.cssText = 'border:0;width:1000px;height:640px'; }); }
  await at(32); if (frame) { await p.mouse.click(285, 199, { delay: 80 }); await p.keyboard.type('Pane', { delay: 50 }); await p.mouse.click(240, 479, { delay: 90 }); } await at(48);
  console.log(K, [...new Set(L)].slice(0, 5).join(' | ')); await b.close(); process.exit(0);
})();
