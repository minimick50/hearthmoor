// Browsers that blur the clock, or have odd ones. node clock.js KIND OUT : 100 | 1000 (steps in ms) | back (jumps backwards now and then) | still (stops for 5 s) | huge (starts in the billions) | zero (nothing between pictures, every other one)
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
const K = process.argv[2], OUT = process.argv[3];
const how = { back: 't - (Math.floor(t / 700) % 3 === 0 ? 400 : 0)', still: 't > 14000 && t < 19000 ? 14000 : t', huge: 't + 4e12' }[K] || `Math.floor(t / ${+K}) * ${+K}`;
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await (await b.newContext({ viewport: { width: 1000, height: 640 }, ignoreHTTPSErrors: true })).newPage(); const L = [];
  p.on('console', m => { if (/error|nan/i.test(m.text())) L.push(m.text().slice(0, 200)); });
  await p.context().route(PAGE + '**', r => { const u = new URL(r.request().url()); const n = u.pathname.replace('/hearthmoor/', ''); const f = path.join(ROOT, n || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); r.fulfill({ status: 200, contentType: T[f.split('.').pop()] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  await p.addInitScript(`(() => { const o = performance.now.bind(performance); performance.now = () => { const t = o(); return ${how}; }; })();`);
  const t0 = Date.now(); await p.goto(PAGE); const at = async n => { await p.waitForTimeout(Math.max(0, n * 1000 - (Date.now() - t0))); await p.screenshot({ path: `${OUT}_${String(n).padStart(3, '0')}.png` }); };
  await at(24); await p.mouse.click(285, 199, { delay: 150 }); await p.keyboard.type('Clock', { delay: 120 }); await p.mouse.click(240, 479, { delay: 250 }); await at(40);
  for (const k of ['Escape', 'Space', 'Space', 'Escape']) { await p.keyboard.press(k, { delay: 250 }); await p.waitForTimeout(900); } await at(50);
  console.log(K, [...new Set(L)].slice(0, 5).join(' | ')); await b.close(); process.exit(0);
})();
