"""Dukkan cephesi (tente, sutun, tezgah, ic mekan), sokak, lamba. Sabit katmanlar."""
import math
import numpy as np
from arac import K, W, H, hexc, spr, shade, mixc, BAYER4
from sahne import Y0, WH, C
from sahne2 import OY, doku

KX0, KX1 = 96, 366          # dukkan x araligi
CORN_Y = 100                # korniş ust
AW_Y0, AW_SL, AW_Y1 = 108, 122, 131   # tente ust, egim sonu, etek sonu
IC_Y0, IC_Y1 = 134, 195     # ic mekan
TZ_Y = 195                  # tezgah ust
ZEMIN_Y = 214


def dukkan():
    """(base K [gece notrlenir], ic K [sicak, notrlenmez], tente_ampulleri listesi)."""
    k = K(W, WH); ic = K(W, WH)
    Y = lambda yy: yy + OY
    # ---- ic mekan (sicak)
    ic.rect(KX0 + 12, Y(IC_Y0), KX1 - KX0 - 24, IC_Y1 - IC_Y0, C('#f1d9a4'))
    # ust duvar: sicak sıva, alt: turkuaz fayans
    for yy in range(IC_Y0, IC_Y1):
        t = (yy - IC_Y0) / float(IC_Y1 - IC_Y0)
        if yy < 152:
            col = mixc(C('#7a4a2e'), C('#e9c486'), min(1, (yy - IC_Y0) / 14.0))
            ic.hline(KX0 + 12, Y(yy), KX1 - KX0 - 24, col)
    # sıva dokusu
    r = np.random.RandomState(5)
    for _ in range(260):
        xx = KX0 + 12 + int(r.randint(0, KX1 - KX0 - 24)); yy = IC_Y0 + 6 + int(r.randint(0, 18))
        ic.px(xx, Y(yy), shade(C('#e9c486'), 0.92))
    # dekoratif bant
    for xx in range(KX0 + 12, KX1 - 12):
        ic.px(xx, Y(152), C('#b4723a')); ic.px(xx, Y(153), C('#f6dfa0'))
        if (xx // 3) % 2 == 0:
            ic.px(xx, Y(154), C('#c9402e'))
    # fayans
    tile_a = C('#2a8a9e'); tile_b = C('#31a0b4'); grout = C('#bfe8ee')
    for yy in range(155, IC_Y1):
        for xx in range(KX0 + 12, KX1 - 12):
            ty = (yy - 155) % 6; tx = (xx - KX0) % 8
            col = tile_a if ((xx - KX0) // 8 + (yy - 155) // 6) % 2 == 0 else tile_b
            if ty == 5 or tx == 7:
                col = grout if (ty == 5 or tx == 7) and (xx + yy) % 2 == 0 else shade(col, 0.75)
            ic.px(xx, Y(yy), col)
    # tavan kirisi
    ic.rect(KX0 + 12, Y(IC_Y0), KX1 - KX0 - 24, 4, C('#4e2d1a')); ic.hline(KX0 + 12, Y(IC_Y0 + 4), KX1 - KX0 - 24, C('#2e1a10'))
    for xx in range(KX0 + 12, KX1 - 12, 22):
        ic.vline(xx, Y(IC_Y0), 4, C('#6a4028'))
    # raflar (sol)
    for (sy, sx, sw) in ((171, 112, 40), (183, 112, 40)):
        ic.rect(sx, Y(sy), sw, 2, C('#8a5530')); ic.hline(sx, Y(sy), sw, C('#c58a52')); ic.hline(sx, Y(sy + 2), sw, C('#3a2216'))
        ic.rect(sx + 3, Y(sy + 2), 2, 3, C('#5a3a22')); ic.rect(sx + sw - 5, Y(sy + 2), 2, 3, C('#5a3a22'))
    # sag raf
    for (sy, sx, sw) in ((171, 304, 44), (183, 304, 44)):
        ic.rect(sx, Y(sy), sw, 2, C('#8a5530')); ic.hline(sx, Y(sy), sw, C('#c58a52')); ic.hline(sx, Y(sy + 2), sw, C('#3a2216'))
    # kavanozlar
    def kavanoz(x, ybase, kind, hh=9):
        cams = {'tursu': ('#cfe8c0', '#6fae3c', '#e2a92f'), 'biber': ('#f5c9c0', '#d4382a', '#e2a92f'), 'salca': ('#f5d0b0', '#c0301e', '#c8c8d0'),
                'bal': ('#fbe6a8', '#e0a020', '#b87a22'), 'zeytin': ('#d4e0c0', '#3a5a22', '#e2a92f'), 'sos': ('#fff0c0', '#ffd04a', '#d03a2a')}
        g, ct, lid = (C(h) for h in cams[kind])
        ic.rect(x, Y(ybase - hh), 7, hh, g)
        ic.rect(x + 1, Y(ybase - hh + 3), 5, hh - 4, ct)
        ic.rect(x, Y(ybase - hh), 7, 2, lid); ic.hline(x, Y(ybase - hh + 1), 7, shade(lid, 0.78))
        ic.vline(x + 1, Y(ybase - hh + 3), hh - 4, shade(ct, 1.25))
        ic.frame(x, Y(ybase - hh), 7, hh, shade(g, 0.62), 120)
        if kind == 'tursu':
            for (dx, dy) in ((2, 1), (4, 3), (2, 5)):
                ic.px(x + dx, Y(ybase - hh + 3 + dy), shade(ct, 0.7))
    for i, kind in enumerate(['tursu', 'biber', 'salca', 'zeytin', 'bal']):
        kavanoz(114 + i * 8 if i < 5 else 0, 171, kind)
    for i, kind in enumerate(['sos', 'tursu', 'biber', 'zeytin', 'salca']):
        kavanoz(114 + i * 8, 183, kind)
    for i, kind in enumerate(['zeytin', 'bal', 'tursu', 'salca', 'biber']):
        kavanoz(307 + i * 8, 171, kind)
    for i, kind in enumerate(['biber', 'sos', 'zeytin']):
        kavanoz(307 + i * 8, 183, kind)
    # kilim (doner yaninda)
    kx, ky, kw, kh = 212, 150, 18, 28
    ic.rect(kx, Y(ky), kw, kh, C('#a8261c')); ic.frame(kx, Y(ky), kw, kh, C('#3a1814'))
    for i in range(0, kh, 2):
        ic.hline(kx + 1, Y(ky + i), kw - 2, C('#d95a3a') if (i // 2) % 2 else C('#7a1810'))
    for dy_ in (6, 15):
        cx_, cy_ = kx + kw // 2, ky + dy_
        for dyy in range(-4, 5):
            for dxx in range(-4, 5):
                if abs(dxx) + abs(dyy) <= 4:
                    ic.px(cx_ + dxx, Y(cy_ + dyy), C('#f2d27a') if abs(dxx) + abs(dyy) >= 3 else C('#1f4a8a'))
    for i in range(kw):
        ic.px(kx + i, Y(ky + kh), C('#f2d27a') if i % 2 else C('#a8261c'))
    # ---- cephe (gece notrlenir)
    # kornis
    k.rect(KX0 - 2, Y(CORN_Y), KX1 - KX0 + 4, 8, C('#d8c090'))
    k.hline(KX0 - 2, Y(CORN_Y), KX1 - KX0 + 4, C('#f2e2b4')); k.hline(KX0 - 2, Y(CORN_Y + 7), KX1 - KX0 + 4, C('#7a5a3a'))
    for xx in range(KX0, KX1, 6):
        k.rect(xx, Y(CORN_Y + 3), 3, 3, C('#a88a5a'))
    # sutunlar
    for sx in (KX0, KX1 - 12):
        k.rect(sx, Y(CORN_Y + 8), 12, ZEMIN_Y - CORN_Y - 8, C('#8a5a34'))
        k.vline(sx + 1, Y(CORN_Y + 8), ZEMIN_Y - CORN_Y - 8, C('#b88050')); k.vline(sx + 10, Y(CORN_Y + 8), ZEMIN_Y - CORN_Y - 8, C('#5a3a20'))
        k.rect(sx - 1, Y(CORN_Y + 8), 14, 3, C('#a87040')); k.hline(sx - 1, Y(CORN_Y + 11), 14, C('#4a2a16'))
        k.rect(sx - 1, Y(ZEMIN_Y - 8), 14, 8, C('#6a4228')); k.hline(sx - 1, Y(ZEMIN_Y - 8), 14, C('#9a6a40'))
        for yy in range(CORN_Y + 16, ZEMIN_Y - 10, 8):
            k.hline(sx + 3, Y(yy), 6, C('#6a4228'))
    # tente
    sw = 11
    n = (KX1 - KX0 + 2) // sw + 1
    red = C('#cf3a26'); cream = C('#f1e4c6')
    for i in range(n):
        x0 = KX0 - 1 + i * sw
        col = red if i % 2 == 0 else cream
        for yy in range(AW_Y0, AW_SL):
            t = (yy - AW_Y0) / float(AW_SL - AW_Y0)
            f = 0.72 + 0.34 * t
            k.hline(x0, Y(yy), sw, shade(col, f))
        k.hline(x0, Y(AW_SL), sw, shade(col, 0.55))
        for yy in range(AW_SL + 1, AW_Y1):
            f = 1.02 if yy < AW_Y1 - 2 else 0.9
            k.hline(x0, Y(yy), sw, shade(col, f))
        k.vline(x0, Y(AW_SL + 1), AW_Y1 - AW_SL - 1, shade(col, 1.18))
        # etek tarama (yarim daire)
        rr = sw / 2.0
        for dx in range(sw):
            dd = int(math.sqrt(max(0.0, rr * rr - (dx - rr + 0.5) ** 2)) + 0.5)
            for dy in range(dd):
                k.px(x0 + dx, Y(AW_Y1 + dy), shade(col, 1.0 - dy * 0.05))
            k.px(x0 + dx, Y(AW_Y1 + dd), shade(col, 0.55)) if dd > 0 else None
    # tente ust kenar
    k.rect(KX0 - 3, Y(AW_Y0 - 2), KX1 - KX0 + 6, 3, C('#5a3320')); k.hline(KX0 - 3, Y(AW_Y0 - 2), KX1 - KX0 + 6, C('#8a5a38'))
    # tezgah
    k.rect(KX0 + 12, Y(TZ_Y), KX1 - KX0 - 24, 5, C('#b9794a')); k.hline(KX0 + 12, Y(TZ_Y), KX1 - KX0 - 24, C('#e6a870'))
    k.hline(KX0 + 12, Y(TZ_Y + 5), KX1 - KX0 - 24, C('#5a3320'))
    # on panel: baklava / geometrik fayans
    pw = KX1 - KX0 - 24
    k.rect(KX0 + 12, Y(TZ_Y + 6), pw, ZEMIN_Y - TZ_Y - 6, C('#efe0c0'))
    for tx in range(0, pw, 12):
        cx_ = KX0 + 12 + tx + 6; cy_ = TZ_Y + 6 + 7
        for dyy in range(-6, 7):
            for dxx in range(-6, 7):
                dd = abs(dxx) + abs(dyy)
                xx = cx_ + dxx; yy = cy_ + dyy
                if yy < TZ_Y + 6 or yy >= ZEMIN_Y:
                    continue
                if dd <= 5:
                    col = C('#c8402e') if (tx // 12) % 2 == 0 else C('#2f6aa0')
                    if dd <= 2:
                        col = C('#efe0c0') if (tx // 12) % 2 == 0 else C('#f2c05a')
                    if dd <= 0:
                        col = col
                    k.px(xx, Y(yy), col)
    k.hline(KX0 + 12, Y(ZEMIN_Y - 1), pw, C('#3a2a22'))
    return k, ic


def sokak():
    """Kaldirim + parke (y 214..270)."""
    k = K(W, WH)
    Y = lambda yy: yy + OY
    # kaldirim
    k.rect(0, Y(ZEMIN_Y), W, 14, C('#6c6192'))
    for xx in range(0, W, 28):
        k.vline(xx + 6, Y(ZEMIN_Y), 12, C('#4a4172'))
    k.hline(0, Y(ZEMIN_Y), W, C('#8f84b8')); k.hline(0, Y(ZEMIN_Y + 1), W, C('#7d72a6'))
    k.hline(0, Y(ZEMIN_Y + 11), W, C('#4a4172'))
    # bordur
    k.rect(0, Y(ZEMIN_Y + 12), W, 3, C('#9a8fc0')); k.hline(0, Y(ZEMIN_Y + 15), W, C('#2e2650'))
    # parke
    r = np.random.RandomState(9)
    y = ZEMIN_Y + 16
    row = 0
    while y < 270:
        sh = 7
        x = -(row % 2) * 7 - int(r.randint(0, 5))
        while x < W:
            sw = int(r.randint(11, 17))
            base = [C('#4d4474'), C('#574d80'), C('#463d6a'), C('#5d5388')][int(r.randint(0, 4))]
            k.rect(x, Y(y), sw - 1, sh - 1, base)
            k.hline(x, Y(y), sw - 1, shade(base, 1.22))
            k.vline(x, Y(y), sh - 1, shade(base, 1.1))
            k.hline(x, Y(y + sh - 2), sw - 1, shade(base, 0.82))
            k.rect(x + sw - 1, Y(y), 1, sh, C('#2a2248')); k.hline(x, Y(y + sh - 1), sw, C('#2a2248'))
            x += sw
        y += sh
        row += 1
    return k


def lamba_govde():
    """Sokak lambasi (K, 24x130, ankraj: alt-orta)."""
    k = K(24, 134)
    dark = C('#1c1730'); mid = C('#2c2548'); hi = C('#524a7c')
    # direk
    k.rect(10, 20, 4, 108, mid); k.vline(10, 20, 108, hi); k.vline(13, 20, 108, dark)
    # taban
    k.rect(7, 118, 10, 4, mid); k.rect(5, 122, 14, 4, dark); k.hline(5, 122, 14, hi); k.rect(3, 126, 18, 4, dark); k.hline(3, 126, 18, mid)
    k.rect(8, 108, 8, 2, hi)
    # susler
    for yy in (30, 64):
        k.rect(8, yy, 8, 2, hi)
    # fener govdesi
    k.rect(5, 6, 14, 3, dark); k.rect(7, 3, 10, 3, mid); k.rect(10, 0, 4, 3, dark)    # sapka
    k.rect(6, 9, 12, 14, C('#ffe9a0'))                                                # cam (yanik)
    k.vline(6, 9, 14, dark); k.vline(17, 9, 14, dark); k.vline(11, 9, 14, C('#c28a2a')); k.vline(12, 9, 14, C('#c28a2a'))
    k.rect(5, 23, 14, 2, dark); k.rect(8, 25, 8, 3, mid)
    return k
