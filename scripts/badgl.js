const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
const KIND = process.argv[2], OUT = process.argv[3];
const NEVER = `(() => { const P = WebGL2RenderingContext.prototype, ge = P.getExtension, gp = P.getProgramParameter; P.getExtension = function (n) { return n === 'KHR_parallel_shader_compile' ? { COMPLETION_STATUS_KHR: 0x91B1 } : ge.call(this, n); }; const gs = P.getSupportedExtensions; P.getSupportedExtensions = function () { return gs.call(this).concat(['KHR_parallel_shader_compile']); }; P.getProgramParameter = function (p, w) { return w === 0x91B1 ? false : gp.call(this, p, w); }; })();`;
const NONE = `(() => { const P = WebGL2RenderingContext.prototype, ge = P.getExtension; P.getExtension = function (n) { return n === 'KHR_parallel_shader_compile' ? null : ge.call(this, n); }; const gs = P.getSupportedExtensions; P.getSupportedExtensions = function () { return gs.call(this).filter(x => x !== 'KHR_parallel_shader_compile'); }; })();`;
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await (await b.newContext({ viewport: { width: 1000, height: 640 }, ignoreHTTPSErrors: true })).newPage(); const L = [];
  p.on('console', m => { if (/error/i.test(m.text())) L.push(m.text().slice(0, 200)); });
  await p.context().route(PAGE + '**', r => { const u = new URL(r.request().url()); const f = path.join(ROOT, u.pathname.replace('/hearthmoor/', '') || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); const e = f.split('.').pop(); r.fulfill({ status: 200, contentType: T[e] || 'application/octet-stream', body: fs.readFileSync(f) }); });
  await p.addInitScript(KIND === 'never' ? NEVER : KIND === 'none' ? NONE : require('./slowgl.js')(+KIND));
  await p.addInitScript(() => { window.__f = 0; const raf = requestAnimationFrame.bind(window); const t = () => { __f++; raf(t); }; raf(t); });
  const t0 = Date.now(); await p.goto(PAGE); const at = async n => { await p.waitForTimeout(Math.max(0, n * 1000 - (Date.now() - t0))); await p.screenshot({ path: `${OUT}_${String(n).padStart(3, '0')}.png` }); console.log(KIND, n + 's', JSON.stringify(await p.evaluate(() => [String(window.hearthmoorWaiting), window.__built, __f, !!document.getElementById("load")]))); };
  await at(20); await p.mouse.click(285, 199, { delay: 80 }); await p.keyboard.type('Bad', { delay: 50 }); await p.mouse.click(240, 479, { delay: 90 }); await at(28); await at(40); await at(58);
  console.log(KIND, [...new Set(L)].slice(0, 5).join(' | ')); await b.close(); process.exit(0);
})();
