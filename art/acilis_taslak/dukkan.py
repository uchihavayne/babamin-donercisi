"""On plan: dukkan cephesi, tente, tabela, ic mekan (doner, Dayi), korkuluk, lamba, masa, kedi. (sahne_ciz.Sahne'ye karisir)"""
import numpy as np

from piksel import yazi_maske, esik, rampa

H, W = 270, 480

# --- bu dosyaya ozel paletler
TAS = rampa("#241a33", "#31223f", "#432c4a", "#5a3a52", "#744c5c", "#936a68", "#b78d76")
DONER = rampa("#2b1208", "#4a2010", "#6e3414", "#94501c", "#b87028", "#d8923a", "#f0b858")
CELIK = rampa("#2a2a40", "#45465e", "#6a6c86", "#9496ae", "#c4c6d8")


def mix(a, b, t):
    return tuple(np.array(a, np.float32) * (1 - t) + np.array(b, np.float32) * t)


class DukkanMixin:
    # ----------------------------------------------------------- yazi
    def yazi(self, x, y, metin, olcek, ust, alt, kontur, golge=None, aralik=1, kalin=False):
        s = self.s
        mk = yazi_maske(metin, olcek, aralik, kalin)
        h, w = mk.shape
        ust_pay = 2 * olcek
        cap = 7 * olcek
        tam = np.zeros((H, W), bool)
        tam[y:y + h, x:x + w] = mk[: H - y, : W - x] if y + h <= H and x + w <= W else mk[: max(0, H - y), : max(0, W - x)]
        if golge is not None:
            for dx, dy in ((1, 1), (1, 2)):
                sh = np.zeros_like(tam)
                sh[dy:, dx:] = tam[:-dy, :-dx]
                s.maske_boya(sh & ~tam, golge)
        ko = s.kontur_maske(tam, 1)
        s.maske_boya(ko, kontur)
        ys, xs = np.nonzero(tam)
        rel = (ys - (y + ust_pay)) / max(1, cap)
        renk = np.where((rel < 0.2)[:, None], np.array(ust, np.float32)[None, :] * 1.0 + 30,
                        np.where((rel < 0.62)[:, None], np.array(ust, np.float32)[None, :], np.array(alt, np.float32)[None, :]))
        s.a[ys, xs] = np.clip(renk, 0, 255)
        s.m[ys, xs] = True
        return w

    # ----------------------------------------------------------- tas / bina
    def tas_doku(self, x, y, w, h, ramp, kurs=(5, 6), tas=(9, 15), acik=0):
        s, r = self.s, self.rng
        s.dik(x, y, w, h, ramp[0])
        yy = y
        while yy < y + h:
            kh = min(int(r.integers(kurs[0], kurs[1] + 1)), y + h - yy)
            xx = x - int(r.integers(0, 8))
            while xx < x + w:
                tw = int(r.integers(tas[0], tas[1] + 1))
                idx = int(np.clip(2 + acik + r.integers(-1, 2), 1, len(ramp) - 2))
                x0, x1 = max(xx, x), min(xx + tw - 1, x + w)
                if x1 > x0 and kh > 1:
                    s.dik(x0, yy, x1 - x0, kh - 1, ramp[idx])
                    s.dik(x0, yy, x1 - x0, 1, ramp[min(idx + 1, len(ramp) - 1)])
                    if r.random() < 0.25:
                        s.dik(x0 + int(r.integers(0, max(1, x1 - x0 - 2))), yy + 1 + int(r.integers(0, max(1, kh - 2))), 2, 1, ramp[max(idx - 1, 0)])
                xx += tw
            yy += kh

    def cati(self, x0, x1, y0, y1):
        s, r = self.s, self.rng
        s.dik(x0, y0, x1 - x0, y1 - y0, CATI_[0])
        sat = 0
        for y in range(y0, y1, 3):
            off = 3 if sat % 2 else 0
            for x in range(x0 - off, x1, 6):
                xa, xb = max(x, x0), min(x + 5, x1)
                if xb <= xa:
                    continue
                k = (y - y0) / max(1, y1 - y0)
                idx = int(np.clip(1 + k * 3 + r.integers(-1, 2), 1, 5))
                s.dik(xa, y, xb - xa, 2, CATI_[idx])
                s.dik(xa, y, xb - xa, 1, CATI_[min(idx + 1, 5)])
            sat += 1
        # sirt (en ust) ve saçak golgesi
        s.dik(x0, y0, x1 - x0, 2, CATI_[5])
        s.dik(x0, y0 + 2, x1 - x0, 1, CATI_[2])
        s.dik(x0 - 3, y1 - 2, x1 - x0 + 6, 3, (0x2a, 0x14, 0x1c))
        s.dik(x0 - 3, y1 - 2, x1 - x0 + 6, 1, (0x7a, 0x3a, 0x34))
        # saçak altı gölgesi (duvara)
        for k in range(5):
            f = 0.55 - k * 0.11
            s.a[y1 + 1 + k, x0:x1] *= (1 - f)

    def baca(self, x, y):
        s = self.s
        s.dik(x, y, 9, 15, (0x5a, 0x30, 0x34))
        for k in range(0, 15, 3):
            s.dik(x, y + k, 9, 1, (0x42, 0x22, 0x2a))
        s.dik(x, y, 1, 15, (0x82, 0x4a, 0x42))
        s.dik(x - 1, y - 2, 11, 3, (0x3a, 0x1c, 0x26))
        s.dik(x - 1, y - 2, 11, 1, (0x76, 0x44, 0x40))

    # ----------------------------------------------------------- pencere
    def kemer_maske(self, x, y, w, h):
        s = self.s
        mk = np.zeros((H, W), bool)
        mk[y + w // 2:y + h, x:x + w] = True
        mk |= s.elips_maske(x + w / 2 - 0.5, y + w / 2, w / 2, w / 2) & (np.arange(H)[:, None] <= y + w // 2)
        return mk

    def pencere_ust(self, cx, y, yanik, panjur=True, saksi=True):
        s, r = self.s, self.rng
        w, h = 16, 24
        x = cx - w // 2
        # panjurlar
        if panjur:
            for dx in (-9, w + 1):
                px = x + dx
                s.dik(px, y + 4, 6, h - 4, TURKUAZ_[1])
                for k in range(y + 5, y + h, 3):
                    s.dik(px, k, 6, 1, TURKUAZ_[2])
                    s.dik(px, k + 1, 6, 1, TURKUAZ_[0])
                s.dik(px, y + 4, 1, h - 4, TURKUAZ_[3])
        # tas cerceve
        dis = self.kemer_maske(x - 2, y - 2, w + 4, h + 3)
        s.maske_boya(dis, TAS[5])
        ko = s.kontur_maske(dis)
        s.maske_boya(ko, TAS[1])
        ic = self.kemer_maske(x, y, w, h)
        ys, xs = np.nonzero(ic)
        if yanik:
            t = (ys - y) / h
            ren = np.array([(255, 226, 150), (255, 200, 106), (250, 168, 78), (226, 126, 58)], np.float32)
            idx = np.clip((t * 3.99).astype(int), 0, 3)
            s.a[ys, xs] = ren[idx]
        else:
            t = (ys - y) / h
            ren = np.array([(0x2c, 0x3c, 0x7c), (0x24, 0x30, 0x6c), (0x1a, 0x24, 0x56)], np.float32)
            s.a[ys, xs] = ren[np.clip((t * 2.99).astype(int), 0, 2)]
            # ay yansimasi: capraz parlak seritler
            for k in range(0, 10):
                if 0 <= x + 3 + k < W:
                    s.nokta(x + 12 - k, y + 6 + k, (0x6a, 0x7c, 0xc4))
            for k in range(0, 6):
                s.nokta(x + 14 - k, y + 12 + k, (0x5a, 0x6a, 0xb0))
        s.m[ys, xs] = True
        # kayitlar
        s.dik(cx, y + 3, 1, h - 3, TAS[1])
        s.dik(x, y + h // 2 + 2, w, 1, TAS[1])
        if yanik:
            # perde: yan koselerde koyu kirmizi ucgenler
            s.cokgen([(x, y + 4), (x + 4, y + 4), (x, y + 14)], (0x9a, 0x28, 0x34))
            s.cokgen([(x + w, y + 4), (x + w - 4, y + 4), (x + w, y + 14)], (0x9a, 0x28, 0x34))
            s.dik(x + 5, y + 16, 6, 2, (0x50, 0x26, 0x20))  # saksi
            s.dik(x + 6, y + 13, 4, 3, (0x2e, 0x7a, 0x34))
        # denizlik
        s.dik(x - 3, y + h, w + 6, 2, TAS[6])
        s.dik(x - 3, y + h + 2, w + 6, 1, TAS[1])
        # cicek sandigi
        if saksi:
            s.dik(x - 2, y + h + 3, w + 4, 4, AHSAP_[2])
            s.dik(x - 2, y + h + 3, w + 4, 1, AHSAP_[4])
            for k in range(x - 1, x + w + 2, 2):
                s.nokta(k, y + h + 2, YESIL_[3])
                s.nokta(k + (1 if r.random() < .5 else 0), y + h + 1, YESIL_[int(r.integers(2, 5))])
                if r.random() < 0.7:
                    s.nokta(k, y + h + (0 if r.random() < 0.5 else 1), [(0xe8, 0x3a, 0x44), (0xff, 0x7a, 0x9a), (0xff, 0xd0, 0x40)][int(r.integers(0, 3))])
        if yanik:
            self.isik_pen.append((x, y, w, h))

    # ----------------------------------------------------------- tabela
    def tabela(self, x, y, w, h):
        s = self.s
        # ahsap cerceve + ince altin cizgi + duz kirmizi zemin (ust kenarda ince aydinlik)
        s.dik(x - 1, y - 1, w + 2, h + 2, (0x14, 0x08, 0x08))
        s.dik(x, y, w, h, AHSAP_[1])
        s.dik(x + 1, y + 1, w - 2, h - 2, ALTIN_[2])
        s.dik(x + 2, y + 2, w - 4, h - 4, (0x14, 0x08, 0x08))
        s.dik(x + 3, y + 3, w - 6, h - 6, KIRMIZI_[2])
        s.dik(x + 3, y + 3, w - 6, 3, KIRMIZI_[3])
        s.dik(x + 3, y + h - 8, w - 6, 5, KIRMIZI_[1])
        for cx_, cy_ in ((x + 5, y + 5), (x + w - 6, y + 5), (x + 5, y + h - 6), (x + w - 6, y + h - 6)):
            s.nokta(cx_, cy_, ALTIN_[4])
        cx = x + w // 2
        t1 = "BABAMIN"
        tw1 = len(t1) * 12 - 2 + 2
        self.yazi(cx - tw1 // 2, y + 5 - 4, t1, 2, (0xff, 0xf4, 0xd6), (0xe6, 0xcc, 0xa0), (0x3a, 0x08, 0x10), golge=(0x24, 0x04, 0x0a), kalin=False)
        for sx in (cx - tw1 // 2 - 11, cx + tw1 // 2 + 6):
            self.hilal_kucuk(sx, y + 17)
        t2 = "DÖNERCİSİ"
        tw2 = len(t2) * 12 - 2
        self.yazi(cx - tw2 // 2, y + 25 - 4, t2, 2, (0xff, 0xd8, 0x60), (0xe0, 0x96, 0x2a), (0x3a, 0x08, 0x10), golge=(0x24, 0x04, 0x0a))
        # ust spot lambalar
        for lx in (x + 14, x + w - 15):
            s.dik(lx - 1, y - 6, 3, 1, (0x20, 0x14, 0x18))
            s.dik(lx, y - 5, 1, 4, (0x20, 0x14, 0x18))
            s.dik(lx - 2, y - 2, 5, 2, (0x30, 0x24, 0x28))
            s.dik(lx - 1, y, 3, 1, (255, 236, 170))
            self.isik_spot.append((lx, y + 1))

    def hilal_kucuk(self, x, y):
        s = self.s
        # 5x5 hilal + nokta yildiz
        for (dx, dy) in ((1, 0), (2, 0), (0, 1), (0, 2), (0, 3), (1, 4), (2, 4)):
            s.nokta(x + dx, y + dy - 2, ALTIN_[4])
        s.nokta(x + 4, y, ALTIN_[3])
        s.nokta(x + 3, y, ALTIN_[2])

    # ----------------------------------------------------------- tente
    def tente(self, ty0, ty1, xt0, xt1, xb0, xb1):
        s = self.s
        n = 16
        # ust kiris
        s.dik(xb0 - 2, ty0 - 3, xb1 - xb0 + 4, 3, AHSAP_[3])
        s.dik(xb0 - 2, ty0 - 3, xb1 - xb0 + 4, 1, AHSAP_[5])
        s.dik(xb0 - 2, ty0, xb1 - xb0 + 4, 1, AHSAP_[0])
        for i in range(n):
            tx0 = xt0 + (xt1 - xt0) * i / n
            tx1 = xt0 + (xt1 - xt0) * (i + 1) / n
            bx0 = xb0 + (xb1 - xb0) * i / n
            bx1 = xb0 + (xb1 - xb0) * (i + 1) / n
            kirmizi = i % 2 == 0
            rmp = KIRMIZI_ if kirmizi else KREM_
            for y in range(ty0 + 1, ty1 + 1):
                t = (y - ty0) / (ty1 - ty0)
                xa = tx0 + (bx0 - tx0) * t
                xb = tx1 + (bx1 - tx1) * t
                idx = 1 if t < 0.22 else (2 if t < 0.55 else (3 if t < 0.85 else 4))
                if not kirmizi:
                    idx = min(4, idx + 0)
                c = rmp[idx]
                xa_i, xb_i = int(round(xa)), int(round(xb))
                s.dik(xa_i, y, max(1, xb_i - xa_i), 1, c)
                # sag kenarda ince golge (kumas kivrimi)
                s.dik(xb_i - 1, y, 1, 1, rmp[max(0, idx - 1)])
            # valans (tente ucu): yarim elips
            cxm = (bx0 + bx1) / 2
            rx = (bx1 - bx0) / 2
            mk = s.elips_maske(cxm - 0.5, ty1, rx, 5.5)
            mk[:ty1 + 1, :] = False
            s.maske_boya(mk, rmp[4] if kirmizi else rmp[4])
            kn = s.kontur_maske(mk)
            kn[:ty1 + 1, :] = False
            s.maske_boya(kn, KIRMIZI_[1] if kirmizi else KREM_[1])
            # valans golgesi (alt yarim koyu)
            sh = mk.copy()
            sh[: ty1 + 3, :] = False
            s.a[sh] = np.array(rmp[3], np.float32)
        # tente altina dusen golge
        for k in range(1, 9):
            f = 0.6 * (1 - k / 9.0) ** 1.4
            s.a[ty1 + 6 + k, xb0:xb1] *= (1 - f)

    # ----------------------------------------------------------- ic mekan
    def doner(self, cx, top, bot):
        s, r = self.s, self.rng
        # iskele ucu + sis
        s.dik(cx, top - 10, 1, bot - top + 14, (0x8a, 0x8c, 0xa4))
        s.dik(cx - 1, top - 11, 3, 2, (0xc4, 0xc6, 0xd8))
        # et govdesi
        for y in range(top, bot + 1):
            t = (y - top) / (bot - top)
            hw = 5.2 + 4.8 * (1 - t) ** 0.9 + 0.7 * np.sin(t * 8.0)
            xa = int(round(cx - hw))
            xb = int(round(cx + hw))
            band = 0.10 * np.sin(t * 26.0)
            for x in range(xa, xb + 1):
                u = (x - cx) / hw
                b = 0.46 + 0.34 * (u * 0.75 + 0.25) + band + r.normal(0, 0.035)
                idx = int(np.clip(b * 7.2, 0, 6))
                s.nokta(x, y, DONER[idx])
            s.nokta(xa, y, DONER[0])
            s.nokta(xb, y, DONER[1])
        # yaglı parlak noktalar
        for _ in range(16):
            y = int(r.integers(top + 3, bot - 2))
            t = (y - top) / (bot - top)
            hw = 5.2 + 4.8 * (1 - t) ** 0.9
            x = int(cx + r.uniform(-hw * 0.6, hw * 0.8))
            s.nokta(x, y, DONER[6])
        # damlama tepsisi
        s.elips(cx, bot + 2, 10, 2, (0x4a, 0x4c, 0x66))
        s.dik(cx - 10, bot + 2, 21, 1, (0x9a, 0x9c, 0xb4))
        s.dik(cx - 6, bot + 1, 13, 1, (0xff, 0x9a, 0x3a))
        # kizdirici panel (sag)
        px = cx + 14
        s.dik(px, top + 2, 8, bot - top + 6, (0x2a, 0x2a, 0x40))
        s.dik(px + 1, top + 3, 6, bot - top + 4, (0x3a, 0x14, 0x0c))
        for k in range(top + 4, bot + 6, 3):
            s.dik(px + 1, k, 6, 2, (0xe8, 0x84, 0x28) if (k // 3) % 2 else (0xd0, 0x62, 0x20))
            s.dik(px + 1, k, 6, 1, (0xff, 0xb4, 0x50))
        self.isik_isitici.append((px + 4, (top + bot) // 2))

    def kilim(self, x, y, w, h):
        s = self.s
        s.dik(x, y, w, h, (0x7a, 0x1c, 0x28))
        s.dik(x, y, w, 1, (0xc8, 0x40, 0x44))
        s.dik(x, y + 1, w, 1, (0x20, 0x34, 0x6a))
        s.dik(x, y + h - 2, w, 1, (0x20, 0x34, 0x6a))
        cx, cy = x + w // 2, y + h // 2
        for k in range(0, 5):
            ren = [(0xf2, 0xc4, 0x4a), (0x20, 0x34, 0x6a), (0xd8, 0x48, 0x4a), (0xf2, 0xc4, 0x4a), (0x20, 0x34, 0x6a)][k]
            for dx in range(-(5 - k), 6 - k):
                for dy in range(-(5 - k) + abs(dx), 6 - k - abs(dx)):
                    pass
        # elmas (ic ice)
        for rr, ren in ((5, (0xf2, 0xc4, 0x4a)), (4, (0x20, 0x34, 0x6a)), (2, (0xd8, 0x48, 0x4a))):
            s.cokgen([(cx, cy - rr), (cx + rr, cy), (cx, cy + rr), (cx - rr, cy)], ren)
        for k in range(x, x + w, 2):
            s.nokta(k, y + h, (0xd8, 0xc0, 0x90))
            s.nokta(k, y + h + 1, (0xa0, 0x88, 0x60))

    def raf(self, x, y, w):
        s, r = self.s, self.rng
        s.dik(x, y, w, 2, AHSAP_[3])
        s.dik(x, y, w, 1, AHSAP_[5])
        s.dik(x + 2, y + 2, 1, 3, AHSAP_[1])
        s.dik(x + w - 3, y + 2, 1, 3, AHSAP_[1])
        k = x + 2
        while k < x + w - 6:
            jw = int(r.integers(4, 7))
            jh = int(r.integers(6, 9))
            ic = [(0x6a, 0x8a, 0x2c), (0xc8, 0x3a, 0x34), (0xe0, 0xb0, 0x3a), (0x8a, 0x4a, 0x24), (0x9a, 0xc8, 0x4c)][int(r.integers(0, 5))]
            s.dik(k, y - jh, jw, jh, (0xc4, 0xd8, 0xe4))
            s.dik(k + 1, y - jh + 3, jw - 2, jh - 3, ic)
            s.dik(k + 1, y - jh - 1, jw - 2, 1, (0x8a, 0x8c, 0xa4))   # kapak
            s.dik(k, y - jh, 1, jh, (0xff, 0xff, 0xff)) if False else None
            s.nokta(k + 1, y - jh + 1, (0xff, 0xff, 0xff))
            k += jw + 1

    def avize(self, x, y):
        """Turk mozaik lambasi: renkli cam parcalari"""
        s = self.s
        s.dik(x, y - 6, 1, 6, (0x20, 0x1c, 0x1c))
        s.cokgen([(x - 1, y), (x + 2, y), (x + 4, y + 4), (x - 3, y + 4)], (0x3a, 0x30, 0x2c))
        cols = [(0xff, 0x7a, 0x2a), (0x4a, 0xd8, 0x8a), (0x3a, 0x9a, 0xff), (0xff, 0xd8, 0x40), (0xff, 0x5a, 0x7a)]
        for k in range(8):
            xx = x - 3 + (k % 4) * 2
            yy = y + 4 + (k // 4) * 3
            s.dik(xx, yy, 2, 3, cols[k % 5])
        s.cokgen([(x - 3, y + 10), (x + 4, y + 10), (x + 1, y + 13), (x, y + 13)], (0x3a, 0x30, 0x2c))
        s.nokta(x, y + 14, (0xff, 0xe0, 0x80))
        self.isik_ic.append((x, y + 8))

    def daiy(self, cx, taban_y):
        """Dayi: fes, buyuk beyaz biyik, kirmizi yelek, kalkik bicak. cx merkez, taban_y = tezgah ustu"""
        s = self.s
        fy = taban_y - 40          # fes ust
        # --- govde (yelek + gomlek)
        s.cokgen([(cx - 12, taban_y), (cx - 11, fy + 25), (cx - 6, fy + 22), (cx + 6, fy + 22), (cx + 11, fy + 25), (cx + 12, taban_y)], (0xa8, 0x1e, 0x2c))
        s.cokgen([(cx - 12, taban_y), (cx - 11, fy + 25), (cx - 9, fy + 24), (cx - 9, taban_y)], (0x6a, 0x12, 0x20))
        s.cokgen([(cx - 4, fy + 22), (cx + 4, fy + 22), (cx + 1, fy + 32), (cx - 1, fy + 32)], (0xe9, 0xdc, 0xc0))   # gomlek V
        s.dik(cx - 1, fy + 32, 3, taban_y - fy - 32, (0xe9, 0xdc, 0xc0))
        s.dik(cx - 1, fy + 34, 1, 1, (0xf2, 0xc1, 0x4e))
        s.dik(cx - 1, fy + 37, 1, 1, (0xf2, 0xc1, 0x4e))
        # yelek nakisi (altin)
        for k in range(0, 5):
            s.nokta(cx - 8, fy + 28 + k * 2, (0xd8, 0x9a, 0x2a))
            s.nokta(cx + 8, fy + 28 + k * 2, (0xd8, 0x9a, 0x2a))
        # --- kollar (beyaz gomlek kollu)
        s.cokgen([(cx - 12, fy + 26), (cx - 17, fy + 22), (cx - 19, fy + 12), (cx - 16, fy + 11), (cx - 14, fy + 20), (cx - 10, fy + 24)], (0xe9, 0xdc, 0xc0))
        s.cokgen([(cx - 19, fy + 12), (cx - 16, fy + 11), (cx - 14, fy + 20), (cx - 16, fy + 19)], (0xb0, 0xa2, 0x90))
        s.cokgen([(cx + 12, fy + 26), (cx + 16, fy + 30), (cx + 16, fy + 38), (cx + 13, fy + 40), (cx + 10, fy + 30)], (0xe9, 0xdc, 0xc0))
        # --- bicak (sol el yukarida)
        bx = cx - 18
        s.dik(bx, fy + 2, 2, 11, (0xd8, 0xdc, 0xf0))
        s.dik(bx, fy + 2, 1, 11, (0xff, 0xff, 0xff))
        s.dik(bx + 1, fy + 3, 1, 10, (0x8a, 0x90, 0xb0))
        s.cokgen([(bx, fy + 2), (bx + 2, fy + 2), (bx + 1, fy)], (0xd8, 0xdc, 0xf0))
        s.dik(bx - 1, fy + 12, 4, 1, (0x4a, 0x30, 0x18))
        s.dik(bx, fy + 13, 2, 3, (0x5a, 0x34, 0x1c))
        s.dik(bx - 1, fy + 16, 4, 3, (0xe0, 0xa8, 0x84))      # el
        s.dik(bx - 1, fy + 16, 1, 3, (0xc0, 0x84, 0x62))
        # --- bas
        # ense / boyun
        s.dik(cx - 3, fy + 19, 6, 4, (0xc0, 0x84, 0x62))
        # yuz
        yuz = s.elips_maske(cx - 0.5, fy + 13, 7.5, 7.5)
        s.maske_boya(s.kontur_maske(yuz), (0x5a, 0x30, 0x2c))
        ys, xs = np.nonzero(yuz)
        t = (xs - (cx - 8)) / 15.0
        s.a[ys, xs] = np.where((t < 0.28)[:, None], np.array((0xb4, 0x78, 0x58), np.float32),
                               np.where((t < 0.72)[:, None], np.array((0xd8, 0x9c, 0x78), np.float32), np.array((0xea, 0xb4, 0x8c), np.float32)))
        s.m[ys, xs] = True
        # sac / favori (beyaz)
        s.cokgen([(cx - 9, fy + 8), (cx - 6, fy + 7), (cx - 6, fy + 16), (cx - 9, fy + 17), (cx - 10, fy + 12)], (0xe2, 0xdc, 0xe0))
        s.cokgen([(cx + 8, fy + 8), (cx + 5, fy + 7), (cx + 5, fy + 16), (cx + 8, fy + 17), (cx + 9, fy + 12)], (0xe2, 0xdc, 0xe0))
        s.dik(cx - 9, fy + 15, 2, 2, (0xb8, 0xb4, 0xc8))
        s.dik(cx + 7, fy + 15, 2, 2, (0xb8, 0xb4, 0xc8))
        # yanaklar
        s.dik(cx - 5, fy + 15, 2, 2, (0xe8, 0x84, 0x78))
        s.dik(cx + 4, fy + 15, 2, 2, (0xe8, 0x84, 0x78))
        # kaslar (beyaz, gur)
        s.dik(cx - 5, fy + 9, 4, 1, (0xf6, 0xf2, 0xea))
        s.dik(cx + 2, fy + 9, 4, 1, (0xf6, 0xf2, 0xea))
        # gozler
        s.dik(cx - 4, fy + 11, 2, 2, (0x2a, 0x16, 0x12))
        s.dik(cx + 3, fy + 11, 2, 2, (0x2a, 0x16, 0x12))
        s.nokta(cx - 3, fy + 11, (0xff, 0xff, 0xff))
        s.nokta(cx + 4, fy + 11, (0xff, 0xff, 0xff))
        # burun
        s.dik(cx - 1, fy + 12, 3, 3, (0xe0, 0x94, 0x78))
        s.nokta(cx, fy + 12, (0xf2, 0xb0, 0x92))
        # biyik: buyuk, beyaz, uclari yukari kivrik
        s.cokgen([(cx - 1, fy + 15), (cx + 1, fy + 15), (cx + 8, fy + 15), (cx + 11, fy + 13), (cx + 12, fy + 11), (cx + 11, fy + 17), (cx + 6, fy + 19),
                  (cx + 1, fy + 18), (cx - 4, fy + 19), (cx - 9, fy + 17), (cx - 12, fy + 11), (cx - 11, fy + 13), (cx - 8, fy + 15)], (0xea, 0xe4, 0xe4))
        s.cokgen([(cx - 9, fy + 17), (cx - 4, fy + 19), (cx + 1, fy + 18), (cx + 6, fy + 19), (cx + 10, fy + 16), (cx + 6, fy + 17), (cx + 1, fy + 17), (cx - 4, fy + 17)], (0xc4, 0xc0, 0xd4))
        s.dik(cx, fy + 15, 1, 3, (0xc4, 0xc0, 0xd4))
        # agiz
        s.dik(cx - 1, fy + 19, 3, 1, (0x7a, 0x2a, 0x2c))
        # --- fes
        s.cokgen([(cx - 5, fy), (cx + 5, fy), (cx + 8, fy + 8), (cx - 8, fy + 8)], (0xc8, 0x20, 0x2c))
        s.cokgen([(cx - 5, fy), (cx - 2, fy), (cx - 5, fy + 8), (cx - 8, fy + 8)], (0xea, 0x4a, 0x4c))
        s.cokgen([(cx + 3, fy), (cx + 5, fy), (cx + 8, fy + 8), (cx + 5, fy + 8)], (0x8a, 0x14, 0x22))
        s.dik(cx - 8, fy + 7, 16, 2, (0x6a, 0x10, 0x1c))
        # puskul (siyah)
        for (dx, dy) in ((0, -1), (1, -1), (2, 0), (3, 1), (4, 2), (4, 3), (5, 4), (5, 5), (5, 6)):
            s.nokta(cx + dx, fy + dy, (0x18, 0x10, 0x10))
        s.dik(cx + 4, fy + 6, 3, 3, (0x18, 0x10, 0x10))

    def tezgah_on(self, x0, x1, y0, y1):
        s = self.s
        # ust tabla
        s.dik(x0 - 3, y0, x1 - x0 + 6, 5, AHSAP_[4])
        s.dik(x0 - 3, y0, x1 - x0 + 6, 1, AHSAP_[5])
        s.dik(x0 - 3, y0 + 4, x1 - x0 + 6, 1, AHSAP_[1])
        # onunde: cini bant
        s.dik(x0, y0 + 5, x1 - x0, y1 - y0 - 5, (0x1a, 0x2c, 0x5a))
        n = (x1 - x0) // 16
        tw = (x1 - x0) // n
        for i in range(n):
            tx = x0 + i * tw
            krem = (i % 2 == 0)
            zem = (0xe8, 0xdc, 0xc8) if krem else (0x9a, 0xc4, 0xdc)
            s.dik(tx + 1, y0 + 6, tw - 2, y1 - y0 - 7, zem)
            s.dik(tx + 1, y0 + 6, tw - 2, 1, tuple(np.clip(np.array(zem) * 1.1, 0, 255)))
            lale = ["#.#.#", "#####", "#####", ".###.", "..g..", "g.g.g", ".ggg.", "..g.."]
            rc = (0xc8, 0x28, 0x34) if krem else (0xfa, 0xf4, 0xe8)
            gc = (0x2c, 0x7a, 0x3a)
            for ry, satir in enumerate(lale):
                for rx, ch in enumerate(satir):
                    if ch == "#":
                        s.dik(tx + 3 + rx * 2, y0 + 7 + ry * 2, 2, 2, rc)
                    elif ch == "g":
                        s.dik(tx + 3 + rx * 2, y0 + 7 + ry * 2, 2, 2, gc)
        # ust golge cizgisi + taban
        s.dik(x0, y1 - 2, x1 - x0, 2, (0x10, 0x0a, 0x12))

    # ----------------------------------------------------------- korkuluk, kazik, lamba
    def korkuluk(self, x0, x1, y):
        s = self.s
        ust = (0x1a, 0x16, 0x36)
        for x in range(x0, x1, 12):
            s.dik(x, y - 8, 2, 9, ust)
            s.dik(x, y - 8, 1, 9, (0x46, 0x42, 0x82))
            s.nokta(x, y - 9, (0x7a, 0x74, 0xb8))
        s.dik(x0, y - 8, x1 - x0, 2, ust)
        s.dik(x0, y - 8, x1 - x0, 1, (0x5a, 0x56, 0x98))
        s.dik(x0, y - 3, x1 - x0, 1, ust)

    def kazik(self, x, y):
        s = self.s
        s.dik(x, y - 8, 6, 9, (0x1e, 0x1a, 0x3c))
        s.dik(x + 1, y - 9, 4, 1, (0x1e, 0x1a, 0x3c))
        s.dik(x, y - 8, 2, 9, (0x4c, 0x48, 0x84))
        s.dik(x + 1, y - 9, 2, 1, (0x80, 0x7a, 0xb8))
        s.dik(x - 1, y, 8, 2, (0x12, 0x10, 0x28))

    def direk_lamba(self, x, ust_y, taban_y):
        s = self.s
        # govde
        s.dik(x, ust_y + 12, 2, taban_y - ust_y - 12, (0x18, 0x14, 0x24))
        s.dik(x, ust_y + 12, 1, taban_y - ust_y - 12, (0x4a, 0x44, 0x6a))
        s.dik(x - 2, taban_y - 6, 6, 6, (0x18, 0x14, 0x24))
        s.dik(x - 3, taban_y - 1, 8, 2, (0x18, 0x14, 0x24))
        s.dik(x - 1, ust_y + 20, 4, 2, (0x30, 0x2a, 0x48))
        s.dik(x - 1, ust_y + 40, 4, 2, (0x30, 0x2a, 0x48))
        # fener
        s.dik(x - 4, ust_y + 11, 10, 2, (0x18, 0x14, 0x24))
        s.cokgen([(x - 4, ust_y + 2), (x + 5, ust_y + 2), (x + 3, ust_y), (x - 2, ust_y)], (0x18, 0x14, 0x24))
        s.nokta(x, ust_y - 2, (0x18, 0x14, 0x24))
        s.nokta(x + 1, ust_y - 1, (0x18, 0x14, 0x24))
        s.dik(x - 3, ust_y + 2, 8, 9, (0x18, 0x14, 0x24))
        s.dik(x - 2, ust_y + 3, 6, 7, (255, 226, 140))
        s.dik(x - 1, ust_y + 4, 4, 5, (255, 244, 200))
        s.dik(x, ust_y + 2, 1, 9, (0x40, 0x34, 0x30))
        self.isik_lamba.append((x + 1, ust_y + 6))

    def masa(self, cx, y):
        s = self.s
        # ayaklar + tabla
        s.dik(cx - 1, y + 3, 2, 12, (0x1c, 0x14, 0x20))
        s.dik(cx - 5, y + 15, 10, 1, (0x1c, 0x14, 0x20))
        s.elips(cx, y + 1, 12, 3, (0x24, 0x18, 0x1c))
        mk = s.elips(cx, y, 12, 3, AHSAP_[4])
        s.dik(cx - 10, y, 20, 1, AHSAP_[5])
        # cay bardaklari (ince belli) + tabaklar
        for bx in (cx - 5, cx + 3):
            s.dik(bx - 1, y + 1, 5, 1, (0xe8, 0xe0, 0xd0))
            s.dik(bx, y - 4, 3, 5, (0xc8, 0x3c, 0x18))
            s.dik(bx, y - 4, 1, 5, (0xff, 0x8a, 0x4a))
            s.dik(bx, y - 5, 3, 1, (0xf0, 0xe8, 0xd8))
        # sekerlik / simit
        s.elips(cx + 9, y - 1, 3, 1, (0xd8, 0x98, 0x4a))
        s.dik(cx + 7, y - 2, 5, 1, (0xf0, 0xc0, 0x6a))
        # tabureler
        for sx in (cx - 20, cx + 20):
            s.dik(sx - 1, y + 7, 2, 9, (0x1c, 0x14, 0x20))
            s.dik(sx + 4, y + 7, 2, 9, (0x1c, 0x14, 0x20))
            s.elips(sx + 2, y + 6, 6, 2, (0x7a, 0x1c, 0x28))
            s.dik(sx - 3, y + 6, 11, 1, (0xc8, 0x3a, 0x44))

    def kedi(self, x, y):
        """uyuyan turuncu tekir (yukleme: 18x10)"""
        s = self.s
        o = (0x2e, 0x16, 0x10)
        a = (0xe0, 0x88, 0x3a)
        A = (0xf6, 0xb0, 0x5e)
        d = (0xb0, 0x58, 0x24)
        w = (0xf8, 0xe8, 0xcc)
        gov = s.elips_maske(x + 11, y + 5, 7.5, 4.5)
        bas = s.elips_maske(x + 3, y + 5.5, 3.8, 3.5)
        kuy = s.cokgen_maske([(x + 16, y + 6), (x + 18, y + 4), (x + 19, y + 7), (x + 17, y + 9)])
        kulak = s.cokgen_maske([(x + 0, y + 3), (x + 1, y + 0), (x + 3, y + 2)]) | s.cokgen_maske([(x + 4, y + 2), (x + 6, y), (x + 7, y + 3)])
        tum = gov | bas | kuy | kulak
        s.maske_boya(s.kontur_maske(tum), o)
        s.maske_boya(gov, a)
        s.maske_boya(bas, a)
        s.maske_boya(kuy, a)
        s.maske_boya(kulak, a)
        # isik (ust)
        up = gov.copy()
        up[y + 6:, :] = False
        s.a[up & (np.arange(W)[None, :] > x + 8)] = A
        # cizgiler
        for k in range(4):
            s.dik(x + 9 + k * 3, y + 2 + (k % 2), 1, 4, d)
        for k in range(3):
            s.nokta(x + 1 + k * 2, y + 3, d)
        # yuz
        s.dik(x + 1, y + 6, 2, 1, o)
        s.dik(x + 5, y + 6, 2, 1, o)
        s.nokta(x + 3, y + 7, (0xe8, 0x8a, 0x8a))
        s.dik(x + 2, y + 8, 3, 1, w)
        s.dik(x + 11, y + 8, 4, 1, w)
        s.nokta(x + 7, y + 8, w)

    def martilar(self):
        s = self.s
        for (x, y) in ((228, 52), (240, 58), (214, 66)):
            s.nokta(x, y, (0xe8, 0xe8, 0xf8))
            s.nokta(x + 1, y + 1, (0xe8, 0xe8, 0xf8))
            s.nokta(x + 2, y, (0xe8, 0xe8, 0xf8))
            s.nokta(x + 3, y - 1, (0xe8, 0xe8, 0xf8))
            s.nokta(x + 4, y, (0xc8, 0xc8, 0xe0))

    def bayrak(self, x, y):
        """direk + dalgalanan Turk bayragi (16x11)"""
        s = self.s
        s.dik(x, y - 2, 1, 40, (0x3a, 0x30, 0x40))
        s.nokta(x, y - 3, (0xf2, 0xc1, 0x4e))
        fw, fh = 17, 11
        for yy in range(fh):
            for xx in range(fw):
                dalga = int(np.round(np.sin(xx * 0.55) * 1.2))
                s.nokta(x + 1 + xx, y + yy + dalga, (0xd8, 0x20, 0x2c) if (xx + yy) % 7 else (0xc0, 0x18, 0x26))
        # hilal + yildiz
        mk = s.elips_maske(x + 7, y + 5.2, 3.2, 3.2) & ~s.elips_maske(x + 8.6, y + 5.2, 2.7, 2.7)
        ys, xs = np.nonzero(mk)
        for yy, xx in zip(ys, xs):
            s.nokta(xx, yy + int(np.round(np.sin((xx - x - 1) * 0.55) * 1.2)), (0xff, 0xff, 0xff))
        s.nokta(x + 11, y + 5 + int(np.round(np.sin(10 * 0.55) * 1.2)), (0xff, 0xff, 0xff))
        s.nokta(x + 11, y + 4 + int(np.round(np.sin(10 * 0.55) * 1.2)), (0xff, 0xff, 0xff))

    def sarmasik(self, yol, sayi, sag_sinir=40, yaprak_orani=1.0):
        """begonvil: yol boyunca yesil yaprak kumeleri, ustune pembe cicek kumeleri"""
        s, r = self.s, self.rng
        pts = np.array(yol, np.float32)

        def konum(sig):
            u = r.random()
            seg = min(int(u * (len(pts) - 1)), len(pts) - 2)
            f = u * (len(pts) - 1) - seg
            p = pts[seg] * (1 - f) + pts[seg + 1] * f
            return int(p[0] + r.normal(0, sig)), int(p[1] + r.normal(0, sig * 1.05))

        for _ in range(int(sayi * 0.9 * yaprak_orani)):
            x, y = konum(4.0)
            if x < 0 or x > sag_sinir:
                continue
            rr = int(r.integers(1, 3))
            mk = s.elips_maske(x, y, rr + 1, rr)
            idx = int(r.integers(1, 4))
            s.maske_boya(mk, YESIL_[idx])
            s.nokta(x - 1, y - rr, YESIL_[min(idx + 1, 4)])
            s.nokta(x + 1, y + rr, YESIL_[max(idx - 1, 0)])
        for _ in range(sayi):
            x, y = konum(3.6)
            if x < 0 or x > sag_sinir:
                continue
            idx = int(r.integers(1, 5))
            n = int(r.integers(2, 5))
            for k in range(n):
                px, py = x + int(r.integers(-2, 3)), y + int(r.integers(-1, 2))
                s.dik(px, py, 2, 2, PEMBE_[idx])
                s.nokta(px, py, PEMBE_[min(idx + 1, 4)])
                if idx < 3:
                    s.nokta(px + 1, py + 1, PEMBE_[max(idx - 1, 0)])


# paletler (modul baglamindan okunur)
from paletler import CATI as CATI_, AHSAP as AHSAP_, KIRMIZI as KIRMIZI_, KREM as KREM_, TURKUAZ as TURKUAZ_, YESIL as YESIL_, PEMBE as PEMBE_, ALTIN as ALTIN_  # noqa: E402
