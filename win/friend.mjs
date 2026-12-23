/* the friend who has no program: opens the link in Chrome on another machine and answers in chess */
import { chromium } from 'playwright-core'; import fs from 'node:fs'; import http from 'node:http'; const nap = t => new Promise(r => setTimeout(r, t));
const CODE = [...String(process.env.GITHUB_RUN_NUMBER || 1).padStart(3, '0')].map(d => 'abcdefghjk'[+d]).join('').slice(-3) + 'x' + 'mnpqrstuvw'[+(process.env.GITHUB_RUN_ATTEMPT || 1) % 10];
http.createServer((q, a) => { a.writeHead(200, { 'content-type': 'text/html' }); a.end(fs.readFileSync('page.html')); }).listen(8099);
const b = await chromium.launch({ channel: 'chrome', headless: true, args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] }), p = await b.newPage({ viewport: { width: 900, height: 560 } }); p.on('pageerror', e => console.log('PAGEERROR', e.message)); p.on('console', m => { if (m.type() === 'error') console.log(m.text().slice(0, 200)); });
await p.addInitScript(() => { localStorage.setItem('bg.name', '"صاحب"'); }); await p.goto('http://localhost:8099/#' + CODE); let met = 0, n = 0; const t0 = Date.now();
while (Date.now() - t0 < 16 * 60000) {
  await nap(1200); const s = await p.evaluate(() => ({ lobby: !document.getElementById('lobby').hidden, who: [...document.querySelectorAll('#teams li,#chairs .chair:not(.plus)')].map(e => e.innerText.replace(/\s+/g, ' ')).join(' | '), chess: document.getElementById('ch').innerText.replace(/\s+/g, ' '), on: document.getElementById('cpN').classList.contains('on') && !document.getElementById('ch').hidden })); const has = /محمد/.test(s.who + s.chess); if (has && !met) { met = Date.now(); console.log('met after', Math.round((met - t0) / 1000), 's'); }
  if (met) console.log(JSON.stringify(s)); if (s.on && n < 2) { n++; for (const k of ['Escape', 'ArrowUp', 'ArrowDown', 'Enter', 'ArrowUp', 'ArrowUp', 'Enter']) { await p.keyboard.press(k); await nap(80); } } if (met && (Date.now() - met > 90000 || !has)) break;
}
console.log(met ? 'done, moves made ' + n : 'nobody came'); await b.close(); process.exit(met ? 0 : 1);
