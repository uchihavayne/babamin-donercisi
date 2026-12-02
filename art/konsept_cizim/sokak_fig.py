# -*- coding: utf-8 -*-
"""Sokaktaki musteriler (arkadan, dukkana bakiyorlar). Elle cizildi.
Yerel koordinat: ayak tabani (0,0). Oranlar: yetiskin ~6 bas, cocuk ~5 bas.
Isik: onlerindeki dukkandan; sirtlari golgede, kenarlarda sicak kenar isigi."""
import math
from cz import *

WARM = '#ffc27a'
SK, SKD = '#efc19c', '#c88a6c'
LINE = '#3a2937'


def _rot(pts, x, y, ang):
    a = math.radians(ang)
    c, s = math.cos(a), math.sin(a)
    return [(x + u * c - v * s, y + u * s + v * c) for u, v in pts]


def el(S, x, y, ang, L=14, W=10, yan=1, sk=SK, skd=SKD, yumruk=False):
    """ang: parmaklarin yonu (derece, 90 = asagi). yan: basparmagin tarafi."""
    if yumruk:
        P = [(0, -W * .5), (L * .45, -W * .6), (L * .7, -W * .3), (L * .72, W * .3), (L * .45, W * .6), (0, W * .5)]
    else:
        P = [(0, -W * .45), (L * .55, -W * .55), (L * .92, -W * .38), (L, 0), (L * .9, W * .38), (L * .5, W * .52), (0, W * .45)]
    S.shape(curve(_rot(P, x, y, ang), True, .9), sk, 1.2, 's')
    T = [(L * .1, yan * W * .4), (L * .35, yan * W * .75), (L * .6, yan * W * .7), (L * .55, yan * W * .45), (L * .3, yan * W * .3)]
    S.shape(curve(_rot(T, x, y, ang), True, .9), sk, 1.1, 's')
    k = _rot([(L * .45, -W * .3), (L * .5, W * .2)], x, y, ang)
    S.line(f'M {k[0][0]:.1f},{k[0][1]:.1f} L {k[1][0]:.1f},{k[1][1]:.1f}', .8, skd, .6)


def bacak(S, x, top, bot, wt, wc, wa, renk, egri=0.0):
    """arkadan bacak: dizden asagi baldir kabarigi, ince bilek."""
    m = top + (bot - top) * .45
    pts = [(x - wt / 2, top), (x - wc / 2 + egri, m), (x - wa / 2 + egri * 1.5, bot - 4), (x - wa / 2 + egri * 1.5, bot),
           (x + wa / 2 + egri * 1.5, bot), (x + wa / 2 + egri * 1.5, bot - 4), (x + wc / 2 + egri, m - 6), (x + wt / 2, top)]
    d = curve(pts, True, .9)
    S.shape(d, renk, 1.3, 's')
    return d


def ayakkabi(S, x, renk, w=15, h=9):
    # arkadan ayakkabi: topuk gorunur
    d = f'M {x - w / 2},0 C {x - w / 2},{-h} {x - w / 3},{-h - 2} {x},{-h - 2} C {x + w / 3},{-h - 2} {x + w / 2},{-h} {x + w / 2},0 Z'
    S.shape(d, renk, 1.3, 's')
    S.fill(f'M {x - w / 2 + 3},{-h + 1} C {x - 2},{-h - 1} {x + 2},{-h - 1} {x + w / 2 - 3},{-h + 1}', 'none')
    S.line(f'M {x - w / 3},{-h + 1} C {x - 2},{-h - .5} {x + 2},{-h - .5} {x + w / 3},{-h + 1}', 1.0, '#ffffff', .35)


def rim(S, d, op=.65):
    S.kenar_isik(d, WARM, -2.6, 1.5, op)
    S.kenar_isik(d, WARM, 2.6, 1.5, op)


def _lay(S, x, y, s, gid):
    return S.layer(tf=f'translate({x},{y}) scale({s})')


# ------------------------------------------------------------------------------------------------- yasli teyze: sari palto, yazma, file canta
def teyze(S, x, y, s=1.0):
    with S.grup('sokak_teyze'), _lay(S, x, y, s, 'teyze'):
        for sx in (-1, 1):
            bacak(S, sx * 11, -78, -8, 15, 15, 10, '#d8b098')
            ayakkabi(S, sx * 12, '#3a2a30', 17, 9)
        S.cut()
        coat = ('M -24,-232 C -34,-230 -40,-222 -42,-206 C -44,-170 -46,-130 -52,-80 C -30,-72 30,-72 52,-80 '
                'C 46,-130 44,-170 42,-206 C 40,-222 34,-230 24,-232 Z')
        S.shape(coat, S.lin([(0, '#e8b84c'), (1, '#b88430')], 0, 0, 1, 0), 1.5, 'm')
        cpc = S.clip(coat)
        S.fill('M -60,-160 C -20,-150 20,-150 60,-160 L 60,-60 L -60,-60 Z', '#6a3a4a', 's', .22, None, cpc)   # sirt golgede
        S.line('M 0,-226 L 0,-150 M 0,-150 L 0,-76', 1.0, '#7a4a2a', .6)
        S.line('M 0,-120 L 0,-76', 2.0, '#7a4a2a', .25)
        S.line('M -30,-150 C -16,-146 16,-146 30,-150', 1.6, '#9a6a2a', .7)   # kemer
        S.shape(rrect(-30, -154, 10, 7, 2), '#9a6a2a', .9, 's')
        S.shape(rrect(20, -154, 10, 7, 2), '#9a6a2a', .9, 's')
        S.line('M -38,-110 C -36,-96 -34,-88 -32,-78 M 38,-110 C 36,-96 34,-88 32,-78', .9, '#7a4a2a', .5)
        rim(S, coat, .55)
        S.cut()
        # kollar: sol sarkik (file canta), sag dirsekten ileri (gorunmez el)
        armL = tube([(-38, -214), (-48, -170), (-50, -136)], 19, 15)
        S.shape(armL, S.lin([(0, '#e8b84c'), (1, '#c8923a')], 0, 0, 1, 0), 1.4, 's')
        S.line('M -46,-176 C -42,-172 -40,-168 -40,-164', .9, '#7a4a2a', .6)
        S.shape(tube([(-50, -140), (-50, -132)], 17, 16), '#d8a440', 1.1, 's')
        armR = tube([(38, -214), (48, -178), (40, -150)], 19, 15)
        S.shape(armR, S.lin([(0, '#d8a440'), (1, '#a8782c')], 0, 0, 1, 0), 1.4, 's')
        rim(S, armL, .5)
        S.cut()
        el(S, -50, -130, 92, 15, 11, 1)
        # file canta: portakallar + ekmek
        S.line('M -54,-120 C -60,-110 -62,-104 -62,-96 M -46,-120 C -40,-110 -38,-104 -38,-96', 1.2, '#4a3a2a', .9)
        bag = 'M -66,-98 C -70,-80 -64,-62 -50,-60 C -36,-62 -30,-80 -34,-98 Z'
        cpb = S.clip(bag)
        for i, (ox, oy) in enumerate(((-58, -88), (-44, -90), (-52, -74), (-40, -72), (-62, -72))):
            S.shape(ell(ox, oy, 7.5, 7.5), S.rad([(0, '#ffb04a'), (1, '#e06a1a')], .4, .35, .7), 1.0, 's')
        S.shape(tube([(-36, -60), (-30, -128)], 9, 8), S.lin([(0, '#e8b06a'), (1, '#c0803a')], 0, 0, 1, 0), 1.1, 's')
        S.line('M -33,-70 l 4,-3 M -32,-86 l 4,-3 M -31,-102 l 4,-3', .9, '#8a5a2a', .7)
        S.line(bag, 1.0, '#4a3a2a', .9)
        S.line('M -66,-90 L -36,-66 M -64,-74 L -46,-60 M -66,-98 L -34,-74 M -34,-90 L -64,-66 M -36,-98 L -66,-72', .7, '#4a3a2a', .5, clip=cpb)
        S.cut()
        # yazma: bas + omuzlara uzanan ucgen
        sc = ('M 0,-290 C 18,-290 29,-276 29,-258 C 29,-246 33,-232 42,-216 C 28,-200 12,-188 0,-178 '
              'C -12,-188 -28,-200 -42,-216 C -33,-232 -29,-246 -29,-258 C -29,-276 -18,-290 0,-290 Z')
        S.shape(sc, S.lin([(0, '#fff4e0'), (1, '#ddd0b4')], 0, 0, 1, 0), 1.5, 'm')
        cps = S.clip(sc)
        R = Rnd(5)
        for i in range(30):
            S.fill(ell(R.a(-40, 40), R.a(-290, -184), 2.6, 2.0), '#d8473c' if i % 3 else '#4f8a56', 's', .85, None, cps)
        S.fill('M -50,-246 C -20,-236 20,-236 50,-246 L 50,-170 L -50,-170 Z', '#6a4a5a', 's', .2, None, cps)
        S.line('M -20,-240 C -12,-224 -5,-206 0,-188 M 20,-240 C 12,-224 5,-206 0,-188 M -26,-252 C -14,-246 14,-246 26,-252', .9, '#a8907a', .7)
        rim(S, sc, .6)


# ------------------------------------------------------------------------------------------------- okullu kiz: sirt cantasi, doneri gosteriyor
def okullu(S, x, y, s=1.0):
    with S.grup('sokak_okullu'), _lay(S, x, y, s, 'okullu'):
        for sx in (-1, 1):
            bacak(S, sx * 10, -112, -6, 13, 13, 9, SK)
            S.shape(f'M {sx * 10 - 6.5},-54 C {sx * 10 - 6},-30 {sx * 10 - 5},-14 {sx * 10 - 5},-6 L {sx * 10 + 5},-6 C {sx * 10 + 5},-14 {sx * 10 + 6},-30 {sx * 10 + 6.5},-54 Z', '#f8f2e8', 1.1, 's')
            S.line(f'M {sx * 10 - 6},-50 L {sx * 10 + 6},-50 M {sx * 10 - 6},-46 L {sx * 10 + 6},-46', 1.0, '#c8453a', .8)
            ayakkabi(S, sx * 10, '#3a2030', 14, 9)
        S.cut()
        skirt = 'M -24,-166 L 24,-166 C 30,-146 36,-126 40,-108 C 14,-100 -14,-100 -40,-108 C -36,-126 -30,-146 -24,-166 Z'
        S.shape(skirt, S.lin([(0, '#3c5290'), (1, '#24346a')], 0, 0, 1, 0), 1.4, 's')
        cps = S.clip(skirt)
        for i in range(-3, 4):
            S.line(f'M {i * 6},-166 L {i * 11},-102', .9, '#101a3a', .5, clip=cps)
        S.line('M -40,-124 L 40,-124', 1.6, '#d85a4a', .65, clip=cps)
        S.fill('M -40,-108 C -14,-100 14,-100 40,-108 L 40,-96 L -40,-96 Z', '#fff', 's', 0)
        rim(S, skirt, .5)
        S.cut()
        # govde: hirka (incecik bel)
        tr = 'M -16,-242 C -26,-240 -30,-232 -30,-220 C -30,-200 -28,-180 -26,-162 L 26,-162 C 28,-180 30,-200 30,-220 C 30,-232 26,-240 16,-242 Z'
        S.shape(tr, S.lin([(0, '#da5444'), (1, '#a8302e')], 0, 0, 1, 0), 1.5, 'm')
        rim(S, tr, .5)
        # sol kol sarkik
        aL = tube([(-26, -230), (-34, -200), (-34, -170)], 13, 11)
        S.shape(aL, '#c8443a', 1.3, 's')
        S.cut()
        el(S, -34, -168, 95, 12, 9, 1)
        # sirt cantasi
        bp = rrect(-24, -238, 48, 66, 10)
        S.shape(bp, S.lin([(0, '#f7c64a'), (1, '#cf8e24')], 0, 0, 1, 1), 1.5, 'm')
        S.shape(rrect(-18, -194, 36, 20, 6), '#e9a533', 1.2, 's')
        S.line('M -18,-186 L 18,-186', .9, '#8a5a1a', .7)
        S.shape(rrect(-4, -248, 8, 14, 4), '#cf8e24', 1.1, 's')
        S.fill('M 6,-238 L 24,-238 L 24,-172 L 6,-172 Z', '#6a3a1a', 's', .2, None, S.clip(bp))
        S.fill(rrect(-20, -232, 6, 34, 3), '#fff4c0', 's', .5)
        S.line('M -14,-236 C -18,-216 -18,-196 -14,-176 M 14,-236 C 18,-216 18,-196 14,-176', 2.4, '#7a4a1a', .8)
        S.line('M 20,-176 q 5,9 1,16', 1.0, LINE, .9)
        S.shape(ell(21, -157, 4.5, 4.5), '#8a4a2a', .9, 's')
        rim(S, bp, .5)
        S.cut()
        # sag kol: ileri-yukari, isaret parmagi doneri gosteriyor
        aR = tube([(26, -230), (44, -218), (56, -252)], 13, 11)
        S.shape(aR, '#da5444', 1.3, 's')
        rim(S, aR, .5)
        S.cut()
        el(S, 58, -258, -72, 12, 9, -1, yumruk=True)
        p = _rot([(8, -1), (20, -1.5)], 58, -258, -72)
        S.fill(tube([p[0], p[1]], 4, 3.4), SK, 's', 1.0)
        S.line(tube([p[0], p[1]], 4, 3.4), 1.0, LINE, 1)
        S.cut()
        # kafa: sac arkadan, iki orgu, kulak
        S.shape('M -6,-252 L 6,-252 L 7,-240 L -7,-240 Z', SK, 1.0, 's')
        for sx in (-1, 1):
            for k, (bx, by) in enumerate(((16, -258), (19, -248), (21, -238), (22, -228), (22, -219))):
                S.shape(ell(sx * bx, by, 5.6 - k * .5, 6.4 - k * .3), '#4b2d2a', 1.1, 's')
                S.fill(ell(sx * bx - 1.5, by - 2, 2.2 - k * .2, 1.6), '#9a6a58', 's', .7)
            S.shape(ell(sx * 22, -214, 4, 3), '#e0483a', .9, 's')
        hd = ell(0, -276, 23, 26)
        S.shape(hd, S.lin([(0, '#6a4036'), (.6, '#4b2d2a'), (1, '#3a2024')], 0, 0, 1, 1), 1.5, 'm')
        cph = S.clip(hd)
        S.line('M 0,-302 L 0,-252', 1.0, '#2a1418', .6, clip=cph)   # ayrik cizgi
        S.line('M -14,-292 C -18,-280 -18,-266 -14,-254 M 14,-292 C 18,-280 18,-266 14,-254 M -6,-298 C -8,-284 -8,-266 -6,-252 M 6,-298 C 8,-284 8,-266 6,-252', .8, '#2a1418', .55, clip=cph)
        S.fill('M -16,-296 C -6,-304 8,-302 16,-294 C 6,-296 -6,-296 -14,-288 Z', '#9a6a58', 's', .6, None, cph)
        rim(S, hd, .65)
        for sx in (-1, 1):
            S.shape(ell(sx * 23, -272, 3.6, 6), SK, 1.0, 's')


# ------------------------------------------------------------------------------------------------- cocuk: cizgili tisort, iki kol havada
def cocuk(S, x, y, s=1.0):
    with S.grup('sokak_cocuk'), _lay(S, x, y, s, 'cocuk'):
        for sx in (-1, 1):
            bacak(S, sx * 10, -96, -6, 13, 13, 9, SK, egri=sx * 1.5)
            S.shape(f'M {sx * 12 - 5.5},-22 L {sx * 12 + 5.5},-22 L {sx * 12 + 5.5},-8 L {sx * 12 - 5.5},-8 Z', '#ffffff', 1.0, 's')
            ayakkabi(S, sx * 12, '#f4f2f4', 16, 10)
            S.line(f'M {sx * 12 - 6},-4 L {sx * 12 + 6},-4', 1.6, '#d8453a', .9)
        S.cut()
        sh = 'M -24,-150 L 24,-150 C 26,-130 28,-110 28,-92 L 4,-92 L 0,-104 L -4,-92 L -28,-92 C -28,-110 -26,-130 -24,-150 Z'
        S.shape(sh, S.lin([(0, '#4a6aa8'), (1, '#2a4078')], 0, 0, 1, 0), 1.4, 's')
        S.line('M 0,-150 L 0,-104', .9, '#1a2a50', .5)
        rim(S, sh, .45)
        S.cut()
        # kollar havada (once, govdenin arkasindan cikar)
        for sx in (-1, 1):
            a = tube([(sx * 20, -200), (sx * 38, -222), (sx * 44, -258)], 12, 10)
            S.shape(a, SK, 1.3, 's')
            S.shape(tube([(sx * 20, -200), (sx * 32, -214)], 17, 15), '#f6f2ea', 1.2, 's')
            S.cut()
            el(S, sx * 45, -262, -95 + sx * 8, 13, 10, -sx)
        S.cut()
        ts = 'M -16,-210 C -24,-208 -28,-200 -28,-190 C -28,-176 -26,-162 -26,-148 L 26,-148 C 26,-162 28,-176 28,-190 C 28,-200 24,-208 16,-210 Z'
        S.shape(ts, '#f8f2ea', 1.5, 'm')
        cpt = S.clip(ts)
        for yy in range(-202, -146, 9):
            S.fill(f'M -30,{yy} L 30,{yy} L 30,{yy + 4.5} L -30,{yy + 4.5} Z', '#d8453a', 's', .95, None, cpt)
        S.fill('M -30,-190 C -10,-184 10,-184 30,-190 L 30,-146 L -30,-146 Z', '#5a2a4a', 's', .18, None, cpt)
        rim(S, ts, .5)
        S.cut()
        # kafa: dikleşik sac, kulaklar
        S.shape('M -6,-218 L 6,-218 L 7,-208 L -7,-208 Z', SK, 1.0, 's')
        for sx in (-1, 1):
            S.shape(ell(sx * 21, -232, 4, 6.4), SK, 1.0, 's')
        hd = ell(0, -236, 21, 23)
        S.shape(hd, S.lin([(0, '#7a4a32'), (1, '#4a2a1e')], 0, 0, 1, 1), 1.4, 'm')
        tuft = 'M -6,-256 L -10,-270 L -2,-260 L 2,-274 L 6,-259 L 14,-266 L 10,-254 Z'
        S.shape(tuft, '#5a3222', 1.1, 's')
        cph = S.clip(hd)
        S.line('M -10,-254 C -14,-244 -14,-232 -10,-220 M 2,-256 C 0,-244 0,-230 2,-216 M 12,-252 C 16,-242 16,-230 12,-220', .8, '#2a160e', .55, clip=cph)
        S.fill('M -14,-252 C -4,-260 8,-258 14,-250 C 6,-252 -4,-252 -12,-246 Z', '#b07a5a', 's', .55, None, cph)
        rim(S, hd, .6)


# ------------------------------------------------------------------------------------------------- memur: arkadan; evrak cantasi, saatine bakiyor
def memur(S, x, y, s=1.0):
    with S.grup('sokak_memur'), _lay(S, x, y, s, 'memur'):
        for sx in (-1, 1):
            leg = curve([(sx * 4, -150), (sx * 24, -150), (sx * 22, -80), (sx * 20, -10), (sx * 6, -10), (sx * 4, -80)], True, .5)
            S.shape(leg, S.lin([(0, '#5a6294'), (1, '#3a406a')], 0, 0, 1, 0), 1.4, 's')
            S.line(f'M {sx * 14},-140 L {sx * 13},-14', .8, '#2a2a4a', .35)
            ayakkabi(S, sx * 13, '#2a1e24', 19, 10)
        S.cut()
        # ceket arkasi
        jk = ('M -22,-290 C -38,-288 -48,-280 -50,-264 C -52,-230 -50,-190 -46,-136 C -20,-130 20,-130 46,-136 '
              'C 50,-190 52,-230 50,-264 C 48,-280 38,-288 22,-290 Z')
        S.shape(jk, S.lin([(0, '#8890c0'), (1, '#5a6294')], 0, 0, 1, 0), 1.5, 'm')
        cpj = S.clip(jk)
        S.fill('M -60,-240 C -20,-232 20,-232 60,-240 L 60,-120 L -60,-120 Z', '#2a2a5a', 's', .22, None, cpj)
        S.line('M 0,-286 L 0,-168', 1.0, '#2a2a4a', .6)
        S.line('M 0,-168 L 0,-134', 1.4, '#2a2a4a', .8)   # yirtmac
        S.line('M -46,-260 C -30,-252 -16,-252 -8,-256 M 46,-260 C 30,-252 16,-252 8,-256', .9, '#2a2a4a', .4)
        rim(S, jk, .55)
        # yaka + gomlek yakasi
        S.shape('M -20,-292 C -12,-284 12,-284 20,-292 L 22,-298 C 10,-294 -10,-294 -22,-298 Z', '#7078a8', 1.2, 's')
        S.shape('M -12,-298 C -6,-296 6,-296 12,-298 L 12,-302 C 6,-300 -6,-300 -12,-302 Z', '#f6f4f8', 1.0, 's')
        S.cut()
        # sol kol: evrak cantasi
        aL = tube([(-46, -276), (-54, -230), (-54, -184)], 20, 17)
        S.shape(aL, S.lin([(0, '#8890c0'), (1, '#6a72a2')], 0, 0, 1, 0), 1.4, 's')
        S.line('M -54,-232 C -50,-228 -48,-222 -48,-216', .9, '#2a2a4a', .5)
        S.shape(tube([(-54, -186), (-54, -182)], 15, 14), '#f6f4f8', 1.0, 's')
        rim(S, aL, .5)
        S.cut()
        el(S, -54, -178, 90, 15, 11, 1, yumruk=True)
        S.line('M -64,-166 C -64,-178 -44,-178 -44,-166', 2.6, '#4a2a1a', 1)
        brief = rrect(-82, -166, 56, 42, 5)
        S.shape(brief, S.lin([(0, '#b8743c'), (1, '#7a4422')], 0, 0, 1, 1), 1.4, 's')
        S.line('M -82,-150 L -26,-150', 1.0, '#4a2a1a', .7)
        S.shape(rrect(-58, -154, 8, 7, 1.5), '#e8c060', .9, 's')
        S.fill(rrect(-78, -162, 4, 30, 2), '#ffe0b0', 's', .35)
        rim(S, brief, .5)
        # sag kol: dirsekten one bukuk (saate bakiyor), ust kol gorunur
        aR = tube([(46, -276), (56, -238), (44, -212)], 20, 17)
        S.shape(aR, S.lin([(0, '#7a82b4'), (1, '#4a5284')], 0, 0, 1, 0), 1.4, 's')
        S.line('M 54,-236 C 50,-232 48,-228 48,-222', .9, '#2a2a4a', .5)
        rim(S, aR, .5)
        S.cut()
        # kafa: ense, kulaklar, kisa sac (arkadan)
        S.shape('M -10,-308 L 10,-308 L 11,-296 L -11,-296 Z', SK, 1.1, 's')
        S.fill('M -10,-306 L 10,-306 L 10,-300 L -10,-300 Z', SKD, 's', .5)
        for sx in (-1, 1):
            S.shape(ell(sx * 21, -326, 4.4, 7.4), SK, 1.0, 's')
        hd = ell(0, -330, 21, 25)
        S.shape(hd, S.lin([(0, '#3a2e3a'), (1, '#1a141c')], 0, 0, 1, 1), 1.5, 'm')
        cph = S.clip(hd)
        S.fill('M -22,-310 C -8,-302 8,-302 22,-310 L 22,-300 L -22,-300 Z', SK, 's', 1.0, None, cph)   # ense, kisa kesim
        S.line('M -18,-309 C -8,-304 8,-304 18,-309', 1.1, LINE, .9, clip=cph)
        S.line('M -12,-350 C -16,-338 -16,-326 -14,-314 M 0,-354 C -2,-340 -2,-326 0,-312 M 12,-350 C 16,-338 16,-326 14,-314', .8, '#000', .5, clip=cph)
        S.fill('M -14,-348 C -4,-356 8,-354 14,-346 C 6,-348 -4,-348 -12,-342 Z', '#7a6a7a', 's', .6, None, cph)
        rim(S, hd, .6)
        # ter damlasi
        S.shape('M 30,-346 C 34,-340 34,-336 30,-334 C 26,-336 26,-340 30,-346 Z', '#d6f0ff', .9, 's')
