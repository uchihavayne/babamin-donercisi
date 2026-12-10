"""Binalar, dukkan cephesi, sokak (sabit katmanlar). Dunya koordinati: y gercek (0..270 son kadraj), tuval satiri = y + 200."""
import math
import numpy as np
from arac import K, W, H, hexc, spr, shade, mixc, BAYER4
from sahne import Y0, WH, C

OY = -Y0   # tuval satir kaydirmasi


def doku(k, x, y, w, h, base, seed, p=0.07, hi=None, lo=None):
    """Sivali duvar dokusu."""
    k.rect(x, y + OY, w, h, base)
    r = np.random.RandomState(seed)
    hi = hi or shade(base, 1.10); lo = lo or shade(base, 0.88)
    m = r.rand(h, w)
    for yy in range(h):
        for xx in range(w):
            v = m[yy, xx]
            if v < p:
                k.px(x + xx, y + yy + OY, lo)
            elif v > 1 - p * 0.7:
                k.px(x + xx, y + yy + OY, hi)


def pencere(k, x, y, w, h, kemer=True, kepenk=True, kepenk_renk='#2d8a86', dolu_kepenk=False, cerceve='#2a1a2c', cam_ust='#1b1f4e', cam_alt='#2b3270', denizlik='#d6b98c', saksi=False):
    """Pencere. (x,y) cam sol-ust. Doner: cam dikdortgeni (x,y,w,h) - ici runtime'da yanabilir."""
    Y = lambda yy: yy + OY
    cf = C(cerceve)
    # kepenkler
    if kepenk:
        kc = C(kepenk_renk); kd = shade(kc, 0.72); kl = shade(kc, 1.18)
        kw = 5 if not dolu_kepenk else w // 2 + 1
        for side in (-1, 1):
            sx = x - kw - 1 if side < 0 else x + w + 1
            if dolu_kepenk:
                sx = x - 1 if side < 0 else x + w // 2 + 1 - 1
            k.rect(sx, Y(y - (4 if kemer else 0)), kw, h + (4 if kemer else 0), kc)
            for yy in range(y - (4 if kemer else 0), y + h, 2):
                k.hline(sx, Y(yy), kw, kd)
            k.vline(sx, Y(y - (4 if kemer else 0)), h + (4 if kemer else 0), kl)
            k.frame(sx, Y(y - (4 if kemer else 0)), kw, h + (4 if kemer else 0), cf, 90)
        if dolu_kepenk:
            return (x, y, w, h)
    # cerceve + cam
    k.rect(x - 1, Y(y - 1), w + 2, h + 2, cf)
    if kemer:
        r = w / 2.0
        for yy in range(y - 1 - int(r), y):
            dy = (y - 1) - yy
            hw = int(math.sqrt(max(0, r * r - dy * dy)) + 0.5)
            k.hline(int(x + r) - hw - 1, Y(yy), 2 * hw + 2, cf)
    # cam gradyani
    for yy in range(h + (int(w / 2.0) if kemer else 0)):
        t = yy / float(h + (int(w / 2.0) if kemer else 0))
        col = mixc(C(cam_ust), C(cam_alt), t)
        top = y - (int(w / 2.0) if kemer else 0)
        py = top + yy
        # kemer genisligi
        if kemer and py < y:
            dy = (y) - py
            hw = int(math.sqrt(max(0, (w / 2.0) ** 2 - dy * dy)) + 0.5)
            k.hline(int(x + w / 2.0) - hw, Y(py), 2 * hw, col)
        else:
            k.hline(x, Y(py), w, col)
    # ay yansimasi (capraz)
    for i in range(0, min(w, h) - 2, 1):
        if i % 3 != 2:
            k.px(x + 1 + i // 1 % w, Y(y + 1 + i), shade(C(cam_alt), 1.6))
    # camlik cubugu
    k.vline(x + w // 2, Y(y), h, cf); k.hline(x, Y(y + h // 2 + 1), w, cf)
    # denizlik
    k.rect(x - 3, Y(y + h + 1), w + 6, 2, C(denizlik)); k.hline(x - 3, Y(y + h + 3), w + 6, C('#6e3f33'))
    return (x, y, w, h)


def cicek_kutusu(k, x, y, w):
    Y = lambda yy: yy + OY
    k.rect(x, Y(y), w, 4, C('#7a4a2a')); k.hline(x, Y(y), w, C('#9a6238'))
    r = np.random.RandomState(x * 7 + y)
    for i in range(w):
        h = int(r.randint(1, 4))
        k.vline(x + i, Y(y - h), h, C('#2f8a44') if i % 3 else C('#3fae58'))
    for i in range(1, w - 1, 3):
        k.px(x + i, Y(y - 3), C('#ff6f91')); k.px(x + i + 1, Y(y - 2), C('#ffd25a'))


def sol_bina():
    """x 0..96, catı y=78, taban 214. Doner: (K, lit_pencereler)."""
    k = K(W, WH)
    Y = lambda yy: yy + OY
    lit = []
    doku(k, 0, 84, 96, 130, C('#bd6444'), 21, 0.07)
    # sag kenar golgesi (dukkana bitisik)
    k.rect(90, Y(84), 6, 130, shade(C('#bd6444'), 0.7))
    k.vline(89, Y(84), 130, shade(C('#bd6444'), 0.85))
    # cati kiremit
    for ry in range(0, 12):
        yy = 72 + ry
        inset = max(0, (12 - ry)) // 2 + (0 if ry > 3 else 6 - 2 * ry if ry < 3 else 0)
        xa = 2 + (11 - ry) // 1 if ry < 11 else -2
        k.hline(max(-2, xa), Y(yy), 98 - max(-2, xa) - max(0, (11 - ry)), C('#b04a33') if ry % 2 == 0 else C('#c25a3c'))
        for xx in range(max(-2, xa) + (ry % 2) * 3, 96 - max(0, (11 - ry)), 6):
            k.px(xx, Y(yy), C('#7e3426'))
    k.rect(-2, Y(82), 100, 3, C('#a8452f')); k.hline(-2, Y(85), 100, C('#6b2f2a'))
    k.hline(-2, Y(81), 100, C('#d97a52'))
    # kat silme
    for yy in (126, 164):
        k.hline(0, Y(yy), 96, C('#e0b98e')); k.hline(0, Y(yy + 1), 96, C('#6e3f33'))
    # tas taban
    k.rect(0, Y(204), 96, 10, C('#8e4f3c'))
    for xx in range(0, 96, 12):
        k.vline(xx + (4 if (xx // 12) % 2 else 0), Y(204), 10, C('#6e3b2e'))
    k.hline(0, Y(204), 96, C('#b26a50')); k.hline(0, Y(209), 96, C('#6e3b2e'))
    # 1. kat pencereler
    for px_ in (16, 62):
        lit.append(pencere(k, px_, 96, 14, 20))
        cicek_kutusu(k, px_ - 2, 122, 18) if px_ == 16 else None
    for px_ in (16, 62):
        lit.append(pencere(k, px_, 134, 14, 20, kepenk=True))
    cicek_kutusu(k, 60, 160, 18)
    # yagmur borusu
    k.rect(91, Y(86), 3, 118, C('#7d7f93')); k.vline(91, Y(86), 118, C('#a6a8bb'))
    for yy in (110, 150, 190):
        k.rect(90, Y(yy), 5, 2, C('#4e5062'))
    # zemin kat: yesil kemerli kapi
    dx, dy, dw, dh = 14, 168, 24, 46
    k.rect(dx - 3, Y(dy - 12), dw + 6, dh + 12, C('#d9b88a'))
    for yy in range(dy - 12, dy + 1):
        pass
    k.rect(dx, Y(dy), dw, dh, C('#2c7a50'))
    r = dw / 2.0
    for yy in range(dy - 11, dy):
        d = dy - yy
        hw = int(math.sqrt(max(0.0, r * r - d * d)) + 0.5)
        k.hline(dx + dw // 2 - hw, Y(yy), 2 * hw, C('#2c7a50'))
    # kapi panelleri
    k.frame(dx + 3, Y(dy + 4), dw - 6, dh - 8, C('#1f5a3a'))
    k.vline(dx + dw // 2, Y(dy + 4), dh - 8, C('#1f5a3a')); k.hline(dx + 3, Y(dy + 22), dw - 6, C('#1f5a3a'))
    k.vline(dx + 1, Y(dy), dh, C('#3f9a6a'))
    k.px(dx + dw - 6, Y(dy + 24), C('#ffd25a')); k.px(dx + dw - 6, Y(dy + 25), C('#c28b22'))
    # kapi ustu isik penceresi
    k.rect(dx + 5, Y(dy - 7), dw - 10, 5, C('#ffd070'))
    lit.append((dx + 5, dy - 7, dw - 10, 5))
    # basamak
    k.rect(dx - 4, Y(dy + dh - 2), dw + 8, 2, C('#a8a0b8'))
    # zemin pencere
    lit.append(pencere(k, 62, 176, 14, 18, kemer=False, kepenk=False, cam_ust='#33305f'))
    k.hline(61, Y(176 + 9), 16, C('#2a1a2c'))
    k.frame(58, Y(172), 22, 28, C('#d9b88a'))
    return k, lit


def sag_bina():
    """x 366..480, ust y=64, taban 214."""
    k = K(W, WH)
    Y = lambda yy: yy + OY
    lit = []
    base = C('#b5788a')
    doku(k, 366, 66, 114, 148, base, 33, 0.07)
    k.rect(366, Y(66), 6, 148, shade(base, 0.74))          # dukkana bitisik golge
    k.vline(372, Y(66), 148, shade(base, 0.88))
    # parapet / kornis
    k.rect(364, Y(58), 118, 8, C('#8a4a5c'))
    k.hline(364, Y(58), 118, C('#d6869a')); k.hline(364, Y(66), 118, C('#4f2a3a'))
    for xx in range(368, 480, 6):
        k.rect(xx, Y(60), 3, 4, C('#a05c70'))
    # catida su deposu + anten
    k.rect(436, Y(40), 18, 18, C('#7e6a86')); k.hline(436, Y(40), 18, C('#a898b0'))
    for xx in (438, 444, 450):
        k.vline(xx, Y(41), 17, C('#5a4866'))
    k.rect(440, Y(58), 2, 3, C('#4a3a56')); k.rect(448, Y(58), 2, 3, C('#4a3a56'))
    k.vline(466, Y(32), 26, C('#2a2234')); k.hline(460, Y(38), 13, C('#2a2234')); k.hline(462, Y(44), 9, C('#2a2234'))
    # pencereler (1. sira)
    for px_ in (384, 428):
        lit.append(pencere(k, px_, 78, 14, 22, kemer=True))
    cicek_kutusu(k, 382, 106, 18)
    # balkon korkulugu + camasir
    k.rect(404, Y(108), 44, 2, C('#2a1a2c'))
    for xx in range(404, 448, 4):
        k.vline(xx, Y(100), 9, C('#2a1a2c'))
    k.line(402, Y(92), 450, Y(94), C('#4a3a56'))
    for i, (cx, cc) in enumerate(((410, '#ff6f61'), (420, '#ffd25a'), (430, '#6fc3ff'), (440, '#f2f2f2'))):
        k.rect(cx, Y(93), 6, 8 - (i % 2) * 2, C(cc)); k.hline(cx, Y(93 + 8 - (i % 2) * 2 - 1), 6, shade(C(cc), 0.8))
    # tas taban
    k.rect(366, Y(204), 114, 10, shade(base, 0.62))
    for xx in range(366, 480, 12):
        k.vline(xx + (4 if (xx // 12) % 2 else 0), Y(204), 10, shade(base, 0.5))
    k.hline(366, Y(204), 114, shade(base, 0.9)); k.hline(366, Y(209), 114, shade(base, 0.5))
    # yagmur borusu (sag)
    k.rect(475, Y(66), 3, 138, C('#7d7f93')); k.vline(475, Y(66), 138, C('#a6a8bb'))
    return k, lit
