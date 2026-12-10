"""Hazir bir ana menu sahnesi gorselini (ornegin kullanicinin kendi gorsel urecinden aldigi 16:9 resim) oyun varliklarina cevirir.

Kullanim:
  python3 art/acilis_taslak/gorsel_isle.py KAYNAK.png [--ayar AYAR.json] [--onizle DOSYA.png] [CIKTI_KLASORU]
    varsayilan cikti: assets/remake/acilis (arka.png + acilis.json; dugme.png ve aion*.png icin sahne_ciz.py'nin kod cizimi kullanilir)

Asamalar:
  1. 16:9'a ortadan kirp, 960x540 oyun tuvaline Lanczos ile kucult (buyuk kaynak = keskin sonuc; 1920x1080 tam 2 kat), hafif keskinlestir
  2. canli efekt noktalarini bul (yildiz, uzak kiyi pencere isiklari, tente ip isiklari, ay): parlak, kucuk, cevresinden belirgin lekeler
  3. acilis.json "canli" bolumunu yaz (oyun bu konumlarda yildiz parlamasi / pencere nabzi / ip isigi haresi cizer)
Her sey belirlenimlidir (rastgelelik yok): ayni kaynak + ayni ayar = ayni cikti.

AYAR.json (hepsi istege bagli; koordinatlar 960x540 HD piksel, ay haric: ay MANTIK piksel = HD / 2):
  gok        [x0,y0,x1,y1]  yildiz aranacak gokyuzu (varsayilan [0,0,960,170])
  yasak      [[x0,y0,x1,y1],...]  yildiz / isik aranmayacak kutular (ornegin logo, tabela)
  yildiz_esik  en dusuk parlaklik (0-255, varsayilan 190)
  uzak_kiyi  [x0,y0,x1,y1]  karsi kiyi penceresi isiklari aranacak kutu (yoksa isik listesi bos kalir)
  tente      [x0,y0,x1,y1]  ip isiklari / ampuller aranacak kutu (yoksa ampul listesi bos kalir)
  ay         [x,y]  mantik px; yoksa gokyuzundeki en buyuk parlak leke
  su         [[x0,y0,x1,y1],...]  suda isiltilar belirecek dikdortgenler
  kayan      [x0,x1,y0,y1]  kayan yildizin gececegi bos gokyuzu
  keskinlik  Lanczos sonrasi keskinlestirme yuzdesi (varsayilan 70)
  yildiz_en_fazla / isik_en_fazla / ampul_en_fazla  en parlak (ampul icin en buyuk) kac nokta tutulsun (varsayilan 90 / 140 / 16)
"""
import json
import os
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageFilter

KOK = os.path.dirname(os.path.abspath(__file__))
HEDEF = (960, 540)


def yukle(yol):
    """kaynagi RGB acar, 16:9'a ortadan kirpar"""
    im = Image.open(yol).convert("RGB")
    w, h = im.size
    if w * 9 > h * 16:                      # fazla genis: yanlardan kirp
        nw = (h * 16) // 9
        x0 = (w - nw) // 2
        im = im.crop((x0, 0, x0 + nw, h))
    elif w * 9 < h * 16:                    # fazla uzun: alttan / ustten kirp
        nh = (w * 9) // 16
        y0 = (h - nh) // 2
        im = im.crop((0, y0, w, y0 + nh))
    return im


def kucult(im, keskinlik=70):
    a = im.resize(HEDEF, Image.LANCZOS)
    if keskinlik > 0:
        a = a.filter(ImageFilter.UnsharpMask(radius=1.0, percent=int(keskinlik), threshold=2))
    return a


def parlaklik(a):
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def kutu_bulanik(a, r):
    k = 2 * r + 1
    p = np.pad(a, r, mode="reflect")
    c = np.cumsum(np.cumsum(p, axis=0, dtype=np.float64), axis=1, dtype=np.float64)
    c = np.pad(c, ((1, 0), (1, 0)))
    return ((c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k)).astype(np.float32)


def bilesenler(maske):
    """8 komsulu bagli bilesenler -> [(N,2) dizi (y, x)]"""
    h, w = maske.shape
    goruldu = np.zeros_like(maske, bool)
    cikti = []
    for y0, x0 in zip(*np.nonzero(maske)):
        if goruldu[y0, x0]:
            continue
        goruldu[y0, x0] = True
        kuyruk = deque([(y0, x0)])
        pk = []
        while kuyruk:
            y, x = kuyruk.popleft()
            pk.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < h and 0 <= xx < w and maske[yy, xx] and not goruldu[yy, xx]:
                        goruldu[yy, xx] = True
                        kuyruk.append((yy, xx))
        cikti.append(np.array(pk))
    return cikti


def kutu_maskesi(shape, kutu):
    m = np.zeros(shape, bool)
    x0, y0, x1, y1 = [int(v) for v in kutu]
    m[max(0, y0):y1, max(0, x0):x1] = True
    return m


def yasak_maskesi(shape, yasak):
    m = np.zeros(shape, bool)
    for k in yasak or []:
        m |= kutu_maskesi(shape, k)
    return m


def lekeler(arka, bolge, esik, fark_esik, alan_min, alan_max, sicak=False, yasak=None):
    """bolge kutusundaki parlak, cevresinden belirgin kucuk lekeler: [(x, y, w, h, parlak_x, parlak_y, ort_renk)]"""
    a = arka.astype(np.float32)
    lum = parlaklik(a)
    cevre = kutu_bulanik(lum, 5)
    m = (lum > esik) & ((lum - cevre) > fark_esik) & kutu_maskesi(lum.shape, bolge) & ~yasak_maskesi(lum.shape, yasak)
    if sicak:
        m &= (a[..., 0] >= a[..., 2] + 10)
    sonuc = []
    for pk in bilesenler(m):
        if not (alan_min <= len(pk) <= alan_max):
            continue
        ys, xs = pk[:, 0], pk[:, 1]
        k = int(np.argmax(lum[ys, xs]))
        ort = a[ys, xs].mean(axis=0)
        sonuc.append((int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1),
                      int(xs[k]), int(ys[k]), (int(ort[0]) << 16) | (int(ort[1]) << 8) | int(ort[2]), float(lum[ys[k], xs[k]]), len(pk)))
    sonuc.sort(key=lambda s: (s[1], s[0]))
    return sonuc


def en_iyiler(liste, anahtar, adet):
    """anahtara gore en iyi `adet` oge; sonuc konuma gore (belirlenimli) siralanir"""
    secilen = sorted(liste, key=lambda s: (-anahtar(s), s[1], s[0]))[:adet]
    return sorted(secilen, key=lambda s: (s[1], s[0]))


def canli_bul(arka, ayar):
    shape = arka.shape[:2]
    yasak = ayar.get("yasak", [])
    gok = ayar.get("gok", [0, 0, 960, 170])
    esik = float(ayar.get("yildiz_esik", 190))
    # ay: en buyuk parlak leke (varsa) ya da ayardaki konum
    ay = ayar.get("ay")
    if ay is None:
        buyuk = lekeler(arka, gok, 225, 25, 60, 4000, yasak=yasak)
        if buyuk:
            b = max(buyuk, key=lambda s: s[2] * s[3])
            ay = [int((b[0] + b[2] / 2) / 2), int((b[1] + b[3] / 2) / 2)]
        else:
            ay = [0, 0]
    # yildizlar: gokte kucuk lekeler; ayin yakinindakileri ve uzak kiyi kutusunu disla
    kendi_yasak = list(yasak)
    if ayar.get("uzak_kiyi"):
        kendi_yasak.append(ayar["uzak_kiyi"])
    kendi_yasak.append([ay[0] * 2 - 40, ay[1] * 2 - 40, ay[0] * 2 + 40, ay[1] * 2 + 40])
    yil = [[s[4], s[5], 1] for s in en_iyiler(lekeler(arka, gok, esik, 28, 1, 14, yasak=kendi_yasak),
                                               lambda s: s[7], int(ayar.get("yildiz_en_fazla", 90)))]
    isik = []
    if ayar.get("uzak_kiyi"):
        for i, s in enumerate(en_iyiler(lekeler(arka, ayar["uzak_kiyi"], 120, 20, 2, 70, sicak=True, yasak=yasak),
                                        lambda s: s[7], int(ayar.get("isik_en_fazla", 140)))):
            isik.append([s[0], s[1], max(2, min(s[2], 6)), max(2, min(s[3], 6)), 1 if i % 3 == 2 else 0, s[6]])
    amp = []
    if ayar.get("tente"):
        amp = [[s[4], s[5]] for s in en_iyiler(lekeler(arka, ayar["tente"], 215, 30, 3, 160, sicak=True, yasak=yasak),
                                               lambda s: s[8], int(ayar.get("ampul_en_fazla", 16)))]
        amp.sort(key=lambda p: p[0])
    su = ayar.get("su", [[680, 300, 940, 470]])
    kayan = ayar.get("kayan", [440, 700, 12, 60])
    return {"yildiz": yil, "isik": isik, "ampul": amp, "ay": ay, "su": su, "kayan": kayan}


def onizleme(arka, canli, yol):
    """bulunan noktalari renkli isaretlerle gosteren 2 kat buyuk kontrol resmi"""
    im = arka.resize((1920, 1080), Image.NEAREST).convert("RGB")
    p = im.load()

    def nokta(x, y, r, renk):
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if max(abs(dx), abs(dy)) == r:
                    xx, yy = int(x) * 2 + dx, int(y) * 2 + dy
                    if 0 <= xx < 1920 and 0 <= yy < 1080:
                        p[xx, yy] = renk
    for x, y, _ in canli["yildiz"]:
        nokta(x, y, 5, (0, 255, 255))
    for s in canli["isik"]:
        nokta(s[0] + s[2] / 2, s[1] + s[3] / 2, 4, (255, 0, 255))
    for x, y in canli["ampul"]:
        nokta(x, y, 7, (0, 255, 0))
    nokta(canli["ay"][0] * 2, canli["ay"][1] * 2, 20, (255, 255, 0))
    for r in canli["su"]:
        for x in range(r[0] * 2, r[2] * 2):
            for y in (r[1] * 2, r[3] * 2 - 1):
                if 0 <= x < 1920 and 0 <= y < 1080:
                    p[x, y] = (80, 160, 255)
    im.save(yol)


def uret(kaynak, ayar, cikti, onizle=None, sade=False):
    """kaynak gorselden arka.png + (sade degilse) dugme / logo / json yazar. `canli` sozlugunu dondurur"""
    arka = kucult(yukle(kaynak), int(ayar.get("keskinlik", 70)))
    os.makedirs(cikti, exist_ok=True)
    arka.save(os.path.join(cikti, "arka.png"), optimize=True)
    canli = canli_bul(np.asarray(arka), ayar)
    if onizle:
        onizleme(arka, canli, onizle)
    return canli


def main():
    a = sys.argv[1:]
    ayar = {}
    onizle = None
    if "--ayar" in a:
        i = a.index("--ayar")
        ayar = json.load(open(a[i + 1]))
        del a[i:i + 2]
    if "--onizle" in a:
        i = a.index("--onizle")
        onizle = a[i + 1]
        del a[i:i + 2]
    if not a:
        raise SystemExit(__doc__)
    kaynak = a[0]
    cikti = a[1] if len(a) > 1 else os.path.join(KOK, "..", "..", "assets", "remake", "acilis")
    sys.path.insert(0, KOK)
    canli = uret(kaynak, ayar, cikti, onizle)
    import arayuz_ciz
    import sahne_ciz
    arayuz_ciz.dugme_dosyasi(cikti)
    arayuz_ciz.logo_dosyalari(cikti)
    sahne_ciz.json_yaz(cikti, canli)
    print("tamam:", os.path.abspath(cikti), "| yildiz", len(canli["yildiz"]), "isik", len(canli["isik"]), "ampul", len(canli["ampul"]), "ay", canli["ay"])


if __name__ == "__main__":
    main()
