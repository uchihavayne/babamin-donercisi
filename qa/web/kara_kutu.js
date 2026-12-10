#!/usr/bin/env node
// Kara kutu denetimi: yayın HTML'ini gerçek Chromium'da, oyuncu gibi (fare / dokunma / klavye) dener.
// Oyunun iç API'lerine DOKUNMAZ; yalnız sayfanın dışarıdan görünen davranışına bakar. Geliştirici testlerinden bağımsızdır.
//
// Kullanım:  node qa/web/kara_kutu.js <html dosyası | http(s) adresi> [çıktı klasörü] [--hizli] [--dosya]
//   --hizli   kısa mod (2 dil, kısa bellek denemesi); kapıda varsayılan değil
//   --dosya   file:// ile aç (varsayılan: yalnız 127.0.0.1'e bağlı küçük bir yerel sunucu)
//   --sadece K-AG,K-KONSOL   yalnız adı bu öneklerle başlayan kontroller (K-ACILIS her zaman koşar)
// Gereken: Node + Playwright + Chromium  (NODE_PATH=$(npm root -g) gerekebilir)
// Çıktı: <klasör>/kara_kutu.json, kara_kutu.md, ekranlar/*.png.  Çıkış kodu: 1 = en az bir ENGEL, 0 = yok.
//
// Koordinatlar oyunun mantıksal 960x540 alanındadır (BASLA / DEVAM ET, ATLA, DÜKKANI AÇ düğmeleri). BASLA / DEVAM ET için (826, 312): 29. turda başlık ekranı
// resimli sahneye geçti (ana düğmeler sağdaki su kolonunda: BASLA y 296-360, DEVAM ET y 264-328); 312 hem kayıtsız hem kayıtlı düzende ana düğmeye denk gelir.
// Sayfa ?acilis=0 ile açılır (AION açılış ekranı atlanır; her girdi zaten atlatır ama ilk 0,3 sn yok sayılır). Düzen değişirse akış kontrolü
// düşer ve denetçi koordinatları yeniden çıkarır; bu bilinçli bir kırılganlıktır (kara kutu = dışarıdan bakış).
'use strict';
const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('playwright');

const args = process.argv.slice(2);
const HIZLI = args.includes('--hizli');
const DOSYA = args.includes('--dosya');
const SADECE = (() => { const i = args.indexOf('--sadece'); return i >= 0 && args[i + 1] ? args[i + 1].split(',') : null; })();   // ör. --sadece K-AG,K-KONSOL (K-ACILIS her zaman koşar)
const konumsal = args.filter((a, i) => !a.startsWith('--') && !(i > 0 && args[i - 1] === '--sadece'));
const girdi = konumsal[0];
const cikti = konumsal[1] || path.join('qa', 'raporlar', 'son');
if (!girdi) {
  console.error('Kullanım: node qa/web/kara_kutu.js <html|url> [çıktı klasörü] [--hizli] [--dosya]');
  process.exit(2);
}
const ekranKlasoru = path.join(cikti, 'ekranlar');
fs.mkdirSync(ekranKlasoru, { recursive: true });

// ------------------------------------------------------------------ kayıt tutma
const bulgular = [];
const kontroller = [];
const olcumler = {};
let bulguNo = 0;
function bulgu(ciddiyet, kategori, baslik, ayrinti = '', kanit = '') {
  bulgular.push({ kimlik: 'K' + String(++bulguNo).padStart(3, '0'), ciddiyet, kategori, baslik, ayrinti: String(ayrinti).slice(0, 700), kanit });
  console.log(`  [${ciddiyet}] ${baslik}${ayrinti ? ' — ' + String(ayrinti).slice(0, 160) : ''}`);
}
async function kontrol(ad, kategori, fn) {
  if (SADECE && !ad.startsWith('K-ACILIS') && !SADECE.some((p) => ad.startsWith(p))) return;
  const t0 = Date.now();
  const onceki = bulgular.length;
  console.log(`> ${ad}`);
  try {
    await fn();
  } catch (e) {
    bulgu('ENGEL', kategori, `Kontrol tamamlanamadı: ${ad}`, (e && e.stack) || e);
  }
  const yeni = bulgular.slice(onceki);
  kontroller.push({ ad, kategori, sure_s: +((Date.now() - t0) / 1000).toFixed(1), bulgu_sayisi: yeni.length, gecti: !yeni.some((b) => b.ciddiyet === 'ENGEL' || b.ciddiyet === 'YÜKSEK') });
}
const bekle = (ms) => new Promise((r) => setTimeout(r, ms));

// ------------------------------------------------------------------ yerel sunucu (yalnız 127.0.0.1)
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.json': 'application/json', '.css': 'text/css', '.svg': 'image/svg+xml', '.txt': 'text/plain; charset=utf-8', '.webmanifest': 'application/manifest+json' };
function sunucuBaslat(klasor) {
  return new Promise((coz) => {
    const sunucu = http.createServer((istek, yanit) => {
      let yol = decodeURIComponent(istek.url.split('?')[0]);
      if (yol.endsWith('/')) yol += 'index.html';
      const tam = path.join(klasor, path.normalize(yol).replace(/^(\.\.[/\\])+/, ''));
      if (!tam.startsWith(klasor) || !fs.existsSync(tam) || !fs.statSync(tam).isFile()) {
        yanit.writeHead(404, { 'Cache-Control': 'no-store' });
        return yanit.end('yok');
      }
      yanit.writeHead(200, { 'Content-Type': MIME[path.extname(tam)] || 'application/octet-stream', 'Cache-Control': 'no-store', 'Content-Length': fs.statSync(tam).size });
      fs.createReadStream(tam).pipe(yanit);
    });
    sunucu.listen(0, '127.0.0.1', () => coz({ sunucu, port: sunucu.address().port }));
  });
}

// ------------------------------------------------------------------ yardımcılar
const TARAYICI_ARGS = ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--no-sandbox'];
// Bilinen, oyunla ilgisiz yazılım-GL gürültüsü (yalnız bu kalıplar elenir; gerisi bulgudur)
const GURULTU = [/GPU stall/i, /Automatic fallback to software WebGL/i, /GL Driver Message/i, /favicon\.ico/i, /Download the React DevTools/i];

function oyunNoktasi(vw, vh, gx, gy) {
  const ow = Math.min(vw, (vh * 16) / 9);
  const oh = (ow * 9) / 16;
  return [(vw - ow) / 2 + (gx * ow) / 960, (vh - oh) / 2 + (gy * oh) / 540];
}

async function sayfaAc(baglam, adres, etiket) {
  const sayfa = await baglam.newPage();
  const g = { etiket, konsol: [], hata: [], istek: [], basarisiz: [], diyalog: [], acilis_s: null, durum: 'zaman_asimi' };
  sayfa.on('console', (m) => g.konsol.push({ tip: m.type(), metin: m.text().slice(0, 300), url: (m.location() || {}).url || '' }));
  sayfa.on('pageerror', (e) => g.hata.push(String(e && e.message).slice(0, 300)));
  sayfa.on('request', (r) => g.istek.push(r.url().slice(0, 160)));
  sayfa.on('websocket', (w) => g.istek.push(w.url().slice(0, 160)));   // WebSocket el sıkışması 'request' olayında görünmez; ws:// / wss:// adresi izinli http kaynağıyla başlamadığı için K-AG'de dış istek sayılır (bağımsız denetçi C-14)
  sayfa.on('requestfailed', (r) => g.basarisiz.push(`${r.url().slice(0, 120)} ${(r.failure() || {}).errorText}`));
  sayfa.on('dialog', async (d) => { g.diyalog.push(d.type() + ': ' + d.message().slice(0, 80)); try { await d.dismiss(); } catch (e) { /* kapandı */ } });
  await sayfa.addInitScript(() => {
    const O = window.AudioContext || window.webkitAudioContext;
    window.__ctxs = [];
    if (O) {
      window.AudioContext = function (...x) { const c = new O(...x); window.__ctxs.push(c); return c; };
      window.AudioContext.prototype = O.prototype;
    }
    // oyunun WebAssembly belleğini (yığın) dışarıdan izlemek için: dışa aktarılan Memory nesnelerini yakala
    window.__wmem = [];
    for (const ad of ['instantiate', 'instantiateStreaming']) {
      const o = WebAssembly[ad];
      if (!o) continue;
      WebAssembly[ad] = function (...a) {
        return o.apply(this, a).then((r) => {
          const inst = r && r.instance ? r.instance : r;
          if (inst && inst.exports) for (const k in inst.exports) if (inst.exports[k] instanceof WebAssembly.Memory) window.__wmem.push(inst.exports[k]);
          return r;
        });
      };
    }
  });
  const t0 = Date.now();
  await sayfa.goto(adres, { waitUntil: 'load', timeout: 90000 });
  const bitis = Date.now() + 120000;
  while (Date.now() < bitis) {
    const d = await sayfa.evaluate(() => {
      const e = document.getElementById('durum');
      if (!e) return 'acildi';
      if (e.classList.contains('hata')) return 'hata:' + ((document.getElementById('bildirim') || {}).textContent || '');
      return 'bekliyor';
    });
    if (d !== 'bekliyor') { g.durum = d; break; }
    await bekle(400);
  }
  g.acilis_s = +((Date.now() - t0) / 1000).toFixed(1);
  return { sayfa, g };
}

function konsolTemiz(g) {
  return g.konsol.filter((m) => !GURULTU.some((k) => k.test(m.metin) || k.test(m.url)));
}

async function tikla(sayfa, x, y, bekleMs = 1500) {
  await sayfa.mouse.move(x, y);
  await sayfa.mouse.down();
  await bekle(80);
  await sayfa.mouse.up();
  await bekle(bekleMs);
}

async function ekran(sayfa, ad) {
  const yol = path.join(ekranKlasoru, ad + '.png');
  const buf = await sayfa.screenshot({ path: yol });
  return buf;
}

// piksel analizi: bağımsız boş bir sayfada (oyun sayfasına dokunmadan) çözülür
let analizSayfasi = null;
async function istatistik(buf) {
  return analizSayfasi.evaluate(async (b64) => {
    const img = new Image();
    img.src = 'data:image/png;base64,' + b64;
    await img.decode();
    const c = document.createElement('canvas');
    c.width = img.width; c.height = img.height;
    const x = c.getContext('2d', { willReadFrequently: true });
    x.drawImage(img, 0, 0);
    const d = x.getImageData(0, 0, c.width, c.height).data;
    const w = c.width, h = c.height;
    const lum = (i) => 0.2126 * d[i] + 0.7152 * d[i + 1] + 0.0722 * d[i + 2];
    const renkler = new Set();
    let top = 0, n = 0;
    for (let i = 0; i < d.length; i += 16) { renkler.add(((d[i] >> 3) << 10) | ((d[i + 1] >> 3) << 5) | (d[i + 2] >> 3)); top += lum(i); n++; }
    const sutunKoyu = (sx) => { let k = 0, m = 0; for (let y = 0; y < h; y += 6) { m++; if (lum((y * w + sx) * 4) < 24) k++; } return k / m > 0.985; };
    const satirKoyu = (sy) => { let k = 0, m = 0; for (let xx = 0; xx < w; xx += 6) { m++; if (lum((sy * w + xx) * 4) < 24) k++; } return k / m > 0.985; };
    let sol = 0; while (sol < w && sutunKoyu(sol)) sol++;
    let sag = 0; while (sag < w - sol && sutunKoyu(w - 1 - sag)) sag++;
    let ust = 0; while (ust < h && satirKoyu(ust)) ust++;
    let alt = 0; while (alt < h - ust && satirKoyu(h - 1 - alt)) alt++;
    return { w, h, renk: renkler.size, ort_parlaklik: +(top / n).toFixed(1), sol: sol / w, sag: sag / w, ust: ust / h, alt: alt / h, kullanilan: (1 - (sol + sag) / w) * (1 - (ust + alt) / h) };
  }, buf.toString('base64'));
}
async function fark(a, b, bolge = null) {   // bolge: [x0, y0, x1, y1] görüntü kesri (0-1); verilmezse tüm görüntü
  return analizSayfasi.evaluate(async ([pa, pb, bol]) => {
    const yukle = async (b64) => {
      const img = new Image(); img.src = 'data:image/png;base64,' + b64; await img.decode();
      const c = document.createElement('canvas'); c.width = img.width; c.height = img.height;
      const x = c.getContext('2d', { willReadFrequently: true }); x.drawImage(img, 0, 0);
      return x.getImageData(0, 0, c.width, c.height);
    };
    const A = await yukle(pa), B = await yukle(pb);
    if (A.width !== B.width || A.height !== B.height) return 1;
    let f = 0, n = 0;
    if (bol) {
      const x0 = Math.floor(bol[0] * A.width), y0 = Math.floor(bol[1] * A.height), x1 = Math.ceil(bol[2] * A.width), y1 = Math.ceil(bol[3] * A.height);
      for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
        const i = (y * A.width + x) * 4; n++;
        if (Math.abs(A.data[i] - B.data[i]) > 24 || Math.abs(A.data[i + 1] - B.data[i + 1]) > 24 || Math.abs(A.data[i + 2] - B.data[i + 2]) > 24) f++;
      }
      return n ? f / n : 0;
    }
    for (let i = 0; i < A.data.length; i += 8) {
      n++;
      if (Math.abs(A.data[i] - B.data[i]) > 24 || Math.abs(A.data[i + 1] - B.data[i + 1]) > 24 || Math.abs(A.data[i + 2] - B.data[i + 2]) > 24) f++;
    }
    return f / n;
  }, [a.toString('base64'), b.toString('base64'), bolge]);
}

async function wasmMb(sayfa) {
  try { return await sayfa.evaluate(() => (window.__wmem || []).reduce((t, m) => Math.max(t, m.buffer.byteLength), 0) / 1048576); } catch (e) { return null; }
}

async function sureciRss(tarayici) {
  try {
    const cdp = await tarayici.newBrowserCDPSession();
    const bilgi = await cdp.send('SystemInfo.getProcessInfo');
    await cdp.detach();
    let toplam = 0;
    for (const p of bilgi.processInfo) {
      const tip = String(p.type).toLowerCase();
      if (tip !== 'renderer' && tip !== 'gpu') continue;
      try {
        const m = fs.readFileSync(`/proc/${p.id}/status`, 'utf8').match(/VmRSS:\s+(\d+) kB/);
        if (m) toplam += +m[1] / 1024;
      } catch (e) { /* süreç kapanmış olabilir */ }
    }
    return Math.round(toplam);
  } catch (e) {
    return null;
  }
}

function rastgele(tohum) {
  let a = tohum >>> 0;
  return () => { a = (a + 0x6d2b79f5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}

// IndexedDB (Godot'un kullanıcı klasörü) yardımcıları
async function idbAnahtarlar(sayfa) {
  return sayfa.evaluate(async () => {
    const sonuc = {};
    const adlar = indexedDB.databases ? (await indexedDB.databases()).map((d) => d.name) : ['/userfs'];
    for (const ad of adlar) {
      sonuc[ad] = await new Promise((coz) => {
        const r = indexedDB.open(ad);
        r.onerror = () => coz(null);
        r.onsuccess = () => {
          const db = r.result;
          const depolar = Array.from(db.objectStoreNames);
          if (!depolar.length) { db.close(); return coz([]); }
          const tx = db.transaction(depolar[0], 'readonly');
          const q = tx.objectStore(depolar[0]).getAllKeys();
          q.onsuccess = () => { db.close(); coz(q.result.map(String)); };
          q.onerror = () => { db.close(); coz(null); };
        };
      });
    }
    return sonuc;
  });
}
async function idbOku(sayfa, db, anahtar) {
  return sayfa.evaluate(([dbAd, k]) => new Promise((coz) => {
    const r = indexedDB.open(dbAd);
    r.onerror = () => coz(null);
    r.onsuccess = () => {
      const d = r.result; const ad = d.objectStoreNames[0];
      const q = d.transaction(ad, 'readonly').objectStore(ad).get(k);
      q.onsuccess = () => { d.close(); const v = q.result; coz(v && v.contents ? Array.from(new Uint8Array(v.contents.buffer ? v.contents.buffer : v.contents)) : null); };
      q.onerror = () => { d.close(); coz(null); };
    };
  }), [db, anahtar]);
}
async function idbYaz(sayfa, db, anahtar, baytlar) {
  return sayfa.evaluate(([dbAd, k, b]) => new Promise((coz) => {
    const r = indexedDB.open(dbAd);
    r.onerror = () => coz(false);
    r.onsuccess = () => {
      const d = r.result; const ad = d.objectStoreNames[0];
      const tx = d.transaction(ad, 'readwrite'); const st = tx.objectStore(ad);
      const q = st.get(k);
      q.onsuccess = () => {
        const eski = q.result || { mode: 33206 };
        st.put({ timestamp: new Date(), mode: eski.mode, contents: new Uint8Array(b) }, k);
      };
      tx.oncomplete = () => { d.close(); coz(true); };
      tx.onerror = () => { d.close(); coz(false); };
    };
  }), [db, anahtar, baytlar]);
}

// ------------------------------------------------------------------ ana akış
(async () => {
  const baslangic = Date.now();
  let sunucu = null;
  let adres;
  if (/^https?:|^file:/.test(girdi)) adres = girdi;
  else if (DOSYA) adres = 'file://' + path.resolve(girdi);
  else {
    const klasor = path.dirname(path.resolve(girdi));
    const s = await sunucuBaslat(klasor);
    sunucu = s.sunucu;
    adres = `http://127.0.0.1:${s.port}/${path.basename(girdi)}`;
  }
  if (!/[?&]acilis=/.test(adres)) adres += (adres.includes('?') ? '&' : '?') + 'acilis=0';   // 29. tur: AION açılışı bu denetimde atlanır (tıklamalar doğrudan BASLA'ya ulaşsın)
  const izinliOrijin = (() => { try { return new URL(adres).origin; } catch (e) { return ''; } })();
  const dilli = (dil) => adres + (adres.includes('?') ? '&' : '?') + 'dil=' + dil;
  console.log('Kara kutu denetimi:', adres, HIZLI ? '(hızlı)' : '(tam)');

  const tarayici = await chromium.launch({ args: TARAYICI_ARGS });
  olcumler.tarayici = tarayici.version();
  const analizBaglami = await tarayici.newContext();
  analizSayfasi = await analizBaglami.newPage();
  await analizSayfasi.goto('about:blank');

  const ana = await tarayici.newContext({ viewport: { width: 960, height: 540 }, locale: 'tr-TR' });
  const tumGunlukler = [];
  let acik = null;

  // -------- K-ACILIS
  await kontrol('K-ACILIS soğuk açılış (960x540)', 'C1', async () => {
    acik = await sayfaAc(ana, adres, 'ana');
    tumGunlukler.push(acik.g);
    olcumler.acilis_s = acik.g.acilis_s;
    if (acik.g.durum !== 'acildi') {
      bulgu('ENGEL', 'C1', 'Oyun açılmadı', `durum=${acik.g.durum}, süre=${acik.g.acilis_s} sn`);
      return;
    }
    if (acik.g.acilis_s > 60) bulgu('YÜKSEK', 'C8', `Açılış çok yavaş: ${acik.g.acilis_s} sn`, 'Yazılım GL ortamında ölçüldü; gerçek cihazda daha hızlı olabilir ama 60 sn üstü kabul edilemez.');
    else if (acik.g.acilis_s > 30) bulgu('ORTA', 'C8', `Açılış yavaş: ${acik.g.acilis_s} sn`, 'Yazılım GL ortamı; gerçek cihazda ölç.');
    await bekle(3000);
    const buf = await ekran(acik.sayfa, '01-ana-menu');
    const s = await istatistik(buf);
    olcumler.menu = s;
    if (s.renk < 40 || s.ort_parlaklik < 6 || s.ort_parlaklik > 245) bulgu('ENGEL', 'C1', 'Açılıştan sonra ekran boş / tek renk görünüyor', JSON.stringify(s), '01-ana-menu.png');
  });
  if (!acik || acik.g.durum !== 'acildi') {
    return bitir(tarayici, sunucu, baslangic);
  }
  const sf = acik.sayfa;

  // -------- K-KABUK
  await kontrol('K-KABUK sayfa kabuğu (meta, dokunma, bağlam menüsü)', 'C12', async () => {
    const k = await sf.evaluate(() => {
      const cv = document.querySelector('canvas');
      const olay = new MouseEvent('contextmenu', { bubbles: true, cancelable: true, clientX: 50, clientY: 50 });
      if (cv) cv.dispatchEvent(olay);
      const vp = document.querySelector('meta[name=viewport]');
      return {
        baslik: document.title, dil: document.documentElement.lang,
        viewport: vp ? vp.content : null,
        favicon: !!document.querySelector('link[rel~="icon"]'),
        temaRengi: !!document.querySelector('meta[name=theme-color]'),
        touchAction: getComputedStyle(document.body).touchAction,
        userSelect: getComputedStyle(document.body).userSelect,
        baglamMenusuEngellendi: olay.defaultPrevented,
        canvasVar: !!cv,
        guvenliBaglam: window.isSecureContext,
      };
    });
    olcumler.kabuk = k;
    if (!k.canvasVar) bulgu('ENGEL', 'C1', 'Sayfada canvas yok');
    if (!k.baslik || /^godot/i.test(k.baslik)) bulgu('ORTA', 'C12', 'Sayfa başlığı yok ya da Godot varsayılanı', k.baslik);
    if (!k.viewport || !/width=device-width/.test(k.viewport)) bulgu('YÜKSEK', 'C11', 'viewport meta etiketi yok / width=device-width değil', k.viewport);
    if (k.viewport && !/user-scalable=no|maximum-scale=1/.test(k.viewport) && k.touchAction !== 'none') bulgu('ORTA', 'C3', 'Çift dokunuşla yakınlaştırma engellenmemiş (touch-action ya da viewport)', k.viewport);
    if (k.touchAction !== 'none') bulgu('ORTA', 'C3', 'body touch-action: none değil; oyun sırasında sayfa kayabilir / yakınlaşabilir', k.touchAction);
    if (k.userSelect !== 'none') bulgu('DÜŞÜK', 'C3', 'Metin seçimi kapalı değil; sürüklerken yazılar seçilebilir', k.userSelect);
    if (!k.baglamMenusuEngellendi) bulgu('YÜKSEK', 'C3', 'Sağ tık tarayıcı menüsünü açıyor (canvas contextmenu engellemiyor)');
    if (!k.favicon) bulgu('DÜŞÜK', 'C12', 'Sayfa simgesi (favicon) bağlantısı yok', 'Tek dosya derlemesinde kaybolmuş olabilir; mağaza / itch sayfası kendi simgesini kullanır.');
    if (!k.temaRengi) bulgu('DÜŞÜK', 'C12', 'theme-color yok');
    if (!k.guvenliBaglam) bulgu('YÜKSEK', 'C7', 'Sayfa güvenli bağlamda değil; ses motoru çalışmayabilir', adres);
  });

  // -------- K-AKIS
  let sonOyunKaresi = null;
  await kontrol('K-AKIS BASLA → prolog → DÜKKANI AÇ → oynama → duraklat', 'C2', async () => {
    const S0 = await ekran(sf, '02-akis-0-menu');
    await tikla(sf, 826, 312, 3000);
    const S1 = await ekran(sf, '02-akis-1-basla-sonrasi');
    const f1 = await fark(S0, S1);
    if (f1 < 0.02) bulgu('YÜKSEK', 'C2', 'BASLA tıklanınca ekran değişmedi', `fark=${(f1 * 100).toFixed(2)}%`, '02-akis-1-basla-sonrasi.png');
    await tikla(sf, 111, 511, 3000);
    const S2 = await ekran(sf, '02-akis-2-prolog-atla');
    await tikla(sf, 480, 302, 3500);
    const S3 = await ekran(sf, '02-akis-3-dukkan-acildi');
    const f23 = await fark(S2, S3);
    if (f23 < 0.02) bulgu('YÜKSEK', 'C2', 'Prolog atlanınca / DÜKKANI AÇ sonrası ekran değişmedi', `fark=${(f23 * 100).toFixed(2)}%`, '02-akis-3-dukkan-acildi.png');
    await bekle(6000);
    const S4 = await ekran(sf, '02-akis-4-oyun');
    sonOyunKaresi = S4;
    const f34 = await fark(S3, S4);
    olcumler.oyun_canlilik_farki = +f34.toFixed(4);
    if (f34 < 0.003) bulgu('YÜKSEK', 'C2', '6 sn boyunca oyun ekranı hiç değişmedi (donmuş ya da animasyonsuz)', `fark=${(f34 * 100).toFixed(3)}%`, '02-akis-4-oyun.png');
    // duraklat
    await sf.keyboard.press('KeyP');
    await bekle(1200);
    const P1 = await ekran(sf, '02-akis-5-duraklatildi');
    await bekle(3000);
    const P2 = await ekran(sf, '02-akis-6-duraklatildi-3sn');
    const fPause = await fark(S4, P1);
    const fFreeze = await fark(P1, P2);
    olcumler.duraklat = { acilis_farki: +fPause.toFixed(4), donma_farki: +fFreeze.toFixed(4) };
    if (fPause < 0.003) bulgu('YÜKSEK', 'C2', 'P tuşu duraklatmayı açmadı (ekran değişmedi)', '', '02-akis-5-duraklatildi.png');
    if (fFreeze > 0.02) bulgu('ORTA', 'C2', 'Duraklatılmışken ekran 3 sn içinde belirgin değişiyor', `fark=${(fFreeze * 100).toFixed(2)}%`, '02-akis-6-duraklatildi-3sn.png');
    await sf.keyboard.press('KeyP');
    await bekle(1500);
    const P3 = await ekran(sf, '02-akis-7-surdu');
    const fResume = await fark(P2, P3);
    if (fResume < 0.003) bulgu('YÜKSEK', 'C2', 'Duraklatma P ile kapanmadı', '', '02-akis-7-surdu.png');
    // ses bağlamı: ilk tıklamadan sonra çalışıyor mu
    const ses = await sf.evaluate(() => (window.__ctxs || []).map((c) => c.state));
    olcumler.ses_baglamlari = ses;
    if (ses.length && !ses.includes('running')) bulgu('YÜKSEK', 'C7', 'Kullanıcı etkileşiminden sonra bile ses bağlamı çalışmıyor', JSON.stringify(ses));
    if (!ses.length) bulgu('ORTA', 'C7', 'AudioContext hiç oluşturulmamış (ses sistemi kapalı olabilir)');
  });

  // -------- K-COZUNURLUK
  await kontrol('K-COZUNURLUK görünüm boyutları matrisi', 'C11', async () => {
    const matris = [
      ['telefon-yatay-iphone-se', 667, 375], ['telefon-yatay-iphone14', 844, 390], ['telefon-yatay-android', 915, 412],
      ['telefon-yatay-notch', 932, 430], ['tablet-4-3', 1024, 768], ['tablet-ipad-pro', 1366, 1024], ['laptop-16-10', 1280, 800],
      ['masaustu-fhd', 1920, 1080], ['ultrageniş-21-9', 2560, 1080], ['en-kucuk-pencere', 480, 270], ['kare', 800, 800],
    ];
    olcumler.cozunurluk = {};
    for (const [ad, w, h] of matris) {
      await sf.setViewportSize({ width: w, height: h });
      await bekle(1800);
      const buf = await ekran(sf, '04-boyut-' + ad);
      const s = await istatistik(buf);
      const sayfaBilgi = await sf.evaluate(() => {
        const cv = document.querySelector('canvas');
        const r = cv ? cv.getBoundingClientRect() : null;
        return { tasmaX: document.documentElement.scrollWidth > window.innerWidth + 1, tasmaY: document.documentElement.scrollHeight > window.innerHeight + 1, canvas: r ? [Math.round(r.width), Math.round(r.height)] : null };
      });
      olcumler.cozunurluk[ad] = { w, h, kullanilan: +s.kullanilan.toFixed(2), renk: s.renk, tasmaX: sayfaBilgi.tasmaX, tasmaY: sayfaBilgi.tasmaY, canvas: sayfaBilgi.canvas };
      if (s.renk < 40 || s.ort_parlaklik < 6) bulgu('ENGEL', 'C11', `${ad} (${w}x${h}) boyutunda ekran boş`, JSON.stringify(s), '04-boyut-' + ad + '.png');
      if (sayfaBilgi.tasmaX || sayfaBilgi.tasmaY) bulgu('YÜKSEK', 'C11', `${ad} (${w}x${h}) boyutunda sayfa kaydırma çubuğu / taşma var`, JSON.stringify(sayfaBilgi), '04-boyut-' + ad + '.png');
      if (!sayfaBilgi.canvas || sayfaBilgi.canvas[0] < w * 0.97 || sayfaBilgi.canvas[1] < h * 0.97) bulgu('ORTA', 'C11', `${ad} (${w}x${h}) canvas görünüm alanını doldurmuyor`, JSON.stringify(sayfaBilgi.canvas), '04-boyut-' + ad + '.png');
      olcumler.cozunurluk[ad].beklenen_alan = +((Math.min(w, (h * 16) / 9) * ((Math.min(w, (h * 16) / 9) * 9) / 16)) / (w * h)).toFixed(2);
    }
    await sf.setViewportSize({ width: 960, height: 540 });
    await bekle(1000);
    // hızlı yeniden boyutlandırma fırtınası
    const onceHata = acik.g.hata.length;
    for (let i = 0; i < 14; i++) { await sf.setViewportSize({ width: 500 + ((i * 137) % 900), height: 300 + ((i * 89) % 500) }); await bekle(120); }
    await sf.setViewportSize({ width: 960, height: 540 });
    await bekle(1500);
    if (acik.g.hata.length > onceHata) bulgu('ENGEL', 'C1', 'Hızlı yeniden boyutlandırma sayfa hatası üretti', acik.g.hata.slice(onceHata).join(' | '));
  });

  // -------- K-YASAM
  await kontrol('K-YASAM sekme gizleme / dondurma / geri dönme', 'C1', async () => {
    const onceHata = acik.g.hata.length;
    const c0 = await ekran(sf, '05-yasam-once-a');
    await bekle(1800);
    const c1 = await ekran(sf, '05-yasam-once-b');
    if ((await fark(c0, c1)) < 0.003) { bulgu('DÜŞÜK', 'C1', 'Yaşam döngüsü denemesi atlandı: ön koşul sağlanmadı (oyun dünyası zaten durağan: modal / ekran açık olabilir)', '', '05-yasam-once-b.png'); return; }
    const ikinci = await ana.newPage();
    await ikinci.goto('about:blank');
    await ikinci.bringToFront();
    await bekle(4000);
    await sf.bringToFront();
    await bekle(1500);
    const cdp = await ana.newCDPSession(sf);
    let dondurmaDenendi = true;
    try {
      await cdp.send('Page.setWebLifecycleState', { state: 'frozen' });
      await bekle(2500);
      await cdp.send('Page.setWebLifecycleState', { state: 'active' });
    } catch (e) { dondurmaDenendi = false; }
    await bekle(2500);
    const a = await ekran(sf, '05-yasam-sonra');
    await bekle(2500);
    const b = await ekran(sf, '05-yasam-sonra-2');
    const f = await fark(a, b);
    olcumler.yasam = { dondurma_denendi: dondurmaDenendi, devam_farki: +f.toFixed(4) };
    if (f < 0.003) bulgu('YÜKSEK', 'C1', 'Sekme gizlenip / dondurulup dönünce oyun kare üretmiyor (donmuş)', `fark=${(f * 100).toFixed(3)}%`, '05-yasam-sonra-2.png');
    if (acik.g.hata.length > onceHata) bulgu('ENGEL', 'C1', 'Sekme gizleme / dondurma sayfa hatası üretti', acik.g.hata.slice(onceHata).join(' | '));
    await ikinci.close();
    await cdp.detach().catch(() => {});
  });

  // -------- K-PERF
  await kontrol('K-PERF kare ritmi ve ana iş parçacığı kilitlenmesi', 'C8', async () => {
    const o = await sf.evaluate(() => new Promise((coz) => {
      const kare = []; const nabiz = [];
      let bit = false;
      const t0 = performance.now();
      const nb = setInterval(() => nabiz.push(performance.now()), 50);
      const raf = (t) => { kare.push(t); if (!bit) requestAnimationFrame(raf); };
      requestAnimationFrame(raf);
      setTimeout(() => {
        bit = true; clearInterval(nb);
        const araliklar = kare.slice(1).map((t, i) => t - kare[i]);
        const nabizAralik = nabiz.slice(1).map((t, i) => t - nabiz[i]);
        const sirali = araliklar.slice().sort((a, b) => a - b);
        coz({ kare: kare.length, sure_ms: performance.now() - t0, p50: sirali[Math.floor(sirali.length * 0.5)] || 0, p95: sirali[Math.floor(sirali.length * 0.95)] || 0, enBuyuk: sirali[sirali.length - 1] || 0, nabizEnBuyuk: Math.max(0, ...nabizAralik) });
      }, 8000);
    }));
    const fps = +(o.kare / (o.sure_ms / 1000)).toFixed(1);
    olcumler.perf = { fps, kare_araligi_p50_ms: +o.p50.toFixed(1), p95_ms: +o.p95.toFixed(1), en_buyuk_ms: +o.enBuyuk.toFixed(0), ana_is_parcacigi_en_uzun_kilit_ms: +o.nabizEnBuyuk.toFixed(0), not: 'Yazılım GL (swiftshader) ortamında ölçüldü; mutlak değerler gerçek cihazı yansıtmaz.' };
    if (o.nabizEnBuyuk > 5000) bulgu('ENGEL', 'C8', `Ana iş parçacığı ${Math.round(o.nabizEnBuyuk)} ms kilitlendi (donma)`, JSON.stringify(olcumler.perf));
    else if (o.nabizEnBuyuk > 1500) bulgu('YÜKSEK', 'C8', `Ana iş parçacığı ${Math.round(o.nabizEnBuyuk)} ms kilitlendi`, JSON.stringify(olcumler.perf));
    if (fps < 4) bulgu('YÜKSEK', 'C8', `Kare hızı çok düşük (${fps} fps; yazılım GL)`, JSON.stringify(olcumler.perf));
  });

  // -------- K-CEVRIMDISI
  await kontrol('K-CEVRIMDISI bağlantı kesilince oyun devam ediyor', 'C12', async () => {
    const onceHata = acik.g.hata.length;
    const c0 = await ekran(sf, '07-cevrimdisi-once-a');
    await bekle(1800);
    const c1 = await ekran(sf, '07-cevrimdisi-once-b');
    if ((await fark(c0, c1)) < 0.003) { bulgu('DÜŞÜK', 'C12', 'Çevrimdışı denemesi atlandı: ön koşul sağlanmadı (oyun dünyası zaten durağan)', '', '07-cevrimdisi-once-b.png'); return; }
    await ana.setOffline(true);
    await bekle(3000);
    const a = await ekran(sf, '07-cevrimdisi-a');
    await bekle(3000);
    const b = await ekran(sf, '07-cevrimdisi-b');
    const f = await fark(a, b);
    await ana.setOffline(false);
    if (acik.g.hata.length > onceHata) bulgu('ENGEL', 'C12', 'Bağlantı kesilince sayfa hatası', acik.g.hata.slice(onceHata).join(' | '));
    if (f < 0.002) bulgu('ORTA', 'C2', 'Çevrimdışı iken ekran değişmedi (oyun durmuş ya da gün sonu ekranında bekliyor olabilir)', `fark=${(f * 100).toFixed(3)}%`, '07-cevrimdisi-b.png');
  });

  // -------- K-KLAVYE / giriş sağlamlığı
  await kontrol('K-KLAVYE tuş yağmuru ve rastgele tıklama sağlamlığı', 'C3', async () => {
    const onceHata = acik.g.hata.length;
    const adresOnce = sf.url();
    const r = rastgele(7);
    const tuslar = ['Space', 'KeyE', 'KeyR', 'KeyQ', 'KeyW', 'KeyA', 'KeyS', 'KeyD', 'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Enter', 'Tab', 'Escape', 'F1'];
    for (let i = 0; i < 60; i++) {
      const t = tuslar[Math.floor(r() * tuslar.length)];
      await sf.keyboard.press(t);
      if (i % 3 === 0) { const [x, y] = oyunNoktasi(960, 540, 20 + r() * 920, 20 + r() * 500); await sf.mouse.click(x, y); }
      await bekle(60);
    }
    await bekle(1500);
    if (acik.g.hata.length > onceHata) bulgu('ENGEL', 'C1', 'Tuş / tıklama yağmuru sayfa hatası üretti', acik.g.hata.slice(onceHata).join(' | '));
    if (sf.url() !== adresOnce) bulgu('YÜKSEK', 'C3', 'Tuş / tıklama sayfayı başka adrese götürdü', sf.url());
    if (acik.g.diyalog.length) bulgu('YÜKSEK', 'C3', 'Beklenmeyen tarayıcı iletişim kutusu', acik.g.diyalog.join(' | '));
    await ekran(sf, '03-klavye-sonrasi');
  });

  // -------- K-BELLEK (soak)
  await kontrol('K-BELLEK rastgele oynama altında bellek eğilimi', 'C1', async () => {
    const sureSn = HIZLI ? 45 : 150;
    const r = rastgele(99);
    const seri = [];
    const onceHata = acik.g.hata.length;
    const t0 = Date.now();
    let sonOlcum = -1e9;
    const olc = async () => {
      sonOlcum = Date.now();
      const rss = await sureciRss(tarayici);
      const wasm = await wasmMb(sf);
      seri.push({ t_s: Math.round((Date.now() - t0) / 1000), rss_mb: rss, wasm_mb: wasm === null ? null : Math.round(wasm) });
    };
    while ((Date.now() - t0) / 1000 < sureSn) {
      const tur = r();
      const [x, y] = oyunNoktasi(960, 540, 10 + r() * 940, 10 + r() * 520);
      if (tur < 0.55) { await sf.mouse.click(x, y); }
      else if (tur < 0.8) { const [x2, y2] = oyunNoktasi(960, 540, 10 + r() * 940, 10 + r() * 520); await sf.mouse.move(x, y); await sf.mouse.down(); await sf.mouse.move(x2, y2, { steps: 8 }); await sf.mouse.up(); }
      else { await sf.keyboard.press(['Space', 'KeyE', 'KeyR', 'Enter', 'ArrowLeft', 'ArrowRight'][Math.floor(r() * 6)]); }
      await bekle(180);
      if (Date.now() - sonOlcum > 8000) await olc();
    }
    await olc();
    olcumler.bellek_seri = seri;
    // eğim (MB/dk): ilk 8 sn ısınma sayılmaz; en küçük kareler doğrusu
    const egim = (a, alan) => {
      const n = a.filter((x) => x.t_s >= 8 && x[alan] !== null && x[alan] !== undefined);
      if (n.length < 4) return null;
      const mx = n.reduce((t, x) => t + x.t_s, 0) / n.length, my = n.reduce((t, x) => t + x[alan], 0) / n.length;
      let pay = 0, payda = 0;
      for (const x of n) { pay += (x.t_s - mx) * (x[alan] - my); payda += (x.t_s - mx) ** 2; }
      return { mb_dk: +((pay / payda) * 60).toFixed(1), fark_mb: n[n.length - 1][alan] - n[0][alan], ilk: n[0][alan], son: n[n.length - 1][alan] };
    };
    const eR = egim(seri, 'rss_mb'), eW = egim(seri, 'wasm_mb');
    olcumler.bellek_ozet = { rss: eR, wasm: eW, soak_sn: sureSn };
    if (eR) {
      if (eR.mb_dk > 40 && eR.fark_mb > 60) bulgu('YÜKSEK', 'C1', `Tarayıcı süreç belleği sürekli büyüyor: +${eR.mb_dk} MB/dk (${eR.ilk} → ${eR.son} MB)`, 'Sızıntı kuşkusu; uzun oturumda (10+ dk) çökme riski. ' + JSON.stringify(seri));
      else if (eR.mb_dk > 15 && eR.fark_mb > 30) bulgu('ORTA', 'C1', `Tarayıcı süreç belleği büyüyor: +${eR.mb_dk} MB/dk (${eR.ilk} → ${eR.son} MB)`, 'Daha uzun denemeyle doğrula (yazılım GL doku kopyaları da sayılır).');
    } else bulgu('DÜŞÜK', 'C1', 'Süreç belleği eğilimi ölçülemedi (süre kısa ya da süreç bilgisi alınamadı)');
    if (eW) {
      if (eW.son > 1024) bulgu('YÜKSEK', 'C8', `Oyun yığını ${Math.round(eW.son)} MB: telefon tarayıcılarında (iOS ~1-1,5 GB sekme sınırı) çökme riski`, JSON.stringify(eW));
      else if (eW.son > 600) bulgu('ORTA', 'C8', `Oyun yığını ${Math.round(eW.son)} MB: düşük bellekli telefonlarda risk`, JSON.stringify(eW));
      if (eW.mb_dk > 10 && eW.fark_mb > 32) bulgu('YÜKSEK', 'C1', `Oyun yığını (WebAssembly) büyüyor: +${eW.mb_dk} MB/dk (${eW.ilk} → ${eW.son} MB)`, JSON.stringify(seri));
    } else bulgu('DÜŞÜK', 'C1', 'Oyun yığını (WebAssembly belleği) dışarıdan okunamadı');
    if (acik.g.hata.length > onceHata) bulgu('ENGEL', 'C1', 'Rastgele oynama sırasında sayfa hatası', acik.g.hata.slice(onceHata).join(' | '));
    await ekran(sf, '06-soak-sonrasi');
  });

  // -------- K-KAYIT
  await kontrol('K-KAYIT bozuk / eksik kayıt dosyasıyla açılış', 'C9', async () => {
    const dbler = await idbAnahtarlar(sf);
    olcumler.idb = dbler;
    let dbAd = null; let dosyalar = [];
    for (const [ad, anahtarlar] of Object.entries(dbler)) {
      const js = (anahtarlar || []).filter((k) => /\.(json|cfg|save|dat)$/i.test(k) && /(user|userfs)/i.test(k + ad));
      if (js.length) { dbAd = ad; dosyalar = js; break; }
    }
    if (!dbAd) {
      bulgu('ORTA', 'C9', 'Oynamadan sonra kalıcı kayıt dosyası (IndexedDB) bulunamadı', 'Kayıt yazılmıyor olabilir (24. tur: gün ORTASINDA kayıt yazılmaz; prolog sonunda, gün sonunda ve dükkânda yazılır) ya da dosya adları beklenenden farklı: ' + JSON.stringify(dbler).slice(0, 300));
      return;
    }
    olcumler.kayit_dosyalari = dosyalar;
    const hedef = dosyalar.find((k) => /records\.json$/i.test(k)) || dosyalar.find((k) => /\.json$/i.test(k)) || dosyalar[0];
    const orijinal = await idbOku(sf, dbAd, hedef);
    if (!orijinal || !orijinal.length) { bulgu('DÜŞÜK', 'C9', 'Kayıt dosyası okunamadı / boş', hedef); return; }
    const enc = (x) => Array.from(new TextEncoder().encode(x));
    const metinOrj = Buffer.from(orijinal).toString('utf8');
    // records.json = {anahtar: "<json dizesi>", ...}; ilerleme kaydı iç içe JSON DİZESİ olarak durur (bağımsız denetçi C-14: eski sürüm bunu atlıyordu)
    const kayitAnahtari = (nesne) => Object.keys(nesne).find((k) => { try { const ic = JSON.parse(nesne[k]); return ic && typeof ic === 'object' && 'day' in ic && 'money' in ic; } catch (e) { return false; } });
    const icDegistir = (degistir) => {
      try {
        const nesne = JSON.parse(metinOrj);
        const k = kayitAnahtari(nesne);
        if (!k) return null;
        const ic = JSON.parse(nesne[k]);
        degistir(ic);
        nesne[k] = JSON.stringify(ic);
        return enc(JSON.stringify(nesne));
      } catch (e) { return null; }
    };
    const icDizeBozuk = () => { try { const nesne = JSON.parse(metinOrj); const k = kayitAnahtari(nesne); if (!k) return null; nesne[k] = '{bozuk'; return enc(JSON.stringify(nesne)); } catch (e) { return null; } };
    const yari = orijinal.slice(0, Math.max(1, Math.floor(orijinal.length / 2)));
    // [ad, ana dosya, yedek (.bak) dosyası ya da null, Devam Et basılsın mı, kontrolEsit: temizlenince sağlam kayıtla AYNI arayüzü vermeli]
    // hızlı kipteki ilk üçü: yedeksiz kesik dosya, TÜR BOZUK ama geçerli JSON (devam edince çizim hatası verirdi), ana + yedek bozuk
    const hepsi = [
      ['kesik-yari', yari, null, false, false],
      ['tur-bozuk', icDegistir((ic) => { ic.money = '5000'; ic.day = '20'; ic.up = { knife: '9' }; }), null, true, true],
      ['ana-ve-yedek-bozuk', enc('}{ bozuk'), enc('}{ bozuk yedek'), false, false],
      ['kesik-yari-yedek-saglam', yari, orijinal, true, false],
      ['cop-metin', enc('}{ bozuk \u0000 ###'), null, false, false],
      ['bos', [], null, false, false],
      ['yanlis-tur-dizi', enc('[1,2,3]'), null, false, false],
      ['asiri-buyuk-sayi', icDegistir((ic) => { ic.day = 1e12; ic.money = 1e30; }), null, true, false],
      ['ic-kayit-bozuk', icDizeBozuk(), null, true, false],
    ];
    const varyantlar = hepsi.filter((v) => v[1] !== null).slice(0, HIZLI ? 3 : hepsi.length);
    if (hepsi.some((v) => v[1] === null)) bulgu('DÜŞÜK', 'C9', 'Bazı kayıt varyantları üretilemedi (records.json yapısı tanınmadı)', hepsi.filter((v) => v[1] === null).map((v) => v[0]).join(', '));
    olcumler.kayit_varyantlari = {};
    // Ortak hazırlık: yeni bağlam, oyun BAŞLA → prolog atla → DÜKKANI AÇ ile gerçekten kayıt yazar. ÖNEMLİ (ilk sürümün kör noktası): Emscripten IDBFS,
    // bellekte bulunmayan dosyayı sonraki eşzamanlamada IndexedDB'den SİLER; oyun henüz kayıt dosyasını oluşturmadan enjekte edilen bozuk dosya silinir,
    // oyun "kayıt yok" görür ve sınama boşa geçer. Bu yüzden önce oyuna kayıt yazdırılır, sonra enjekte edilir ve enjeksiyonun SÜRDÜĞÜ doğrulanır.
    const hazirla = async (etiket) => {
      const baglam = await tarayici.newContext({ viewport: { width: 960, height: 540 }, locale: 'tr-TR' });
      const k = await sayfaAc(baglam, adres, 'kayit-' + etiket);
      tumGunlukler.push(k.g);
      if (k.g.durum !== 'acildi') return { baglam, k, mevcut: null };
      await bekle(3000);
      await tikla(k.sayfa, 826, 312, 3000);
      await tikla(k.sayfa, 111, 511, 3000);
      await tikla(k.sayfa, 480, 302, 3500);
      await bekle(5000);
      return { baglam, k, mevcut: await idbOku(k.sayfa, dbAd, hedef) };
    };
    const yenidenAc = async (k) => {
      await k.sayfa.reload({ waitUntil: 'load' });
      let d = 'bekliyor';
      for (let i = 0; i < 240 && d === 'bekliyor'; i++) {
        d = await k.sayfa.evaluate(() => { const e = document.getElementById('durum'); return !e ? 'acildi' : (e.classList.contains('hata') ? 'hata' : 'bekliyor'); });
        if (d === 'bekliyor') await bekle(500);
      }
      await bekle(3500);
      return d;
    };
    // başlıkta kayıt varken DEVAM ET (ana düğme, y ≈ 272 px) → oyuna gir, birkaç sn çiz
    const devamEt = async (sayfa, dosyaAdi) => { await tikla(sayfa, 826, 312, 4000); await tikla(sayfa, 480, 302, 5000); return ekran(sayfa, dosyaAdi); };
    // KONTROL: sağlam (orijinal) kayıtla aynı akış. Tür bozuk kayıt temizlenince aynı arayüzü vermeli; eski sürümde HUD yazıları karışıp tamamen
    // bozuluyordu ve konsola HİÇBİR hata yazılmıyordu, yani yalnız konsol izleyen bir sınama bunu göremezdi.
    let kontrolBuf = null;
    if (varyantlar.some((v) => v[4])) {
      const h = await hazirla('kontrol');
      if (h.mevcut && h.mevcut.length) {
        await idbYaz(h.k.sayfa, dbAd, hedef, orijinal);
        if ((await yenidenAc(h.k)) === 'acildi') kontrolBuf = await devamEt(h.k.sayfa, '08-kayit-kontrol-devam');
      }
      await h.baglam.close();
      if (!kontrolBuf) bulgu('DÜŞÜK', 'C9', 'Kayıt kontrol koşusu (sağlam kayıtla devam) alınamadı: arayüz karşılaştırması yapılamadı');
    }
    for (const [ad, baytlar, yedek, devam, kontrolEsit] of varyantlar) {
      const { baglam, k, mevcut } = await hazirla(ad);
      let sonuc = 'acildi';
      if (k.g.durum === 'acildi') {
        if (!mevcut || !mevcut.length) {
          bulgu('ORTA', 'C9', `Kayıt varyantı (${ad}) sınanamadı: oyun kayıt dosyasını oluşturmadı`, 'Gün içi / ilerleme kaydı yazılmıyor olabilir.');
          olcumler.kayit_varyantlari[ad] = 'enjeksiyon-yok';
          await baglam.close();
          continue;
        }
        await idbYaz(k.sayfa, dbAd, hedef, baytlar);
        if (yedek) await idbYaz(k.sayfa, dbAd, hedef + '.bak', yedek);
        const d = await yenidenAc(k);
        sonuc = d;
        const kalan = await idbOku(k.sayfa, dbAd, hedef);
        // enjekte edilen dosya (ya da oyunun onarıp yeniden yazdığı sürüm) hâlâ var mı? idbOku yoksa null, var ama BOŞSA [] döner:
        // boş dosya da "var"dır (bos varyantı tam olarak bunu sınar), bu yüzden uzunluğa değil varlığa bakılır.
        const surdu = kalan !== null;
        olcumler.kayit_varyantlari[ad] = { sonuc, enjeksiyon_surdu: surdu };
        if (!surdu) bulgu('ORTA', 'C9', `Kayıt varyantı (${ad}) sınanamadı: enjekte edilen dosya yeniden yüklemede kayboldu`, 'IndexedDB eşzamanlaması dosyayı sildi; sınama anlamsız.');
        const buf = await ekran(k.sayfa, '08-kayit-' + ad);
        const st = await istatistik(buf);
        if (d !== 'acildi') bulgu('ENGEL', 'C9', `Bozuk kayıtla (${ad}) oyun açılmıyor`, '', '08-kayit-' + ad + '.png');
        else if (st.renk < 40 || st.ort_parlaklik < 6) bulgu('ENGEL', 'C9', `Bozuk kayıtla (${ad}) ekran boş`, JSON.stringify(st), '08-kayit-' + ad + '.png');
        if (devam && d === 'acildi') {
          const dbuf = await devamEt(k.sayfa, '08-kayit-' + ad + '-devam');
          if (kontrolEsit && kontrolBuf) {
            const fh = await fark(kontrolBuf, dbuf, [0, 0, 1, 0.09]);   // üst çubuk (gün, saat, borç, sayaçlar)
            olcumler.kayit_varyantlari[ad].hud_fark = +fh.toFixed(3);
            if (fh > 0.12) bulgu('YÜKSEK', 'C9', `Tür bozuk kayıt (${ad}) devam edilince arayüz bozuluyor: üst çubuk sağlam kayıttan %${(fh * 100).toFixed(0)} farklı`, 'Konsola hata yazılmadan HUD yazıları karışıyor / sayılar bozuk görünüyor (kayıt doğrulanmıyor olabilir).', '08-kayit-' + ad + '-devam.png');
          }
        }
        const motorHatalari = konsolTemiz(k.g).filter((m) => m.tip === 'error').map((m) => m.metin);
        if (k.g.hata.length || motorHatalari.length) bulgu('YÜKSEK', 'C9', `Bozuk kayıt (${ad}) ${devam ? 'devam edilince ' : ''}hata üretti`, k.g.hata.concat(motorHatalari).slice(0, 4).join(' | '), '08-kayit-' + ad + (devam ? '-devam' : '') + '.png');
      } else {
        bulgu('ENGEL', 'C1', `Kayıt denemesi (${ad}) için oyun açılamadı`, k.g.durum);
        olcumler.kayit_varyantlari[ad] = k.g.durum;
      }
      await baglam.close();
    }
  });

  // -------- K-DIL
  await kontrol('K-DIL altı dilde açılış ve menü farkı', 'C5', async () => {
    const diller = HIZLI ? ['tr', 'en'] : ['tr', 'en', 'de', 'fr', 'es', 'pt'];
    const menuler = {};
    for (const dil of diller) {
      const baglam = await tarayici.newContext({ viewport: { width: 960, height: 540 }, locale: dil === 'tr' ? 'tr-TR' : 'en-US' });
      const k = await sayfaAc(baglam, dilli(dil), 'dil-' + dil);
      tumGunlukler.push(k.g);
      if (k.g.durum !== 'acildi') { bulgu('ENGEL', 'C5', `Dil ${dil}: oyun açılmadı`, k.g.durum); await baglam.close(); continue; }
      const kabukDil = await k.sayfa.evaluate(() => document.documentElement.lang);
      if (kabukDil !== dil) bulgu('YÜKSEK', 'C5', `?dil=${dil} verildi ama sayfa dili "${kabukDil}"`);
      await bekle(3500);
      menuler[dil] = await ekran(k.sayfa, '09-dil-' + dil + '-menu');
      await tikla(k.sayfa, 826, 312, 3000);
      await ekran(k.sayfa, '09-dil-' + dil + '-prolog');
      await tikla(k.sayfa, 111, 511, 3000);
      await tikla(k.sayfa, 480, 302, 4500);
      await ekran(k.sayfa, '09-dil-' + dil + '-oyun');
      await baglam.close();
    }
    const adlar = Object.keys(menuler);
    olcumler.dil_menu_farklari = {};
    for (let i = 0; i < adlar.length; i++) {
      for (let j = i + 1; j < adlar.length; j++) {
        const f = await fark(menuler[adlar[i]], menuler[adlar[j]]);
        olcumler.dil_menu_farklari[adlar[i] + '-' + adlar[j]] = +f.toFixed(4);
        if (f < 0.002) bulgu('YÜKSEK', 'C5', `Menü ${adlar[i]} ve ${adlar[j]} dillerinde aynı görünüyor (dil değişmiyor olabilir)`, `fark=${(f * 100).toFixed(3)}%`);
      }
    }
  });

  // -------- K-DOKUNMA
  await kontrol('K-DOKUNMA telefon dokunma emülasyonu (yatay + dikey)', 'C3', async () => {
    const baglam = await tarayici.newContext({
      viewport: { width: 844, height: 390 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true, locale: 'tr-TR',
      userAgent: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
    });
    const k = await sayfaAc(baglam, adres, 'dokunma');
    tumGunlukler.push(k.g);
    if (k.g.durum !== 'acildi') { bulgu('ENGEL', 'C3', 'Telefon emülasyonunda oyun açılmadı', k.g.durum); await baglam.close(); return; }
    const sp = k.sayfa;
    await bekle(3000);
    const bilgi = await sp.evaluate(() => ({ kaba: matchMedia('(pointer: coarse)').matches, yatayBanner: (() => { const e = document.getElementById('yatay'); return e ? getComputedStyle(e).display : 'yok'; })() }));
    olcumler.dokunma = bilgi;
    if (!bilgi.kaba) bulgu('DÜŞÜK', 'C3', 'Emülasyonda pointer: coarse algılanmadı (test ortamı)');
    if (bilgi.yatayBanner !== 'none' && bilgi.yatayBanner !== 'yok') bulgu('ORTA', 'C11', 'Yatay modda "telefonu çevir" bandı görünüyor', bilgi.yatayBanner);
    const T0 = await ekran(sp, '10-dokunma-0-menu');
    const [bx, by] = oyunNoktasi(844, 390, 826, 312);
    await sp.touchscreen.tap(bx, by);
    await bekle(3000);
    const T1 = await ekran(sp, '10-dokunma-1-basla');
    if ((await fark(T0, T1)) < 0.02) bulgu('YÜKSEK', 'C3', 'Dokunuşla BASLA çalışmadı (ekran değişmedi)', '', '10-dokunma-1-basla.png');
    const [ax, ay] = oyunNoktasi(844, 390, 111, 511);
    await sp.touchscreen.tap(ax, ay);
    await bekle(3000);
    const [dx, dy] = oyunNoktasi(844, 390, 480, 302);
    await sp.touchscreen.tap(dx, dy);
    await bekle(4500);
    const T3 = await ekran(sp, '10-dokunma-3-oyun');
    await bekle(4000);
    const T4 = await ekran(sp, '10-dokunma-4-oyun-sonra');
    if ((await fark(T3, T4)) < 0.003) bulgu('YÜKSEK', 'C3', 'Dokunmatik modda oyun 4 sn boyunca değişmedi', '', '10-dokunma-4-oyun-sonra.png');
    // dikey: banner çıkmalı, oyun boş kalmamalı
    await sp.setViewportSize({ width: 390, height: 844 });
    await bekle(2500);
    const D = await ekran(sp, '10-dokunma-5-dikey');
    const sd = await istatistik(D);
    const banner = await sp.evaluate(() => { const e = document.getElementById('yatay'); return e ? { hidden: e.hidden, display: getComputedStyle(e).display } : null; });
    olcumler.dikey = { banner, kullanilan: +sd.kullanilan.toFixed(2) };
    if (sd.renk < 40) bulgu('YÜKSEK', 'C11', 'Dikey telefon ekranında görüntü boş', '', '10-dokunma-5-dikey.png');
    if (!banner || banner.display === 'none') bulgu('ORTA', 'C11', 'Dikey telefonda "yan çevir" bandı görünmüyor', JSON.stringify(banner), '10-dokunma-5-dikey.png');
    // çoklu parmak / uzun basma: sayfa hatası olmamalı
    await sp.setViewportSize({ width: 844, height: 390 });
    await bekle(1500);
    const onceHata = k.g.hata.length;
    for (let i = 0; i < 12; i++) { const [x, y] = oyunNoktasi(844, 390, 40 + i * 70, 60 + (i % 5) * 80); await sp.touchscreen.tap(x, y); await bekle(120); }
    if (k.g.hata.length > onceHata) bulgu('ENGEL', 'C3', 'Dokunma yağmuru sayfa hatası üretti', k.g.hata.slice(onceHata).join(' | '));
    await baglam.close();
  });

  // -------- K-AG ve K-KONSOL (tüm sayfalar toplu)
  await kontrol('K-AG dış ağ istekleri', 'C12', async () => {
    const dis = new Set();
    for (const g of tumGunlukler) for (const u of g.istek) {
      if (u.startsWith('data:') || u.startsWith('blob:') || u.startsWith('about:') || u.startsWith('file:')) continue;
      if (izinliOrijin && u.startsWith(izinliOrijin)) continue;
      dis.add(u);
    }
    olcumler.dis_istekler = Array.from(dis);
    if (dis.size) bulgu('ENGEL', 'C12', `Oyun dış adreslere istek yapıyor (${dis.size})`, Array.from(dis).slice(0, 5).join(' | '));
    const basarisiz = tumGunlukler.flatMap((g) => g.basarisiz).filter((x) => !/favicon/i.test(x));
    if (basarisiz.length) bulgu('YÜKSEK', 'C1', `Başarısız istek (${basarisiz.length})`, basarisiz.slice(0, 4).join(' | '));
  });
  await kontrol('K-KONSOL tüm oturumlarda konsol hataları ve uyarıları', 'C1', async () => {
    const hatalar = []; const uyarilar = [];
    for (const g of tumGunlukler) {
      for (const h of g.hata) hatalar.push(`[${g.etiket}] pageerror: ${h}`);
      for (const m of konsolTemiz(g)) {
        if (m.tip === 'error') hatalar.push(`[${g.etiket}] ${m.metin}`);
        else if (m.tip === 'warning') uyarilar.push(`[${g.etiket}] ${m.metin}`);
      }
    }
    olcumler.konsol = { hata: hatalar.length, uyari: uyarilar.length };
    const benzersiz = (a) => Array.from(new Set(a.map((x) => x.replace(/^\[[^\]]+\] /, '')))).slice(0, 8);
    if (hatalar.length) bulgu('YÜKSEK', 'C1', `Konsolda ${hatalar.length} hata`, benzersiz(hatalar).join(' | '));
    const onemliUyari = uyarilar.filter((u) => /script|invalid|failed|cannot|null instance|deprecated|not found/i.test(u));
    if (onemliUyari.length) bulgu('ORTA', 'C1', `Konsolda ${onemliUyari.length} önemli uyarı`, benzersiz(onemliUyari).join(' | '));
    const dialog = tumGunlukler.flatMap((g) => g.diyalog);
    if (dialog.length) bulgu('YÜKSEK', 'C3', 'Tarayıcı iletişim kutusu açıldı', dialog.join(' | '));
  });

  await bitir(tarayici, sunucu, baslangic);
})().catch((e) => {
  console.error('KARA KUTU ÇÖKTÜ', e);
  process.exit(3);
});

async function bitir(tarayici, sunucu, baslangic) {
  try { await tarayici.close(); } catch (e) { /* kapanmış */ }
  if (sunucu) sunucu.close();
  const sayilar = { ENGEL: 0, YÜKSEK: 0, ORTA: 0, DÜŞÜK: 0 };
  for (const b of bulgular) sayilar[b.ciddiyet] = (sayilar[b.ciddiyet] || 0) + 1;
  const sonuc = { tarih: new Date().toISOString(), sure_s: Math.round((Date.now() - baslangic) / 1000), hizli: HIZLI, girdi, sayilar, olcumler, kontroller, bulgular };
  fs.writeFileSync(path.join(cikti, 'kara_kutu.json'), JSON.stringify(sonuc, null, 1));
  const md = [];
  md.push('# Kara kutu denetimi');
  md.push('');
  md.push(`Sayılar: ENGEL ${sayilar.ENGEL}, YÜKSEK ${sayilar.YÜKSEK}, ORTA ${sayilar.ORTA}, DÜŞÜK ${sayilar.DÜŞÜK} — süre ${sonuc.sure_s} sn${HIZLI ? ' (hızlı mod)' : ''}`);
  md.push('');
  md.push('| Kontrol | Kat. | Süre | Bulgu | Sonuç |');
  md.push('| --- | --- | --- | --- | --- |');
  for (const k of kontroller) md.push(`| ${k.ad} | ${k.kategori} | ${k.sure_s} sn | ${k.bulgu_sayisi} | ${k.gecti ? 'geçti' : '**KALDI**'} |`);
  md.push('');
  md.push('## Bulgular');
  md.push('');
  if (!bulgular.length) md.push('Bulgu yok.');
  for (const b of bulgular) md.push(`- **${b.kimlik} [${b.ciddiyet}] ${b.kategori}** ${b.baslik}${b.ayrinti ? ' — ' + b.ayrinti.replace(/\n/g, ' ') : ''}${b.kanit ? ' (kanıt: ekranlar/' + b.kanit + ')' : ''}`);
  md.push('');
  md.push('## Ölçümler');
  md.push('');
  md.push('```json');
  md.push(JSON.stringify(olcumler, null, 1));
  md.push('```');
  fs.writeFileSync(path.join(cikti, 'kara_kutu.md'), md.join('\n') + '\n');
  console.log(`KARA KUTU: ENGEL ${sayilar.ENGEL}, YÜKSEK ${sayilar.YÜKSEK}, ORTA ${sayilar.ORTA}, DÜŞÜK ${sayilar.DÜŞÜK} (${sonuc.sure_s} sn) -> ${path.join(cikti, 'kara_kutu.md')}`);
  process.exit(sayilar.ENGEL > 0 ? 1 : 0);
}
