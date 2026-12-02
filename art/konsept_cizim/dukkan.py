# -*- coding: utf-8 -*-
"""Dukkan: cephe, ic mekan, Baba, tezgah, tente, tabela."""
from cz import *
import arka, esya

ZEMIN = 915
CX0, CX1 = 565, 1352                 # dukkan cephesi
OX0, OX1, OY0, OY1 = 655, 1265, 540, 812   # tezgah acikligi
SLAB_Y = 812


def cephe(S):
    d = poly([(CX0, 300), (CX1, 300), (CX1, ZEMIN), (CX0, ZEMIN)])
    with S.layer(box=(CX0 - 30, 270, CX1 - CX0 + 60, 680), ws=2.6):
        g = S.lin([(0, '#f7d9b4'), (.5, '#f0cfa2'), (1, '#d3a086')], 0, 0, 0, 1)
        S.shape(d, g, 1.9, 'l', pen=True)
        arka.siva_lekeleri(S, CX0, 320, CX1 - CX0, 580, d, 21, tek='#8a5a5a', adet=11)
        # sag-sol kose sutunlari golgesi
        S.shade(poly([(CX0, 300), (CX0 + 16, 300), (CX0 + 16, ZEMIN), (CX0, ZEMIN)]), '#4a2a58', d, .25, 'm')
        S.shade(poly([(CX1 - 16, 300), (CX1, 300), (CX1, ZEMIN), (CX1 - 16, ZEMIN)]), '#4a2a58', d, .3, 'm')
        # alt kisim: taban lamasi (kirli siva izleri)
        S.shade(poly([(CX0, 860), (CX1, 860), (CX1, ZEMIN), (CX0, ZEMIN)]), '#5a3a58', d, .28, 'l')
        S.hatch(poly([(CX0, 880), (CX1, 880), (CX1, ZEMIN), (CX0, ZEMIN)]), 80, 5, .8, .35, clip_d=d)
        # korniş + disli bezek
        S.shape(poly([(CX0 - 10, 296), (CX1 + 10, 296), (CX1 + 10, 322), (CX0 - 10, 322)]), '#d9a46c', 1.6, 'm', pen=True)
        S.shade(poly([(CX0 - 10, 312), (CX1 + 10, 312), (CX1 + 10, 322), (CX0 - 10, 322)]), '#6a3a50', None, .3)
        dn = ''
        for i in range(int((CX1 - CX0 + 20) / 18)):
            dn += f'M {CX0 - 4 + i * 18},322 l 0,10 l 9,0 l 0,-10 '
        S.line(dn, 1.1, op=.85)
        S.fill(poly([(CX0 - 4, 322), (CX1 + 6, 322), (CX1 + 6, 332), (CX0 - 4, 332)]), '#c78a5a', 's', .35)
        # acikligin cercevesi (siva kasa)
        fr = rrect(OX0 - 12, OY0 - 12, OX1 - OX0 + 24, OY1 - OY0 + 12, 3)
        S.shape(fr, '#e7c18f', 1.8, 'm', pen=True)
        S.shade(rrect(OX0 - 12, OY0 - 12, 12, OY1 - OY0 + 12, 0), '#6a3a58', fr, .25, 's')
        # duvar fenerleri
        for lx in (CX0 + 40, CX1 - 40):
            S.shape(rrect(lx - 6, 598, 12, 30, 3), '#3e303c', 1.2, 's')
            S.shape(poly([(lx - 11, 628), (lx + 11, 628), (lx + 8, 660), (lx - 8, 660)]), '#ffe29a', 1.2, 's')
            S.line(f'M {lx},628 L {lx},660', .8, op=.6)
            S.glow(lx, 644, 70, '#ffc060', .8)


def ic_mekan(S):
    ow, oh = OX1 - OX0, OY1 - OY0
    op = rrect(OX0, OY0, ow, oh, 0)
    R = Rnd(33)
    with S.layer(box=(OX0 - 20, OY0 - 20, ow + 40, oh + 40), ws=1.7):
        cp = S.clip(op)
        wall = S.rad([(0, '#fff2c6'), (.5, '#ffd596'), (1, '#e88c4c')], .5, .45, .85)
        S.fill(op, wall, 'm', 1.0, clip=cp)
        # ust duvar sivasi lekeleri
        for i in range(7):
            cx, cy = R.a(OX0, OX1), R.a(OY0, 690)
            S.fill(ell(cx, cy, R.a(20, 60), R.a(10, 26)), '#e0a066', 'm', .22, 'multiply', cp)
        # fayans alani
        S.fill(rrect(OX0, 698, ow, 114, 0), S.lin([(0, '#55a8c0'), (1, '#2f6a8c')], 0, 0, 0, 1), 's', 1.0, clip=cp)
        for j in range(24):
            for k in range(5):
                if R.r() < .3:
                    S.fill(rrect(OX0 + j * 26 + 1.5, 698 + k * 26 + 1.5, 23, 23, 1), R.pick(['#8ccddb', '#fdf3e0', '#2d5a84', '#3f86a8']), 's', R.a(.25, .6), None, cp)
        grid = ''.join(f'M {OX0},{698 + k * 26} L {OX1},{698 + k * 26} ' for k in range(0, 6)) + ''.join(f'M {OX0 + j * 26},698 L {OX0 + j * 26},{OY1} ' for j in range(0, 25))
        S.line(grid, .7, '#1c3a5a', .5, clip=cp)
        S.fill(rrect(OX0, 690, ow, 9, 0), '#244a72', 's', 1.0, clip=cp)
        S.line(f'M {OX0},690 L {OX1},690 M {OX0},699 L {OX1},699', 1.1, clip=cp)
        S.dots([(OX0 + 12 + i * 24, 694.5, 1) for i in range(25)], '#f6e8c8', 1.7, .9)
        # alt (fayans) sicak isik yansimasi
        S.fill(rrect(OX0, 698, ow, 114, 0), S.rad([(0, '#ffb04a', .55), (1, '#ffb04a', 0)], .3, .55, .55), 'm', 1.0, 'screen', cp)
        # raf (sag) + planklar
        for yy in (618, 668):
            S.shape(rrect(1182, yy, 82, 7, 1), '#9b6a45', 1.2, 's')
            S.line(f'M 1192,{yy + 7} l 0,11 M 1254,{yy + 7} l 0,11', 1.5)
        S.hatch(rrect(OX0, OY0, ow, 40, 0), 90, 6, .8, .25, clip_d=op)


def raf_esya(S):
    jars = [(1200, 618, 0, '#c4452f'), (1222, 618, 1, '#78a84a'), (1244, 618, 2, '#e8a83a'), (1202, 668, 1, '#e8c06a'), (1226, 668, 0, '#a85a3a'), (1250, 668, 2, '#78a84a')]
    for x, y, t, c in jars:
        esya.kavanoz(S, x, y, .78, t, c)


def baba(S, x, y, s=.86):
    skin, skin_g = '#f2bb90', '#d88f6c'
    with S.layer(box=(-250, -320, 500, 360), tf=f'translate({x},{y}) scale({s})', ws=1.9):
        # --- BICAK (soldaki el): kemik saplı uzun doner bicagi
        blade = poly([(-128, -150), (-117, -150), (-114, -262), (-132, -250)])
        S.shape(blade, S.lin([(0, '#f4f7ff'), (.5, '#b8c0d8'), (1, '#7a82a0')], 0, 0, 1, 0), 1.3, 's')
        S.line('M -126,-156 L -123,-244', 1.8, '#ffffff', .9)
        S.shape(rrect(-130, -128, 17, 28, 4), '#6a4230', 1.3, 's')
        S.cut()
        S.shape(rrect(-17, -146, 34, 32, 8), skin_g, 1.2, 's')   # boyun
        S.cut()
        # --- govde: gomlek + yelek
        shirt = curve([(-84, 30), (-93, -30), (-88, -98), (-64, -120), (-30, -128), (30, -128), (64, -120), (88, -98), (93, -30), (84, 30)], True)
        S.shape(shirt, S.lin([(0, '#fffaf0'), (1, '#e6dac2')], 0, 0, 1, 0), 1.6, 'm')
        vl = curve([(-84, 30), (-93, -30), (-88, -98), (-64, -118), (-34, -124), (-16, -86), (-12, -30), (-14, 30)], True)
        vr = curve([(84, 30), (93, -30), (88, -98), (64, -118), (34, -124), (16, -86), (12, -30), (14, 30)], True)
        vg = S.lin([(0, '#cf4338'), (1, '#8e2224')], 0, 0, 1, 0)
        S.shape(vl, vg, 1.5, 'm')
        S.shape(vr, vg, 1.5, 'm')
        S.shade(curve([(-84, 30), (-93, -30), (-88, -98), (-80, -110), (-70, -40), (-72, 30)], True), '#3a1a3a', vl, .3, 's')
        S.shade(curve([(84, 30), (93, -30), (88, -98), (80, -110), (70, -40), (72, 30)], True), '#3a1a3a', vr, .3, 's')
        S.line('M -50,-110 C -56,-70 -52,-30 -50,10 M 50,-110 C 56,-70 52,-30 50,10', .9, '#3a1a2a', .5)
        S.dots([(18, -72, 1), (18, -42, 1), (18, -12, 1)], '#f0c860', 3.2, 1)
        S.dots([(18, -72, 1), (18, -42, 1), (18, -12, 1)], INK, 3.4, .0)
        for by in (-72, -42, -12):
            S.line(ell(18, by, 3.2, 3.2), .9)
        # yaka
        S.shape(poly([(-32, -128), (-9, -120), (-15, -98), (-40, -110)]), '#ffffff', 1.1, 's')
        S.shape(poly([(32, -128), (9, -120), (15, -98), (40, -110)]), '#ffffff', 1.1, 's')
        S.cut()
        # --- kollar (soldaki yukari, bicakli; sagdaki durum tutuyor)
        for sgn, pts, hand in ((-1, [(-80, -100), (-114, -78), (-124, -118)], (-122, -134)), (1, [(82, -100), (120, -62), (146, -104)], (150, -108))):
            sleeve = tube(pts[:2], 34, 30)
            S.shape(sleeve, S.lin([(0, '#fffaf0'), (1, '#e0d3b8')], 0, 0, 1, 0), 1.4, 's')
            S.shape(tube(pts[1:], 24, 20, cap0=False), skin, 1.4, 's')
            ex, ey = pts[1]
            S.line(f'M {ex - 14},{ey - 8} Q {ex},{ey - 2} {ex + 14},{ey - 8}', 1.1, INK, .6)      # kivrik kol
            S.shape(ell(hand[0], hand[1], 14, 13), skin, 1.3, 's')
            S.line(f'M {hand[0] - 7},{hand[1] - 2} q 4,5 8,0 M {hand[0] - 5},{hand[1] + 5} q 4,4 8,0', .9, INK, .65)
        S.cut()
        # --- kulaklar
        for sx in (-1, 1):
            S.shape(ell(sx * 51, -184, 8, 13), skin, 1.2, 's')
            S.line(f'M {sx * 51},{-189} q {sx * 3},4 0,9', .9, INK, .65)
        # --- beyaz sac tutamlari
        for sx in (-1, 1):
            S.shape(curve([(sx * 44, -214), (sx * 58, -204), (sx * 62, -184), (sx * 54, -168), (sx * 47, -176), (sx * 50, -192)], True), '#f6f3ee', 1.1, 's')
            S.line(f'M {sx * 52},{-204} q {sx * 5},10 {sx * 2},22', .8, '#9a96a4', .7)
        S.cut()
        # --- yuz
        head = ell(0, -186, 50, 56)
        S.shape(head, S.rad([(0, '#f9cba4'), (.7, '#f2b88e'), (1, '#dd9570')], .5, .4, .62), 1.6, 'm', pen=True)
        S.fill(ell(-30, -164, 14, 9), '#ec8c7e', 's', .5)
        S.fill(ell(30, -164, 14, 9), '#ec8c7e', 's', .5)
        # kaslar (tuylu beyaz)
        for sx in (-1, 1):
            S.shape(tube([(sx * 38, -207), (sx * 24, -216), (sx * 7, -210)], 11, 6), '#f4f0ea', 1.1, 's')
            S.line(f'M {sx * 34},{-208} q {sx * -2},-4 {sx * 6},-6 M {sx * 24},{-212} q {sx * -1},-4 {sx * 5},-5 M {sx * 14},{-212} q 0,-3 {sx * 4},-3', .8, '#8a8696', .75)
        # gulen gozler (^ ^) + kaz ayagi
        for sx in (-1, 1):
            S.line(f'M {sx * 30},{-190} Q {sx * 20},{-204} {sx * 10},{-190}', 3.0, INK, 1)
            S.line(f'M {sx * 36},{-193} l {sx * 7},-3 M {sx * 37},{-186} l {sx * 8},0', 1.1, INK, .7)
        # burun
        S.shape(ell(0, -170, 14, 12), S.rad([(0, '#f9b69a'), (1, '#dc7e66')], .4, .35, .7), 1.4, 's')
        S.fill(ell(-4, -175, 4, 2.6), '#fff0e0', 's', .8)
        S.line('M -6,-164 q 1,3 4,2 M 6,-164 q -1,3 -4,2', 1.0, INK, .7)
        # agiz (bıyık altinda), gulme cizgileri
        S.shape(ell(0, -138, 12, 7), '#8a2a30', 1.0, 's')
        S.fill(ell(0, -135, 7, 3.4), '#e88a8a', 's', .9)
        S.line('M -38,-152 q -6,12 -2,24 M 38,-152 q 6,12 2,24', 1.0, INK, .45)
        S.cut()
        # biyik
        mus = curve([(-64, -160), (-56, -146), (-38, -138), (-18, -141), (0, -148), (18, -141), (38, -138), (56, -146), (64, -160), (52, -153), (36, -157), (18, -167), (0, -166), (-18, -167), (-36, -157), (-52, -153)], True, .9)
        S.shape(mus, S.lin([(0, '#fffdf8'), (.55, '#efecf0'), (1, '#c8c4d2')], 0, 0, 0, 1), 1.5, 's')
        S.shade(poly([(-70, -146), (70, -146), (70, -134), (-70, -134)]), '#7a6a8a', mus, .3, 's')
        S.line('M -50,-152 Q -34,-145 -14,-150 M 50,-152 Q 34,-145 14,-150 M -42,-146 Q -26,-141 -10,-146 M 42,-146 Q 26,-141 10,-146 M -60,-158 q 4,6 8,5 M 60,-158 q -4,6 -8,5', .8, '#8a8696', .8)
        # kisa sakal golgesi
        S.dots([(-22 + i * 5.5, -124 + (i % 3) * 3, 1) for i in range(9)], '#b8a8a8', 1.0, .5)
        S.cut()
        # --- fes
        fez = curve([(-40, -224), (-32, -268), (-12, -282), (12, -282), (32, -268), (40, -224), (0, -214)], True, .8)
        S.shape(fez, S.lin([(0, '#da473b'), (1, '#9a2428')], 0, 0, 1, 0), 1.6, 'm')
        S.shape(poly([(-42, -234), (42, -234), (43, -222), (-43, -222)]), '#7a1e24', 1.3, 's')
        S.light('M -26,-272 C -28,-258 -30,-240 -30,-232 L -22,-232 C -22,-242 -20,-258 -18,-274 Z', '#ff8a7a', fez, .5)
        S.line('M 0,-282 Q 22,-288 30,-266 L 30,-246', 1.6, '#2a2030', 1)
        S.shape(tube([(30, -246), (31, -234), (30, -222)], 7, 9), '#2a2030', .8, 's')
        S.hatch(poly([(14, -284), (42, -284), (42, -214), (4, -214)]), 55, 4, .8, .5, clip_d=fez)


def tezgah(S):
    ow = OX1 - OX0
    with S.layer(box=(OX0 - 40, SLAB_Y - 10, ow + 80, 130), ws=1.9):
        # on panel: fayans mozaik
        pn = rrect(OX0, SLAB_Y + 20, ow, ZEMIN - SLAB_Y - 20, 2)
        S.shape(pn, '#f6ead0', 1.7, 'm')
        cp = S.clip(pn)
        R = Rnd(51)
        for j in range(int(ow / 38) + 1):
            for k in range(3):
                cx, cy = OX0 + 19 + j * 38, SLAB_Y + 38 + k * 32 + (19 if j % 2 else 0) - 10
                S.fill(poly([(cx, cy - 15), (cx + 15, cy), (cx, cy + 15), (cx - 15, cy)]), '#2f6fa6' if (j + k) % 2 == 0 else '#c85a4a', 's', .85, None, cp)
                S.fill(ell(cx, cy, 3.6, 3.6), '#f6ead0', 's', .95, None, cp)
        dl = ''
        for j in range(int(ow / 38) + 2):
            dl += f'M {OX0 + j * 38},{SLAB_Y + 20} L {OX0 + j * 38 - 40},{ZEMIN} M {OX0 + j * 38 - 40},{SLAB_Y + 20} L {OX0 + j * 38},{ZEMIN} '
        S.line(dl, .6, '#2a3a5a', .35, clip=cp)
        S.shade(poly([(OX0, SLAB_Y + 20), (OX1, SLAB_Y + 20), (OX1, SLAB_Y + 38), (OX0, SLAB_Y + 38)]), '#2a1a3a', pn, .35, 's')
        S.shade(poly([(OX0, ZEMIN - 22), (OX1, ZEMIN - 22), (OX1, ZEMIN), (OX0, ZEMIN)]), '#2a1a3a', pn, .3, 's')
        # tezgah ust tahtasi
        slab = rrect(OX0 - 16, SLAB_Y, ow + 32, 22, 4)
        S.shape(slab, S.lin([(0, '#d8a46e'), (.55, '#b87c4a'), (1, '#8a5638')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        S.light(rrect(OX0 - 12, SLAB_Y + 2, ow + 24, 4, 2), '#fff0c8', slab, .6)
        for i in range(8):
            yy = SLAB_Y + 6 + (i % 3) * 5
            xx = OX0 + R.a(0, ow - 120)
            S.line(f'M {xx:.0f},{yy} q {R.a(30, 70):.0f},{R.a(-2, 2):.0f} {R.a(80, 170):.0f},{R.a(-2, 2):.0f}', .8, '#5a3a2a', .4)
        S.shape(rrect(OX0 - 14, SLAB_Y + 22, ow + 28, 8, 2), '#6a4230', 1.3, 's')


def tezgah_esya(S):
    y = SLAB_Y + 12   # tahtanin ust yuzu: esyalarin oturma cizgisi
    esya.ayran(S, 700, y + 2, .78)
    esya.ayran(S, 736, y + 4, .78)
    esya.durum(S, 880, y - 2, -8, .92)
    esya.durum(S, 902, y - 20, 6, .88, fx=True)
    esya.durum(S, 862, y - 24, -4, .86)
    esya.cay(S, 1008, y + 3, .9)
    esya.cay(S, 1046, y + 5, .9)
    esya.patates(S, 1172, y + 4, .98)
    esya.baklava(S, 1196, y + 6, .8)


def tente(S):
    top, bot = 452, 541
    xt0, xt1, xb0, xb1 = 596, 1322, 558, 1360
    n = 18
    outline = poly([(xt0, top), (xt1, top), (xb1, bot), (xb0, bot)])
    with S.layer(box=(530, 420, 860, 170), ws=2.0):
        S.shape(outline, '#f6e9cc', 1.7, 'm')
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            p = [(xt0 + (xt1 - xt0) * t0, top), (xt0 + (xt1 - xt0) * t1, top), (xb0 + (xb1 - xb0) * t1, bot), (xb0 + (xb1 - xb0) * t0, bot)]
            col = '#c9453a' if i % 2 == 0 else '#f7ebce'
            S.fill(poly(p), col, 'm', .96)
            xa, xb = xb0 + (xb1 - xb0) * t0, xb0 + (xb1 - xb0) * t1
            r = (xb - xa) / 2
            sc = f'M {xa:.1f},{bot} A {r:.1f},{r * .66:.1f} 0 0 0 {xb:.1f},{bot} Z'
            S.shape(sc, col, 1.4, 's')
            S.line(f'M {p[0][0]:.1f},{top} L {p[3][0]:.1f},{bot}', 1.0, op=.65)
        S.shade(poly([(xt0, top + 46), (xt1, top + 46), (xb1, bot), (xb0, bot)]), '#5a2a58', outline, .24, 'm')
        S.shade(poly([(xt0, top), (xt1, top), (xt1, top + 14), (xt0, top + 14)]), '#5a2a58', outline, .2, 'm')
        S.hatch(poly([(xb0, bot - 22), (xb1, bot - 22), (xb1, bot), (xb0, bot)]), 25, 4.4, .8, .5, clip_d=outline)
        # kumas kivrimlari
        for fx in (.18, .37, .6, .82):
            S.line(f'M {xt0 + (xt1 - xt0) * fx:.0f},{top + 6} Q {xt0 + (xt1 - xt0) * fx - 8:.0f},{(top + bot) / 2:.0f} {xb0 + (xb1 - xb0) * fx:.0f},{bot - 4}', .8, '#6a3a4a', .3)
        S.shape(rrect(xt0 - 8, top - 9, xt1 - xt0 + 16, 11, 3), '#8a5a3a', 1.5, 's')
        # tente alti golgesi (ic mekana dusen)
    with S.layer(box=(OX0, OY0, OX1 - OX0, 80), ws=0):
        S.fill(rrect(OX0, OY0 + 20, OX1 - OX0, 70, 0), S.lin([(0, '#3a1a4a', .55), (1, '#3a1a4a', 0)], 0, 0, 0, 1), 's', 1.0, 'multiply', to='over')


def tabela(S):
    x, y, w, h = 706, 350, 508, 86
    with S.layer(box=(x - 50, y - 60, w + 100, h + 120), ws=2.1):
        S.line(f'M {x + 40},{y} L {x + 40},{y - 26} M {x + w - 40},{y} L {x + w - 40},{y - 26}', 1.8)
        S.shape(ell(x + 40, y - 28, 5, 5), '#c8a05a', 1.0, 's')
        S.shape(ell(x + w - 40, y - 28, 5, 5), '#c8a05a', 1.0, 's')
        # tabela golgesi (cepheye)
        S.fill(rrect(x + 8, y + 12, w, h, 12), '#5a3050', 'm', .3, 'multiply')
        S.shape(rrect(x, y, w, h, 12), S.lin([(0, '#d94b3b'), (1, '#a8281f')], 0, 0, 0, 1), 2.1, 'm', pen=True)
        S.line(rrect(x + 9, y + 9, w - 18, h - 18, 8), 1.6, '#f9e2aa', .95)
        S.line(rrect(x + 13, y + 13, w - 26, h - 26, 6), .8, '#f9e2aa', .6)
        S.light(rrect(x + 14, y + 6, w - 28, 8, 4), '#ffb09a', None, .45)
        S.text(x + w / 2, y + h * .67, 'BABAMIN DÖNERCİSİ', 41, '#fbe8b0', '#5a1a1a', 2.0, ls=1.8)


def fener(S, x, y, renk='#2fa093', s=1.0):
    with S.layer(box=(-70, -50, 140, 160), tf=f'translate({x},{y}) scale({s})', ws=1.5):
        S.glow(0, 36, 90, '#ffb860', .8)
        S.line('M 0,-50 L 0,0', 1.2)
        S.shape(rrect(-8, 0, 16, 7, 2), '#c8963a', 1.0, 's')
        body = curve([(-9, 7), (-26, 24), (-26, 50), (-8, 66), (8, 66), (26, 50), (26, 24), (9, 7)], True)
        S.shape(body, S.lin([(0, acik(renk, .55)), (.5, renk), (1, koyu(renk, .3))], 0, 0, 1, 0), 1.3, 's', op=.95)
        for i in range(-2, 3):
            S.line(f'M {i * 7},8 Q {i * 13},36 {i * 6},65', .8, '#3a2a3a', .5)
        S.fill(ell(0, 38, 14, 20), '#fff0b0', 's', .55)
        S.shape(rrect(-8, 65, 16, 7, 2), '#c8963a', 1.0, 's')
        S.line('M 0,72 l 0,12 M -3,72 l -2,10 M 3,72 l 2,10', 1.6, '#c85a3a', .95)
