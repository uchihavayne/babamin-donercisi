"""Piksel sanat cizim takimi (yalniz numpy + Pillow): tuval, ilkel sekiller, titresimli (Bayer) gradyan, isik, yazi, palet.

Bu dosya baslik sahnesini (sahne_ciz.py) kodla cizmek icin yazildi; hicbir hazir gorsel / yapay zeka ciktisi kullanmaz.
Tum cizim mantik cozunurlukte (480x270) yapilir; oyuna 2 kat buyutulerek (en yakin komsu) gider -> her sahne pikseli 2x2 HD piksel,
oyunun arayuz piksel izgarasina birebir oturur.
"""
import numpy as np
from PIL import Image, ImageDraw


def rgb(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def rampa(*renkler):
    return [rgb(r) for r in renkler]


_B8 = np.array([
    [0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26],
    [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
    [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
    [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]], np.float32)
BAYER = (_B8 + 0.5) / 64.0


def esik(x0, y0, w, h):
    return BAYER[(np.arange(y0, y0 + h)[:, None]) % 8, (np.arange(x0, x0 + w)[None, :]) % 8]


class Tuval:
    def __init__(self, w, h, zemin=(0, 0, 0), seffaf=False):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 3), np.float32)
        self.a[:] = zemin
        self.m = np.zeros((h, w), bool) if seffaf else np.ones((h, w), bool)
        self.i = np.zeros((h, w, 3), np.float32)      # eklemeli isik (parlama)

    # ------------------------------------------------------------ temel boya
    def _kes(self, x, y, w, h):
        x0, y0 = max(0, x), max(0, y)
        x1, y1 = min(self.w, x + w), min(self.h, y + h)
        return x0, y0, x1, y1

    def dik(self, x, y, w, h, c):
        x0, y0, x1, y1 = self._kes(x, y, w, h)
        if x1 > x0 and y1 > y0:
            self.a[y0:y1, x0:x1] = c
            self.m[y0:y1, x0:x1] = True

    def nokta(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x] = c
            self.m[y, x] = True

    def al(self, x, y):
        return self.a[y, x].copy()

    def maske_boya(self, mk, c):
        """mk: (h,w) bool. c: tek renk ya da (n,3) dizi (mk'daki True sayisi kadar)"""
        self.a[mk] = c
        self.m[mk] = True

    def _maske(self, cizim):
        im = Image.new("L", (self.w, self.h), 0)
        cizim(ImageDraw.Draw(im))
        return np.asarray(im) > 0

    def cokgen_maske(self, pts):
        return self._maske(lambda d: d.polygon([(float(x), float(y)) for x, y in pts], fill=255))

    def elips_maske(self, cx, cy, rx, ry):
        return self._maske(lambda d: d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255))

    def cokgen(self, pts, c):
        mk = self.cokgen_maske(pts)
        self.maske_boya(mk, c)
        return mk

    def elips(self, cx, cy, rx, ry, c):
        mk = self.elips_maske(cx, cy, rx, ry)
        self.maske_boya(mk, c)
        return mk

    def cizgi(self, x0, y0, x1, y1, c):
        mk = self._maske(lambda d: d.line([(x0, y0), (x1, y1)], fill=255, width=1))
        self.maske_boya(mk, c)

    def yol(self, pts, c):
        mk = self._maske(lambda d: d.line([(float(x), float(y)) for x, y in pts], fill=255, width=1))
        self.maske_boya(mk, c)
        return mk

    def kontur_maske(self, mk, kalin=1):
        """maskenin 4-komsu genisletilmis hali eksi kendisi"""
        g = mk.copy()
        for _ in range(kalin):
            n = g.copy()
            n[1:] |= g[:-1]
            n[:-1] |= g[1:]
            n[:, 1:] |= g[:, :-1]
            n[:, :-1] |= g[:, 1:]
            g = n
        return g & ~mk

    # ------------------------------------------------------------ gradyan (titresimli)
    def gradyan(self, x, y, w, h, renkler, yon="d", bant=0.55, maske=None, f0=0.0, f1=1.0):
        """renkler: rampa listesi (baslangictan sona). yon 'd' dikey (ust->alt), 'y' yatay. bant: gecis dar mi (kucuk = daha belirgin bantlar)."""
        x0, y0, x1, y1 = self._kes(x, y, w, h)
        if x1 <= x0 or y1 <= y0:
            return
        gy = np.arange(y0, y1)[:, None]
        gx = np.arange(x0, x1)[None, :]
        t = ((gy - y) / max(1, h - 1)) * np.ones_like(gx, np.float32) if yon == "d" else ((gx - x) / max(1, w - 1)) * np.ones_like(gy, np.float32)
        t = f0 + (f1 - f0) * t
        n = len(renkler)
        f = np.clip(t, 0, 1) * (n - 1)
        i = np.minimum(np.floor(f).astype(int), n - 2)
        fr = f - i
        lo = 0.5 - bant / 2
        fr = np.clip((fr - lo) / max(bant, 1e-3), 0, 1)
        idx = i + (fr > esik(x0, y0, x1 - x0, y1 - y0)).astype(int)
        pal = np.array(renkler, np.float32)
        col = pal[idx]
        mk = np.ones(idx.shape, bool) if maske is None else maske[y0:y1, x0:x1]
        self.a[y0:y1, x0:x1][mk] = col[mk]
        self.m[y0:y1, x0:x1][mk] = True

    # ------------------------------------------------------------ isik (parlama) ve son islem
    def isik(self, x, y, c, r, guc=1.0, p=2.0, ry=None):
        ry = r if ry is None else ry
        x0, y0, x1, y1 = self._kes(int(x - r), int(y - ry), int(2 * r + 2), int(2 * ry + 2))
        if x1 <= x0 or y1 <= y0:
            return
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
        d = np.sqrt(((xx - x) / r) ** 2 + ((yy - y) / ry) ** 2)
        f = np.clip(1 - d, 0, 1) ** p
        self.i[y0:y1, x0:x1] += f[..., None] * np.array(c, np.float32) * guc

    def isik_dik(self, x, y, w, h, c, yayil=4, guc=1.0):
        """dikdortgen kaynakli yumusak parlama (pencere, vitrin)"""
        for k in range(yayil, 0, -1):
            f = (1 - k / (yayil + 1)) ** 1.6 * guc
            x0, y0, x1, y1 = self._kes(x - k, y - k, w + 2 * k, h + 2 * k)
            if x1 > x0 and y1 > y0:
                self.i[y0:y1, x0:x1] += np.array(c, np.float32) * f * 0.35

    def birlestir(self, palet=None, titre=14.0):
        """boya + isik -> son goruntu (uint8). palet verilirse en yakin palet rengine oturtur (isikli bolgelerde titresimli)."""
        out = np.clip(self.a + self.i, 0, 255)
        if palet is not None:
            h, w = out.shape[:2]
            lum = self.i.sum(axis=2)
            kuvvet = np.clip(lum / 90.0, 0, 1)[..., None]
            out = out + (esik(0, 0, w, h)[..., None] - 0.5) * titre * 2 * kuvvet
            out = en_yakin(out, palet)
        return np.clip(out + 0.5, 0, 255).astype(np.uint8)

    # ------------------------------------------------------------ yapistirma (sprite)
    def yapistir(self, src, x, y, kontur=None, kontur_kalin=1):
        if kontur is not None:
            ko = src.kontur_maske(src.m, kontur_kalin)
            ys, xs = np.nonzero(ko)
            for yy, xx in zip(ys, xs):
                self.nokta(x + xx, y + yy, kontur)
        ys, xs = np.nonzero(src.m)
        for yy, xx in zip(ys, xs):
            self.nokta(x + xx, y + yy, src.a[yy, xx])

    def sprite(self, x, y, satirlar, renk, ayna=False):
        """satirlar: karakter dizileri; renk: {karakter: (r,g,b)}; '.' ve eslesmeyenler saydam"""
        for r, s in enumerate(satirlar):
            if ayna:
                s = s[::-1]
            for k, ch in enumerate(s):
                if ch in renk:
                    self.nokta(x + k, y + r, renk[ch])


def en_yakin(img, palet):
    """img (h,w,3) float; palet (K,3) -> en yakin palet rengi (algisal agirlikli RGB)"""
    h, w, _ = img.shape
    p = np.asarray(palet, np.float32)
    wgt = np.array([2.0, 4.0, 1.6], np.float32)
    out = np.empty_like(img)
    sat = 18000
    flat = img.reshape(-1, 3)
    res = np.empty_like(flat)
    for b in range(0, flat.shape[0], sat):
        blk = flat[b:b + sat]
        d = (((blk[:, None, :] - p[None, :, :]) * wgt) ** 2).sum(axis=2)
        res[b:b + sat] = p[np.argmin(d, axis=1)]
    return res.reshape(h, w, 3)


def buyut(arr, k=2):
    """uint8 (h,w,3) -> k kat en yakin komsu"""
    return np.repeat(np.repeat(arr, k, axis=0), k, axis=1)


# ---------------------------------------------------------------- 5x7 yazi (tabela / logo)
_G = {
    "A": ".###.|#...#|#...#|#####|#...#|#...#|#...#",
    "B": "####.|#...#|#...#|####.|#...#|#...#|####.",
    "C": ".####|#....|#....|#....|#....|#....|.####",
    "D": "####.|#...#|#...#|#...#|#...#|#...#|####.",
    "E": "#####|#....|#....|####.|#....|#....|#####",
    "G": ".####|#....|#....|#..##|#...#|#...#|.####",
    "I": ".###.|..#..|..#..|..#..|..#..|..#..|.###.",
    "M": "#...#|##.##|#.#.#|#.#.#|#...#|#...#|#...#",
    "N": "#...#|##..#|#.#.#|#..##|#...#|#...#|#...#",
    "O": ".###.|#...#|#...#|#...#|#...#|#...#|.###.",
    "R": "####.|#...#|#...#|####.|#.#..|#..#.|#...#",
    "S": ".####|#....|#....|.###.|....#|....#|####.",
    "T": "#####|..#..|..#..|..#..|..#..|..#..|..#..",
    "U": "#...#|#...#|#...#|#...#|#...#|#...#|.###.",
    " ": ".....|.....|.....|.....|.....|.....|.....",
}
GLIF = {k: [list(r) for r in v.split("|")] for k, v in _G.items()}
NOKTALI = {"Ö": "O", "İ": "I"}   # ust nokta(lar) 2 satir yukarida


def yazi_maske(metin, olcek=1, aralik=1, kalin=False):
    """metin icin (h,w) bool maske dondurur; ust nokta icin 2*olcek ek satir ustte tutulur"""
    hh = 7 * olcek
    ust = 2 * olcek
    gen = len(metin) * (5 + aralik) * olcek - aralik * olcek + (olcek if kalin else 0)
    mk = np.zeros((hh + ust, gen), bool)
    x = 0
    for ch in metin:
        taban = NOKTALI.get(ch, ch)
        g = GLIF.get(taban)
        if g is None:
            x += (5 + aralik) * olcek
            continue
        for r in range(7):
            for k in range(5):
                if g[r][k] == "#":
                    mk[ust + r * olcek:ust + (r + 1) * olcek, x + k * olcek:x + (k + 1) * olcek] = True
        if ch == "Ö":
            for k in (1, 3):
                mk[0:olcek, x + k * olcek:x + (k + 1) * olcek] = True
        if ch == "İ":
            mk[0:olcek, x + 2 * olcek:x + 3 * olcek] = True
        x += (5 + aralik) * olcek
    if kalin:
        k = mk.copy()
        k[:, olcek:] |= mk[:, :-olcek]
        mk = k
    return mk
