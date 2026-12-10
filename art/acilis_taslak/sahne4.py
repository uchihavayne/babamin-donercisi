"""Hareketli ogeler: doner, isitici, kedi, insanlar, guvercin, ip isiklar, fener, pencere isigi, buhar."""
import math
import numpy as np
from arac import K, W, H, hexc, shade, mixc, spr
from sahne import C
from yazi import yaz, text_w

OY = 200


def _h2(a, b):
    """kucuk deterministik hash [0,1)."""
    v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
    return v - math.floor(v)


# ------------------------------------------------------------------ doner (ic mekan, usul sinirli)
DON_RAMP = [C('#4e230d'), C('#76381a'), C('#a35a26'), C('#cf7d35'), C('#eaa352')]


def doner_ciz(k, t, x0=164, ytop=147, h=42, wmax=22, oy=OY):
    """Procedural donen doner. k: tuval (dunya satiri y+oy)."""
    cx = x0 + wmax // 2
    # mil
    k.vline(cx, ytop - 10 + oy, 11, C('#9aa0b4'))
    k.rect(cx - 5, ytop - 2 + oy, 11, 2, C('#c8ccd8')); k.hline(cx - 5, ytop - 2 + oy, 11, C('#f0f2fa'))
    phase = t * 1.2
    for row in range(h):
        u = row / float(h - 1)
        half = 6.2 + 4.6 * (u ** 0.9) + 0.28 * math.sin(u * 22.0)
        hw = int(half)
        for xx in range(-hw, hw + 1):
            s = xx / max(1.0, half)
            s = max(-0.999, min(0.999, s))
            theta = math.asin(s) + phase
            # isik soldan on
            lit = 0.30 + 0.70 * max(0.0, 1.0 - ((s + 0.28) ** 2) * 1.5)
            n = _h2(math.floor(theta * 6.5), math.floor(row / 2.0))
            lvl = lit * 3.6 + (n - 0.5) * 1.1
            if row % 7 == 6:
                lvl -= 0.9
            if abs(xx) >= hw:
                lvl -= 1.4
            lvl = int(round(max(0, min(4, lvl))))
            k.px(cx + xx, ytop + row + oy, DON_RAMP[lvl])
    # alt tabla + damla tepsisi
    k.rect(cx - 6, ytop + h + oy, 13, 2, C('#c8ccd8')); k.hline(cx - 6, ytop + h + oy, 13, C('#f0f2fa'))
    k.rect(cx - 10, ytop + h + 2 + oy, 21, 3, C('#8e94a8')); k.hline(cx - 10, ytop + h + 2 + oy, 21, C('#c8ccd8'))


def isitici_ciz(k, t, x=190, y=147, oy=OY):
    k.rect(x, y + oy, 10, 44, C('#2a1a14')); k.frame(x, y + oy, 10, 44, C('#5a3a2a'))
    for i in range(8):
        f = 0.5 + 0.5 * math.sin(t * 5.0 + i * 1.3 + _h2(i, 3) * 6)
        col = mixc(C('#ff6a1a'), C('#ffd04a'), f)
        k.rect(x + 2, y + 3 + i * 5 + oy, 6, 3, col)
        k.hline(x + 2, y + 3 + i * 5 + oy, 6, mixc(col, C('#fff2b0'), 0.5))


# ------------------------------------------------------------------ kedi
def kedi_ciz(k, t, cx=338, by=198, oy=OY):
    o = C('#e8903a'); od = C('#b8602a'); cr = C('#f6e2c0'); ol = C('#f6b060'); kk = C('#1f1218')
    # kuyruk (sallanir)
    ang0 = -0.4
    px_, py_ = cx + 6, by - 3
    for i in range(9):
        a = ang0 + math.sin(t * 2.2 + i * 0.35) * 0.55 - i * 0.12
        px_ += math.cos(a) * 1.6; py_ -= math.sin(a) * 1.6 + 0.35
        k.px(int(px_), int(py_) + oy, od if i % 3 == 2 else o); k.px(int(px_), int(py_) + 1 + oy, o)
    # govde
    k.ell(cx, by - 5 + oy, 6, 6, o)
    k.ell(cx, by - 4 + oy, 3, 4, cr)
    k.rect(cx - 5, by - 1 + oy, 4, 2, o); k.rect(cx + 2, by - 1 + oy, 4, 2, o)
    for i in range(3):
        k.hline(cx - 6, by - 8 + i * 2 + oy, 2, od); k.hline(cx + 5, by - 8 + i * 2 + oy, 2, od)
    # kafa
    hy = by - 13
    k.ell(cx, hy + oy, 5, 4, o)
    # kulaklar
    for sx in (-1, 1):
        k.poly([(cx + sx * 5, hy - 2 + oy), (cx + sx * 2, hy - 4 + oy), (cx + sx * 4, hy - 7 + oy)], o)
        k.px(cx + sx * 4, hy - 4 + oy, C('#f08a8a'))
    # gozler (goz kirpma)
    blink = (math.sin(t * 0.9) > 0.97) or ((t % 4.1) > 4.0)
    for sx in (-2, 2):
        if blink:
            k.hline(cx + sx - 1, hy + oy, 2, kk)
        else:
            k.px(cx + sx, hy + oy, C('#8de05a')); k.px(cx + sx, hy - 1 + oy, C('#8de05a')); k.px(cx + sx, hy + oy, kk if False else C('#2a6a1a'))
    k.px(cx, hy + 2 + oy, C('#f08a9a'))
    for sx in (-1, 1):
        k.px(cx + sx * 6, hy + 2 + oy, cr); k.px(cx + sx * 7, hy + 1 + oy, cr)
    k.hline(cx - 3, hy - 3 + oy, 2, od); k.hline(cx + 2, hy - 3 + oy, 2, od); k.px(cx, hy - 3 + oy, od)


# ------------------------------------------------------------------ tezgah ustu esyalar
def tezgah_esya(k, t, oy=OY):
    """Statik/yari-statik tezgah esyalari (tezgah ustu y=195)."""
    top = 195
    # tabak yigini
    for i in range(3):
        k.rect(118, top - 3 - i * 2 + oy, 16, 2, C('#f4efe0')); k.hline(118, top - 3 - i * 2 + oy, 16, C('#9fc3e8')); k.hline(118, top - 2 - i * 2 + oy, 16, C('#c9c3b0'))
    # durumlar (tepsi uzerinde)
    k.rect(204, top - 1 + oy, 34, 2, C('#b0b6c8')); k.hline(204, top - 1 + oy, 34, C('#e6eaf8'))
    for i, xx in enumerate((206, 218, 229)):
        yy = top - 7 + oy
        k.rect(xx, yy, 9, 6, C('#f3dfb4')); k.hline(xx, yy, 9, C('#fff1d0')); k.hline(xx, yy + 5, 9, C('#c9a870'))
        k.rect(xx + 3, yy, 3, 6, C('#d1402e')); k.vline(xx + 3, yy, 6, C('#f26a4a'))
        k.px(xx, yy + 2, C('#7ac043')); k.px(xx + 8, yy + 3, C('#e04a2a'))
    # cay bardaklari
    for xx in (282, 291):
        k.rect(xx, top - 7 + oy, 5, 6, C('#d9701a')); k.hline(xx, top - 7 + oy, 5, C('#ffb860')); k.px(xx + 1, top - 6 + oy, C('#ffe0a0'))
        k.rect(xx - 1, top - 1 + oy, 7, 1, C('#f4efe0')); k.hline(xx, top - 8 + oy, 5, C('#fff2d8'))
    # ayran bardaklari
    for xx in (301, 310):
        k.rect(xx, top - 9 + oy, 6, 8, C('#f6f2ea')); k.vline(xx, top - 9 + oy, 8, C('#d5d0e0')); k.vline(xx + 5, top - 9 + oy, 8, C('#c4bed4'))
        k.rect(xx + 1, top - 6 + oy, 4, 2, C('#4a86d0')); k.px(xx + 2, top - 7 + oy, C('#4a86d0')); k.px(xx + 3, top - 5 + oy, C('#ffffff'))
    # patates kizartmasi
    xx = 320
    k.poly([(xx, top - 7 + oy), (xx + 9, top - 7 + oy), (xx + 7, top - 1 + oy), (xx + 2, top - 1 + oy)], C('#cf3a26'))
    for i in range(5):
        k.vline(xx + 1 + i * 2, top - 11 + (i % 2) + oy, 5, C('#ffd25a')); k.px(xx + 1 + i * 2, top - 11 + (i % 2) + oy, C('#fff0a0'))
    k.hline(xx + 1, top - 6 + oy, 7, C('#f8e8c0'))


# ------------------------------------------------------------------ insanlar (arkadan)
def _rim(sp, renk=(255, 190, 120), a=0.42):
    """Sprite K'sinin dis kenarlarina sicak kenar isigi."""
    s = sp.a
    h, w = s.shape[:2]
    op = s[..., 3] > 0
    for y in range(int(h * 0.58)):
        for x in range(w):
            if not op[y, x]:
                continue
            up = y == 0 or not op[y - 1, x]
            lf = x == 0 or not op[y, x - 1]
            rt = x == w - 1 or not op[y, x + 1]
            if up or lf or rt:
                for i in range(3):
                    s[y, x, i] = int(s[y, x, i] * (1 - a) + renk[i] * a)


NIGHT = np.array([0.62, 0.6, 0.85], np.float32)


def _gn(c):
    return tuple(int(min(255, v * NIGHT[i])) for i, v in enumerate(c[:3]))


def kisi_arka(p, kare=0, t=0.0):
    """Arkadan insan (K). p: dict. kare 0/1 (hafif agirlik degisimi). Cikti ayak = alt orta."""
    h = p.get('boy', 32)
    w = 26
    k = K(w, h + 6)
    gx = w // 2
    ten = C(p.get('ten', '#e0a878')); ust = C(p['ust']); alt = C(p['alt']); ayk = C(p.get('ayak', '#2a1c20'))
    base = h + 6
    # bacaklar
    lh = int(h * 0.42)
    sp = 1 if kare == 0 else 2
    ly = base - lh - 1
    lw = max(3, int(h * 0.1))
    k.rect(gx - lw - 0, ly, lw, lh, alt); k.rect(gx + 1, ly, lw, lh, alt)
    k.vline(gx - lw, ly, lh, shade(alt, 1.2)); k.vline(gx + lw, ly, lh, shade(alt, 0.78))
    k.rect(gx - lw - 1, base - 2, lw + 1, 2, ayk); k.rect(gx + 1, base - 2, lw + 1, 2, ayk)
    # govde
    th = int(h * 0.36)
    ty = ly - th + 1
    sw = p.get('omuz', 11)
    k.rect(gx - sw // 2, ty, sw, th, ust)
    k.vline(gx - sw // 2, ty, th, shade(ust, 1.18)); k.vline(gx + sw // 2 - 1, ty, th, shade(ust, 0.75))
    if p.get('uzun_palto'):
        k.rect(gx - sw // 2 - 1, ty + th - 1, sw + 2, lh // 2, ust)
        k.vline(gx, ty + th, lh // 2, shade(ust, 0.78))
    # kollar
    if p.get('kol_yukari'):
        up = kare == 1
        for sx in (-1, 1):
            ax = gx + sx * (sw // 2 + 1)
            k.rect(ax - (1 if sx < 0 else 0), ty - (5 if up else 3), 2, 6 if up else 4, ust)
            k.px(ax - (1 if sx < 0 else 0), ty - (6 if up else 4), ten); k.px(ax - (1 if sx < 0 else 0) + 1, ty - (6 if up else 4), ten)
    else:
        for sx in (-1, 1):
            ax = gx + sx * (sw // 2 + 1) - (1 if sx < 0 else 0)
            k.rect(ax, ty + 1, 2, th - 1, ust); k.vline(ax + (0 if sx < 0 else 1), ty + 1, th - 1, shade(ust, 0.85))
            k.px(ax, ty + th, ten); k.px(ax + 1, ty + th, ten)
    # canta / sirt cantasi / bavul
    if p.get('canta'):
        bx = gx - sw // 2 - 4
        k.rect(bx, ty + th + 1 + (kare), 5, 5, C(p['canta'])); k.hline(bx, ty + th + 1 + kare, 5, shade(C(p['canta']), 1.3))
        for i in range(3):
            k.px(bx + i + 1, ty + th + 2 + kare, C('#ff9a2a'))
        k.vline(bx + 2, ty + th - 1, 2, C('#7a5a3a'))
    if p.get('sirt'):
        k.rect(gx - 4, ty + 1, 8, th - 2, C(p['sirt'])); k.hline(gx - 4, ty + 1, 8, shade(C(p['sirt']), 1.25))
        k.vline(gx - 4, ty + 1, th - 2, shade(C(p['sirt']), 1.15)); k.rect(gx - 2, ty + th - 5, 4, 3, shade(C(p['sirt']), 0.8))
    if p.get('bavul'):
        bx = gx + sw // 2 + 2
        k.rect(bx, ty + th + 2, 6, 5, C(p['bavul'])); k.hline(bx, ty + th + 2, 6, shade(C(p['bavul']), 1.3)); k.hline(bx + 1, ty + th + 1, 4, C('#2a1a10'))
    # kafa
    hr = max(4, int(h * 0.125))
    hy = ty - hr + 1
    k.rect(gx - 1, ty - 1, 3, 2, ten)  # boyun
    k.ell(gx, hy, hr, hr, ten)
    if p.get('esarp'):
        es = C(p['esarp']); k.ell(gx, hy - 1, hr + 1, hr, es)
        k.rect(gx - hr - 1, hy, hr * 2 + 3, 4, es); k.hline(gx - hr, hy + 4, hr * 2 + 1, shade(es, 0.8))
        for (dx, dy) in ((-3, -2), (0, -3), (3, -1), (-2, 1), (2, 2)):
            k.px(gx + dx, hy + dy, C(p.get('esarp_benek', '#c8402e')))
    else:
        sac = C(p.get('sac', '#2a1c20'))
        k.ell(gx, hy - 1, hr, hr, sac)
        k.rect(gx - hr, hy - 1, hr * 2 + 1, 4, sac)
        if p.get('orgu'):
            for i in (-2, 0, 2):
                k.vline(gx + i, hy + 3, 7, sac); k.px(gx + i, hy + 9, C('#c8402e'))
        if p.get('sapka'):
            k.rect(gx - hr - 1, hy - 4, hr * 2 + 3, 3, C(p['sapka'])); k.rect(gx - hr - 2, hy - 1, hr * 2 + 5, 1, shade(C(p['sapka']), 0.8))
    if p.get('golgeli', True):
        pass
    # gece notrlemesi + kenar isigi
    s = k.a
    for i in range(3):
        s[..., i] = np.where(s[..., 3] > 0, np.minimum(255, s[..., i] * NIGHT[i]), s[..., i]).astype(np.uint8)
    _rim(k)
    return k


KISILER = {
    'teyze': dict(boy=42, ust='#d6a42a', alt='#7a5a3a', ten='#e8b890', esarp='#f2ead4', canta='#f2a030', uzun_palto=True, omuz=16, ayak='#3a2a22'),
    'kiz': dict(boy=40, ust='#d6402e', alt='#2a4a9a', ten='#f0c098', sac='#3a2418', sirt='#f0c030', orgu=True, omuz=14, ayak='#e8e8f0'),
    'cocuk': dict(boy=30, ust='#f0f0f0', alt='#3a5ab0', ten='#f0c098', sac='#2a1c20', kol_yukari=True, omuz=12),
    'bay': dict(boy=46, ust='#4a5a9a', alt='#2e3a6a', ten='#e0a878', sac='#1c1418', bavul='#a8742a', omuz=17, ayak='#1c1418'),
}


# ------------------------------------------------------------------ yuruyen (yandan)
def kisi_yan(p, adim=0, sag=True):
    h = p.get('boy', 30)
    w = 28
    k = K(w, h + 4)
    ten = C(p.get('ten', '#e0a878')); ust = C(p['ust']); alt = C(p['alt']); ayk = C(p.get('ayak', '#2a1c20'))
    base = h + 4
    lh = int(h * 0.42); ly = base - lh - 1; gx = w // 2
    sw = (adim % 4)
    off = [(-3, 3), (-1, 1), (3, -3), (1, -1)][sw]
    for (dx, col) in ((off[0], shade(alt, 0.75)), (off[1], alt)):
        k.rect(gx - 1 + dx, ly, 4, lh, col)
        k.rect(gx - 1 + dx + 1, base - 2, 4, 2, ayk)
    th = int(h * 0.36); ty = ly - th + 1
    k.rect(gx - 4, ty, 9, th, ust); k.vline(gx - 4, ty, th, shade(ust, 1.2))
    ao = -off[0] // 2
    k.rect(gx - 1 + ao, ty + 1, 2, th - 1, shade(ust, 0.8)); k.px(gx - 1 + ao, ty + th, ten); k.px(gx + ao, ty + th, ten)
    hr = 5; hy = ty - hr + 1
    k.rect(gx, ty - 1, 3, 2, ten)
    k.ell(gx + 1, hy, hr, hr, ten)
    sac = C(p.get('sac', '#2a1c20'))
    k.ell(gx, hy - 1, hr, hr - 1, sac); k.rect(gx - hr, hy - 1, hr + 1, 4, sac)
    if p.get('sapka'):
        k.rect(gx - hr, hy - 4, hr * 2, 3, C(p['sapka'])); k.hline(gx + 2, hy - 1, 6, shade(C(p['sapka']), 0.8))
    k.px(gx + 4, hy + 1, C('#1c1418'))
    s = k.a
    for i in range(3):
        s[..., i] = np.where(s[..., 3] > 0, np.minimum(255, s[..., i] * NIGHT[i]), s[..., i]).astype(np.uint8)
    _rim(k)
    if not sag:
        k.a = k.a[:, ::-1].copy()
    return k


# ------------------------------------------------------------------ guvercin
def guvercin_ciz(k, t, x, y, ph=0.0, oy=OY, sag=True):
    g = C('#7a80a8'); gd = C('#555a82'); gl = C('#a4aad0'); mor = C('#8a6aa8'); gz = C('#ffb050')
    peck = max(0.0, math.sin(t * 2.4 + ph)) ** 6
    hd = int(round(peck * 3))
    s = 1 if sag else -1
    k.ell(x, y - 3 + oy, 5, 3, g)
    k.hline(x - 4, y - 5 + oy, 9, gl)
    for i in range(3):
        k.px(x - s * (5 + i), y - 3 + i // 2 + oy, gd)          # kuyruk
    k.rect(x - 3 * s, y - 4 + oy, 4 * s if s > 0 else 4, 2, gd) if False else None
    hx = x + s * 4; hy = y - 7 + hd
    k.disc(hx, hy + oy, 2, gd if False else g)
    k.px(hx, hy - 1 + oy, mor); k.px(hx - s, hy + oy, mor)
    k.px(hx + s * 2, hy + 1 + oy, gz); k.px(hx + s, hy - 1 + oy, C('#101018'))
    k.vline(x - 1, y + oy, 2, gz); k.vline(x + 2, y + oy, 2, gz)
    if hd > 1:
        k.px(x + s * 3, y - 5 + oy, g)


# ------------------------------------------------------------------ ip isiklari
def ip_noktalari(p0, p1, sag, n):
    pts = []
    for i in range(n + 1):
        u = i / float(n)
        x = p0[0] + (p1[0] - p0[0]) * u
        y = p0[1] + (p1[1] - p0[1]) * u + sag * 4 * u * (1 - u)
        pts.append((x, y))
    return pts


BULB_COLS = [C('#fff2c0'), C('#ffd060'), C('#ff9a68'), C('#ffe6a0')]


def ip_isik_ciz(em, glow_list, t, t_on, p0=(10, 14), p1=(466, 30), sag=22, n=34, oy=OY):
    """Ip + ampuller. em: emissive K. glow_list: (x,y,R,col,str) ekler."""
    pts = ip_noktalari(p0, p1, sag, n * 3)
    for (x, y) in pts:
        em.px(int(round(x)), int(round(y)) + oy, C('#1a1438'))
    for i in range(n + 1):
        u = i / float(n)
        x = p0[0] + (p1[0] - p0[0]) * u
        y = p0[1] + (p1[1] - p0[1]) * u + sag * 4 * u * (1 - u)
        ton = t_on + i * 0.07
        if t < ton:
            em.rect(int(x), int(y) + 1 + oy, 2, 3, C('#3a2e48'))
            continue
        fl = 1.0
        if t < ton + 0.5:
            fl = 1.0 if int((t - ton) * 14) % 2 == 0 else 0.35
        col = BULB_COLS[i % 4]
        col = tuple(int(c * (0.78 + 0.22 * math.sin(t * 3.0 + i))) for c in col)
        col = tuple(int(c * fl) for c in col)
        em.rect(int(x), int(y) + 1 + oy, 2, 3, col)
        em.px(int(x), int(y) + 1 + oy, (255, 255, 240))
        glow_list.append((x + 1, y + 2, 7, BULB_COLS[i % 4], 0.55 * fl))


# ------------------------------------------------------------------ buhar
def buhar_ciz(em, t, kaynaklar, oy=OY, n=7):
    """kaynaklar: [(x,y_taban, yukseklik, genislik)] - beyaz kabarciklar."""
    for si, (sx, sy, hh, ww) in enumerate(kaynaklar):
        for i in range(n):
            ph = (t * 0.55 + i / float(n) + si * 0.31) % 1.0
            yy = sy - ph * hh
            xx = sx + math.sin(ph * 6.28 * 1.5 + i * 1.9 + si) * ww * (0.4 + ph)
            a = int(95 * math.sin(ph * math.pi))
            if a > 6:
                em.px(int(xx), int(yy) + oy, (245, 240, 235), a)
                if ph > 0.25:
                    em.px(int(xx) + 1, int(yy) + oy, (245, 240, 235), a // 2)
                    em.px(int(xx), int(yy) + 1 + oy, (245, 240, 235), a // 2)
