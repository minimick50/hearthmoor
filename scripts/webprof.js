// Walks about in the browser version and says what makes it stop: long pictures, reads back from the graphics card, and programs being built. ROOT, NAME, SECS.
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-frame-rate-limit', '--disable-gpu-vsync'] });
  const c = await b.newContext({ viewport: { width: 1000, height: 640 }, ignoreHTTPSErrors: true }); const p = await c.newPage(); const errs = [];
  await c.route(PAGE + '**', r => { const u = new URL(r.request().url()); const f = path.join(ROOT, u.pathname.replace('/hearthmoor/', '') || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404 }); r.fulfill({ status: 200, contentType: T[f.split('.').pop()] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  p.on('console', m => { if (/ERROR|error/i.test(m.text())) errs.push(m.text().slice(0, 160)); });
  if (process.env.SLOW) await p.addInitScript(require('./slowgl.js')(+process.env.SLOW));
  await p.addInitScript(() => {
    window.__all = []; window.__gl = {}; const raf = window.requestAnimationFrame.bind(window);
    window.requestAnimationFrame = f => raf(t => { const g = window.__now = {}; const a = performance.now(); f(t); __all.push([performance.now() - a, g]); });
    const P = WebGL2RenderingContext.prototype; for (const k of ['getBufferSubData', 'readPixels', 'linkProgram', 'getProgramParameter', 'getShaderParameter', 'compileShader', 'texImage2D', 'clientWaitSync', 'bufferData']) { const o = P[k]; P[k] = function (...a) { const q = performance.now(); if (k === 'compileShader') (window.__src = window.__src || []).push(((this.getShaderSource(a[0]) || '').match(/#define (USE_|MODE_|DISABLE_|BASE_|ADDITIVE|LIGHT|RENDER_|UNSHADED|SHADOW|ENABLE|APPLY)[A-Z_0-9]*/g) || []).join(' ').replace(/#define /g, '') + ' ' + (this.getShaderSource(a[0]) || '').length); const r = o.apply(this, a); const d = performance.now() - q; const g = window.__now || (window.__now = {}); (g[k] = g[k] || [0, 0]); g[k][0]++; g[k][1] += d; return r; }; } });
  await p.goto(PAGE); await p.waitForTimeout(+(process.env.LOAD || 17) * 1000); await p.mouse.click(285, 199, { delay: 80 }); await p.keyboard.type('Speed', { delay: 50 }); await p.mouse.click(240, 479, { delay: 90 }); await p.waitForTimeout(4500);
  for (const k of ['Escape', 'Space', 'Space']) { await p.keyboard.press(k, { delay: 120 }); await p.waitForTimeout(800); }
  await p.setViewportSize({ width: 660, height: 400 }); await p.waitForTimeout(1500);
  if (process.env.SHOT) await p.screenshot({ path: process.env.SHOT });
  const cd = await c.newCDPSession(p); await cd.send('Profiler.enable'); await cd.send('Profiler.setSamplingInterval', { interval: 200 });
  await p.evaluate(() => { window.__all = []; }); await cd.send('Profiler.start'); await p.waitForTimeout(+(process.env.SECS || 25) * 1000); const { profile } = await cd.send('Profiler.stop');
  const n = await p.evaluate(() => __all.length), busy = await p.evaluate(() => __all.reduce((a, x) => a + x[0], 0));
  const self = {}, by = {}, dt = profile.timeDeltas; const node = {}; for (const q of profile.nodes) node[q.id] = q; const par = {}; for (const q of profile.nodes) for (const k of q.children || []) par[k] = q.id;
  let total = 0; profile.samples.forEach((id, i) => { const f = node[id].callFrame.functionName || '(anon)'; if (f === '(idle)' || f === '(program)') return; const d = dt[i] / 1000; total += d; self[f] = (self[f] || 0) + d; const seen = new Set(); for (let k = id; k; k = par[k]) { const g = node[k].callFrame.functionName; if (!seen.has(g)) { seen.add(g); by[g] = (by[g] || 0) + d; } } });
  const short = f => f.replace(/\(.*/, '').replace(/std::__2::|unsigned |const/g, '').slice(0, 90);
  console.log(n + ' pictures, busy ' + (busy / n).toFixed(2) + ' ms each'); console.log('BY ITSELF'); for (const [f, v] of Object.entries(self).sort((a, b) => b[1] - a[1]).slice(0, +(process.env.TOP || 45))) console.log('  ' + (v / n).toFixed(3) + '  ' + short(f));
  console.log('WITH ALL THAT IT CALLS'); for (const [f, v] of Object.entries(by).sort((a, b) => b[1] - a[1]).slice(0, +(process.env.TOP || 60))) console.log('  ' + (v / n).toFixed(3) + '  ' + short(f));
  await b.close(); process.exit(0);
})();
