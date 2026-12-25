// Imitates browsers that can't do one of the two steps that people need. node bones.js KIND OUT : fine | nosub | nofeed | check
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/'; const K = process.argv[2], OUT = process.argv[3];
const BAD = { nosub: "const P = WebGL2RenderingContext.prototype, o = P.texSubImage2D; P.texSubImage2D = function (...a) { if (a[7] === 0x1406 && a[6] === 0x1908) return; return o.apply(this, a); };", nofeed: "const P = WebGL2RenderingContext.prototype; let on = false; const b = P.beginTransformFeedback, e = P.endTransformFeedback, d = ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced']; P.beginTransformFeedback = () => { on = true; }; P.endTransformFeedback = () => { on = false; }; for (const k of d) { const o = P[k]; P[k] = function (...a) { if (!on) o.apply(this, a); }; }" }[K] || '';
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await (await b.newContext({ viewport: { width: 1000, height: 640 }, ignoreHTTPSErrors: true })).newPage(); const L = [];
  p.on('console', m => { if (/error/i.test(m.text())) L.push(m.text().slice(0, 200)); }); p.on('pageerror', e => L.push('PAGE ' + String(e).slice(0, 200)));
  await p.context().route(PAGE + '**', r => { const n = new URL(r.request().url()).pathname.replace('/hearthmoor/', ''); const f = path.join(ROOT, n || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); r.fulfill({ status: 200, contentType: T[f.split('.').pop()] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  if (BAD) await p.addInitScript(`(() => { ${BAD} })();`);
  const t0 = Date.now(); await p.goto(PAGE + (K === 'check' ? '?check' : '')); const at = async n => { await p.waitForTimeout(Math.max(0, n * 1000 - (Date.now() - t0))); await p.screenshot({ path: `${OUT}_${String(n).padStart(3, '0')}.png` }); };
  await at(3); const says = await p.evaluate(() => [window.hearthmoorBones, window.hearthmoorCard]); const any = await p.$('text=Play anyway'); if (any) await any.click(); await at(26); if (K !== 'check') { await p.mouse.click(240, 479, { delay: 200 }); await at(40); }
  console.log(K, JSON.stringify(says), [...new Set(L)].slice(0, 4).join(' | ')); await b.close(); process.exit(0);
})();
