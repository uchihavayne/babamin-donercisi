# -*- coding: utf-8 -*-
"""Oyun ekrani (ust yarisi): fayans duvar, tas sutunlar, sokak manzarali pencere, on yuzlu musteriler, siparis balonlari."""
from cz import *
import arka, esya, sokak

WX0, WY0, WX1, WY1 = 604, 134, 1732, 512     # pencere acikligi
K_SIYAH = '#2b1d2c'


# ------------------------------------------------------------------------------------------------- duvarlar
def duvar_fayans(S, x0=170, x1=1750, y0=0, y1=660):
    R = Rnd(14)
    ts = 46
    cols = ['#3e8fb0', '#4a9cbc', '#357fa4', '#58a8c2', '#2f6f96']
    groups = {c: '' for c in cols}
    nx, ny = int((x1 - x0) / ts) + 1, int((y1 - y0) / ts) + 1
    for j in range(ny):
        for i in range(nx):
            x, y = x0 + i * ts, y0 + j * ts
            groups[R.pick(cols)] += f'M {x + 1.5:.1f},{y + 1.5:.1f} L {x + ts - 1.5:.1f},{y + 1.5:.1f} L {x + ts - 1.5:.1f},{y + ts - 1.5:.1f} L {x + 1.5:.1f},{y + ts - 1.5:.1f} Z '
    with S.layer(box=(x0 - 10, y0 - 10, x1 - x0 + 20, y1 - y0 + 20), ws=1.4):
        base = rrect(x0, y0, x1 - x0, y1 - y0, 0)
        S.fill(base, '#2a5a7c', 'l')
        for c, d in groups.items(): S.fill(d, c, 's', 1.0)
        grid = ''.join(f'M {x0},{y0 + j * ts} L {x1},{y0 + j * ts} ' for j in range(ny + 1)) + ''.join(f'M {x0 + i * ts},{y0} L {x0 + i * ts},{y1} ' for i in range(nx + 1))
        S.line(grid, 1.0, '#143252', .55)
        hl = ''
        for j in range(ny):
            for i in range(nx):
                if R.r() < .5:
                    x, y = x0 + i * ts, y0 + j * ts
                    hl += f'M {x + 6:.1f},{y + 7:.1f} L {x + ts * .5:.1f},{y + 6:.1f} '
        S.line(hl, 1.6, '#e8f6ff', .45)
        # ust kosegen koyulasma + sicak isik (sol: doner/isitici)
        S.fill(base, S.lin([(0, '#14284a', .55), (.28, '#14284a', .0), (1, '#14284a', 0)], 0, 0, 0, 1), 'l', 1.0, 'multiply', to='over')
        S.fill(base, S.rad([(0, '#ffb45a', .6), (1, '#ffb45a', 0)], .22, .55, .5), 'l', 1.0, 'screen', to='over')


def tas_sutun(S, x0, x1, seed=3, y0=0, y1=1080, koyu_sag=True):
    R = Rnd(seed)
    pal = ['#b09c96', '#9c8c90', '#c0aca2', '#8e8088', '#a8949a']
    groups = {c: [] for c in pal}
    y = y0
    while y < y1:
        h = R.a(48, 66)
        x = x0 - R.a(0, 70)
        while x < x1:
            w = R.a(66, 124)
            xa, xb = max(x, x0), min(x + w, x1)
            if xb - xa > 16:
                groups[R.pick(pal)].append(rrect(xa + 1.5, y + 1.5, xb - xa - 3, min(h, y1 - y) - 3, 7))
            x += w
        y += h
    with S.layer(box=(x0 - 12, y0 - 4, x1 - x0 + 24, y1 - y0 + 8), ws=2.0):
        S.fill(rrect(x0, y0, x1 - x0, y1 - y0, 0), '#4a3c4c', 'l')
        allp = ''
        for c, L in groups.items():
            d = ' '.join(L)
            allp += d + ' '
            S.fill(d, c, 's', 1.0)
        S.line(allp, 1.2, INK, .75)
        a, b = (0, 1) if koyu_sag else (1, 0)
        S.fill(rrect(x0, y0, x1 - x0, y1 - y0, 0), S.lin([(0, '#2a1a3a', .05), (1, '#2a1a3a', .55)], a, 0, b, 0), 'l', 1.0, 'multiply', to='over')


# ------------------------------------------------------------------------------------------------- pencere manzarasi
def _evler(S, cp, taban, x0, x1, renk, seed, yuksek, oran, ink=.45):
    R = Rnd(seed)
    x = x0 - R.a(0, 40)
    while x < x1:
        bw, bh = R.a(80, 150), R.a(*yuksek)
        col = mix(renk, '#5a4a86', R.r() * .35)
        top = taban - bh
        p = poly([(x, taban + 4), (x, top), (x + bw, top - R.a(-6, 12)), (x + bw, taban + 4)])
        S.fill(p, col, 'm', .96, clip=cp)
        S.line(p, 1.0, INK, ink, clip=cp)
        for yy in range(int(top + 14), int(taban - 14), 26):
            for xx in range(int(x + 10), int(x + bw - 14), 24):
                if R.r() < oran:
                    S.fill(rrect(xx, yy, 10, 14, 1), '#ffd58a', 's', R.a(.6, .95), clip=cp)
        x += bw + R.a(-8, 4)


def taksi(S, x, y, s=1.0):
    with S.layer(box=(-120, -90, 240, 130), tf=f'translate({x},{y}) scale({s})', ws=1.4):
        body = curve([(-92, 0), (-90, -22), (-70, -30), (-46, -52), (30, -52), (56, -30), (86, -24), (94, -4), (90, 8), (-90, 8)], True, .7)
        S.shape(body, S.lin([(0, '#ffd648'), (1, '#e8a81e')], 0, 0, 0, 1), 1.5, 's')
        S.shape(poly([(-44, -30), (-34, -46), (-4, -46), (-4, -30)]), '#b8dcf0', 1.1, 's')
        S.shape(poly([(4, -30), (4, -46), (28, -46), (46, -30)]), '#b8dcf0', 1.1, 's')
        S.shape(rrect(-14, -66, 30, 14, 3), '#fff4c0', 1.1, 's')
        S.text(1, -55, 'TAKSİ', 9, '#3a2733', '#3a2733', 0, ls=.5, style='normal', weight='bold')
        S.line('M -88,-8 L 90,-8', .9, '#7a5a14', .6)
        for wx in (-52, 56):
            S.shape(ell(wx, 8, 14, 14), '#2a2230', 1.3, 's')
            S.fill(ell(wx, 8, 6, 6), '#a8a8c0', 's', 1.0)
        S.fill(ell(90, -10, 9, 7), '#fff6c0', 's', 1.0)
        S.glow(98, -10, 60, '#ffe9a0', .9, ry=34)


def pencere_manzara(S):
    w, h = WX1 - WX0, WY1 - WY0
    op = rrect(WX0, WY0, w, h, 0)
    with S.layer(box=(WX0 - 20, WY0 - 20, w + 40, h + 40), ws=1.6):
        cp = S.clip(op)
        sky = S.lin([(0, '#2e3f78'), (.3, '#6f62a2'), (.55, '#e88c9e'), (.78, '#ffb894'), (1, '#ffd8a2')], 0, 0, 0, 1)
        S.fill(op, sky, 'l', 1.0, clip=cp)
        for cx, cy, rx, ry, col, opc in [(780, 230, 220, 20, '#ffa6b4', .55), (1200, 300, 260, 22, '#ffd0a8', .6), (1560, 215, 240, 18, '#ff9cb0', .5), (940, 168, 200, 14, '#b890c8', .4)]:
            S.fill(ell(cx, cy, rx, ry), col, 'sis', opc, clip=cp)
        # uzak siluet: cami + evler
        _evler(S, cp, 470, WX0, WX1, '#9a82b6', 31, (70, 150), .3, .4)
        mx = 1250
        for d in (f'M {mx - 80},470 L {mx - 80},430 C {mx - 80},368 {mx + 80},368 {mx + 80},430 L {mx + 80},470 Z',):
            S.fill(d, '#8b76ac', 'm', .95, clip=cp)
            S.line(d, 1.0, INK, .45, clip=cp)
        S.fill(f'M {mx - 3},374 L {mx},352 L {mx + 3},374 Z', '#8b76ac', 's', .95, clip=cp)
        for dx in (-108, 108):
            S.fill(rrect(mx + dx - 6, 330, 12, 142, 2), '#8b76ac', 's', .95, clip=cp)
            S.fill(f'M {mx + dx - 8},330 L {mx + dx},296 L {mx + dx + 8},330 Z', '#8b76ac', 's', .95, clip=cp)
            S.line(f'M {mx + dx - 6},330 L {mx + dx - 6},470 M {mx + dx + 6},330 L {mx + dx + 6},470', .9, INK, .4, clip=cp)
        for i in range(5):
            S.fill(arch(mx - 56 + i * 26, 424, 12, 26, 6), '#ffd58a', 's', .85, clip=cp)
        # karsi sokak: pembe-turuncu binalar
        _evler(S, cp, 520, WX0, WX1, '#c98aa0', 44, (110, 200), .45, .5)
    taksi(S, 690, 506, .92)
    # lamba diregi (iki yan)
    sokak.lamba_diregi(S, 668, 512, 252)
    sokak.lamba_diregi(S, 1700, 512, 262)
    # ip isiklar
    arka.isik_dizisi(S, [(WX0, 190), ((WX0 + WX1) / 2, 236), (WX1, 186)], 20)


# ------------------------------------------------------------------------------------------------- yuz parcalari (temiz, ozenli; anime-vari ama anime degil)
def yuz_sekli(genis=41, ust=47, cene=48, cene_genis=1.0, dy=0.0):
    pts = [(0, -ust), (genis * .64, -ust * .9), (genis, -ust * .43), (genis, genis * .15), (genis * .84 * cene_genis, genis * .68), (genis * .45 * cene_genis, cene * .89), (0, cene),
           (-genis * .45 * cene_genis, cene * .89), (-genis * .84 * cene_genis, genis * .68), (-genis, genis * .15), (-genis, -ust * .43), (-genis * .64, -ust * .9)]
    return curve([(px, py + dy) for px, py in pts], True, .9)


def goz(S, x, y, w=15, h=10.5, iris='#6a4030', yan=1, bak=0.0, kirpik=True, kalin=2.1, yorgun=0.0):
    a = (f'M {x - w / 2:.1f},{y + .5:.1f} Q {x:.1f},{y - h * 1.05:.1f} {x + w / 2:.1f},{y + .5:.1f} '
         f'Q {x:.1f},{y + h * .78:.1f} {x - w / 2:.1f},{y + .5:.1f} Z')
    cp = S.clip(a)
    S.fill(a, '#fffaf4', 's', 1.0)
    ir = S.rad([(0, acik(iris, .45, '#fff0d8')), (.6, iris), (1, koyu(iris, .45))], .5, .66, .58)
    S.fill(ell(x + bak, y + h * .06, h * .60, h * .66), ir, 's', 1.0, None, cp)
    S.fill(ell(x + bak, y + h * .02, h * .27, h * .32), '#1a1020', 's', 1.0, None, cp)
    S.fill(ell(x + bak, y - h * .42, h * .85, h * .42), '#2a1a28', 's', .32, 'multiply', cp)
    S.fill(ell(x + bak - h * .2, y - h * .22, h * .16, h * .19), '#ffffff', 's', 1.0, None, cp)
    S.fill(ell(x + bak + h * .2, y + h * .2, h * .08, h * .08), '#ffffff', 's', .85, None, cp)
    S.line(f'M {x - w / 2 - 1.2:.1f},{y + .8 + yorgun:.1f} Q {x:.1f},{y - h * 1.28:.1f} {x + w / 2 + 1.2:.1f},{y + .3:.1f}', kalin, INK, 1)
    if kirpik: S.line(f'M {x + yan * (w / 2 + 1.2):.1f},{y + .3:.1f} l {yan * 3.8:.1f},-2.4', 1.5, INK, 1)
    S.line(f'M {x - w / 2 + 2:.1f},{y + h * .52:.1f} Q {x:.1f},{y + h * .88:.1f} {x + w / 2 - 2:.1f},{y + h * .5:.1f}', .8, '#8a5a52', .55)


def kas(S, x, y, w=15, egim=0.0, renk='#4a3040', kalin=3.4, yan=1):
    """tepeden inceye kil kas: ic uc kalin, dis uc ince. egim>0: ic uc asagida (sinirli/stresli)"""
    ox, ix = (x - w / 2, x + w / 2) if yan == -1 else (x + w / 2, x - w / 2)
    pts = [(ox, y), ((ox + ix) / 2, y - 3.2 + egim * .5), (ix, y + egim)]
    S.fill(tube(pts, 1.0, kalin), renk, 's', .97)


def agiz(S, x, y, tur='gulen', w=10):
    if tur == 'gulen':
        d = f'M {x - w:.1f},{y:.1f} Q {x:.1f},{y + w * 1.2:.1f} {x + w:.1f},{y:.1f} Q {x:.1f},{y - 1.6:.1f} {x - w:.1f},{y:.1f} Z'
        cp = S.clip(d)
        S.fill(d, '#8a2e34', 's', 1.0)
        S.fill(rrect(x - w * .8, y - 2.5, w * 1.6, 5.4, 2.2), '#ffffff', 's', 1.0, None, cp)
        S.fill(ell(x, y + w * .8, w * .6, w * .34), '#f08a8a', 's', 1.0, None, cp)
        S.line(d, 1.4, '#7a2a2e', 1)
    elif tur == 'nazik':
        S.line(f'M {x - w:.1f},{y:.1f} Q {x:.1f},{y + w * .8:.1f} {x + w:.1f},{y:.1f}', 1.9, '#9a4a46', 1)
        S.line(f'M {x - w - 1.5:.1f},{y - 1.2:.1f} l 1.8,2.4 M {x + w + 1.5:.1f},{y - 1.2:.1f} l -1.8,2.4', 1.1, '#9a5a52', .7)
    elif tur == 'sakin':
        S.line(f'M {x - w * .6:.1f},{y + 1:.1f} Q {x:.1f},{y + 4:.1f} {x + w * .6:.1f},{y + 1:.1f}', 1.7, '#9a4a46', 1)
    elif tur == 'stres':
        S.line(f'M {x - w:.1f},{y + 3:.1f} q {w * .5:.1f},-4.6 {w:.1f},0 t {w:.1f},0', 1.8, '#9a4a46', 1)


def yanak(S, x, y, rx=9, ry=6, renk='#ff8f86', op=.42):
    S.fill(ell(x, y, rx, ry), renk, 'b4', op)


def burun(S, x, y, tur=0):
    if tur == 0:
        S.line(f'M {x - 2:.1f},{y:.1f} q 2,3.2 4.2,0', 1.2, '#a8644c', .85)
    else:
        S.line(f'M {x + 1:.1f},{y - 9:.1f} q -5,9 0,14 q 4,2 7,-2', 1.3, '#a8644c', .85)
    S.fill(ell(x + 1.2, y - 5, 1.7, 2.6), '#ffffff', 's', .3)


def sac_isik(S, parlak_d, gol_d, clip_d, renk_parlak, renk_gol, op_p=.7, op_g=.45):
    S.shade(gol_d, renk_gol, clip_d, op_g, 's')
    S.light(parlak_d, renk_parlak, clip_d, op_p, 's')


# ------------------------------------------------------------------------------------------------- musteriler (pencerenin ardinda, bel ustu)
def kiz_bust(S, x, y, s=1.2, klip=None):
    sk, sk_g = '#f8d6b8', '#e0a888'
    h0, h1, h2 = '#6a4038', '#43262a', '#a87460'
    with S.layer(box=(-150, -120, 300, 340), tf=f'translate({x},{y}) scale({s})', ws=1.6, clip=klip):
        for sx in (-1, 1):
            pt = tube([(sx * 40, -8), (sx * 64, 30), (sx * 62, 88)], 25, 15)
            S.shape(pt, S.lin([(0, h0), (1, h1)], 0, 0, 1, 0), 1.3, 's')
            S.fill(tube([(sx * 48, 2), (sx * 67, 34), (sx * 64, 80)], 5, 2.6), h2, 's', .55, None, S.clip(pt))
        S.cut()
        S.shape(rrect(-12, 30, 24, 34, 8), sk_g, 1.2, 's')
        S.cut()
        tr = curve([(-64, 62), (-70, 112), (-68, 210), (68, 210), (70, 112), (64, 62), (34, 52), (-34, 52)], True)
        S.shape(tr, S.lin([(0, '#e55f4c'), (1, '#b2342f')], 0, 0, 1, 0), 1.5, 'm')
        S.shade('M 18,52 L 64,62 L 70,112 L 68,210 L 28,210 Z', '#5a1a2a', tr, .30, 's')
        S.light('M -60,66 L -48,60 L -52,150 L -62,150 Z', '#ff9a86', tr, .5, 's')
        S.line('M -42,58 C -50,100 -48,160 -44,206 M 42,58 C 50,100 48,160 44,206', 3.2, '#6a3a1a', .8)
        S.cut()
        S.shape(poly([(-34, 52), (-2, 58), (-18, 96)]), '#ffffff', 1.2, 's')
        S.shape(poly([(34, 52), (2, 58), (18, 96)]), '#ffffff', 1.2, 's')
        S.shade('M 34,52 L 2,58 L 18,96 Z', '#8a7a9a', None, .22, 's')
        S.shape(poly([(-9, 70), (0, 76), (-9, 86)]), '#d8453a', 1.0, 's')
        S.shape(poly([(9, 70), (0, 76), (9, 86)]), '#d8453a', 1.0, 's')
        S.shape(ell(0, 76, 3.2, 3.2), '#b2342f', .9, 's')
        S.line('M 0,98 L 0,210', .9, '#5a1a2a', .55)
        S.dots([(0, 124, 1), (0, 154, 1), (0, 184, 1)], '#f6d070', 3.4, 1)
        S.cut()
        # kol: para tutan el yukari
        S.shape(tube([(60, 78), (94, 62), (98, 22)], 24, 19), '#e55f4c', 1.4, 's')
        S.shade(tube([(70, 80), (100, 66), (104, 26)], 7, 5), '#7a1a2a', None, .3, 's')
        S.shape(ell(98, 12, 11, 12), sk, 1.3, 's')
        S.line('M 93,6 q 2,4 0,8 M 99,4 q 2,4 0,9', .9, '#a8644c', .7)
        S.shape(ell(108, -12, 10, 10), '#f6cc4a', 1.2, 's')
        S.line(ell(108, -12, 6.4, 6.4), .8, '#a87a14', .8)
        S.light('M 103,-18 q 4,-3 8,0', '#fff6c8', None, .9, 's')
        S.cut()
        S.shape(ell(0, -8, 49, 53), S.lin([(0, h0), (1, h1)], 0, 0, 1, 1), 1.5, 'm')
        S.cut()
        head = yuz_sekli(41, 47, 48)
        S.shape(head, S.rad([(0, '#fee4cc'), (.7, sk), (1, '#eabb98')], .5, .4, .65), 1.5, 'm')
        S.shade('M 16,-46 C 42,-34 46,12 32,32 C 24,44 12,50 0,50 C 14,34 20,2 16,-46 Z', '#c8866a', head, .30, 's')
        yanak(S, -26, 21, 10, 6.5)
        yanak(S, 26, 21, 10, 6.5)
        S.cut()
        goz(S, -16, 5, 15.5, 11.2, '#7a4a38', yan=-1, bak=.6)
        goz(S, 16, 5, 15.5, 11.2, '#7a4a38', yan=1, bak=-.6)
        kas(S, -16, -11, 15, 0, '#4a2a2a', 3.2, yan=-1)
        kas(S, 16, -11, 15, 0, '#4a2a2a', 3.2, yan=1)
        burun(S, 0, 19)
        agiz(S, 0, 30, 'gulen', 9.5)
        S.cut()
        bangs = curve([(-47, -2), (-45, -32), (-26, -52), (0, -58), (26, -52), (45, -32), (47, -2), (38, -17), (29, -31), (17, -17), (5, -33), (-8, -18), (-20, -31), (-33, -16)], True, .85)
        S.shape(bangs, S.lin([(0, h0), (1, h1)], 0, 0, 1, 1), 1.4, 's')
        sac_isik(S, 'M -32,-48 C -14,-58 12,-57 28,-45 C 8,-52 -12,-50 -28,-38 Z', 'M 6,-56 L 47,-4 L 38,-17 L 29,-31 L 17,-17 L 5,-33 Z', bangs, h2, '#2a1418')
        S.line('M -24,-30 Q -8,-44 -2,-52 M 6,-34 Q 16,-44 18,-52', .8, '#2a1418', .55, clip=S.clip(bangs))
        for sx in (-1, 1):
            S.shape(ell(sx * 40, -22, 7, 6), '#e04a3a', 1.0, 's')
            S.light(f'M {sx * 40 - 3},-25 q 3,-2 6,0', '#ffb0a0', None, .8, 's')


def teyze_bust(S, x, y, s=1.2, klip=None):
    sk, kum = '#f3c8a4', '#f8eed6'
    with S.layer(box=(-150, -130, 300, 360), tf=f'translate({x},{y}) scale({s})', ws=1.6, clip=klip):
        tr = curve([(-76, 66), (-84, 120), (-80, 214), (80, 214), (84, 120), (76, 66), (40, 54), (-40, 54)], True)
        S.shape(tr, S.lin([(0, '#f0bc52'), (1, '#b98430')], 0, 0, 1, 0), 1.5, 'm')
        S.shade('M 18,54 L 76,66 L 84,120 L 80,214 L 30,214 Z', '#5a2a3a', tr, .30, 's')
        S.light('M -70,70 L -56,62 L -60,160 L -72,160 Z', '#ffe08a', tr, .45, 's')
        S.shape(poly([(-40, 54), (0, 106), (-12, 60)]), '#94622e', 1.2, 's')
        S.shape(poly([(40, 54), (0, 106), (12, 60)]), '#94622e', 1.2, 's')
        S.dots([(0, 134, 1), (0, 168, 1), (0, 202, 1)], '#6a3a1a', 4.8, .95)
        S.dots([(-1.4, 132.6, 1), (-1.4, 166.6, 1), (-1.4, 200.6, 1)], '#c89a60', 1.6, .9)
        S.cut()
        # basortusu: arka kisim
        sc = ell(0, -2, 56, 58)
        S.shape(sc, S.lin([(0, '#fff6e2'), (1, '#e6d4b0')], 0, 0, 1, 1), 1.5, 'm')
        R = Rnd(21)
        cpk = S.clip(sc)
        for i in range(26):
            S.fill(ell(R.a(-52, 52), R.a(-54, 54), 3.4, 2.4), '#d8453a' if i % 3 else '#4f8a56', 's', .85, None, cpk)
        S.shade('M 18,-56 L 56,-20 L 52,40 L 10,58 Z', '#8a6a7a', sc, .22, 's')
        S.cut()
        # yuz
        face = yuz_sekli(38, 43, 46, .96, dy=8)
        S.shape(face, S.rad([(0, '#fcdcc0'), (.7, sk), (1, '#e0a98a')], .5, .45, .65), 1.4, 'm')
        S.shade('M 14,-34 C 40,-22 44,22 30,42 C 22,52 10,56 0,56 C 12,40 18,12 14,-34 Z', '#c8866a', face, .28, 's')
        yanak(S, -24, 27, 10, 6.5, '#f0786e', .45)
        yanak(S, 24, 27, 10, 6.5, '#f0786e', .45)
        S.cut()
        S.line('M -31,9 l -6,-3 M -31,14 l -7,1 M 31,9 l 6,-3 M 31,14 l 7,1 M -21,37 q -3,4 -1,9 M 21,37 q 3,4 1,9', .9, '#a8644c', .5)
        goz(S, -16, 8, 11.5, 8.4, '#5a4636', yan=-1, kirpik=False, kalin=1.7, yorgun=1.2)
        goz(S, 16, 8, 11.5, 8.4, '#5a4636', yan=1, kirpik=False, kalin=1.7, yorgun=1.2)
        for sx in (-1, 1):
            S.line(ell(sx * 16, 8, 13.5, 13), 1.5, '#6a5a62', .95)
            S.light(f'M {sx * 16 - 8},2 q 4,-5 11,-3', '#ffffff', None, .75, 's')
        S.line('M -2.5,8 q 2.5,-3 5,0', 1.4, '#6a5a62', .95)
        kas(S, -16, -9, 15, -1, '#a8a0a8', 2.6, yan=-1)
        kas(S, 16, -9, 15, -1, '#a8a0a8', 2.6, yan=1)
        burun(S, 0, 13, 1)
        agiz(S, 0, 34, 'nazik', 10)
        S.cut()
        band = 'M -43,-6 C -41,-46 41,-46 43,-6 C 30,-27 -30,-27 -43,-6 Z'
        S.shape(band, S.lin([(0, '#fff6e2'), (1, '#e6d4b0')], 0, 0, 1, 1), 1.3, 's')
        cpb = S.clip(band)
        for i in range(10):
            S.fill(ell(R.a(-38, 38), R.a(-42, -14), 3.0, 2.2), '#d8453a' if i % 3 else '#4f8a56', 's', .9, None, cpb)
        S.shade('M -41,-12 C -30,-27 30,-27 41,-12 L 41,-6 C 28,-21 -28,-21 -41,-6 Z', '#6a3a4a', band, .28, 's')
        S.shape(poly([(-6, 57), (-21, 73), (-8, 70)]), kum, 1.1, 's')
        S.shape(poly([(6, 57), (21, 73), (8, 70)]), kum, 1.1, 's')
        S.shape(ell(0, 54, 12, 8), kum, 1.2, 's')
        S.dots([(-14, 66, 1), (14, 66, 1), (-2, 52, 1), (3, 55, 1)], '#d8453a', 1.8, .9)


def memur_bust(S, x, y, s=1.2, klip=None):
    sk, sk_g = '#f0c098', '#d9a07c'
    with S.layer(box=(-150, -120, 300, 340), tf=f'translate({x},{y}) scale({s})', ws=1.6, clip=klip):
        S.shape(rrect(-14, 32, 28, 34, 8), sk_g, 1.2, 's')
        S.cut()
        tr = curve([(-72, 66), (-80, 120), (-76, 214), (76, 214), (80, 120), (72, 66), (38, 54), (-38, 54)], True)
        S.shape(tr, S.lin([(0, '#a2aad0'), (1, '#6c74a0')], 0, 0, 1, 0), 1.5, 'm')
        S.shade('M 18,54 L 72,66 L 80,120 L 76,214 L 28,214 Z', '#1a2050', tr, .30, 's')
        S.light('M -70,70 L -56,62 L -60,170 L -72,170 Z', '#c8d0ff', tr, .4, 's')
        S.line('M -50,70 C -54,120 -50,170 -46,214', .9, '#1a1a3a', .4)
        S.cut()
        S.shape(poly([(-36, 54), (0, 62), (-16, 108)]), '#ffffff', 1.2, 's')
        S.shape(poly([(36, 54), (0, 62), (16, 108)]), '#ffffff', 1.2, 's')
        S.shade('M 36,54 L 0,62 L 16,108 Z', '#8a8aa8', None, .2, 's')
        S.shape(poly([(-6, 68), (6, 68), (4, 78), (-4, 78)]), '#d8453a', 1.0, 's')
        S.shape(poly([(-5, 80), (5, 80), (9, 150), (0, 164), (-9, 150)]), '#d8453a', 1.3, 's')
        S.shade('M 0,80 L 5,80 L 9,150 L 0,164 Z', '#5a0a1a', None, .3, 's')
        S.line('M -36,70 L -18,214 M 36,70 L 18,214', 1.0, '#1a1a3a', .5)
        S.cut()
        S.shape(tube([(-62, 84), (-100, 128), (-88, 70), (-84, 58)], 26, 21), '#a2aad0', 1.4, 's')
        S.shape(rrect(-98, 40, 28, 12, 4), '#ffffff', 1.1, 's')
        S.shape(ell(-84, 34, 12, 13), sk, 1.3, 's')
        S.shape(ell(-84, 56, 11, 11), '#f6f2e8', 1.3, 's')
        S.line('M -84,56 l 0,-6 M -84,56 l 5,2', 1.1, INK, 1)
        S.cut()
        S.shape(ell(-31, 2, 8, 11), sk, 1.1, 's')
        S.shape(ell(31, 2, 8, 11), sk, 1.1, 's')
        head = yuz_sekli(39, 46, 47, 1.08)
        S.shape(head, S.rad([(0, '#f8d2ae'), (.7, sk), (1, '#d9a07c')], .5, .45, .65), 1.5, 'm')
        S.shade('M 14,-45 C 40,-32 44,12 30,34 C 22,46 10,49 0,49 C 12,32 18,2 14,-45 Z', '#c0805e', head, .30, 's')
        yanak(S, -24, 22, 9, 5.5, '#e8786e', .32)
        yanak(S, 24, 22, 9, 5.5, '#e8786e', .32)
        S.cut()
        goz(S, -17, 7, 13.5, 9.6, '#3a3a4e', yan=-1, kirpik=False, kalin=1.8, bak=.5)
        goz(S, 17, 7, 13.5, 9.6, '#3a3a4e', yan=1, kirpik=False, kalin=1.8, bak=-.5)
        for sx in (-1, 1):
            S.line(rrect(sx * 17 - 13.5, -4, 27, 21, 7), 1.5, '#3a2a3a', .95)
            S.light(f'M {sx * 17 - 10},-1 l 11,-1', '#ffffff', None, .75, 's')
        S.line('M -3.5,5 q 3.5,-3 7,0', 1.4, '#3a2a3a', .95)
        kas(S, -17, -11, 18, 4.2, '#2f2229', 3.4, yan=-1)
        kas(S, 17, -11, 18, 4.2, '#2f2229', 3.4, yan=1)
        burun(S, 0, 18, 1)
        agiz(S, 0, 33, 'stres', 8)
        S.cut()
        hr = curve([(-44, 2), (-44, -30), (-28, -50), (0, -55), (28, -50), (44, -30), (44, 2), (36, -14), (22, -28), (0, -24), (-18, -30), (-30, -16)], True, .85)
        S.shape(hr, S.lin([(0, '#4a3a44'), (1, '#1e161e')], 0, 0, 1, 1), 1.4, 's')
        sac_isik(S, 'M -28,-46 C -10,-56 14,-54 26,-42 C 8,-48 -8,-46 -24,-35 Z', 'M 8,-54 L 44,-6 L 36,-14 L 22,-28 L 0,-24 Z', hr, '#8a7a8a', '#0a060a', .6, .5)
        for dx, dy, r in ((52, -26, 4.4), (60, -8, 3.4), (46, -44, 3.4)):
            S.shape(f'M {dx},{dy - r * 1.6} Q {dx + r},{dy} {dx},{dy + r} Q {dx - r},{dy} {dx},{dy - r * 1.6} Z', '#c8eaff', .9, 's')


# ------------------------------------------------------------------------------------------------- pencere cercevesi + denizlik + balonlar
def cam_yansima(S):
    with S.layer(box=(WX0, WY0, WX1 - WX0, WY1 - WY0), ws=0):
        for x0, w in ((820, 70), (1180, 46), (1520, 90)):
            S.raw(f'<path d="M {x0},{WY0} L {x0 + w},{WY0} L {x0 + w - 150},{WY1} L {x0 - 150},{WY1} Z" fill="#ffffff" opacity=".10" filter="url(#b8)" style="mix-blend-mode:screen"/>')
        S.fill(rrect(WX0, WY0, WX1 - WX0, 70, 0), S.lin([(0, '#12102a', .55), (1, '#12102a', 0)], 0, 0, 0, 1), 'l', 1.0, 'multiply', to='over')


def kepenk_ve_cerceve(S):
    w = WX1 - WX0
    with S.layer(box=(WX0 - 40, WY0 - 50, w + 80, 120), ws=1.8):
        # sarili kepenk varili
        bar = rrect(WX0, WY0 - 4, w, 40, 14)
        S.shape(bar, S.lin([(0, '#cfd3e2'), (.5, '#8e94ac'), (1, '#4a4f68')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.line(''.join(f'M {WX0 + 14 + i * 22},{WY0 - 2} l 0,34 ' for i in range(int((w - 28) / 22))), .8, '#2a2a44', .35)
        S.light(rrect(WX0 + 10, WY0 + 1, w - 20, 5, 2), '#ffffff', bar, .6)
        # yarim inik kepenk (oluklu)
        sl = rrect(WX0, WY0 + 34, w, 34, 3)
        S.shape(sl, S.lin([(0, '#a8aec4'), (1, '#6a7088'), ], 0, 0, 0, 1), 1.5, 'm')
        S.line(''.join(f'M {WX0},{WY0 + 40 + i * 7} L {WX1},{WY0 + 40 + i * 7} ' for i in range(4)), 1.0, '#2a2a44', .55)
        S.light(rrect(WX0 + 6, WY0 + 36, w - 12, 3, 1), '#ffffff', sl, .5)
        S.shade(rrect(WX0, WY0 + 60, w, 8, 0), '#10102a', sl, .4, 's')
    with S.layer(box=(WX0 - 60, WY0 - 40, w + 120, WY1 - WY0 + 120), ws=2.0):
        wood = S.lin([(0, '#7a4a46'), (1, '#4a2c3a')], 0, 0, 1, 0)
        for r in (rrect(WX0 - 30, WY0 - 28, 32, WY1 - WY0 + 36, 4), rrect(WX1 - 2, WY0 - 28, 32, WY1 - WY0 + 36, 4)):
            S.shape(r, wood, 1.7, 'm', pen=True)
        S.shape(rrect(WX0 - 30, WY0 - 36, w + 60, 14, 5), '#5a3a3e', 1.6, 's')
        S.light(rrect(WX0 - 26, WY0 - 34, 6, WY1 - WY0 + 30, 3), '#d9a08a', None, .4)
        S.light(rrect(WX1 + 22, WY0 - 34, 6, WY1 - WY0 + 30, 3), '#d9a08a', None, .3)
        # cam kenar golgesi
        S.shade(rrect(WX0, WY0, 20, WY1 - WY0, 0), '#10102a', None, .35, 's')
        S.shade(rrect(WX1 - 20, WY0, 20, WY1 - WY0, 0), '#10102a', None, .3, 's')


def denizlik(S):
    x0, x1, y = WX0 - 44, WX1 + 44, WY1 - 6
    with S.layer(box=(x0 - 20, y - 20, x1 - x0 + 40, 90), ws=2.0):
        slab = rrect(x0, y, x1 - x0, 36, 6)
        S.shape(slab, S.lin([(0, '#d8a46e'), (.5, '#b8784a'), (1, '#7a4a34')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        R = Rnd(81)
        for i in range(12):
            xx = x0 + R.a(0, x1 - x0 - 200)
            S.line(f'M {xx:.0f},{y + 8 + (i % 3) * 8} q {R.a(40, 90):.0f},{R.a(-2, 2):.0f} {R.a(120, 260):.0f},{R.a(-2, 2):.0f}', .8, '#4a2a1a', .4)
        S.light(rrect(x0 + 6, y + 2, x1 - x0 - 12, 5, 2), '#ffeac0', slab, .6)
        S.shade(rrect(x0, y + 36, x1 - x0, 14, 0), '#10102a', None, .45, 's')


def sabir_cubugu(S, cx, y, w, oran, yari=False):
    h = 11
    x0 = cx - w / 2
    col = '#5fb85a' if oran > .6 else ('#e8c03a' if oran > .32 else '#e0553a')
    with S.layer(box=(x0 - 10, y - 12, w + 20, 40), ws=1.0):
        S.shape(rrect(x0, y, w, h, 5), '#efe3c8', 1.3, 's')
        S.fill(rrect(x0 + 1.5, y + 1.5, max(6, (w - 3) * oran), h - 3, 4), col, 's', 1.0)
        S.light(rrect(x0 + 4, y + 2, max(4, (w - 8) * oran), 2.4, 1), '#ffffff', None, .55)
        if yari: S.line(f'M {cx},{y - 3} L {cx},{y + h + 3}', 1.6, '#c8451a', 1.0)


def balon_set(S, cx, cy, tur, oran, acele=False, seed=1):
    """siparis balonu + icindeki yemek simgeleri + sabir cubugu"""
    w, h = 170, 130
    sokak.balon(S, cx, cy, w, h, acele, seed)
    if tur == 'kiz':
        esya.patates(S, cx - 36, cy + 12, .9)
        esya.ayran(S, cx + 38, cy + 20, .78)
    elif tur == 'teyze':
        esya.durum(S, cx - 8, cy - 14, -8, .8)
        esya.durum(S, cx + 2, cy + 10, 6, .8, fx=True)
        esya.cay(S, cx + 54, cy + 18, .62, False)
    elif tur == 'memur':
        esya.durum(S, cx - 6, cy - 2, -6, 1.05)
    sabir_cubugu(S, cx, cy + h / 2 - 28, 120, oran, yari=acele)
