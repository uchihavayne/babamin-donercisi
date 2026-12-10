"""Baslik sahnesi: "Bogaz'da gece" -- KODLA cizilmis ozgun piksel sanat (hazir gorsel / yapay zeka yok).

Kullanim:  python3 art/acilis_taslak/sahne_ciz.py [CIKTI_KLASORU] [--onizle DOSYA.png]
  varsayilan cikti: assets/remake/acilis (arka.png + acilis.json "canli" bolumu)

480x270 mantik cozunurlukte cizilir, 2 kat buyutulur (960x540). Her sahne pikseli = oyunun 2x2 HD pikseli.
Tum rastgelelik sabit tohumludur: ayni kod her calistirmada AYNI resmi uretir.
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from piksel import Tuval, rampa, rgb, esik, buyut, yazi_maske  # noqa: E402

W, H = 480, 270
HOR = 100      # karsi kiyinin taban cizgisi (su burada baslar)
KEY = 226      # kaldirimin uzak kenari (su burada biter)
ZEM = 246      # dukkan taban cizgisi

from paletler import *  # noqa: E402,F401,F403
from dukkan import DukkanMixin, TAS, DONER, CELIK  # noqa: E402,F401


def gok_rengi(y):
    """gokyuzu rampasinin y satirindaki (aralikli) rengi"""
    t = np.clip(y / HOR, 0, 1) * (len(GOK) - 1)
    i = int(min(np.floor(t), len(GOK) - 2))
    f = t - i
    return tuple(np.array(GOK[i]) * (1 - f) + np.array(GOK[i + 1]) * f)


class Sahne(DukkanMixin):
    def __init__(self):
        self.s = Tuval(W, H)
        self.rng = np.random.default_rng(20261210)
        self.pencere = []     # uzak kiyi isiklari: [x, y, w, h, kapanir, zemin_renk_int]
        self.ampul = []       # ip isiklari (mantik px)
        self.yildiz = []      # mantik px
        self.ay = (318, 34)
        self.su_pencere = []  # suda isiltilar icin uygun dikdortgenler (HD px)
        self.isik_pen = []    # dukkan ust kat pencereleri (parlama)
        self.isik_spot = []   # tabela lambalari
        self.isik_ic = []     # ic mekan isiklari
        self.isik_lamba = []  # direk lambasi
        self.su_isik_nokta = []
        self.yildiz_renk = []
        self.isik_isitici = []

    # =================================================================== gokyuzu
    def gokyuzu(self):
        s, r = self.s, self.rng
        # alt kisim (sehir isigi) daha genis, ust kisim koyu: rampa aralarini kaydir
        r2 = [GOK[0], GOK[1], GOK[1], GOK[2], GOK[2], GOK[3], GOK[4], GOK[5], GOK[6], GOK[7], GOK[8], GOK[9], GOK[10], GOK[11]]
        s.gradyan(0, 0, W, HOR + 2, r2, "d", bant=0.5)
        # bulutlar: ince, alttan sehir isigiyla aydinlanan
        for cx, cy, rx, ry in [(70, 58, 38, 5), (96, 64, 24, 3), (250, 52, 46, 4), (280, 58, 30, 3), (410, 70, 40, 4), (440, 76, 22, 3), (150, 76, 30, 3)]:
            mk = s.elips_maske(cx, cy, rx, ry) | s.elips_maske(cx - rx // 3, cy - ry // 2, rx // 2, ry) | s.elips_maske(cx + rx // 3, cy - ry // 3, rx // 2, ry)
            ys, xs = np.nonzero(mk)
            top, bot = ys.min(), ys.max()
            t = (ys - top) / max(1, bot - top)
            ren = np.array([(0x28, 0x2c, 0x70), (0x3b, 0x3a, 0x86), (0x62, 0x47, 0x96), (0xa4, 0x58, 0x92), (0xe0, 0x78, 0x8a)], np.float32)
            idx = np.clip((t * (len(ren) - 0.01)).astype(int), 0, len(ren) - 1)
            # sadece gokyuzu cok koyu degilse (alt bulutlar daha acik)
            s.a[ys, xs] = ren[idx] * 0.85 + np.array(gok_rengi(cy)) * 0.15
        # yildizlar
        ay_x, ay_y = self.ay
        sayi = 0
        while sayi < 78:
            x = int(r.integers(2, W - 2))
            y = int(r.integers(2, 82))
            if (x - ay_x) ** 2 + (y - ay_y) ** 2 < 20 ** 2:
                continue
            if x < 222 and y > 40:
                continue
            if y > 40 and x > 340 and r.random() < 0.6:
                continue
            sayi += 1
            ton = r.random()
            c = (255, 244, 200) if ton < 0.35 else ((200, 214, 255) if ton < 0.7 else (236, 234, 255))
            soluk = tuple(np.array(c) * (0.62 if r.random() < 0.55 else 0.85))
            s.nokta(x, y, soluk)
            self.yildiz_renk.append(soluk)
            if r.random() < 0.28:
                s.nokta(x - 1, y, tuple(np.array(c) * 0.4))
                s.nokta(x + 1, y, tuple(np.array(c) * 0.4))
                s.nokta(x, y - 1, tuple(np.array(c) * 0.4))
                s.nokta(x, y + 1, tuple(np.array(c) * 0.4))
                s.nokta(x, y, c)
                self.yildiz_renk[-1] = c
            self.yildiz.append((x, y, 1 if r.random() < 0.8 else 2))
        # hilal
        cx, cy = self.ay
        d1 = s.elips_maske(cx, cy, 11, 11)
        d2 = s.elips_maske(cx + 5, cy - 3, 10, 10)
        hilal = d1 & ~d2
        ys, xs = np.nonzero(hilal)
        t = np.clip((xs - (cx - 11)) / 14.0, 0, 1)
        ren = np.array([(255, 244, 196), (255, 232, 160), (240, 206, 130)], np.float32)
        s.a[ys, xs] = ren[np.clip((t * 2.99).astype(int), 0, 2)]
        s.m[ys, xs] = True
        s.isik(cx, cy, (255, 226, 150), 34, 0.55, 2.2)
        # Turk bayragindan esinli kucuk yildiz (hilalin acik tarafinda)
        s.nokta(cx + 9, cy - 4, (255, 244, 200))
        s.nokta(cx + 8, cy - 4, (255, 226, 150))
        s.nokta(cx + 10, cy - 4, (255, 226, 150))
        s.nokta(cx + 9, cy - 5, (255, 226, 150))
        s.nokta(cx + 9, cy - 3, (255, 226, 150))

    # =================================================================== karsi kiyi
    def siluet(self, x0, x1, taban, renk, yuk, gen, pen_oran, isik_oran, katman, piksel_ort=None):
        """rastgele bina dizisi. dondurur: pencere listesi. katman: 0 uzak, 1 orta, 2 yakin"""
        s, r = self.s, self.rng
        x = x0
        while x < x1:
            w = int(r.integers(gen[0], gen[1] + 1))
            h = int(r.integers(yuk[0], yuk[1] + 1))
            top = taban - h
            s.dik(x, top, w, h + 1, renk)
            ton = int(r.integers(0, 3))
            if r.random() < 0.45:   # egimli cati
                for k in range(w // 2 + 1):
                    s.dik(x + k, top - 1 - k // 2 - (1 if k > 0 else 0) + 0, 1, 1, renk) if False else None
                zi = max(1, w // 2)
                pts = [(x, top), (x + w, top), (x + w // 2, top - zi * 0.8)]
                s.cokgen(pts, renk)
            # ust kenar isigi (ayin / ufuk isigi): 1 px acik cizgi
            soluk = tuple(np.clip(np.array(renk) * 1.28 + 6, 0, 255))
            s.dik(x, top, w, 1, soluk)
            # pencereler
            if h >= 5 and w >= 4:
                for py in range(top + 2, taban - 1, 3 if katman > 0 else 3):
                    for px in range(x + 1, x + w - 1, 2 if katman == 0 else 3):
                        if r.random() < pen_oran:
                            yanik = r.random() < isik_oran
                            if yanik:
                                c = [(255, 214, 120), (255, 190, 90), (255, 232, 160), (255, 160, 70)][int(r.integers(0, 4))]
                                ph = 1 if katman == 0 else 2
                                s.dik(px, py, 1, ph, c)
                                self.pencere.append((px, py, 1, ph, 1 if r.random() < 0.14 else 0, (int(renk[0]) << 16) | (int(renk[1]) << 8) | int(renk[2]), c))
                            elif katman > 0:
                                s.dik(px, py, 1, 2, tuple(np.array(renk) * 0.7))
            x += w + (0 if r.random() < 0.6 else 1)

    def minare(self, cx, taban, ust, renk, parlak):
        s = self.s
        s.dik(cx - 1, ust + 8, 3, taban - ust - 8, renk)         # govde
        s.dik(cx - 2, ust + 7, 5, 2, renk)                         # serefe
        s.dik(cx - 2, ust + 7, 5, 1, parlak)
        s.dik(cx - 1, ust + 10, 3, 1, parlak)
        # sivri uc
        s.cokgen([(cx - 1, ust + 7), (cx + 2, ust + 7), (cx + 1, ust + 2), (cx, ust + 2)], renk)
        s.cokgen([(cx, ust + 2), (cx + 1, ust + 2), (cx, ust - 1)], renk)
        s.nokta(cx, ust - 2, parlak)
        # ince bilezik + kucuk isik
        s.dik(cx - 2, ust + 20, 5, 1, renk)
        s.nokta(cx, ust + 8, (255, 210, 120))   # serefede isik
        self.pencere.append((cx, ust + 8, 1, 1, 0, (int(renk[0]) << 16) | (int(renk[1]) << 8) | int(renk[2]), (255, 210, 120)))

    def cami(self, cx, taban, renk, parlak):
        s = self.s
        # govde
        s.dik(cx - 24, taban - 18, 49, 19, renk)
        s.dik(cx - 24, taban - 18, 49, 1, parlak)
        # yarim kubbeler
        for dx, rx, ry in [(-17, 9, 9), (17, 9, 9), (-9, 7, 7), (9, 7, 7)]:
            mk = s.elips_maske(cx + dx, taban - 17, rx, ry)
            mk[taban - 17:, :] = False
            s.maske_boya(mk, renk)
            ust = s.kontur_maske(mk) & (np.arange(H)[:, None] < taban - 17) & (np.arange(W)[None, :] < cx + dx + 1)
            s.a[ust] = parlak
        # ana kubbe
        mk = s.elips_maske(cx, taban - 18, 15, 15)
        mk[taban - 18:, :] = False
        s.maske_boya(mk, renk)
        ko = s.kontur_maske(mk) & (np.arange(H)[:, None] < taban - 18) & (np.arange(W)[None, :] < cx + 2)
        s.a[ko] = parlak
        # alem (kubbe ucu)
        s.dik(cx, taban - 36, 1, 4, renk)
        s.nokta(cx, taban - 37, parlak)
        # kemerli pencere sirasi (isikli)
        for k in range(-9, 10, 3):
            s.dik(cx + k * 2 - 1, taban - 13, 2, 3, (255, 196, 100) if (k % 2 == 0) else tuple(np.array(renk) * 0.6))
            if k % 2 == 0:
                self.pencere.append((cx + k * 2 - 1, taban - 13, 2, 3, 0, (int(renk[0]) << 16) | (int(renk[1]) << 8) | int(renk[2]), (255, 196, 100)))
        # minareler: dis ikisi uzun, ic ikisi kisa
        for dx, ust in [(-33, taban - 66), (33, taban - 66), (-27, taban - 54), (27, taban - 54)]:
            self.minare(cx + dx, taban, ust, renk, parlak)

    def galata(self, cx, taban, renk, parlak):
        s = self.s
        # kaide + govde
        s.cokgen([(cx - 8, taban), (cx + 8, taban), (cx + 6, taban - 8), (cx - 6, taban - 8)], renk)
        s.dik(cx - 6, taban - 40, 12, 33, renk)
        s.dik(cx - 6, taban - 40, 1, 33, parlak)
        # balkon halkasi
        s.dik(cx - 8, taban - 42, 17, 3, renk)
        s.dik(cx - 8, taban - 42, 17, 1, parlak)
        for k in range(cx - 7, cx + 9, 3):
            s.nokta(k, taban - 41, tuple(np.array(renk) * 0.55))
        # ust silindir
        s.dik(cx - 5, taban - 50, 10, 8, renk)
        s.dik(cx - 5, taban - 50, 1, 8, parlak)
        # konik catinin siyah-mavi cesidi
        s.cokgen([(cx - 6, taban - 50), (cx + 6, taban - 50), (cx + 1, taban - 66), (cx - 1, taban - 66)], tuple(np.array(renk) * 0.92))
        s.dik(cx, taban - 68, 1, 3, renk)
        s.nokta(cx, taban - 69, parlak)
        # pencereler
        for yy in (taban - 36, taban - 29, taban - 22, taban - 15):
            s.dik(cx - 1, yy, 2, 3, (255, 200, 110))
        s.dik(cx - 4, taban - 47, 2, 3, (255, 200, 110))
        s.dik(cx + 2, taban - 47, 2, 3, (255, 200, 110))
        for yy in (taban - 36, taban - 29, taban - 22):
            self.pencere.append((cx - 1, yy, 2, 3, 0, (int(renk[0]) << 16) | (int(renk[1]) << 8) | int(renk[2]), (255, 200, 110)))

    def kiyi(self):
        s, r = self.s, self.rng
        # tepe profili: uzak katman bir tepe gibi yukselir
        uzak = (0x4a, 0x3c, 0x86)
        orta = (0x2e, 0x27, 0x66)
        yakin = (0x1b, 0x18, 0x46)
        # uzak sirt (sis icinde, ufuk rengine yakin)
        for x in range(0, W):
            h = 12 + 6 * np.sin(x / 31.0) + 4 * np.sin(x / 11.0 + 1.3)
            s.dik(x, HOR - int(h), 1, int(h) + 1, uzak)
        self.siluet(214, W, HOR - 4, uzak, (6, 18), (4, 9), 0.5, 0.12, 0)
        # orta katman: tepeye yaslanan evler (bir tepe + cami + kule)
        tepe = np.zeros(W, int)
        for x in range(0, W):
            tepe[x] = int(14 + 8 * np.exp(-((x - 392) / 42.0) ** 2) + 5 * np.exp(-((x - 282) / 26.0) ** 2) + 2 * np.sin(x / 9.0))
        for x in range(214, W):
            s.dik(x, HOR - 2 - tepe[x] // 2, 1, tepe[x] // 2 + 3, orta)
        self.siluet(214, 262, HOR - 2, orta, (8, 18), (4, 9), 0.55, 0.30, 1)
        self.siluet(300, 360, HOR - 2, orta, (8, 20), (4, 9), 0.55, 0.30, 1)
        self.siluet(430, W, HOR - 2, orta, (8, 22), (4, 9), 0.55, 0.30, 1)
        # cami (sag) + galata (orta) tepenin ustunde
        self.cami(392, HOR - 14, orta, (0x5a, 0x4c, 0x9c))
        self.galata(282, HOR - 12, orta, (0x5a, 0x4c, 0x9c))
        # yakin sahil seridi: alcak, koyu, isikli
        s.dik(214, HOR - 3, W - 214, 5, yakin)
        self.siluet(214, W, HOR + 1, yakin, (3, 7), (6, 14), 0.5, 0.45, 2)
        s.dik(214, HOR, W - 214, 2, yakin)

    # =================================================================== su
    def su(self):
        s, r = self.s, self.rng
        # zemin: gokyuzunun aynasi (sikistirilmis), koyulastirilmis
        for y in range(HOR + 1, KEY + 1):
            k = (y - HOR)
            sky_y = max(0.0, HOR - k * 0.55)
            c = np.array(gok_rengi(sky_y), np.float32)
            koyu = 0.55 - 0.18 * min(1.0, k / 90.0)
            c = c * koyu + np.array([6, 9, 34], np.float32) * (1 - koyu) * 0.6
            s.a[y, :, :] = c
            s.m[y, :] = True
        # titresimli degisim: yatay bantlar (kucuk dalga kalibi)
        s.gradyan(0, HOR + 1, W, KEY - HOR, [(0x2a, 0x2a, 0x6a), (0x16, 0x1a, 0x4c), (0x0c, 0x10, 0x34)], "d", bant=0.5,
                  maske=None, f0=0.0, f1=1.0) if False else None
        # aynalama: karsi kiyi silueti suya yansir (dalga kaydirmali, solarak)
        kaynak = s.a[HOR - 46:HOR + 1].copy()
        for k in range(1, 56):
            yy = HOR + k
            sy = HOR - int(k * 0.95)
            if sy < HOR - 45:
                break
            satir = kaynak[sy - (HOR - 46)]
            kay = int(np.round(np.sin(k * 1.9 + 0.7) * (0.6 + k * 0.05)))
            sat = np.roll(satir, kay, axis=0)
            a = 0.62 * (1 - k / 62.0)
            if (k % 3 == 0) and r.random() < 0.4:
                a *= 0.35   # dalga boslugu
            sat = sat * 0.62 + np.array([10, 12, 40], np.float32) * 0.38
            s.a[yy, 214:] = s.a[yy, 214:] * (1 - a) + sat[214:] * a
        # dalga cizgileri: ufukta ince, yakinda genis
        for y in range(HOR + 3, KEY, 2):
            k = (y - HOR) / (KEY - HOR)
            adet = int(2 + 14 * k)
            for _ in range(adet):
                x = int(r.integers(0, W))
                ln = int(2 + r.integers(0, 4 + int(10 * k)))
                parlak = 1.0 + 0.30 * (1 - k * 0.4)
                c = np.clip(s.a[y, min(W - 1, x)] * parlak + np.array([8, 6, 18]), 0, 255)
                s.dik(x, y, ln, 1, tuple(c))
            for _ in range(int(adet * 0.7)):
                x = int(r.integers(0, W))
                ln = int(2 + r.integers(0, 3 + int(8 * k)))
                c = np.clip(s.a[y, min(W - 1, x)] * 0.78, 0, 255)
                s.dik(x, y + 1, ln, 1, tuple(c))

    def su_isiklari(self):
        """karsi kiyi pencerelerinin ve ayin sudaki dikey isiltilari"""
        s, r = self.s, self.rng
        for (x, y, w, h, kap, zem, c) in self.pencere:
            if y < HOR - 30:
                continue
            ay = HOR + (HOR - y)
            uz = int(5 + r.integers(0, 9))
            for k in range(uz):
                yy = ay + k
                if yy > KEY - 4:
                    break
                if k > 1 and r.random() < 0.28 + k * 0.03:
                    continue
                f = (1 - k / uz) * 0.75
                kayma = int(np.round(np.sin((yy) * 1.3 + x * 0.5) * 1.0))
                for dx in range(w):
                    px = x + dx + kayma
                    if 0 <= px < W:
                        s.a[yy, px] = s.a[yy, px] * (1 - f) + np.array(c, np.float32) * f
        # ay yolu
        cx, cy = self.ay
        for k in range(3, 100, 2):
            yy = HOR + 2 + k
            if yy > KEY - 3:
                break
            gen = int(3 + 10 * np.sin(k / 12.0) ** 2 + r.integers(0, 5))
            if r.random() < 0.12 + k * 0.003:
                continue
            f = 0.85 * (1 - k / 118.0)
            x0 = cx - gen // 2 + int(np.round(np.sin(k * 0.9) * 2))
            for dx in range(gen):
                px = x0 + dx
                if 0 <= px < W:
                    s.a[yy, px] = s.a[yy, px] * (1 - f) + np.array((255, 236, 170), np.float32) * f

    # =================================================================== vapur
    def vapur(self, x0, su_y):
        s = self.s
        L = 80
        kara = (0x16, 0x14, 0x30)
        # --- tekne govdesi (pruva sagda, hafif yukselir)
        s.cokgen([(x0, su_y - 6), (x0 + L - 9, su_y - 6), (x0 + L, su_y - 9), (x0 + L - 6, su_y), (x0 + 4, su_y)], kara)
        s.cokgen([(x0, su_y - 6), (x0 + L - 9, su_y - 6), (x0 + L, su_y - 9)], (0x2a, 0x28, 0x4c)) if False else None
        s.dik(x0 + 1, su_y - 6, L - 10, 1, (0x52, 0x4e, 0x86))
        s.dik(x0 + 5, su_y - 2, L - 12, 1, (0x9a, 0x20, 0x30))
        # --- alt guverte (uzun)
        s.dik(x0 + 8, su_y - 13, L - 22, 7, (0x6e, 0x68, 0x92))
        s.dik(x0 + 8, su_y - 13, L - 22, 1, (0xa8, 0xa2, 0xc8))
        s.dik(x0 + 8, su_y - 7, L - 22, 1, (0x46, 0x42, 0x6c))
        for k in range(x0 + 11, x0 + L - 16, 4):
            s.dik(k, su_y - 11, 2, 3, (255, 208, 108))
        # --- ust guverte (daha kisa)
        s.dik(x0 + 18, su_y - 20, L - 44, 7, (0x7c, 0x76, 0xa0))
        s.dik(x0 + 18, su_y - 20, L - 44, 1, (0xb4, 0xae, 0xd2))
        for k in range(x0 + 21, x0 + L - 29, 4):
            s.dik(k, su_y - 18, 2, 3, (255, 222, 128))
        # korkuluk
        for k in range(x0 + 10, x0 + L - 18, 3):
            s.nokta(k, su_y - 14, (0x38, 0x34, 0x5a))
        # --- kopru ustu (pruvaya yakin)
        s.dik(x0 + 50, su_y - 26, 14, 6, (0x84, 0x7e, 0xa8))
        s.dik(x0 + 50, su_y - 26, 14, 1, (0xbc, 0xb6, 0xdc))
        for k in range(x0 + 52, x0 + 63, 3):
            s.dik(k, su_y - 24, 2, 2, (255, 238, 160))
        # --- baca: kirmizi govde, siyah uc, beyaz serit
        s.dik(x0 + 34, su_y - 33, 9, 13, (0xb0, 0x24, 0x30))
        s.dik(x0 + 34, su_y - 33, 9, 3, (0x14, 0x10, 0x1c))
        s.dik(x0 + 34, su_y - 28, 9, 1, (0xe8, 0xe0, 0xe8))
        s.dik(x0 + 34, su_y - 33, 2, 13, (0xd8, 0x44, 0x48)) if False else None
        s.dik(x0 + 41, su_y - 30, 2, 10, (0x78, 0x14, 0x24))
        # --- direkler + isiklar
        s.dik(x0 + 57, su_y - 36, 1, 10, (0x1c, 0x18, 0x2c))
        s.nokta(x0 + 57, su_y - 37, (255, 244, 190))
        s.dik(x0 + 9, su_y - 22, 1, 9, (0x1c, 0x18, 0x2c))
        s.nokta(x0 + 9, su_y - 23, (255, 96, 76))
        # --- yansima
        for k in range(1, 30):
            yy = su_y + k
            if yy >= KEY - 2:
                break
            sy = su_y - int(k * 0.95)
            kay = int(np.round(np.sin(k * 2.1 + x0) * 1.2))
            satir = s.a[sy].copy()
            a = 0.5 * (1 - k / 30.0) * (0.35 if k % 3 == 0 else 1.0)
            xs = slice(x0 + 1, x0 + L)
            kes = np.roll(satir, kay, axis=0)[xs]
            kes = kes * 0.7 + np.array([12, 14, 44], np.float32) * 0.3
            s.a[yy, xs] = s.a[yy, xs] * (1 - a) + kes * a
        # --- dalga izi
        for k in range(8):
            s.dik(x0 + L - 2 + k * 2, su_y - 1 + k % 2, 3, 1, (0xb0, 0xb8, 0xe0) if k < 3 else (0x60, 0x68, 0xa8))
        for k in range(12):
            s.dik(x0 - 3 - k * 3, su_y + (k % 2), 3, 1, (0x50, 0x58, 0x98))
        s.isik(x0 + 36, su_y - 14, (255, 190, 100), 42, 0.22, 2.0, ry=15)


    def su_isiltilari(self):
        """suya serpilmis yildiz / sehir isigi kivilcimlari (sabit; canli olanlar oyunda ustune biner)"""
        s, r = self.s, self.rng
        for _ in range(150):
            x = int(r.integers(214, W))
            y = int(r.integers(HOR + 4, KEY - 3))
            k = (y - HOR) / (KEY - HOR)
            if r.random() < 0.35 + 0.5 * k:
                continue
            c = [(0xb8, 0xc8, 0xff), (0x9a, 0xb0, 0xf0), (0xff, 0xe0, 0xa8)][int(r.integers(0, 3))]
            f = 0.55 - 0.25 * k
            ln = 1 + int(r.integers(0, 2 + int(3 * k)))
            for dx in range(ln):
                if x + dx < W:
                    s.a[y, x + dx] = s.a[y, x + dx] * (1 - f) + np.array(c, np.float32) * f

    def yelkenli(self, x, y):
        s = self.s
        s.cokgen([(x, y), (x + 14, y), (x + 12, y + 2), (x + 2, y + 2)], (0x16, 0x12, 0x2a))
        s.dik(x + 7, y - 14, 1, 14, (0x16, 0x12, 0x2a))
        s.cokgen([(x + 8, y - 13), (x + 8, y - 1), (x + 14, y - 1)], (0xb8, 0xb0, 0xd2))
        s.cokgen([(x + 8, y - 13), (x + 8, y - 1), (x + 10, y - 1)], (0x7a, 0x74, 0xa4))
        s.cokgen([(x + 6, y - 11), (x + 6, y - 1), (x + 1, y - 1)], (0x8a, 0x84, 0xb0))
        s.nokta(x + 7, y - 15, (255, 236, 170))
        for k in range(1, 7):
            f = 0.4 * (1 - k / 7.0)
            if k % 2 == 0:
                s.a[y + 2 + k, x + 1:x + 13] = s.a[y + 2 + k, x + 1:x + 13] * (1 - f) + np.array([150, 150, 210], np.float32) * f * 0.5

    def tekne(self, x, y):
        s = self.s
        s.cokgen([(x, y - 3), (x + 22, y - 3), (x + 19, y + 1), (x + 4, y + 1)], (0x16, 0x12, 0x2a))
        s.dik(x + 1, y - 3, 20, 1, (0x4a, 0x42, 0x72))
        s.dik(x + 6, y - 8, 6, 5, (0x2a, 0x22, 0x44))
        s.dik(x + 7, y - 7, 2, 2, (255, 200, 100))
        s.dik(x + 15, y - 13, 1, 10, (0x16, 0x12, 0x2a))
        s.dik(x + 14, y - 14, 3, 2, (255, 214, 130))
        s.isik(x + 15, y - 13, (255, 200, 110), 14, 0.7, 2.0)
        for k in range(1, 9):
            f = 0.5 * (1 - k / 9.0)
            sh = int(np.round(np.sin(k * 2.3 + x) * 1))
            if k % 2 == 0:
                s.a[y + 1 + k, x + 2 + sh:x + 20 + sh] = s.a[y + 1 + k, x + 2 + sh:x + 20 + sh] * (1 - f) + np.array([255, 190, 100], np.float32) * f * 0.35
        self.su_isik_nokta.append((x + 15, y - 12))

    # =================================================================== on plan zemini
    def kaldirim(self):
        s, r = self.s, self.rng
        s.dik(0, KEY, W, H - KEY, (0x10, 0x0e, 0x26))
        y = KEY
        sira = 0
        while y < H:
            kh = int(round(3.6 + (y - KEY) * 0.11))
            kh = min(kh, H - y)
            tw = int(round(7 + (y - KEY) * 0.21))
            x = -int(r.integers(0, tw))
            while x < W:
                ww = int(tw + r.integers(-2, 3))
                base = [(0x22, 0x20, 0x4a), (0x2a, 0x28, 0x56), (0x31, 0x2e, 0x62), (0x28, 0x26, 0x52), (0x38, 0x34, 0x6c)][int(r.integers(0, 5))]
                x0, x1 = max(x, 0), min(x + ww - 1, W)
                if x1 > x0 and kh > 1:
                    s.dik(x0, y, x1 - x0, kh - 1, base)
                    s.dik(x0, y, x1 - x0, 1, tuple(np.clip(np.array(base) * 1.32 + 7, 0, 255)))
                    if ww > 6 and kh > 3:
                        s.nokta(x0, y + 1, tuple(np.clip(np.array(base) * 1.18 + 4, 0, 255)))
                    if r.random() < 0.3 and x1 - x0 > 4:
                        s.dik(x0 + int(r.integers(1, x1 - x0 - 2)), y + 1 + int(r.integers(0, max(1, kh - 2))), 2, 1, tuple(np.array(base) * 0.78))
                x += ww
            y += kh
            sira += 1
        # uzak kenar tas siniri
        s.dik(0, KEY - 1, W, 2, (0x3a, 0x36, 0x6e))
        s.dik(0, KEY - 1, W, 1, (0x66, 0x5e, 0x9c))

    # =================================================================== dukkan
    def cini_duvar(self, x, y, w, h):
        s, r = self.s, self.rng
        for ty in range(y, y + h, 5):
            for tx in range(x, x + w, 7):
                ton = int(r.integers(1, 4))
                c = TURKUAZ[ton]
                s.dik(tx, ty, 6, 4, c)
                s.dik(tx, ty, 6, 1, TURKUAZ[min(ton + 1, 4)])
                if r.random() < 0.1:
                    s.nokta(tx + 2, ty + 2, TURKUAZ[4])
                s.dik(tx + 6, ty, 1, 5, (0x0c, 0x24, 0x38))
                s.dik(tx, ty + 4, 7, 1, (0x0c, 0x24, 0x38))

    def dukkan_ciz(self):
        s, r = self.s, self.rng
        BX0, BX1 = -4, 214
        IX0, IX1, IY0, IY1 = 22, 198, 173, 222
        TY0, TY1 = 152, 173
        # --- duvar
        self.tas_doku(BX0, 62, BX1 - BX0, ZEM - 62, TAS, kurs=(5, 6), tas=(10, 16))
        # --- ic mekan (once; tente ve tezgah ustune gelir)
        s.dik(IX0 - 2, IY0 - 2, IX1 - IX0 + 4, IY1 - IY0 + 3, AHSAP[1])
        s.dik(IX0, IY0, IX1 - IX0, IY1 - IY0, (0x2e, 0x1a, 0x2c))
        s.gradyan(IX0, IY0, IX1 - IX0, 24, [(0x24, 0x12, 0x22), (0x40, 0x22, 0x2e), (0x5a, 0x32, 0x36)], "d", bant=0.5)
        self.cini_duvar(IX0, 196, IX1 - IX0, 26)
        s.dik(IX0, 194, IX1 - IX0, 2, AHSAP[4])
        s.dik(IX0, 194, IX1 - IX0, 1, AHSAP[5])
        self.kilim(80, 180, 14, 16)
        self.raf(148, 190, 48)
        self.raf(148, 206, 48)
        self.doner(48, 187, 212)
        self.avize(134, 177)
        self.avize(68, 177)
        self.daiy(116, 221)
        self.tezgah_on(IX0, IX1, 221, ZEM)
        # --- direkler: ince kabartma
        s.dik(IX0 - 3, 152, 1, ZEM - 152, TAS[6])
        s.dik(IX1 + 2, 152, 1, ZEM - 152, TAS[1])
        # --- sag duvar kenari: golge + yagmur borusu
        for k in range(4):
            s.a[62:ZEM, BX1 - 1 - k] *= (0.62 + 0.09 * k)
        s.dik(BX1 - 8, 66, 3, ZEM - 66, (0x28, 0x26, 0x40))
        s.dik(BX1 - 8, 66, 1, ZEM - 66, (0x6a, 0x66, 0x92))
        for yy in (90, 130, 170, 210):
            s.dik(BX1 - 9, yy, 5, 2, (0x1a, 0x18, 0x2c))
        # --- cati
        self.cati(BX0 - 4, BX1 + 4, 44, 63)
        self.baca(176, 31)
        # --- ust kat
        self.pencere_ust(36, 68, True)
        self.pencere_ust(110, 68, False)
        self.pencere_ust(184, 68, True)
        # --- tabela + tente
        self.tabela(40, 102, 140, 46)
        self.tente(TY0, TY1, 18, 202, 12, 208)
        # --- ip isiklari (tente altinda)
        for i in range(7):
            bx = 35 + i * 23
            by = 184
            s.dik(bx, TY1 + 5, 1, 4, (0x30, 0x24, 0x24))
            s.dik(bx - 1, by - 1, 3, 3, (255, 244, 196))
            s.nokta(bx, by, (255, 255, 240))
            self.ampul.append((bx, by))
        # --- sarmasik
        self.sarmasik([(6, 246), (9, 222), (8, 192), (11, 160), (8, 130), (11, 100), (20, 80), (34, 68)], 330, sag_sinir=42)
        # --- bayrak
        self.bayrak(212, 22)

    def islak_yansima(self, x0, x1, y_taban, satir, guc=0.3):
        """taban cizgisinin altina yaris sonuk, dalgali ayna (islak kaldirim)"""
        s = self.s
        for k in range(1, satir + 1):
            src = y_taban - k
            dst = y_taban + k
            if dst >= H or src < 0:
                break
            kay = int(np.round(np.sin(k * 1.7 + 0.5) * (1 + k * 0.08)))
            a = guc * (1 - k / (satir + 1.0)) * (0.55 if k % 3 == 0 else 1.0)
            kes = np.roll(s.a[src, x0:x1], kay, axis=0)
            s.a[dst, x0:x1] = s.a[dst, x0:x1] * (1 - a) + kes * a

    def dis_nesneler(self):
        s = self.s
        self.korkuluk(218, W, 234)
        for x in (276, 336, 404, 462):
            self.kazik(x, 247)
        self.direk_lamba(238, 124, 248)
        self.masa(380, 248)
        self.kedi(330, 253)
        self.islak_yansima(0, 214, ZEM, 14, 0.34)

    def isiklar(self):
        s = self.s
        for (x, y, w, h, kap, zem, c) in self.pencere:
            s.isik(x + w / 2, y + h / 2, c, 4.5, 0.30, 2.0)
        for (x, y, w, h) in self.isik_pen:
            s.isik_dik(x, y, w, h, (255, 190, 100), yayil=5, guc=0.9)
            s.isik(x + w / 2, y + h / 2, (255, 190, 100), 34, 0.16, 2.0)
        for (x, y) in self.isik_spot:
            s.isik(x, y + 6, (255, 236, 170), 18, 0.26, 2.0, ry=22)
        for (x, y) in self.isik_ic:
            s.isik(x, y, (255, 170, 70), 30, 0.30, 1.8, ry=24)
        for (x, y) in self.isik_isitici:
            s.isik(x, y, (255, 120, 40), 22, 0.55, 2.0, ry=26)
        for (x, y) in self.ampul:
            s.isik(x, y, (255, 208, 120), 12, 0.70, 1.6)
        for (x, y) in self.isik_lamba:
            s.isik(x, y, (255, 214, 130), 46, 0.52, 1.8, ry=54)
        # dukkan onunden kaldirima sicak sizinti
        s.isik(112, 258, (255, 140, 60), 130, 0.34, 1.5, ry=24)
        s.isik(238, 244, (255, 200, 110), 36, 0.28, 1.6, ry=12)

    # =================================================================== disa aktar
    def canli_veri(self):
        yil = [[x * 2, y * 2, b] for (x, y, b) in self.yildiz]
        pen = [[x * 2, y * 2, w * 2, h * 2, kap, zem] for (x, y, w, h, kap, zem, c) in self.pencere if x >= 214]
        amp = [[x * 2 + 1, y * 2 + 1] for (x, y) in self.ampul]
        return {
            "yildiz": yil, "isik": pen, "ampul": amp,
            "ay": [self.ay[0], self.ay[1]],
            "su": [[440, 214, 676, 300], [440, 300, 676, 440]],
            "kayan": [440, 700, 12, 60],
        }

    def bitir(self, cikti, onizle=None, renk_sayisi=128):
        from PIL import Image
        a, isik = self.s.a, self.s.i
        img = np.clip(a + isik, 0, 255)
        # parlama bolgelerinde Bayer titresimi; ama yazi / kenar gibi ince ayrintilarda YOK (okunakli kalsin)
        mx = a.copy()
        mn = a.copy()
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                kay = np.roll(np.roll(a, dy, axis=0), dx, axis=1)
                mx = np.maximum(mx, kay)
                mn = np.minimum(mn, kay)
        kenar = ((mx - mn).max(axis=2) > 46)
        kuvvet = np.clip(isik.sum(axis=2) / 90.0, 0, 1) * (~kenar)
        img = img + (esik(0, 0, W, H)[..., None] - 0.5) * 20.0 * kuvvet[..., None]
        # hafif vinyet
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        d = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
        img = img * (1 - 0.20 * np.clip(d - 0.55, 0, 1) ** 1.5)[..., None]
        q = Image.fromarray(np.clip(img + 0.5, 0, 255).astype(np.uint8)).quantize(colors=renk_sayisi, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        sonuc = np.array(q.convert("RGB"))
        # canli yildiz capalari: siluetin / binanin ARKASINDA kalanlar ayiklanir, kalanlarin merkez pikseli sonradan tam renkte damgalanir
        kalan, kalan_renk = [], []
        for (x, y, b), c in zip(self.yildiz, self.yildiz_renk):
            if np.abs(self.s.a[y, x] - np.array(c, np.float32)).max() > 2:
                continue
            sonuc[y, x] = np.clip(np.array(c), 0, 255).astype(np.uint8)
            kalan.append((x, y, b))
            kalan_renk.append(c)
        self.yildiz, self.yildiz_renk = kalan, kalan_renk
        arr = buyut(sonuc, 2)
        os.makedirs(cikti, exist_ok=True)
        Image.fromarray(arr).save(os.path.join(cikti, "arka.png"), optimize=True)
        if onizle:
            Image.fromarray(sonuc).save(onizle)
        return sonuc


ISILTI = [[0.50, 0.08, 0.0], [0.39, 0.22, 0.9], [0.61, 0.22, 1.7], [0.29, 0.45, 2.4], [0.76, 0.45, 3.1], [0.50, 0.47, 3.9], [0.31, 0.85, 4.6], [0.66, 0.85, 5.3]]


def json_yaz(cikti, canli):
    yol = os.path.join(cikti, "acilis.json")
    veri = {
        "hd": 2,
        "boyut": [960, 540],
        "dugme": {"kirmizi": [0, 0, 202, 64, 32], "kirmizi_sade": [0, 66, 202, 64, 32], "koyu": [0, 132, 188, 48, 26], "koyu_sade": [0, 182, 188, 48, 26]},
        "aion": {"w": 682, "h": 340, "pay": 40, "isilti": ISILTI},
        "canli": canli,
    }
    with open(yol, "w") as f:
        json.dump(veri, f, separators=(",", ":"))


def main():
    cikti = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "remake", "acilis")
    onizle = None
    a = sys.argv[1:]
    if "--onizle" in a:
        i = a.index("--onizle")
        onizle = a[i + 1]
        del a[i:i + 2]
    if a:
        cikti = a[0]
    sc = Sahne()
    sc.gokyuzu()
    sc.kiyi()
    sc.su()
    sc.su_isiklari()
    sc.vapur(256, 132)
    sc.tekne(300, 178)
    sc.yelkenli(270, 160)
    sc.su_isiltilari()
    sc.kaldirim()
    sc.dukkan_ciz()
    sc.dis_nesneler()
    sc.isiklar()
    sc.bitir(cikti, onizle)
    import arayuz_ciz
    arayuz_ciz.dugme_dosyasi(cikti)
    arayuz_ciz.logo_dosyalari(cikti)
    json_yaz(cikti, sc.canli_veri())
    print("tamam:", os.path.abspath(cikti))


if __name__ == "__main__":
    main()
