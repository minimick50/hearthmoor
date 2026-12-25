// Walks about in the browser version and says what makes it stop: long pictures, reads back from the graphics card, and programs being built. ROOT, NAME, SECS.
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-frame-rate-limit', '--disable-gpu-vsync'] });
  const c = await b.newContext({ viewport: { width: 1000, height: 640 }, ignoreHTTPSErrors: true }); const p = await c.newPage(); const errs = [];
  await c.route(PAGE + '**', r => { const u = new URL(r.request().url()); const f = path.join(ROOT, u.pathname.replace('/hearthmoor/', '') || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404 }); r.fulfill({ status: 200, contentType: T[f.split('.').pop()] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  p.on('console', m => { if (/ERROR|error/i.test(m.text())) errs.push(m.text().slice(0, 400)); });
  if (process.env.SLOW) await p.addInitScript(require('./slowgl.js')(+process.env.SLOW));
  await p.addInitScript(() => {
    window.__grow = []; const gr = WebAssembly.Memory.prototype.grow; WebAssembly.Memory.prototype.grow = function (n) { const q = performance.now(); const r = gr.call(this, n); __grow.push([Math.round(q - (window.__t0 || q)), n * 64, Math.round((performance.now() - q) * 10) / 10, Math.round(this.buffer.byteLength / 1048576)]); return r; };
    window.__all = []; window.__gl = {}; const raf = window.requestAnimationFrame.bind(window);
    window.requestAnimationFrame = f => raf(t => { const g = window.__now = {}; const a = performance.now(); f(t); __all.push([performance.now() - a, g, Math.round(a - (window.__t0 || a))]); });
    const P = WebGL2RenderingContext.prototype; for (const k of ['getBufferSubData', 'readPixels', 'linkProgram', 'getProgramParameter', 'getShaderParameter', 'compileShader', 'texImage2D', 'clientWaitSync', 'bufferData']) { const o = P[k]; P[k] = function (...a) { const q = performance.now(); if (k === 'compileShader') (window.__src = window.__src || []).push(((this.getShaderSource(a[0]) || '').match(/#define (USE_|MODE_|DISABLE_|BASE_|ADDITIVE|LIGHT|RENDER_|UNSHADED|SHADOW|ENABLE|APPLY)[A-Z_0-9]*/g) || []).join(' ').replace(/#define /g, '') + ' ' + (this.getShaderSource(a[0]) || '').length + ' ' + ((this.getShaderSource(a[0]) || '').match(/m_[a-z_0-9]+;/g) || []).slice(0,8).join(' ')); const r = o.apply(this, a); const d = performance.now() - q; const g = window.__now || (window.__now = {}); (g[k] = g[k] || [0, 0]); g[k][0]++; g[k][1] += d; return r; }; } });
  await p.goto(PAGE); await p.waitForTimeout(+(process.env.LOAD || 17) * 1000); await p.mouse.click(285, 199, { delay: 80 }); await p.keyboard.type('Speed', { delay: 50 }); await p.mouse.click(240, 479, { delay: 90 }); await p.waitForTimeout(4500);
  for (const k of ['Escape', 'Space', 'Space']) { await p.keyboard.press(k, { delay: 120 }); await p.waitForTimeout(800); }
  await p.setViewportSize({ width: 660, height: 400 }); await p.waitForTimeout(1500);
  if (process.env.SHOT) await p.screenshot({ path: process.env.SHOT });
  await p.evaluate(() => { window.__all = []; window.__t0 = performance.now(); window.__src = []; window.__w0 = window.__waited || 0; });
  // Click up the screen, over and over: the character sets off that way and new country keeps coming into view.
  const secs = +(process.env.SECS || 45), end = Date.now() + secs * 1000; let i = 0; const spots = (process.env.WAY || '330,70').split(';').map(s => s.split(',').map(Number));
  while (Date.now() < end) { const s = spots[Math.floor(i++ / 4) % spots.length]; await p.mouse.click(s[0] + (i % 3) * 14, s[1], { delay: 60 }); await p.waitForTimeout(1300); }
  const r = await p.evaluate(() => { const a = __all.map(x => x[0]).sort((x, y) => x - y), q = f => a[Math.min(a.length - 1, Math.floor(a.length * f))]; const g = {}; for (const x of __all) for (const k in x[1]) { g[k] = g[k] || [0, 0, 0]; g[k][0] += x[1][k][0]; g[k][1] += x[1][k][1]; g[k][2] = Math.max(g[k][2], x[1][k][1]); }
    return { n: a.length, mid: q(.5), p90: q(.9), p99: q(.99), worst: a[a.length - 1], over16: a.filter(x => x > 16).length, over33: a.filter(x => x > 33).length, over60: a.filter(x => x > 60).length, gl: g, bad: __all.filter(x => x[0] > 30).sort((x, y) => y[0] - x[0]).slice(0, 12).map(x => Math.round(x[0]) + ' at ' + x[2] + ' ms: ' + Object.entries(x[1]).filter(e => e[1][1] > 2).map(e => e[0] + ' x' + e[1][0] + ' ' + e[1][1].toFixed(0)).join(' ')) }; });
  if (process.env.SHOT) await p.screenshot({ path: process.env.SHOT.replace('.png', '2.png') });
  console.log(process.env.NAME || 'new', Object.entries(r).filter(([k]) => k !== 'gl' && k !== 'bad').map(([k, v]) => k + ' ' + (+v).toFixed(1)).join('  '), 'errors', errs.length, 'built', await p.evaluate(() => (window.__src || []).length / 2), 'stood still', await p.evaluate(() => Math.round((window.__waited || 0) - (window.__w0 || 0))), 'ms');
  console.log('   ', Object.entries(r.gl).map(([k, v]) => k + ' x' + v[0] + ' ' + v[1].toFixed(0) + 'ms (most ' + v[2].toFixed(0) + ')').join(', ')); for (const l of r.bad) console.log('    ', l);
  console.log('grow', JSON.stringify(await p.evaluate(() => window.__grow)));
  const src = await p.evaluate(() => window.__src || []); for (const l of src) console.log('     built:', l);
  for (const e of [...new Set(errs)]) console.log('     error:', e);
  await b.close(); process.exit(0);
})();
