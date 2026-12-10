"""Gece sokagi sahnesi: sabit katmanlar (dunya koordinatlari, y: -200 .. 270). Taslak, oyuna baglanmaz."""
import math
import numpy as np
from arac import K, W, H, hexc, spr, shade, mixc, BAYER4, glow

Y0 = -200          # dunya ust siniri
WH = 270 - Y0      # dunya yuksekligi (470)


def C(s):
    return hexc(s)


# ---------------------------------------------------------------- gokyuzu
SKY_STOPS = [(-200, '#05051a'), (-130, '#0a0a2a'), (-60, '#12113a'), (0, '#1d1850'), (40, '#2d2060'),
             (80, '#4a2a68'), (110, '#7a3b6e'), (135, '#b4506e'), (155, '#e07a6a'), (175, '#f2a070')]


def _sky_color(y):
    for i in range(len(SKY_STOPS) - 1):
        (ya, ca), (yb, cb) = SKY_STOPS[i], SKY_STOPS[i + 1]
        if ya <= y <= yb:
            t = (y - ya) / float(yb - ya)
            return mixc(C(ca), C(cb), t)
    return C(SKY_STOPS[-1][1])


def gokyuzu():
    """Dithered gradient sky -> K (480 x WH)."""
    N = 22
    ramp = [_sky_color(Y0 + (WH - 100) * i / float(N - 1)) for i in range(N)]
    k = K(W, WH)
    ys = np.arange(WH)
    xs = np.arange(W)
    pos = np.clip(ys / float(WH - 100), 0, 1) * (N - 1)
    bay = BAYER4[ys[:, None] % 4, xs[None, :] % 4]
    idx = np.floor(pos[:, None] + bay).astype(int)
    idx = np.clip(idx, 0, N - 1)
    rampa = np.array(ramp, np.uint8)
    k.a[..., :3] = rampa[idx]
    k.a[..., 3] = 255
    # Samanyolu: capraz acik bant (dither)
    r = np.random.RandomState(7)
    yy, xx = np.mgrid[0:WH, 0:W]
    # bant merkez dogrusu: (0, 150+Y0)->(480, -10+Y0)
    cy = (150 - (xx / 480.0) * 170) + 0
    dist = np.abs((yy + Y0) - cy - 0)
    inten = np.exp(-(dist / 26.0) ** 2) * 0.55
    th = BAYER4[yy % 4, xx % 4]
    noise = r.rand(WH, W) * 0.5
    sel = (inten > th * 0.9 + noise * 0.25) & (yy + Y0 < 100)
    lift = np.clip(idx + 2, 0, N - 1)
    k.a[..., :3][sel] = rampa[lift][sel]
    return k


def yildizlar(n=150, seed=3):
    r = np.random.RandomState(seed)
    lst = []
    for _ in range(n):
        x = int(r.randint(0, W)); y = int(Y0 + 10 + (r.rand() ** 1.5) * 235)
        # ay civari bos
        if (x - 415) ** 2 + (y - 32) ** 2 < 30 ** 2:
            continue
        kind = r.choice([0, 1, 2], p=[0.62, 0.30, 0.08])
        lst.append((x, y, kind, r.rand() * 6.28, 0.6 + r.rand() * 1.6))
    return lst


STAR_COLS = [C('#4b57a8'), C('#7f8ed8'), C('#c3cdfb'), C('#ffffff')]


def ay_ciz(k, cx, cy, R=15):
    """Hilal + hale. k: sky K (dunya koord)."""
    oy = -Y0
    cy += oy
    # hale (adimli)
    for rr, al in ((R + 16, 18), (R + 11, 28), (R + 6, 44)):
        for yy in range(cy - rr, cy + rr + 1):
            for xx in range(cx - rr, cx + rr + 1):
                d = (xx - cx) ** 2 + (yy - cy) ** 2
                if d <= rr * rr and (xx + yy) % 2 == 0:
                    k.px(xx, yy, C('#d9c8ff'), al)
    # hilal
    ox, oyy = 6, -3
    for yy in range(cy - R, cy + R + 1):
        for xx in range(cx - R, cx + R + 1):
            d1 = (xx - cx) ** 2 + (yy - cy) ** 2
            d2 = (xx - cx - ox) ** 2 + (yy - cy - oyy) ** 2
            if d1 <= R * R and d2 > (R - 1) ** 2:
                # ic kenar daha sicak
                t = min(1.0, max(0.0, (d1 / float(R * R))))
                col = mixc(C('#fff6d6'), C('#ffd58a'), t ** 2)
                k.px(xx, yy, col)
    # kraterler
    for (dx, dy) in ((-9, 2), (-6, 8), (-10, -5)):
        k.px(cx + dx, cy + dy, C('#e8c37a')); k.px(cx + dx + 1, cy + dy, C('#e8c37a'))


def bulut_kanvas(seed, w, h, tur=0):
    """Puflu piksel bulut (K): tepe isikli, alt golgeli, alt kenar dither."""
    r = np.random.RandomState(seed)
    k = K(w, h)
    mask = np.zeros((h, w), bool)
    n = int(r.randint(5, 8))
    for i in range(n):
        cx = (0.14 + 0.72 * (i + r.rand() * 0.6) / float(n)) * w
        ry = h * (0.22 + r.rand() * 0.24)
        rx = w * (0.10 + r.rand() * 0.10)
        cy = h * (0.66 - r.rand() * 0.22) - ry * 0.2
        for y in range(h):
            for x in range(w):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    mask[y, x] = True
    # taban: duzlestir (yarim elips yumusatma)
    for x in range(w):
        col = np.where(mask[:, x])[0]
        if len(col):
            bot = col.max()
            lim = int(h * 0.80 - 2.2 * (abs(x - w / 2.0) / (w / 2.0)) ** 2 * h * 0.18)
            if bot > lim:
                mask[lim + 1:, x] = False
    rim = C('#a090d0'); top = C('#8672b8'); mid = C('#6a5aa4'); low = C('#4a3c84'); lo2 = C('#3a2f70')
    for x in range(w):
        col = np.where(mask[:, x])[0]
        if not len(col):
            continue
        y0, y1 = col.min(), col.max()
        for y in col:
            t = (y - y0) / float(max(1, y1 - y0))
            c = rim if y == y0 else (top if t < 0.28 else (mid if t < 0.58 else low))
            if t >= 0.78 and (x + y) % 2 == 0:
                c = lo2
            k.px(x, y, c)
    return k


# ---------------------------------------------------------------- uzak siluet (cami + catilar)
def uzak_siluet():
    k = K(W, WH)
    oy = -Y0
    sil = C('#1c1744'); sil2 = C('#251e55'); rim = C('#4c3f8a'); pen = C('#ffcf6a')

    def Y(y): return y + oy

    # uzak catilar (cami arkasi): cesitli bina tipleri + pencere izgarasi
    r = np.random.RandomState(11)
    x = 0
    while x < W:
        w = int(r.randint(14, 30)); h = int(r.randint(12, 30))
        tip = int(r.randint(0, 4))
        top = 104 - h
        k.rect(x, Y(top), w, h + 60, sil2)
        if tip == 1:       # beşik cati
            for i in range(w // 2 + 1):
                k.hline(x + i, Y(top) - i // 2 - 1, 1, sil2); k.hline(x + w - 1 - i, Y(top) - i // 2 - 1, 1, sil2)
        elif tip == 2:     # parapet + baca
            k.rect(x + 2, Y(top) - 3, 3, 3, sil2); k.rect(x + w - 6, Y(top) - 5, 4, 5, sil2)
        elif tip == 3:     # kule + mini kubbe
            k.rect(x + w // 2 - 2, Y(top) - 6, 5, 6, sil2)
            for i in range(3):
                k.hline(x + w // 2 - 2 + i, Y(top) - 7 - i, 5 - 2 * i, sil2)
        # pencere izgarasi (yanik / sonuk)
        for wy in range(top + 4, top + h - 2, 5):
            for wx in range(x + 3, x + w - 3, 5):
                if r.rand() < 0.22:
                    k.rect(wx, Y(wy), 2, 2, pen if r.rand() < 0.8 else C('#ff9f68'))
                elif r.rand() < 0.5:
                    k.rect(wx, Y(wy), 2, 2, C('#2c2560'))
        x += w + int(r.randint(0, 3))

    # cami: kubbe + yarim kubbeler + iki minare (sol)
    cx, base = 48, 84
    R = 27
    for yy in range(base - R, base + 1):
        hw = int(math.sqrt(max(0, R * R - (yy - base) ** 2)))
        k.hline(cx - hw, Y(yy), 2 * hw, sil)
        k.px(cx + hw - 1, Y(yy), rim)           # ay isigi (sag kenar)
    # kubbe tepesi: alem
    k.vline(cx, Y(base - R - 6), 6, sil); k.px(cx, Y(base - R - 7), rim); k.px(cx + 1, Y(base - R - 6), rim)
    # yan yarim kubbeler
    for sx in (-1, 1):
        r2 = 13; cxx = cx + sx * 25
        for yy in range(base - r2, base + 1):
            hw = int(math.sqrt(max(0, r2 * r2 - (yy - base) ** 2)))
            k.hline(cxx - hw, Y(yy), 2 * hw, sil)
        k.px(cxx + (hw - 1 if sx > 0 else -hw), Y(base - 6), rim)
    # govde
    k.rect(cx - 36, Y(base), 72, 60, sil)
    for i in range(7):                           # pencereler
        wx = cx - 30 + i * 10
        k.rect(wx, Y(base + 6), 3, 6, pen)
        k.px(wx + 1, Y(base + 5), pen)
    # minareler
    for mx in (14, 84):
        k.rect(mx - 2, Y(22), 5, 70, sil)
        k.px(mx + 2, Y(30), rim); k.vline(mx + 2, Y(32), 50, rim)
        k.rect(mx - 4, Y(36), 9, 3, sil)         # serefe
        k.rect(mx - 3, Y(34), 7, 2, sil)
        for i in range(0, 18):                   # konik tepe
            hw = max(0, 2 - i // 5) if i < 10 else 0
            k.hline(mx - hw, Y(21 - i), 2 * hw + 1, sil)
        k.vline(mx, Y(2), 6, sil); k.px(mx + 1, Y(4), rim)
        k.rect(mx - 1, Y(44), 3, 4, pen)         # ince pencere isigi
    # sagda uzak su kulesi / anten
    k.rect(310, Y(70), 3, 40, sil); k.rect(306, Y(66), 11, 6, sil)
    k.vline(330, Y(56), 30, sil); k.hline(326, Y(62), 9, sil); k.hline(328, Y(68), 5, sil)
    return k
