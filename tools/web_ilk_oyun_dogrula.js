// tools/web_ilk_oyun_dogrula.js URL ONEK [dil] : 27. tur (ikinci yarisi) GERCEK TARAYICI dogrulamasi (tek dosyalik web-DEV derlemesi, Chromium / SwiftShader, 960x540).
// Yazilimsal GL yavas oldugu icin oyun zamani gercek zamandan yavas akar: sahneleri sabit beklemeyle degil, DEVAM'a iki kez basarak (ilk basis yazi
// daktilosunu bitirir, ikincisi sonraki sahneye gecer) ve bol beklemeyle yurur.
//  AKIS 1: baslik -> BASLA -> prolog sahne 1..5 (4. sahne icra kagidi) -> prolog sonu -> 1. gun karti
//  AKIS 2 (yeni sayfa): BASLA -> ATLA -> DUKKANI AC -> ogretici 1. adim (ust serit karartili mi) -> gelistirici paneli GUN +1 / GUN BIT -> dukkan + DERS (3 adim)
const { chromium } = require('playwright');
(async () => {
  const [url, onek, dil = 'tr'] = process.argv.slice(2);
  const tr = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--no-sandbox', '--autoplay-policy=no-user-gesture-required'] });
  const log = [];
  const ac = async () => {
    const b = await tr.newContext({ viewport: { width: 960, height: 540 }, locale: dil + '-' + dil.toUpperCase() });
    const s = await b.newPage();
    s.on('console', m => log.push(`[${m.type()}] ${m.text()}`));
    s.on('pageerror', e => log.push(`[pageerror] ${e.message}`));
    await s.goto(url + (url.includes('?') ? '&' : '?') + 'dil=' + dil, { waitUntil: 'load' });
    await s.waitForTimeout(14000);
    return s;
  };
  const araclar = (s) => ({
    tikla: async (x, y, bekle = 1200) => { await s.mouse.move(x, y); await s.mouse.down(); await s.waitForTimeout(80); await s.mouse.up(); await s.waitForTimeout(bekle); },
    shot: async (ad) => { await s.screenshot({ path: `${onek}-${ad}.png` }); },
  });

  // ---------------- AKIS 1: prolog
  let s = await ac();
  let { tikla, shot } = araclar(s);
  await s.mouse.move(480, 300); await s.waitForTimeout(500);
  await shot('a0-baslik');
  await tikla(480, 330, 4000);                      // BASLA -> prolog 1
  for (let sahne = 1; sahne <= 4; sahne++) {
    await s.mouse.move(480, 300); await s.waitForTimeout(2500);
    if (sahne === 4) break;
    await tikla(895, 510, 1200);                    // 1. basis: yazi daktilosu biter
    await tikla(895, 510, 2500);                    // 2. basis: sonraki sahne
  }
  await s.waitForTimeout(9000);                     // 4. sahne: damga + metin tamamlansin
  await shot('a2-prolog4-icra-kagidi');
  await tikla(895, 510, 1200); await tikla(895, 510, 2500);   // -> 5. sahne
  await s.mouse.move(480, 300); await s.waitForTimeout(9000);
  await shot('a3-prolog5');
  await tikla(895, 510, 4500);                      // DUKKANI AC (prolog sonu) -> 1. gun karti
  await s.mouse.move(700, 200); await s.waitForTimeout(2500);
  await shot('a4-gun1-karti');
  await s.context().close();

  // ---------------- AKIS 2: ogretici + dukkan dersi
  s = await ac();
  ({ tikla, shot } = araclar(s));
  await tikla(480, 330, 4000);                      // BASLA
  await tikla(111, 511, 4000);                      // ATLA (prolog) -> 1. gun karti
  await s.mouse.move(700, 200); await s.waitForTimeout(2500);
  await shot('a5-gun1-karti-atla');
  await tikla(480, 302, 5000);                      // DUKKANI AC -> oyun + ogretici 1. adim
  await s.mouse.move(480, 300); await s.waitForTimeout(3500);
  await shot('b0-ogretici1');
  await s.keyboard.press('KeyT'); await s.waitForTimeout(1500);
  await tikla(748, 68, 3000);                       // GUN +1 (ogretici gunu atlar)
  await tikla(860, 68, 5500);                       // GUN BIT
  await s.keyboard.press('KeyT'); await s.waitForTimeout(1500);
  await shot('b1-gun-sonu');
  await tikla(480, 421, 4500);                      // DUKKANA GIT
  await s.mouse.move(700, 200); await s.waitForTimeout(2500);
  await shot('c1-ders1');
  // dugme konumu: panel genisligi dile gore (shop_draw.f_dersPanelGenisligi); 1. adim altta (panel y 178), 2.-3. adim ustte (panel y 30)
  const PW = { tr: 221, en: 206, de: 249, fr: 247, es: 227, pt: 218 }[dil] || 221;
  const pxx = Math.floor((480 - PW) / 2 + 0.5);
  const bx = (pxx + PW - 34) * 2;                   // dugme merkezi (HD px)
  await tikla(bx, (178 + 66 - 21 + 7.5) * 2, 2000); // DEVAM (1. adim)
  await s.mouse.move(700, 400); await s.waitForTimeout(1500);
  await shot('c2-ders2');
  await tikla(bx, (30 + 66 - 21 + 7.5) * 2, 2000);  // DEVAM (2. adim)
  await s.mouse.move(700, 400); await s.waitForTimeout(1500);
  await shot('c3-ders3');
  await tikla(bx, (30 + 66 - 21 + 7.5) * 2, 3000);  // AL (3. adim; DEPO hediye)
  await s.mouse.move(700, 400); await s.waitForTimeout(1500);
  await shot('c4-ders-sonrasi');
  console.log('KONSOL', log.length, log.filter(x => /pageerror|error|invalid|cannot/i.test(x) && !/GPU stall|swiftshader|WebGL/i.test(x)).slice(0, 8).join(' | ').slice(0, 600));
  await tr.close();
})().catch(e => { console.error('HATA', e); process.exit(1); });
