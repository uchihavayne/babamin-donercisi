# -*- coding: utf-8 -*-
"""Arka plan: aksam gokyuzu, uzak siluet (cami), yan binalar, isik dizisi."""
from cz import *


# ------------------------------------------------------------------------------------------------- kucuk parcalar
def pencere(S, x, y, w, h, parla=False, kep=True, seed=0, pervaz=True, perde=False, tur=0):
    """kemerli pencere: cam gradyani, kasa, ortada kayit, pervaz, ahsap kepenk"""
    R = Rnd(seed + 5)
    ar = arch(x, y, w, h, w / 2)
    if tur == 1:   # kepenkler kapali
        col = '#2f8f8a' if seed % 2 == 0 else '#3a7a9a'
        ar2 = arch(x - 4, y - 3, w + 8, h + 3, (w + 8) / 2)
        S.shape(ar2, col, 1.5, 's')
        S.hatch(ar2, 0, 5, .8, .38, clip_d=ar2)
        S.shade(f'M {x + w * .55},{y - 4} L {x + w + 4},{y - 4} L {x + w + 4},{y + h} L {x + w * .55},{y + h} Z', '#10284a', ar2, .28, 's')
        S.line(f'M {x + w / 2},{y - 2} L {x + w / 2},{y + h}', 1.2)
        S.line(arch(x, y + 2, w, h - 2, w / 2), .7, op=.4)
        S.shape(ell(x + w / 2 - 5, y + h * .5, 2.2, 2.2), '#c8a05a', .8, 's')
        S.shape(ell(x + w / 2 + 5, y + h * .5, 2.2, 2.2), '#c8a05a', .8, 's')
        if pervaz:
            p = rrect(x - 7, y + h, w + 14, 8, 2)
            S.shape(p, '#caa578', 1.2, 's')
            S.shade(rrect(x - 7, y + h + 4, w + 14, 4, 0), '#5a3a5a', p, .35, 's')
        return
    if parla:
        cam = S.lin([(0, '#ffe9b0'), (.55, '#ffc46a'), (1, '#f08e48')], 0, 0, 0, 1)
    else:
        cam = S.lin([(0, '#6577b5'), (.6, '#3f4d8a'), (1, '#2f3a70')], 0, 0, 0, 1)
    if kep:   # acik ahsap kepenkler
        kw = w * .46
        for sx in (x - kw + 2, x + w - 2):
            col = '#2f8f8a' if seed % 2 == 0 else '#3a7a9a'
            r = rrect(sx, y + w * .38, kw, h - w * .38 + 2, 2)
            S.shape(r, col, 1.2, 's', pen=False)
            S.hatch(r, 0, 5, .8, .35, clip_d=r)
            S.line(f'M {sx + kw / 2},{y + w * .38} L {sx + kw / 2},{y + h + 2}', .7, op=.5)
    S.shape(ar, cam, 1.4, 's')
    if parla:
        S.fill(ar, S.rad([(0, '#fff6c8', .9), (1, '#ffb050', 0)], .5, .55, .55), 's', .8)
        if perde:
            S.light(f'M {x},{y + w / 2} L {x + w * .3},{y + h} L {x},{y + h} Z', '#f6c8a8', ar, .55)
            S.light(f'M {x + w},{y + w / 2} L {x + w * .72},{y + h} L {x + w},{y + h} Z', '#f6c8a8', ar, .55)
    else:
        S.light(f'M {x + w * .12},{y + h * .15} L {x + w * .42},{y + h * .15} L {x + w * .12},{y + h * .55} Z', '#aab8f0', ar, .5)
    S.line(f'M {x + w / 2},{y + 2} L {x + w / 2},{y + h} M {x},{y + h * .55} L {x + w},{y + h * .55}', 1.0, op=.85, clip=S.clip(ar))
    S.line(arch(x + 4, y + 4, w - 8, h - 6, w / 2 - 4), .7, op=.5)
    if pervaz:
        p = rrect(x - 7, y + h, w + 14, 8, 2)
        S.shape(p, '#caa578', 1.2, 's')
        S.shade(rrect(x - 7, y + h + 4, w + 14, 4, 0), '#5a3a5a', p, .35, 's')
    if tur == 2:   # pervazda oturan kedi silueti
        cx, cy = x + w * .5, y + h
        S.shape(curve([(cx - 11, cy), (cx - 12, cy - 12), (cx - 5, cy - 19), (cx + 4, cy - 19), (cx + 10, cy - 12), (cx + 10, cy)], True), '#2a2238', 1.0, 's')
        S.shape(ell(cx, cy - 24, 7, 6.4), '#2a2238', 1.0, 's')
        S.shape(poly([(cx - 6, cy - 28), (cx - 5, cy - 35), (cx - 1, cy - 29)]), '#2a2238', .8, 's')
        S.shape(poly([(cx + 6, cy - 28), (cx + 5, cy - 35), (cx + 1, cy - 29)]), '#2a2238', .8, 's')
        S.fill(ell(cx - 2.6, cy - 24, 1.3, 1.5), '#ffe08a', 's', 1.0)
        S.fill(ell(cx + 2.6, cy - 24, 1.3, 1.5), '#ffe08a', 's', 1.0)
        S.line(f'M {cx + 10},{cy - 2} q 10,-2 8,-14', 1.6, '#2a2238', 1.0)
    if tur == 3:   # cicek sandigi
        S.shape(rrect(x - 6, y + h + 8, w + 12, 12, 2), '#9b6a45', 1.2, 's')
        for i in range(6):
            fx = x + 2 + i * (w - 4) / 5
            S.shape(ell(fx, y + h + 6, 6.5, 5.5), '#4f9a56', .8, 's')
            S.shape(ell(fx + 1, y + h - 1, 4.6, 4.2), ['#e04a5a', '#f08a3a', '#f0708a'][i % 3], .8, 's')


def saksi(S, x, y, s=1.0, cicek='#e04a5a', yaprak='#4f9a56'):
    """saksi + cicekli bitki (taban ortasi x,y)"""
    R = Rnd(int(x * 3 + y))
    pot = poly([(x - 20 * s, y - 26 * s), (x + 20 * s, y - 26 * s), (x + 14 * s, y), (x - 14 * s, y)])
    # yapraklar
    for i in range(7):
        a = -90 + (i - 3) * 24 + R.a(-6, 6)
        L = R.a(26, 40) * s
        ex, ey = x + math.cos(math.radians(a)) * L, y - 26 * s + math.sin(math.radians(a)) * L
        lf = curve([(x + (i - 3) * 3 * s, y - 24 * s), ((x + ex) / 2 + 7 * s, (y - 26 * s + ey) / 2), (ex, ey), ((x + ex) / 2 - 7 * s, (y - 26 * s + ey) / 2 + 2)], True)
        S.shape(lf, mix(yaprak, '#2a6a50', R.r() * .6), .9, 's')
    for i in range(5):
        cx, cy = x + R.a(-20, 20) * s, y - 26 * s - R.a(18, 40) * s
        S.shape(ell(cx, cy, 6 * s, 5.2 * s), cicek, .9, 's')
        S.fill(ell(cx - 1.5 * s, cy - 1.5 * s, 2.2 * s, 1.8 * s), '#ffd6d0', 's', .8)
    S.shape(pot, '#c4663f', 1.3, 's')
    S.shade(poly([(x + 6 * s, y - 26 * s), (x + 20 * s, y - 26 * s), (x + 14 * s, y), (x + 4 * s, y)]), '#5a2a4a', pot, .35)
    S.shape(rrect(x - 22 * s, y - 30 * s, 44 * s, 7 * s, 2), '#d4764a', 1.1, 's')


def balkon(S, x, y, w, seed=0):
    """demir korkuluklu balkon (sol ust x,y; zemin plakasi y'de)"""
    S.shape(rrect(x, y, w, 9, 2), '#bfa07c', 1.3, 's')
    S.shade(rrect(x, y + 5, w, 4, 0), '#5a3a5a', None, .3)
    top = y - 38
    S.line(f'M {x + 3},{top} L {x + w - 3},{top}', 1.5)
    S.line(f'M {x + 3},{y - 8} L {x + w - 3},{y - 8}', 1.1)
    n = int(w / 9)
    for i in range(n + 1):
        bx = x + 3 + i * (w - 6) / n
        S.line(f'M {bx},{y} L {bx},{top}', .9)
        if i % 2 == 0: S.line(f'M {bx},{y - 8} q 4,-8 0,-16 q -4,-8 0,-14', .8, op=.8)


def kiremit_sirasi(S, x0, x1, y, h=10, c='#c66a44'):
    d = ''
    x = x0
    while x < x1:
        d += f'M {x:.0f},{y} q {h * .9:.0f},{-h * 1.1:.0f} {h * 1.8:.0f},0 '
        x += h * 1.8
    S.line(d, 1.0, op=.8)


def siva_lekeleri(S, x, y, w, h, clip_d, seed=0, tek='#7a3a4a', adet=9):
    """dokulu duvar: siva dokulmesi (acik tugla), koyu/acik lekeler, ince cizik"""
    if S.temiz: return
    R = Rnd(seed + 9)
    for i in range(adet):
        cx, cy = x + R.a(.05, .95) * w, y + R.a(.05, .95) * h
        r = R.a(10, 34)
        blob = curve([(cx + math.cos(a) * r * R.a(.6, 1.2), cy + math.sin(a) * r * R.a(.5, 1.0)) for a in [k * math.pi / 3 for k in range(6)]], True)
        if R.r() < .35:   # dokulmus siva -> tugla
            S.fill(blob, '#b4573f', 's', .9, None, S.clip(clip_d))
            d = ''
            for k in range(3):
                d += f'M {cx - r * .8:.0f},{cy - r * .4 + k * r * .4:.0f} l {r * 1.6:.0f},0 '
            S.line(d, .8, op=.6, clip=S.clip(blob))
            S.line(blob, .8, op=.6, clip=S.clip(clip_d))
        else:
            S.fill(blob, tek, 'm', .13, 'multiply', S.clip(clip_d))
    for i in range(int(adet * .7)):
        sx, sy = x + R.a(.05, .95) * w, y + R.a(.05, .95) * h
        S.line(f'M {sx:.0f},{sy:.0f} q {R.a(-8, 8):.0f},{R.a(6, 16):.0f} {R.a(-5, 5):.0f},{R.a(18, 34):.0f}', .6, op=.35, clip=S.clip(clip_d))


# ------------------------------------------------------------------------------------------------- gokyuzu
def gokyuzu(S):
    sky = S.lin([(0, '#27386f'), (.22, '#4c4f94'), (.42, '#9a73a8'), (.58, '#e88c9e'), (.74, '#ffb393'), (.9, '#ffd8a0')], 0, 0, 0, 1)
    with S.layer(box=(-60, -60, 2040, 1200)):
        S.fill(rrect(-60, -60, 2040, 860, 0), sky, 'xl')
        # su yuzeyi gibi yumusak bulut serileri (sis filtresi: kenarsiz)
        for cx, cy, rx, ry, col, op in [(380, 300, 330, 34, '#ffa6b4', .5), (700, 380, 300, 24, '#ffd0a8', .55), (1500, 250, 360, 30, '#ff9cb0', .45),
                                        (1180, 130, 280, 22, '#b890c8', .35), (260, 110, 240, 18, '#9a86c8', .4), (1700, 400, 260, 26, '#ffc0a0', .5)]:
            S.fill(ell(cx, cy, rx, ry), col, 'sis', op)
            S.fill(ell(cx + rx * .25, cy - ry * .6, rx * .5, ry * .55), acik(col, .5), 'sis', op * .7)
        # yildizlar
        R = Rnd(77)
        for i in range(46):
            x, y = R.a(40, 1880), R.a(30, 300)
            if y > 150 and R.r() < .5: continue
            r = R.a(.8, 2.0)
            S.fill(ell(x, y, r, r), '#fff1c9', 's', R.a(.5, .95), to='over')
        for x, y in [(520, 90), (1430, 70), (260, 220), (1720, 190)]:
            S.fill(f'M {x},{y - 9} L {x + 2},{y - 2} L {x + 9},{y} L {x + 2},{y + 2} L {x},{y + 9} L {x - 2},{y + 2} L {x - 9},{y} L {x - 2},{y - 2} Z', '#fff4cc', 's', .9, to='over')
        # kus suruleri
        for bx, by, s in [(700, 190, 1.0), (746, 168, .8), (786, 196, .7), (1560, 120, .9), (1610, 104, .7)]:
            S.line(f'M {bx},{by} q {7 * s},{-9 * s} {14 * s},0 q {7 * s},{-9 * s} {14 * s},0', 1.5, '#4a3a58')


def hilal(S, x, y, s=1.0, rot=-22):
    """ince hilal ay + isigi"""
    with S.layer(box=(x - 140, y - 140, 280, 280), ws=1.6):
        S.glow(x, y, 130 * s, '#ffe9b0', .55)
        S.fill(f'M {x},{y - 44 * s} A {44 * s},{44 * s} 0 0 0 {x},{y + 44 * s} A {18 * s},{44 * s} 0 0 1 {x},{y - 44 * s} Z', '#fff2c8', 's', 1.0)
        S.line(f'M {x},{y - 44 * s} A {44 * s},{44 * s} 0 0 0 {x},{y + 44 * s}', 1.2, '#7a6a8a', .6)


# ------------------------------------------------------------------------------------------------- uzak siluet
def cami(S, cx, base, olcek=1.0, renk='#8d79b2', op=.85):
    s = olcek
    with S.layer(box=(cx - 320 * s, base - 460 * s, 640 * s, 520 * s), ws=1.8):
        # ana kubbe + yari kubbeler + govde
        body = rrect(cx - 130 * s, base - 120 * s, 260 * s, 130 * s, 4)
        dome = f'M {cx - 108 * s},{base - 118 * s} C {cx - 108 * s},{base - 232 * s} {cx + 108 * s},{base - 232 * s} {cx + 108 * s},{base - 118 * s} Z'
        h1 = f'M {cx - 190 * s},{base - 60 * s} C {cx - 190 * s},{base - 140 * s} {cx - 100 * s},{base - 140 * s} {cx - 96 * s},{base - 78 * s} L {cx - 96 * s},{base - 20 * s} L {cx - 190 * s},{base - 20 * s} Z'
        h2 = f'M {cx + 190 * s},{base - 60 * s} C {cx + 190 * s},{base - 140 * s} {cx + 100 * s},{base - 140 * s} {cx + 96 * s},{base - 78 * s} L {cx + 96 * s},{base - 20 * s} L {cx + 190 * s},{base - 20 * s} Z'
        for d in (h1, h2, body, dome):
            S.shape(d, renk, 1.1, 'm', op=op, lop=.55)
        S.shape(f'M {cx - 7 * s},{base - 222 * s} L {cx},{base - 252 * s} L {cx + 7 * s},{base - 222 * s} Z', renk, 1.0, 's', op=op, lop=.5)
        S.shade(f'M {cx + 20 * s},{base - 232 * s} L {cx + 108 * s},{base - 232 * s} L {cx + 108 * s},{base - 118 * s} L {cx + 20 * s},{base - 118 * s} Z', '#4a3a78', dome, .25, 'm')
        # ince minareler
        for dx in (-210, 210):
            mx = cx + dx * s
            sh = rrect(mx - 8 * s, base - 330 * s, 16 * s, 330 * s, 2)
            S.shape(sh, renk, 1.0, 's', op=op, lop=.5)
            S.shape(rrect(mx - 14 * s, base - 270 * s, 28 * s, 9 * s, 2), mix(renk, '#c8a0c0', .3), 1.0, 's', op=op, lop=.5)
            S.shape(f'M {mx - 11 * s},{base - 330 * s} L {mx},{base - 398 * s} L {mx + 11 * s},{base - 330 * s} Z', renk, 1.0, 's', op=op, lop=.5)
            S.line(f'M {mx},{base - 398 * s} l 0,-14', 1.0, op=.55)
            S.shade(rrect(mx + 2 * s, base - 330 * s, 6 * s, 330 * s, 0), '#4a3a78', sh, .3, 's')
        # kucuk isikli pencereler
        for i in range(5):
            wx = cx - 90 * s + i * 45 * s
            S.fill(arch(wx, base - 100 * s, 16 * s, 34 * s, 8 * s), '#ffd58a', 's', .85)


def siluet_evler(S, y0, y1, x0, x1, renk, seed, op=.9, pencere_orani=.35, yuksek=(70, 190)):
    R = Rnd(seed)
    with S.layer(box=(x0 - 20, y0 - 260, x1 - x0 + 40, y1 - y0 + 280), ws=1.8):
        x = x0
        while x < x1:
            bw, bh = R.a(70, 150), R.a(*yuksek)
            col = mix(renk, '#5a4a86', R.r() * .35)
            top = y1 - bh
            S.shape(poly([(x, y1), (x, top), (x + bw, top - R.a(-6, 14)), (x + bw, y1)]), col, 1.0, 'm', op=op, lop=.45)
            if R.r() < .35:   # su deposu / baca
                S.shape(rrect(x + bw * .2, top - 22, 18, 22, 2), col, .9, 's', op=op, lop=.4)
            for yy in range(int(top + 14), int(y1 - 18), 28):
                for xx in range(int(x + 10), int(x + bw - 14), 24):
                    if R.r() < pencere_orani:
                        S.fill(rrect(xx, yy, 9, 13, 1), '#ffd58a', 's', R.a(.55, .95))
            x += bw + R.a(-8, 4)


# ------------------------------------------------------------------------------------------------- yan binalar
def bina_sol(S):
    x1, top = 565, 236
    d = poly([(-40, 270), (236, 270), (262, top), (x1, top), (x1, 925), (-40, 925)])
    with S.layer(box=(-60, 200, 680, 760)):
        g = S.lin([(0, '#f0a276'), (.45, '#d9835c'), (1, '#a85a58')], 0, 0, 0, 1)
        S.shape(d, g, 1.8, 'l', pen=True)
        S.shade(poly([(x1 - 26, top), (x1, top), (x1, 925), (x1 - 26, 925)]), '#4a2a58', d, .32, 'm')          # sag yan duvar golgesi
        S.shade(poly([(-40, 270), (236, 270), (236, 300), (-40, 300)]), '#6a3a58', d, .3, 'm')                # saçak altı
        S.shade(poly([(-40, 800), (x1, 790), (x1, 925), (-40, 925)]), '#4a2a58', d, .22, 'l')
        siva_lekeleri(S, -40, 270, 600, 640, d, 3, adet=14)
        # catı: kiremit saçak
        S.shape(poly([(-50, 258), (240, 258), (266, 230), (x1 + 6, 230), (x1 + 6, 246), (266, 246), (240, 272), (-50, 272)]), '#b8603f', 1.4, 'm')
        kiremit_sirasi(S, -40, 228, 266, 11)
        kiremit_sirasi(S, 270, 560, 241, 11)
        # pencereler (3 sira)
        for r, wy in enumerate((312, 482, 652)):
            for c, wx in enumerate((18, 150, 282, 414)):
                pencere(S, wx, wy, 66, 104, parla=((r * 3 + c) % 3 == 1), kep=True, seed=r * 4 + c, perde=(c % 2 == 0), tur=[0, 3, 1, 0, 2, 0, 1, 3, 0, 0, 2, 1][r * 4 + c])
        balkon(S, 130, 596, 108, 1)
        saksi(S, 156, 560, .9, '#e04a5a')
        saksi(S, 206, 560, .8, '#f08a3a', '#5aa06a')
        # yagmur borusu
        S.shape(rrect(528, 262, 11, 648, 3), '#a89ab0', 1.1, 's')
        for yy in (330, 520, 710): S.line(f'M 524,{yy} L 543,{yy}', 1.3)
    # zemin kat: yesil kapi + fener
    with S.layer(box=(0, 740, 600, 200)):
        door = arch(200, 760, 110, 150, 55)
        S.shape(arch(188, 748, 134, 162, 67), '#c9a070', 1.4, 's')
        S.shape(door, '#2e7a5c', 1.5, 's')
        S.line(f'M 255,800 L 255,910 M 214,840 L 296,840 M 214,880 L 296,880', .9, op=.8)
        S.fill(ell(270, 850, 4, 4), '#e8c060', 's')
        S.hatch(door, 90, 6, .8, .3, clip_d=door)
        S.shade(rrect(200, 760, 38, 150, 0), '#1a2a4a', door, .28, 's')


def bina_sag(S):
    x0, top = 1352, 296
    d = poly([(x0, top + 8), (1560, top + 8), (1580, top - 20), (1980, top - 20), (1980, 925), (x0, 925)])
    with S.layer(box=(1320, 240, 640, 700)):
        g = S.lin([(0, '#e6a4a0'), (.5, '#cf8a8c'), (1, '#9a5a6a')], 0, 0, 0, 1)
        S.shape(d, g, 1.8, 'l', pen=True)
        S.shade(poly([(x0, top + 8), (x0 + 26, top + 8), (x0 + 26, 925), (x0, 925)]), '#3a2a58', d, .32, 'm')
        S.shade(poly([(x0, 770), (1980, 760), (1980, 925), (x0, 925)]), '#4a2a58', d, .22, 'l')
        siva_lekeleri(S, x0, top, 600, 640, d, 8, tek='#6a3a5a', adet=12)
        S.shape(poly([(x0 - 6, top + 6), (1560, top + 6), (1582, top - 22), (1990, top - 22), (1990, top - 8), (1582, top - 8), (1562, top + 20), (x0 - 6, top + 20)]), '#b8603f', 1.4, 'm')
        kiremit_sirasi(S, x0, 1556, top + 14, 11)
        kiremit_sirasi(S, 1590, 1980, top - 14, 11)
        for r, wy in enumerate((350, 520, 690)):
            for c, wx in enumerate((1396, 1528, 1660, 1792)):
                pencere(S, wx, wy, 66, 104, parla=((r * 2 + c) % 3 == 0), kep=True, seed=r * 4 + c + 11, perde=(c % 2 == 1), tur=[1, 0, 3, 0, 0, 2, 0, 1, 3, 0, 1, 0][r * 4 + c])
        balkon(S, 1514, 650, 108, 2)
        saksi(S, 1540, 614, .9, '#f0708a', '#58a064')
        saksi(S, 1596, 614, .8, '#e8503a')
        # camasir ipi
        S.line('M 1356,404 Q 1450,436 1544,408', 1.1)
        for i, (cx, col) in enumerate([(1390, '#f4efe2'), (1428, '#4a7ab8'), (1470, '#e8b54a'), (1510, '#d85a6a')]):
            t = (cx - 1356) / 188
            yy = 404 + 4 * 2 * t * (1 - t) * 8 + 4
            S.shape(poly([(cx - 11, yy), (cx + 11, yy), (cx + 9, yy + 30), (cx - 9, yy + 30)]), col, 1.0, 's')
    with S.layer(box=(1340, 740, 640, 200)):
        # zemin kat: gri kepenk + sebze sandiklari
        S.shape(rrect(1400, 770, 200, 140, 3), '#8a8aa2', 1.5, 's')
        for yy in range(776, 906, 9): S.line(f'M 1402,{yy} L 1598,{yy}', .8, op=.55)
        S.shade(rrect(1400, 770, 200, 24, 0), '#3a2a58', None, .3)
        S.shape(rrect(1630, 830, 120, 80, 3), '#b98a5a', 1.4, 's')
        for i in range(4): S.line(f'M 1632,{846 + i * 17} L 1750,{846 + i * 17}', .9, op=.6)
        for i in range(8):
            S.shape(ell(1644 + i * 14, 828 - (i % 2) * 5, 8, 7), '#d8453a' if i % 3 else '#e8b13a', .9, 's')


# ------------------------------------------------------------------------------------------------- isik dizisi
def isik_dizisi(S, pts, say=22, renk='#ffe08a', tel=INK):
    """ucu ucuna asili ampul dizisi; pts: kontrol noktalari (sarkma bir yay), say: ampul"""
    (x0, y0), (xm, ym), (x1, y1) = pts
    d = f'M {x0},{y0} Q {xm},{ym} {x1},{y1}'
    with S.layer(box=(min(x0, x1) - 40, min(y0, y1) - 40, abs(x1 - x0) + 80, abs(ym - y0) + 200), ws=1.4):
        S.line(d, 1.3, tel, .85)
        for i in range(1, say):
            t = i / say
            x = (1 - t) ** 2 * x0 + 2 * (1 - t) * t * xm + t * t * x1
            y = (1 - t) ** 2 * y0 + 2 * (1 - t) * t * ym + t * t * y1
            S.line(f'M {x:.1f},{y:.1f} l 0,6', 1.0)
            S.fill(ell(x, y + 14, 5.2, 7.2), '#fff6c8', 's', 1.0, to='over')
            S.line(ell(x, y + 14, 5.2, 7.2), .9, tel, .85, clip=None) if False else None
            S.glow(x, y + 14, 30, renk, .75)
            S.glow(x, y + 14, 11, '#fff6d0', .9)
