// Plays the browser version with a made-up controller: a new game, walking, a window. ROOT, OUT.
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const ROOT = process.env.ROOT || '/home/user/hearthmoor/builds/web', OUT = process.env.OUT || '@WORK@/wp', T = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png' }, PAGE = 'https://minimick50.github.io/hearthmoor/';
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const c = await b.newContext({ viewport: { width: 1280, height: 800 }, screen: { width: 1280, height: 800 }, ignoreHTTPSErrors: true }); const p = await c.newPage(); const errs = [];
  await c.route(PAGE + '**', r => { const u = new URL(r.request().url()); const f = path.join(ROOT, u.pathname.replace('/hearthmoor/', '') || 'index.html'); if (!f.startsWith(ROOT) || !fs.existsSync(f)) return r.fulfill({ status: 404, body: '' }); r.fulfill({ body: fs.readFileSync(f), contentType: T[f.split('.').pop()] || 'application/octet-stream' }); });
  p.on('console', m => { if (/ERROR|error/i.test(m.text())) errs.push(m.text().slice(0, 300)); });
  await p.addInitScript(() => {
    const mk = () => ({ pressed: false, touched: false, value: 0 });
    window.__pad = { id: 'Xbox 360 Controller (XInput STANDARD GAMEPAD)', index: 0, connected: true, mapping: 'standard', timestamp: 0, axes: [0, 0, 0, 0], buttons: Array.from({ length: 17 }, mk) };
    navigator.getGamepads = () => window.__there ? [window.__pad, null, null, null] : [null, null, null, null];
  });
  await p.goto(PAGE); await p.waitForTimeout(+(process.env.LOAD || 17) * 1000);
  await p.evaluate(() => { window.__there = true; const e = new Event('gamepadconnected'); e.gamepad = window.__pad; window.dispatchEvent(e); });
  const hit = async (i, ms = 140) => { await p.evaluate(i => { __pad.buttons[i] = { pressed: true, touched: true, value: 1 }; __pad.timestamp++; }, i); await p.waitForTimeout(ms); await p.evaluate(i => { __pad.buttons[i] = { pressed: false, touched: false, value: 0 }; __pad.timestamp++; }, i); await p.waitForTimeout(260); };
  const stick = async (x, y, ms) => { await p.evaluate(a => { __pad.axes = [a[0], a[1], 0, 0]; __pad.timestamp++; }, [x, y]); await p.waitForTimeout(ms); await p.evaluate(() => { __pad.axes = [0, 0, 0, 0]; __pad.timestamp++; }); await p.waitForTimeout(400); };
  const snap = n => p.screenshot({ path: OUT + '/' + n + '.png' });
  await p.waitForTimeout(500); await hit(13); await snap('1title'); for (let i = 0; i < 12; i++) await hit(13); await hit(0); await p.waitForTimeout(3000); await snap('2game');
  await stick(0, -1, 3500); await snap('3walked'); await hit(3); await p.waitForTimeout(500); await snap('4satchel'); await hit(1); await hit(8); await p.waitForTimeout(900); await snap('5map');
  console.log('errors', errs.length); for (const e of [...new Set(errs)].slice(0, 5)) console.log('  ', e); await b.close(); process.exit(0);
})();
