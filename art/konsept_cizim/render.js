// node render.js girdi.svg cikti.(png|jpg) [genislik=1920] [yukseklik=1080] [olcek=1] [kirpX kirpY kirpG kirpY]
const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const [, , svgYol, cikti, w = '1920', h = '1080', olcek = '1', cx, cy, cw, ch] = process.argv;
  const svg = fs.readFileSync(svgYol, 'utf8');
  const t = await chromium.launch();
  const s = await t.newPage({ viewport: { width: +w, height: +h }, deviceScaleFactor: +olcek });
  await s.setContent(`<!doctype html><html><body style="margin:0;background:#000">${svg}</body></html>`);
  await s.waitForTimeout(500);
  const jpg = cikti.toLowerCase().endsWith('.jpg');
  await s.screenshot({ path: cikti, type: jpg ? 'jpeg' : 'png', ...(jpg ? { quality: 93 } : {}), ...(cw ? { clip: { x: +cx, y: +cy, width: +cw, height: +ch } } : {}) });
  await t.close();
})();
