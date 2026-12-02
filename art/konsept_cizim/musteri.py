# -*- coding: utf-8 -*-
"""Pencerenin ardindaki musteriler: elle, path duzeyinde cizildi.
Isik: onden-soldan sicak dukkan isigi; arkadan-sagdan pembe gokyuzu kenar isigi.
Oranlar: kafa ~ omuz genisliginin yarisi; gozler kucuk-orta (anime kadar iri degil)."""
from cz import *

RIM = '#ffc4d6'      # gokyuzu kenar isigi
LINE = '#3a2937'


# ------------------------------------------------------------------------------------------------- ortak yuz parcalari
def goz(S, x, y, w=13, h=7.6, iris='#6a4030', bak=0.0, bak_y=0.0, yan=1, kapak=0.0, kirpik=1.0, kalin=2.2, cizgi=True):
    """badem goz. yan: -1 sol goz (dis kose solda), +1 sag goz. kapak: ust kapak inisi (0..1)."""
    ox, ix = x + yan * w / 2, x - yan * w / 2          # dis / ic kose
    oy, iy = y - h * .12, y + h * .08                  # dis kose hafif yukarida
    top_c = (x + yan * w * .08, y - h * (1.0 - kapak * .5))
    d = (f'M {ix:.1f},{iy:.1f} C {ix + yan * w * .18:.1f},{top_c[1]:.1f} {ox - yan * w * .22:.1f},{top_c[1]:.1f} {ox:.1f},{oy:.1f} '
         f'C {ox - yan * w * .25:.1f},{y + h * .72:.1f} {ix + yan * w * .25:.1f},{y + h * .72:.1f} {ix:.1f},{iy:.1f} Z')
    cp = S.clip(d)
    S.fill(d, '#fbf4ee', 's', 1.0)
    ir = h * .62
    cx, cy = x + bak, y + h * .08 + bak_y
    S.fill(ell(cx, cy, ir, ir * 1.04), S.rad([(0, acik(iris, .5, '#ffe6c8')), (.55, iris), (1, koyu(iris, .5))], .5, .7, .6), 's', 1.0, None, cp)
    S.fill(ell(cx, cy + ir * .05, ir * .46, ir * .5), '#1c1220', 's', 1.0, None, cp)
    # ust kapak golgesi
    S.fill(f'M {ix - 2:.1f},{iy - h:.1f} L {ox + 2:.1f},{oy - h:.1f} L {ox + 2:.1f},{oy + h * .1:.1f} C {x:.1f},{y - h * .3:.1f} {x:.1f},{y - h * .3:.1f} {ix - 2:.1f},{iy + h * .1:.1f} Z',
           '#5a3a50', 's', .28, None, cp)
    S.fill(ell(cx - ir * .38, cy - ir * .4, ir * .24, ir * .26), '#ffffff', 's', 1.0, None, cp)
    S.fill(ell(cx + ir * .36, cy + ir * .38, ir * .11, ir * .11), '#ffffff', 's', .8, None, cp)
    if cizgi:
        # ust kapak: dis uca dogru kalinlasan cizgi
        S.fill(tube([(ix - yan * .5, iy + .3), (x - yan * w * .1, top_c[1] + h * .22), (x + yan * w * .25, top_c[1] + h * .18), (ox + yan * 1.2, oy - .2)], kalin * .45, kalin * 1.15), LINE, 's', 1.0)
        if kirpik:
            S.fill(tube([(ox, oy), (ox + yan * 2.6, oy - 1.4), (ox + yan * 4.4, oy - 3.2)], 1.6 * kirpik, .3), LINE, 's', 1.0)
        # alt kapak: ince, yarim
        S.line(f'M {ox - yan * 1.5:.1f},{oy + 1.6:.1f} C {ox - yan * w * .25:.1f},{y + h * .66:.1f} {x:.1f},{y + h * .66:.1f} {x - yan * w * .1:.1f},{y + h * .6:.1f}', .9, '#8a5a5a', .7)
        # cift kapak kivrimi
        S.line(f'M {ix + yan * w * .2:.1f},{top_c[1] - h * .02:.1f} C {x:.1f},{top_c[1] - h * .42:.1f} {ox - yan * w * .2:.1f},{top_c[1] - h * .35:.1f} {ox:.1f},{oy - h * .55:.1f}', .8, '#a46a62', .55)


def kas(S, x, y, w=14, egim=0.0, renk='#4a3040', kalin=2.8, yan=1, kavis=2.4):
    ox, ix = x + yan * w / 2, x - yan * w / 2
    S.fill(tube([(ix, y + egim), ((ix + ox) / 2, y - kavis + egim * .4), (ox, y + 1.2)], kalin, .6), renk, 's', 1.0)


def burun(S, x, y, golge='#d0907a', uzun=11, yan=1):
    # sirt: golge tarafinda yumusak kama; uc: kucuk kivrim + burun deligi
    S.fill(f'M {x + yan * 1.2:.1f},{y - uzun:.1f} C {x + yan * 4:.1f},{y - uzun * .4:.1f} {x + yan * 5.5:.1f},{y - 1:.1f} {x + yan * 3.5:.1f},{y + 2.2:.1f} '
           f'C {x + yan * 2:.1f},{y + 1:.1f} {x + yan * 2:.1f},{y - uzun * .4:.1f} {x + yan * 1.2:.1f},{y - uzun:.1f} Z', golge, 's', .55)
    S.line(f'M {x - 3.4:.1f},{y + 1.2:.1f} C {x - 2:.1f},{y + 3.4:.1f} {x + 2:.1f},{y + 3.6:.1f} {x + 3.8:.1f},{y + 1.4:.1f}', 1.15, '#a8604e', .9)
    S.fill(ell(x - 1.2, y - 2.6, 1.6, 1.3), '#ffffff', 's', .55)


def yanak(S, x, y, rx=8, ry=4.6, renk='#ff8e86', op=.38):
    S.fill(ell(x, y, rx, ry), renk, 'b4', op)


def kulak(S, x, y, yan, sk, skg, h=13):
    d = (f'M {x:.1f},{y - h * .5:.1f} C {x + yan * 7:.1f},{y - h * .75:.1f} {x + yan * 9:.1f},{y - h * .1:.1f} {x + yan * 6.5:.1f},{y + h * .3:.1f} '
         f'C {x + yan * 5:.1f},{y + h * .62:.1f} {x + yan * 2:.1f},{y + h * .6:.1f} {x:.1f},{y + h * .45:.1f} Z')
    S.shape(d, sk, 1.3, 's')
    S.line(f'M {x + yan * 1.5:.1f},{y - h * .25:.1f} C {x + yan * 5:.1f},{y - h * .3:.1f} {x + yan * 5:.1f},{y + h * .1:.1f} {x + yan * 2.5:.1f},{y + h * .2:.1f}', .9, skg, .9)


# ------------------------------------------------------------------------------------------------- KIZ: okul kazagi, iki atkuyrugu, para gosteriyor
def kiz(S, x, y, s=1.15, klip=None):
    sk, skg, skd = '#fbdcc3', '#eeb196', '#d08a74'
    h0, h1, hl = '#5e3830', '#3a2125', '#a06a58'
    kz0, kz1, kzg = '#e2574a', '#c03a36', '#8a2234'
    tf = f'translate({x},{y}) scale({s})'
    with S.grup('musteri_kiz'):
        with S.layer(tf=tf, clip=klip):
            # --- arka sac (kafa hacmi)
            back = curve([(0, -56), (30, -50), (46, -30), (48, 0), (42, 24), (-42, 24), (-48, 0), (-46, -30), (-30, -50)], True)
            S.shape(back, h1, 1.4, 's')
            # --- boyun
            neck = 'M -11,30 C -11,44 -12,54 -14,62 L 14,62 C 12,54 11,44 11,30 Z'
            S.shape(neck, sk, 1.3, 's')
            S.fill('M -12,30 L 12,30 L 12,50 C 4,46 -4,44 -12,46 Z', skd, 's', .5, None, S.clip(neck))
            S.cut()
            # --- govde: kazak (trapez kas egimi + yuvarlak omuz)
            tr = ('M -15,57 C -30,62 -48,64 -60,74 C -70,83 -72,98 -71,120 L -70,212 L 70,212 L 71,120 '
                  'C 72,98 70,83 60,74 C 48,64 30,62 15,57 Z')
            S.shape(tr, S.lin([(0, kz0), (1, kz1)], 0, 0, 1, 0), 1.5, 'm')
            S.fill('M 22,62 C 40,66 58,70 64,80 C 72,96 70,140 70,212 L 34,212 C 40,160 40,110 30,80 Z', kzg, 's', .32, None, S.clip(tr))
            S.fill('M -60,78 C -52,70 -40,66 -30,64 C -42,74 -50,90 -54,120 L -66,120 C -66,100 -64,86 -60,78 Z', '#ff9a86', 's', .45, None, S.clip(tr))
            S.kenar_isik(tr, RIM, -4, 1.5, .55)
            # kazak V yaka + beyaz gomlek
            S.shape('M -16,58 C -8,80 -4,100 0,118 C 4,100 8,80 16,58 C 8,62 -8,62 -16,58 Z', '#fbf6ee', 1.2, 's')
            S.fill('M 0,62 C 6,62 12,60 16,58 C 8,80 4,100 0,118 Z', '#b8b0c8', 's', .35)
            S.line('M -16,58 C -8,80 -4,100 0,118 C 4,100 8,80 16,58', 2.6, '#f4a090', .9)   # yaka ribanasi
            S.line('M -10,59 C -14,66 -18,72 -21,76 L -6,70 Z', 1.1, LINE, .9)
            S.shape('M -1,61 L -21,76 C -14,77 -8,74 -3,68 Z', '#ffffff', 1.1, 's')
            S.shape('M 1,61 L 21,76 C 14,77 8,74 3,68 Z', '#f1ecf4', 1.1, 's')
            # kurdele
            S.shape('M 0,70 C -6,64 -14,64 -14,70 C -14,76 -6,76 0,72 Z', '#2f4a86', 1.0, 's')
            S.shape('M 0,70 C 6,64 14,64 14,70 C 14,76 6,76 0,72 Z', '#2f4a86', 1.0, 's')
            S.shape('M -2,72 L -6,90 L -1,86 Z', '#253a6c', .9, 's')
            S.shape('M 2,72 L 6,90 L 1,86 Z', '#253a6c', .9, 's')
            S.shape(ell(0, 71, 3, 3.4), '#3a5aa0', .9, 's')
            # kazak dokusu: dikis + dugmeler
            S.line('M -50,120 C -48,150 -47,180 -46,210 M 50,120 C 48,150 47,180 46,210', 1.0, '#7a1a2a', .35)
            S.dots([(-4, 132, 1), (-6, 160, 1), (-7, 188, 1)], '#f6e2b0', 2.6, 1)
            S.line('M -60,88 C -58,96 -56,104 -56,112', 1.0, '#7a1a2a', .5)   # omuz dikisi
            S.cut()
            # --- atkuyruklari (omuzun onunde)
            for sx in (-1, 1):
                tl = curve([(sx * 38, -28), (sx * 54, -22), (sx * 64, -2), (sx * 66, 30), (sx * 70, 62), (sx * 76, 92), (sx * 70, 118),
                            (sx * 60, 128), (sx * 62, 106), (sx * 56, 80), (sx * 52, 50), (sx * 48, 18), (sx * 40, -6)], True, .9)
                if sx == 1:
                    S.cut()
                S.shape(tl, S.lin([(0, h0), (1, h1)], 0, 0, 1, 1), 1.4, 's')
                cpt = S.clip(tl)
                S.fill(curve([(sx * 50, -16), (sx * 58, 10), (sx * 60, 50), (sx * 66, 88), (sx * 62, 110), (sx * 58, 80), (sx * 54, 40), (sx * 50, 4)], True), hl, 's', .55, None, cpt)
                S.line(f'M {sx * 58},{20} C {sx * 60},{50} {sx * 64},{76} {sx * 66},{104}', .9, h1, .7, clip=cpt)
                S.line(f'M {sx * 52},{40} C {sx * 55},{64} {sx * 58},{86} {sx * 62},{116}', .8, h1, .6, clip=cpt)
                if sx == 1:
                    S.kenar_isik(tl, RIM, -3.5, 1, .6)
                # toka
                S.shape(curve([(sx * 36, -36), (sx * 44, -40), (sx * 50, -32), (sx * 46, -22), (sx * 38, -22)], True), '#e8473c', 1.1, 's')
                S.fill(ell(sx * 42 - 2, -35, 3, 1.8), '#ffb4a6', 's', .9)
            S.cut()
            # --- kaldirilan kol (dirsek sill hizasinda, onkol yukari)
            arm = ('M 52,70 C 68,70 84,84 94,104 C 98,112 100,122 100,132 L 118,132 C 116,110 114,84 113,60 '
                   'L 89,60 C 89,80 88,98 86,112 C 78,108 68,104 60,100 C 56,90 53,80 52,70 Z')
            S.shape(arm, S.lin([(0, kz0), (1, kz1)], 0, 0, 1, 0), 1.4, 's')
            cpa = S.clip(arm)
            S.fill('M 105,60 L 113,60 C 114,84 116,110 118,132 L 108,132 C 108,110 106,84 105,60 Z', kzg, 's', .42, None, cpa)
            S.fill('M 60,100 C 68,104 78,108 86,112 L 92,132 L 56,132 Z', kzg, 's', .35, None, cpa)
            S.kenar_isik(arm, RIM, -3.5, 0, .6)
            S.line('M 88,104 C 92,106 94,110 95,116 M 72,82 C 78,86 82,92 84,98', 1.0, '#7a1a2a', .55)   # kirisiklar
            # manset
            S.shape('M 88,60 C 88,54 89,51 90,50 L 113,50 C 114,52 114,56 113,60 Z', '#f6a294', 1.2, 's')
            S.line('M 93,51 L 93,60 M 98,50 L 98,60 M 103,50 L 103,60 M 108,50 L 108,60', .8, '#c0544a', .7)
            S.cut()
            # el: yumruk bize donuk; bas + isaret parmak yukarida parayi tutuyor
            hand = 'M 90,52 C 88,44 89,36 93,32 C 98,28 108,28 112,32 C 115,36 115,46 113,52 Z'
            S.shape(hand, S.lin([(0, sk), (1, skg)], 0, 0, 1, 0), 1.3, 's')
            cph = S.clip(hand)
            S.fill('M 106,30 C 112,32 114,40 113,52 L 104,52 C 108,44 108,36 106,30 Z', skg, 's', .6, None, cph)
            S.line('M 96,38 C 101,37 106,37 111,38 M 95,44 C 100,43 106,43 112,44', .9, skd, .85)    # katli parmaklar
            # isaret parmagi
            S.shape('M 102,34 C 101,30 101,25 103,21 C 104,19 107,19 108,21 C 108,26 108,30 109,34 Z', sk, 1.2, 's')
            # para
            S.shape(ell(100, 10, 10.5, 10.5), S.lin([(0, '#ffe27a'), (1, '#d8a02a')], 0, 0, 1, 1), 1.3, 's')
            S.line(ell(100, 10, 7, 7), 1.0, '#a8741a', .8)
            S.text(100, 14.5, '$', 11, '#b07a1c', 'none', 0, fam='Liberation Serif, serif', ls=0, style='normal')
            S.fill('M 93,6 C 95,1 100,-1 104,1 C 99,1 96,3 94,8 Z', '#fffbe0', 's', .95)
            # basparmak (paranin onunde)
            S.shape('M 91,42 C 88,36 89,28 93,22 C 95,19 98,20 98,23 C 97,28 96,33 97,38 Z', sk, 1.2, 's')
            S.shape('M 103,22 C 103,18 106,17 108,19 C 109,21 108,23 106,24 Z', sk, 1.0, 's')
            S.cut()
            # --- yuz
            face = curve([(0, -48), (26, -44), (37, -27), (39, -6), (36, 12), (29, 28), (16, 40), (0, 45),
                          (-16, 40), (-29, 28), (-36, 12), (-39, -6), (-37, -27), (-26, -44)], True, .95)
            kulak(S, -37, 6, -1, sk, skd)
            kulak(S, 37, 6, 1, sk, skd)
            S.shape(face, S.rad([(0, '#fee8d4'), (.65, sk), (1, '#f0bda0')], .42, .38, .7), 1.5, 'm')
            cpf = S.clip(face)
            S.fill('M 22,-40 C 36,-28 40,-6 36,12 C 32,26 20,38 4,45 L 40,45 L 40,-40 Z', skg, 's', .55, None, cpf)    # cel golge
            S.fill('M -40,-6 C -20,-20 20,-20 40,-6 L 40,-60 L -40,-60 Z', skd, 's', .35, None, cpf)                 # perce golgesi
            S.kenar_isik(face, RIM, -3, 0, .5)
            yanak(S, -22, 19, 8.5, 4.6)
            yanak(S, 22, 19, 8.5, 4.6, op=.32)
            S.cut()
            goz(S, -15.5, 4, 14, 8.6, '#7a4632', bak=.8, yan=-1, kirpik=1.0)
            goz(S, 15.5, 4, 14, 8.6, '#7a4632', bak=.4, yan=1, kirpik=1.0)
            kas(S, -16, -9, 15, 1.2, '#4a2a2a', 2.6, yan=-1)
            kas(S, 16, -9, 15, 1.2, '#4a2a2a', 2.6, yan=1)
            burun(S, 0, 17, skd, 9, 1)
            # agiz: dudaklari ayrik, mutlu
            m = 'M -9,27 C -5,29 5,29 9,27 C 6,34 -6,34 -9,27 Z'
            S.fill(m, '#9a3a3e', 's', 1.0)
            S.fill('M -6,28 C -2,29 2,29 6,28 L 5,30 C 2,30.5 -2,30.5 -5,30 Z', '#ffffff', 's', 1.0, None, S.clip(m))
            S.fill(ell(0, 33, 4.2, 2), '#e68080', 's', 1.0, None, S.clip(m))
            S.line('M -10.5,26.4 C -6,29 6,29 10.5,26.4', 1.3, '#7a2a30', 1)
            S.line('M -4,36 C -1,37 1,37 4,36', .9, '#c0786a', .7)
            S.cut()
            # --- on sac: yana taranmis kahkul, sivri tutamlar
            bangs = ('M -40,10 C -44,-14 -40,-38 -22,-50 C -6,-60 18,-60 32,-50 C 44,-40 48,-20 44,10 '
                     'C 42,0 40,-10 36,-16 C 36,-8 34,-2 30,4 C 30,-6 28,-16 24,-24 '
                     'C 20,-14 16,-10 10,-6 C 12,-14 12,-22 10,-30 C 2,-20 -8,-14 -18,-10 '
                     'C -14,-16 -12,-22 -12,-28 C -20,-20 -28,-14 -34,-6 C -34,-14 -32,-22 -30,-28 C -36,-18 -38,-4 -40,10 Z')
            S.shape(bangs, S.lin([(0, h0), (1, h1)], 0, 0, 1, 1), 1.4, 's')
            cpb = S.clip(bangs)
            S.fill('M -30,-44 C -14,-56 10,-56 26,-46 C 20,-44 14,-44 8,-42 C -4,-46 -16,-44 -26,-38 Z', hl, 's', .75, None, cpb)   # parlak hale
            S.fill('M 24,-56 C 40,-44 48,-20 44,10 L 30,4 C 36,-16 32,-36 20,-50 Z', h1, 's', .6, None, cpb)
            S.line('M -20,-46 C -24,-34 -26,-24 -30,-14 M 0,-52 C 4,-40 6,-30 10,-10 M 14,-50 C 20,-40 24,-32 26,-22', .9, h1, .7, clip=cpb)
            S.kenar_isik(bangs, RIM, -3, 1, .55)
            # kulak onu tutamlari
            for sx in (-1, 1):
                S.shape(f'M {sx * 38},-6 C {sx * 42},8 {sx * 41},20 {sx * 36},30 C {sx * 37},18 {sx * 36},8 {sx * 33},0 Z', h0, 1.1, 's')


# ------------------------------------------------------------------------------------------------- TEYZE: cicekli yazma, hirka, eller cantada
def teyze(S, x, y, s=1.15, klip=None):
    sk, skg, skd = '#f4caa8', '#e2a688', '#c27e66'
    yz0, yz1 = '#fff6e4', '#e8d6b4'
    hr0, hr1, hrg = '#d9a24a', '#b07a2e', '#7a4a2a'
    tf = f'translate({x},{y}) scale({s})'
    R = Rnd(21)

    def desen(cp, x0, x1, y0, y1, n, r=3.0):
        for i in range(n):
            px, py = R.a(x0, x1), R.a(y0, y1)
            S.fill(ell(px, py, r, r * .8), '#d8473c' if i % 3 else '#4f8a56', 's', .9, None, cp)
            if i % 3: S.fill(ell(px - .8, py - .6, r * .35, r * .3), '#ffd0c0', 's', .9, None, cp)

    with S.grup('musteri_teyze'):
        with S.layer(tf=tf, clip=klip):
            # --- hirka govde: yuvarlak, yumusak omuzlar
            tr = ('M -20,58 C -38,60 -58,64 -70,76 C -80,88 -82,104 -82,124 L -80,214 L 80,214 L 82,124 '
                  'C 82,104 80,88 70,76 C 58,64 38,60 20,58 Z')
            S.shape(tr, S.lin([(0, hr0), (1, hr1)], 0, 0, 1, 0), 1.5, 'm')
            cpt = S.clip(tr)
            S.fill('M 30,62 C 52,66 70,72 76,86 C 82,100 82,150 80,214 L 40,214 C 46,160 46,110 38,84 Z', hrg, 's', .35, None, cpt)
            S.fill('M -70,80 C -62,70 -50,66 -38,64 C -54,76 -62,96 -64,130 L -78,130 C -78,104 -76,90 -70,80 Z', '#ffe08a', 's', .5, None, cpt)
            S.kenar_isik(tr, RIM, -4, 1.5, .5)
            # bluz + hirka yakasi
            S.shape('M -20,58 C -10,74 -4,96 0,130 C 4,96 10,74 20,58 C 10,62 -10,62 -20,58 Z', '#7a5a8a', 1.2, 's')
            S.fill('M 0,62 C 8,62 14,60 20,58 C 10,74 4,96 0,130 Z', '#3a2a4a', 's', .3)
            for sx in (-1, 1):
                S.shape(f'M {sx * 20},58 C {sx * 12},76 {sx * 5},100 {sx * 1},132 L {sx * 12},132 C {sx * 16},104 {sx * 22},80 {sx * 30},62 Z', hr0, 1.2, 's')
            S.line('M -22,90 C -30,92 -34,98 -34,104 M 22,90 C 30,92 34,98 34,104', .9, hrg, .6)
            # orgu dokusu (dikey ince cizgiler)
            for px in (-62, -50, -38, 38, 50, 62):
                S.line(f'M {px},{100 if abs(px) > 40 else 116} C {px * 1.02},150 {px * 1.03},180 {px * 1.04},212', .8, hrg, .35)
            S.cut()
            # --- yazma: arka/kafa hacmi
            sc = curve([(0, -60), (34, -54), (54, -30), (58, 4), (54, 34), (40, 60), (0, 70), (-40, 60), (-54, 34), (-58, 4), (-54, -30), (-34, -54)], True)
            S.shape(sc, S.lin([(0, yz0), (1, yz1)], 0, 0, 1, 1), 1.5, 'm')
            cps = S.clip(sc)
            desen(cps, -56, 56, -58, 68, 34)
            S.fill('M 20,-58 C 46,-46 60,-14 56,24 C 52,48 40,62 20,70 L 70,70 L 70,-60 Z', '#7a5a70', 's', .28, None, cps)
            S.kenar_isik(sc, RIM, -4, 1, .6)
            # kivrimlar
            S.line('M -50,30 C -44,46 -34,56 -22,62 M 50,30 C 44,46 34,56 22,62 M -46,-30 C -40,-40 -30,-48 -18,-52', 1.0, '#a8907a', .7)
            S.cut()
            # --- yuz (yazmanin icinde)
            face = curve([(0, -38), (22, -36), (33, -20), (35, 0), (33, 16), (26, 32), (14, 44), (0, 48),
                          (-14, 44), (-26, 32), (-33, 16), (-35, 0), (-33, -20), (-22, -36)], True, .95)
            S.shape(face, S.rad([(0, '#fde2cc'), (.65, sk), (1, '#e8b092')], .42, .4, .7), 1.4, 'm')
            cpf = S.clip(face)
            S.fill('M 18,-36 C 32,-24 36,-2 32,16 C 28,30 18,42 2,48 L 40,48 L 40,-36 Z', skg, 's', .55, None, cpf)
            S.fill('M -40,-24 C -20,-30 20,-30 40,-24 L 40,-50 L -40,-50 Z', skd, 's', .4, None, cpf)
            yanak(S, -20, 22, 8.5, 5, '#f0766c', .42)
            yanak(S, 20, 22, 8.5, 5, '#f0766c', .36)
            # yas izleri: ince, az
            S.line('M -27,4 C -29,6 -30,9 -30,12 M 27,4 C 29,6 30,9 30,12', .8, skd, .55)
            S.line('M -12,30 C -16,34 -17,39 -15,43 M 12,30 C 16,34 17,39 15,43', .9, skd, .6)
            S.line('M -10,-14 C -4,-16 4,-16 10,-14', .7, skd, .45)
            S.cut()
            # gozler: yumusak, hafif kapakli, gulumseyen
            goz(S, -14, 6, 11.5, 6.6, '#5a4636', bak=.3, yan=-1, kapak=.35, kirpik=0, kalin=1.9)
            goz(S, 14, 6, 11.5, 6.6, '#5a4636', bak=-.2, yan=1, kapak=.35, kirpik=0, kalin=1.9)
            for sx in (-1, 1):   # gulme kirisigi
                S.line(f'M {sx * 21},{9} C {sx * 23},{11} {sx * 23},{13} {sx * 22},{15}', .8, skd, .65)
            kas(S, -14, -6, 13, -.8, '#b0a4a8', 2.2, yan=-1, kavis=2.0)
            kas(S, 14, -6, 13, -.8, '#b0a4a8', 2.2, yan=1, kavis=2.0)
            # gozluk: ince altin cerceve
            for sx in (-1, 1):
                gl = rrect(sx * 14 - 11, -2, 22, 17, 7.5)
                S.line(gl, 1.3, '#9a7a3a', 1)
                S.fill(f'M {sx * 14 - 8},1 L {sx * 14 - 3},1 L {sx * 14 - 9},12 L {sx * 14 - 11},10 Z', '#ffffff', 's', .45)
            S.line('M -3,4 C -1,2 1,2 3,4', 1.3, '#9a7a3a', 1)
            S.line('M -25,4 L -33,2 M 25,4 L 33,2', 1.2, '#9a7a3a', 1)
            burun(S, 0, 20, skd, 12, 1)
            # agiz: kapali, sicak gulumseme
            S.line('M -9,31 C -4,35 4,35 9,31', 1.6, '#9a4a46', 1)
            S.fill('M -6,33.5 C -2,36.5 2,36.5 6,33.5 C 3,37.5 -3,37.5 -6,33.5 Z', '#d07a72', 's', .8)
            S.line('M -10.5,29.8 l 1.8,1.6 M 10.5,29.8 l -1.8,1.6', .9, '#9a5a52', .7)
            S.cut()
            # --- yazmanin on kenari (yuzu cerceveler) + ceneden bagli dugum
            band = 'M -37,6 C -40,-30 -20,-44 0,-44 C 20,-44 40,-30 37,6 C 33,-18 18,-32 0,-32 C -18,-32 -33,-18 -37,6 Z'
            S.shape(band, S.lin([(0, yz0), (1, yz1)], 0, 0, 1, 1), 1.3, 's')
            cpb = S.clip(band)
            desen(cpb, -38, 38, -44, -20, 12, 2.6)
            S.fill('M -36,-6 C -32,-24 -18,-32 0,-32 C 18,-32 32,-24 36,-6 L 37,6 C 33,-18 18,-30 0,-30 C -18,-30 -33,-18 -37,6 Z', '#6a4a5a', 's', .25, None, cpb)
            S.line('M -33,20 C -30,40 -18,52 -6,58 M 33,20 C 30,40 18,52 6,58', 1.3, LINE, .9)
            S.fill('M -34,18 C -36,40 -24,56 -6,60 L -10,64 C -30,58 -42,42 -40,20 Z', yz1, 's', 1.0)
            S.fill('M 34,18 C 36,40 24,56 6,60 L 10,64 C 30,58 42,42 40,20 Z', yz1, 's', 1.0)
            # dugum + uclari
            S.shape('M -4,56 C -12,64 -20,76 -24,88 C -16,84 -10,78 -6,70 Z', yz0, 1.1, 's')
            S.shape('M 4,56 C 10,66 14,78 14,92 C 8,84 4,76 2,68 Z', yz1, 1.1, 's')
            S.shape(ell(0, 60, 8, 6.5), yz0, 1.2, 's')
            S.dots([(-14, 72, 1), (10, 78, 1), (-2, 58, 1), (3, 62, .8)], '#d8473c', 1.8, .9)
            S.cut()
            # --- eller: sill ustunde cantasini tutuyor (sadece ust kisim goruniyor)
            bag = rrect(-30, 86, 60, 40, 8)
            S.shape('M -18,88 C -18,68 18,68 18,88', 'none', 2.2, 's', c='#5a2a2a')
            S.shape(bag, S.lin([(0, '#a8463c'), (1, '#7a2a2e')], 0, 0, 1, 1), 1.4, 's')
            S.fill('M -26,90 L 26,90 L 26,96 L -26,96 Z', '#ffffff', 's', .12, None, S.clip(bag))
            S.shape(rrect(-5, 90, 10, 7, 2), '#e8c060', 1.0, 's')
            for sx in (-1, 1):
                # onkol: alt koseden cantaya dogru capraz
                slv = tube([(sx * 74, 140), (sx * 56, 118), (sx * 40, 104)], 30, 24, cap0=False)
                S.shape(slv, S.lin([(0, hr0), (1, hr1)], 0, 0, 1, 1), 1.3, 's')
                S.fill(tube([(sx * 70, 146), (sx * 52, 122), (sx * 38, 112)], 10, 7, cap0=False), hrg, 's', .3, None, S.clip(slv))
                S.shape(tube([(sx * 44, 108), (sx * 40, 103)], 22, 20), '#e8b450', 1.1, 's')     # hirka mansetti
                S.line(f'M {sx * 36},{98} L {sx * 44},{112} M {sx * 40},{96} L {sx * 48},{110}', .7, hrg, .6)
                # el: cantanin ust kosesini kavriyor (parmaklar one kivrik)
                hd = (f'M {sx * 40},94 C {sx * 34},88 {sx * 24},88 {sx * 18},92 C {sx * 13},96 {sx * 13},104 {sx * 18},108 '
                      f'C {sx * 24},110 {sx * 34},110 {sx * 40},106 Z')
                S.shape(hd, sk, 1.3, 's')
                S.fill(f'M {sx * 14},100 C {sx * 15},106 {sx * 22},109 {sx * 32},109 L {sx * 40},106 L {sx * 40},104 C {sx * 30},106 {sx * 20},105 {sx * 14},100 Z', skd, 's', .5)
                S.line(f'M {sx * 19},96 C {sx * 22},99 {sx * 26},100 {sx * 31},100 M {sx * 18},102 C {sx * 22},104 {sx * 27},105 {sx * 32},105', .8, skd, .85)
                S.fill(ell(sx * 26, 93, 4, 1.6), '#ffffff', 's', .35)
            # yuzuk
            S.shape(ell(-30, 101, 2.2, 1.6), '#e8c060', .8, 's')


# ------------------------------------------------------------------------------------------------- MEMUR: takim elbise, saatine bakiyor
def memur(S, x, y, s=1.15, klip=None):
    sk, skg, skd = '#f2c6a0', '#dca284', '#be7c62'
    c0, c1, cg = '#8c96c4', '#5c6496', '#2a3060'
    tf = f'translate({x},{y}) scale({s})'
    with S.grup('musteri_memur'):
        with S.layer(tf=tf, clip=klip):
            neck = 'M -12,30 C -12,44 -13,54 -15,62 L 15,62 C 13,54 12,44 12,30 Z'
            S.shape(neck, sk, 1.3, 's')
            S.fill('M -13,30 L 13,30 L 13,52 C 4,46 -4,46 -13,50 Z', skd, 's', .55, None, S.clip(neck))
            S.cut()
            # --- ceket: daha keskin, dik omuz (vatka)
            tr = ('M -16,56 C -34,60 -56,62 -68,70 C -78,78 -80,96 -79,120 L -78,214 L 78,214 L 79,120 '
                  'C 80,96 78,78 68,70 C 56,62 34,60 16,56 Z')
            S.shape(tr, S.lin([(0, c0), (1, c1)], 0, 0, 1, 0), 1.5, 'm')
            cpt = S.clip(tr)
            S.fill('M 26,62 C 50,64 68,68 74,82 C 80,98 79,150 78,214 L 36,214 C 42,160 44,110 34,84 Z', cg, 's', .35, None, cpt)
            S.fill('M -68,74 C -58,66 -46,64 -34,62 C -52,74 -60,96 -62,130 L -76,130 C -76,104 -74,86 -68,74 Z', '#c8d2ff', 's', .45, None, cpt)
            S.kenar_isik(tr, RIM, -4, 1.5, .55)
            # gomlek + kravat
            S.shape('M -16,56 C -10,80 -6,110 0,150 C 6,110 10,80 16,56 C 8,60 -8,60 -16,56 Z', '#f8f6fa', 1.2, 's')
            S.fill('M 0,60 C 8,60 12,58 16,56 C 10,80 6,110 0,150 Z', '#a8a8c8', 's', .35)
            S.shape('M -1,59 L -17,56 L -12,74 Z', '#ffffff', 1.1, 's')
            S.shape('M 1,59 L 17,56 L 12,74 Z', '#e8e8f2', 1.1, 's')
            S.shape('M -5,62 L 5,62 L 4,71 L -4,71 Z', '#c8383a', 1.0, 's')
            S.shape('M -4,71 L 4,71 L 8,128 L 0,138 L -8,128 Z', S.lin([(0, '#d8453a'), (1, '#a82c30')], 0, 0, 1, 0), 1.2, 's')
            S.line('M -6,84 L 6,94 M -7,100 L 7,110 M -8,116 L 8,126', 1.6, '#f08a7a', .5)
            # yakalar (klapa)
            for sx in (-1, 1):
                lap = f'M {sx * 16},56 C {sx * 14},74 {sx * 10},96 {sx * 2},150 L {sx * 14},150 C {sx * 18},120 {sx * 22},100 {sx * 26},90 L {sx * 18},82 L {sx * 30},74 C {sx * 28},66 {sx * 24},60 {sx * 16},56 Z'
                S.shape(lap, c0 if sx < 0 else c1, 1.2, 's')
            S.shape('M -50,104 L -32,104 L -32,108 L -50,108 Z', '#f8f6fa', .9, 's')   # cep mendili
            S.cut()
            # --- sol kol: onkol gogus hizasinda yatay, saat bize donuk
            arm = ('M -64,72 C -78,80 -82,96 -78,112 C -74,124 -60,126 -40,122 C -24,118 -6,112 6,106 '
                   'L 4,84 C -10,88 -26,94 -42,98 C -46,88 -52,78 -64,72 Z')
            S.shape(arm, S.lin([(0, c0), (1, c1)], 0, 0, 0, 1), 1.4, 's')
            cpa = S.clip(arm)
            S.fill('M -78,110 C -70,122 -50,124 -30,120 C -14,116 -2,110 6,106 L 6,130 L -80,130 Z', cg, 's', .4, None, cpa)
            S.fill('M -70,82 C -66,78 -60,76 -56,78 C -62,86 -66,96 -68,106 L -74,104 Z', '#c8d2ff', 's', .5, None, cpa)
            S.line('M -46,100 C -40,106 -36,110 -34,116 M -28,98 C -24,104 -22,108 -22,114', 1.0, cg, .6)
            S.cut()
            # gomlek mansetti + saat
            S.shape('M 2,84 L 14,82 L 16,104 L 6,108 Z', '#f8f6fa', 1.1, 's')
            S.shape('M 14,84 C 22,80 30,82 36,86 L 38,100 C 30,104 22,106 16,104 Z', sk, 1.2, 's')       # bilek
            S.shape(rrect(17, 82, 9, 24, 2.5), '#3a2a2a', 1.0, 's')                                         # kayis
            S.shape(ell(21.5, 94, 9, 9.4), S.lin([(0, '#f4e2a0'), (1, '#c8a04a')], 0, 0, 1, 1), 1.3, 's')
            S.shape(ell(21.5, 94, 6.6, 7), '#fbf8f0', .9, 's')
            S.line('M 21.5,94 L 21.5,89 M 21.5,94 L 25,96', 1.1, LINE, 1)
            S.fill('M 16,90 C 18,87 21,86 24,87 C 21,88 19,89 17,92 Z', '#ffffff', 's', .9)
            # el: yumruk, parmaklar asagi kivrik
            hd = ('M 36,86 C 42,82 50,82 54,86 C 58,90 58,98 55,104 C 52,108 46,108 40,106 C 37,104 36,100 37,96 Z')
            S.shape(hd, S.lin([(0, sk), (1, skg)], 0, 0, 0, 1), 1.3, 's')
            S.line('M 44,84 C 46,90 46,98 44,106 M 50,84 C 52,90 52,98 50,106', .9, skd, .85)
            S.shape('M 38,88 C 42,86 48,88 50,92 C 46,92 42,92 38,94 Z', sk, 1.0, 's')                  # basparmak
            S.cut()
            # --- yuz
            kulak(S, -36, 6, -1, sk, skd)
            kulak(S, 36, 6, 1, sk, skd)
            face = curve([(0, -48), (25, -44), (36, -28), (38, -6), (36, 14), (30, 30), (18, 42), (0, 47),
                          (-18, 42), (-30, 30), (-36, 14), (-38, -6), (-36, -28), (-25, -44)], True, .9)
            S.shape(face, S.rad([(0, '#fbdcc0'), (.65, sk), (1, '#e0a888')], .42, .4, .7), 1.5, 'm')
            cpf = S.clip(face)
            S.fill('M 20,-40 C 34,-26 38,-6 35,12 C 32,28 20,40 4,47 L 40,47 L 40,-40 Z', skg, 's', .55, None, cpf)
            S.fill('M -40,-12 C -20,-24 20,-24 40,-12 L 40,-60 L -40,-60 Z', skd, 's', .35, None, cpf)
            S.kenar_isik(face, RIM, -3, 0, .45)
            yanak(S, -20, 20, 8, 4.2, '#e8786e', .26)
            S.line('M -14,40 C -6,44 6,44 14,40', .9, skd, .4)   # cene alti (traş golgesi)
            S.cut()
            # gozler: asagi, saate bakiyor; kaslar catik
            goz(S, -15, 6, 13, 7.0, '#3a3a50', bak=-1.4, bak_y=1.6, yan=-1, kapak=.4, kirpik=.5, kalin=2.1)
            goz(S, 15, 6, 13, 7.0, '#3a3a50', bak=-2.0, bak_y=1.6, yan=1, kapak=.4, kirpik=.5, kalin=2.1)
            kas(S, -15, -7, 16, 3.6, '#2c2028', 3.2, yan=-1, kavis=1.2)
            kas(S, 15, -7, 16, 3.6, '#2c2028', 3.2, yan=1, kavis=1.2)
            S.line('M -3,-4 C -2,-1 -2,1 -3,3 M 3,-4 C 2,-1 2,1 3,3', .8, skd, .7)    # kas catma cizgisi
            for sx in (-1, 1):
                gl = rrect(sx * 15 - 12, -2, 24, 16, 4)
                S.line(gl, 1.7, '#2a2030', 1)
                S.fill(f'M {sx * 15 - 9},1 L {sx * 15 - 4},1 L {sx * 15 - 10},11 L {sx * 15 - 11},9 Z', '#ffffff', 's', .4)
            S.line('M -3,4 C -1,2 1,2 3,4', 1.5, '#2a2030', 1)
            S.line('M -27,4 L -35,2 M 27,4 L 35,2', 1.5, '#2a2030', 1)
            burun(S, 0, 20, skd, 12, 1)
            # agiz: sikkin, yan cekik
            S.line('M -8,32 C -4,30 2,30 8,33', 1.6, '#8a3e3e', 1)
            S.line('M -4,35.5 C -1,36.5 2,36.5 4,35.5', .8, skd, .6)
            S.cut()
            # --- sac: duzgun, yandan ayrik, kisa
            hr = ('M -38,8 C -42,-20 -36,-44 -14,-54 C 4,-60 26,-56 38,-42 C 46,-30 44,-10 40,6 '
                  'C 38,-6 36,-16 30,-24 C 22,-28 10,-30 -2,-28 C -6,-34 -10,-38 -14,-40 '
                  'C -18,-30 -26,-22 -32,-16 C -34,-8 -36,0 -38,8 Z')
            S.shape(hr, S.lin([(0, '#4a3a46'), (1, '#1e161e')], 0, 0, 1, 1), 1.4, 's')
            cph = S.clip(hr)
            S.fill('M -30,-40 C -14,-54 10,-56 28,-46 C 14,-46 -2,-44 -18,-34 Z', '#8a7a8e', 's', .7, None, cph)
            S.fill('M 22,-54 C 40,-42 46,-20 40,6 L 30,-24 C 32,-36 28,-46 18,-52 Z', '#0a060a', 's', .55, None, cph)
            S.line('M -14,-40 C -6,-48 6,-52 18,-52 M -8,-34 C 4,-42 16,-44 28,-40', .9, '#0a060a', .6, clip=cph)
            S.kenar_isik(hr, RIM, -3, 1, .6)
            # ter damlasi
            for dx, dy, r in ((46, -22, 4.2), (52, -4, 3.2)):
                S.shape(f'M {dx},{dy - r * 1.7} C {dx + r * 1.2},{dy - r * .2} {dx + r},{dy + r} {dx},{dy + r} C {dx - r},{dy + r} {dx - r * 1.2},{dy - r * .2} {dx},{dy - r * 1.7} Z', '#d6f0ff', 1.0, 's')
                S.fill(ell(dx - r * .35, dy - r * .1, r * .25, r * .4), '#ffffff', 's', .9)


# ------------------------------------------------------------------------------------------------- BABA: fesli, beyaz biyikli, bicak bir elde, durum oburunde
def baba(S, x, y, s=.86):
    sk, skg, skd = '#f4c09a', '#e0a07c', '#c07a5a'
    v0, v1, vg = '#d2463a', '#9a2628', '#5a1428'
    sh0, sh1 = '#fffaf0', '#e4d8c0'
    tf = f'translate({x},{y}) scale({s})'
    with S.grup('baba'):
        with S.layer(tf=tf):
            # --- bicak (yumrugun ustunde): kemik sap + uzun genis bicak
            blade = 'M -134,-176 L -114,-176 C -112,-210 -112,-250 -116,-282 C -124,-276 -132,-262 -136,-244 Z'
            S.shape(blade, S.lin([(0, '#f6f8ff'), (.55, '#c0c8dc'), (1, '#7c84a2')], 0, 0, 1, 0), 1.3, 's')
            S.line('M -129,-182 C -129,-210 -128,-240 -124,-266', 1.6, '#ffffff', .9)
            S.line('M -134,-180 L -114,-180', 1.0, '#6a7090', .8)
            S.shape(rrect(-132, -176, 16, 30, 4), S.lin([(0, '#8a5a40'), (1, '#5a3424')], 0, 0, 1, 0), 1.3, 's')
            S.dots([(-124, -168, 1), (-124, -156, 1)], '#e8d8b0', 1.8, 1)
            S.cut()
            # --- boyun
            S.shape('M -20,-150 C -20,-134 -22,-124 -26,-116 L 26,-116 C 22,-124 20,-134 20,-150 Z', sk, 1.3, 's')
            S.fill('M -22,-150 L 22,-150 L 22,-128 C 8,-134 -8,-134 -22,-130 Z', skd, 's', .5)
            S.cut()
            # --- govde: genis omuz, hafif gobek; gomlek + yelek
            body = ('M -26,-124 C -50,-120 -76,-116 -90,-102 C -100,-90 -102,-70 -100,-40 C -100,-10 -98,20 -94,44 '
                    'L 94,44 C 98,20 100,-10 100,-40 C 102,-70 100,-90 90,-102 C 76,-116 50,-120 26,-124 Z')
            S.shape(body, S.lin([(0, sh0), (1, sh1)], 0, 0, 1, 0), 1.6, 'm')
            cpb = S.clip(body)
            for sx in (-1, 1):
                vest = (f'M {sx * 30},-122 C {sx * 56},-118 {sx * 78},-112 {sx * 90},-100 C {sx * 100},-88 {sx * 102},-66 {sx * 100},-40 '
                        f'C {sx * 100},-10 {sx * 98},20 {sx * 94},44 L {sx * 8},44 C {sx * 10},10 {sx * 14},-30 {sx * 16},-70 C {sx * 18},-96 {sx * 22},-112 {sx * 30},-122 Z')
                S.shape(vest, S.lin([(0, v0), (1, v1)], 0, 0, 1, 0), 1.5, 'm')
                # kenar sim seridi
                S.line(f'M {sx * 30},-120 C {sx * 22},-110 {sx * 18},-96 {sx * 16},-70 C {sx * 14},-30 {sx * 10},10 {sx * 8},42', 3.2, '#f0c860', .95)
                S.line(f'M {sx * 40},-60 C {sx * 46},-40 {sx * 46},-20 {sx * 42},0', 2.2, '#f0c860', .6)   # cep isleme
            S.fill('M 30,-118 C 60,-112 86,-104 94,-84 C 102,-60 100,0 94,44 L 54,44 C 64,0 62,-60 50,-96 Z', vg, 's', .35, None, cpb)
            S.fill('M -90,-96 C -80,-108 -64,-114 -50,-116 C -70,-100 -80,-70 -82,-20 L -96,-20 C -98,-60 -96,-84 -90,-96 Z', '#ff9a86', 's', .4, None, cpb)
            for by in (-70, -40, -10):
                S.shape(ell(14, by, 3.4, 3.4), '#f0c860', .9, 's')
            # gomlek yakasi
            S.shape('M -2,-120 L -26,-126 L -30,-104 L -10,-108 Z', '#ffffff', 1.1, 's')
            S.shape('M 2,-120 L 26,-126 L 30,-104 L 10,-108 Z', '#efe8da', 1.1, 's')
            S.line('M 0,-118 L 2,-80', .9, '#a89a80', .6)
            S.cut()
            # --- bicakli kol (sol): ust kol disari, dirsek kivrik, onkol yukari
            up = 'M -66,-116 C -94,-112 -124,-102 -148,-88 L -104,-70 C -98,-78 -90,-86 -78,-92 Z'
            S.shape(up, S.lin([(0, sh0), (1, sh1)], 0, 0, 1, 1), 1.4, 's')
            S.fill('M -148,-88 L -104,-70 C -98,-78 -90,-86 -78,-92 L -80,-80 L -110,-66 Z', '#b8a888', 's', .5, None, S.clip(up))
            S.line('M -106,-96 C -110,-88 -114,-80 -114,-72 M -120,-90 C -124,-84 -126,-78 -126,-72', 1.0, '#b8a888', .7)
            fa = 'M -142,-76 C -146,-96 -144,-116 -140,-132 L -108,-132 C -106,-116 -106,-96 -108,-70 C -118,-62 -134,-64 -142,-76 Z'
            S.shape(fa, S.lin([(0, sk), (1, skg)], 0, 0, 1, 0), 1.4, 's')
            S.fill('M -118,-132 L -108,-132 C -106,-116 -106,-96 -108,-70 L -118,-68 C -116,-90 -116,-112 -118,-132 Z', skd, 's', .4, None, S.clip(fa))
            S.line('M -136,-110 l 3,-3 M -132,-100 l 3,-3 M -128,-118 l 3,-3', .9, skd, .6)   # kol killari
            # kivrik kol (dirsekte katlanmis gomlek)
            S.shape('M -148,-88 C -136,-83 -116,-83 -104,-88 L -102,-70 C -116,-64 -136,-64 -149,-70 Z', '#f2ead8', 1.3, 's')
            S.line('M -148,-79 C -136,-75 -116,-75 -103,-79', .9, '#b8a888', .8)
            # yumruk: sapi kavrar
            fist = 'M -144,-134 C -148,-146 -144,-158 -134,-160 L -114,-160 C -104,-158 -100,-146 -104,-134 C -110,-128 -138,-128 -144,-134 Z'
            S.shape(fist, sk, 1.3, 's')
            S.line('M -140,-150 C -132,-148 -122,-148 -110,-150 M -142,-142 C -132,-140 -120,-140 -108,-142', .9, skd, .85)
            S.shape('M -148,-150 C -150,-160 -144,-168 -136,-166 C -132,-160 -132,-154 -136,-148 Z', sk, 1.1, 's')   # basparmak
            S.fill('M -110,-158 C -104,-152 -102,-142 -104,-134 L -110,-132 Z', skd, 's', .45)
            S.cut()
            # --- durum kolu (sag): ust kol asagi, onkol one-yukari
            up2 = ('M 70,-114 C 92,-112 110,-100 118,-82 C 124,-68 122,-54 112,-50 C 102,-48 94,-56 90,-66 C 86,-78 82,-90 78,-96 Z')
            S.shape(up2, S.lin([(0, sh0), (1, sh1)], 0, 0, 1, 1), 1.4, 's')
            S.fill('M 104,-104 C 116,-94 124,-76 122,-58 L 112,-50 C 116,-70 112,-90 100,-100 Z', '#c8b898', 's', .5)
            fa2 = 'M 100,-70 C 114,-82 130,-96 142,-110 L 160,-94 C 148,-78 132,-62 118,-50 C 108,-46 98,-56 100,-70 Z'
            S.shape(fa2, S.lin([(0, sk), (1, skg)], 0, 0, 0, 1), 1.4, 's')
            S.fill('M 118,-50 C 132,-62 148,-78 160,-94 L 154,-100 C 142,-84 128,-70 112,-58 Z', skd, 's', .45, None, S.clip(fa2))
            S.shape('M 96,-62 C 92,-74 112,-84 120,-74 C 126,-64 106,-50 96,-62 Z', '#f2ead8', 1.3, 's')   # kivrik kol
            # el: avuc yukari, durumu tasiyor (parmaklar durumun onunde, sahne1 durumu sonra cizer)
            hd = 'M 138,-112 C 146,-122 160,-124 168,-118 C 174,-112 172,-102 166,-96 C 158,-90 146,-90 140,-96 Z'
            S.shape(hd, sk, 1.3, 's')
            S.line('M 150,-118 C 154,-112 156,-104 154,-96 M 158,-120 C 162,-114 164,-106 162,-98', .9, skd, .85)
            S.cut()
            # --- kulaklar + beyaz favoriler
            for sx in (-1, 1):
                kulak(S, sx * 48, -186, sx, sk, skd, 20)
                S.shape(f'M {sx * 42},-216 C {sx * 54},-210 {sx * 58},-196 {sx * 56},-180 C {sx * 54},-172 {sx * 50},-170 {sx * 46},-174 '
                        f'C {sx * 48},-186 {sx * 46},-200 {sx * 40},-206 Z', '#f6f3ee', 1.1, 's')
                S.line(f'M {sx * 50},-206 C {sx * 53},-198 {sx * 53},-188 {sx * 50},-180', .8, '#a8a2b0', .8)
            S.cut()
            # --- yuz: genis, yuvarlak cene
            face = curve([(0, -232), (28, -228), (44, -212), (48, -188), (46, -164), (38, -144), (22, -130), (0, -125),
                          (-22, -130), (-38, -144), (-46, -164), (-48, -188), (-44, -212), (-28, -228)], True, .95)
            S.shape(face, S.rad([(0, '#fcd8b8'), (.65, sk), (1, '#e6a882')], .42, .38, .7), 1.6, 'm')
            cpf = S.clip(face)
            S.fill('M 28,-226 C 44,-210 50,-186 46,-160 C 42,-142 28,-128 6,-124 L 50,-124 L 50,-226 Z', skg, 's', .55, None, cpf)
            S.kenar_isik(face, '#ffd8a0', -3, 0, .4)
            yanak(S, -28, -160, 12, 7, '#f0786a', .45)
            yanak(S, 28, -160, 12, 7, '#f0786a', .38)
            S.line('M -14,-214 C -6,-216 6,-216 14,-214 M -10,-208 C -4,-209 4,-209 10,-208', .8, skd, .45)   # alin cizgileri
            S.cut()
            # gozler: gulmekten kisik ama canli (kucuk iris parlak)
            goz(S, -19, -184, 15, 7.8, '#5a3a2a', bak=.6, yan=-1, kapak=.6, kirpik=0, kalin=2.6)
            goz(S, 19, -184, 15, 7.8, '#5a3a2a', bak=-.4, yan=1, kapak=.6, kirpik=0, kalin=2.6)
            for sx in (-1, 1):
                S.line(f'M {sx * 10},{-177} C {sx * 16},{-173} {sx * 24},{-173} {sx * 29},{-177}', 1.2, skd, .8)   # alt kapak gulme kabarigi
                S.line(f'M {sx * 30},{-188} l {sx * 6},-3 M {sx * 31},{-183} l {sx * 7},0 M {sx * 30},{-178} l {sx * 6},3', .9, skd, .8)   # kaz ayagi
            # kaslar: gur, beyaz
            for sx in (-1, 1):
                br = (f'M {sx * 8},-196 C {sx * 14},-206 {sx * 26},-208 {sx * 34},-202 C {sx * 38},-200 {sx * 40},-196 {sx * 38},-194 '
                      f'C {sx * 30},-198 {sx * 20},-198 {sx * 8},-192 Z')
                S.shape(br, '#f4f0ea', 1.1, 's')
                S.line(f'M {sx * 16},{-200} l {sx * 4},-3 M {sx * 24},{-202} l {sx * 4},-2', .8, '#9a96a6', .8)
            # burun: yuvarlak, kirmizimsi
            nose = 'M -4,-190 C -8,-180 -16,-170 -12,-162 C -8,-156 8,-156 12,-162 C 16,-170 8,-180 4,-190 Z'
            S.shape(nose, S.rad([(0, '#fbbf9e'), (1, '#e08a70')], .4, .35, .7), 1.3, 's')
            S.fill('M 4,-186 C 10,-176 14,-168 12,-162 C 10,-159 6,-158 4,-158 C 8,-166 8,-176 4,-186 Z', skd, 's', .5, None, S.clip(nose))
            S.fill(ell(-5, -168, 3.6, 2.4), '#fff4e8', 's', .8)
            # agiz: acik kahkaha (biyigin altinda)
            mo = 'M -16,-146 C -8,-148 8,-148 16,-146 C 12,-132 -12,-132 -16,-146 Z'
            S.shape(mo, '#8a2a30', 1.2, 's')
            S.fill(ell(0, -136, 8, 4), '#e8888a', 's', 1.0, None, S.clip(mo))
            S.line('M -40,-158 C -44,-148 -42,-138 -36,-132 M 40,-158 C 44,-148 42,-138 36,-132', 1.0, skd, .7)   # gulme cizgisi
            S.cut()
            # biyik: kalin, uclari kivrik; tutamlar
            mus = ('M 0,-160 C -10,-166 -24,-166 -36,-160 C -46,-156 -56,-156 -64,-164 C -68,-168 -72,-164 -70,-158 '
                   'C -66,-148 -54,-142 -40,-144 C -26,-146 -12,-150 0,-152 C 12,-150 26,-146 40,-144 C 54,-142 66,-148 70,-158 '
                   'C 72,-164 68,-168 64,-164 C 56,-156 46,-156 36,-160 C 24,-166 10,-166 0,-160 Z')
            S.shape(mus, S.lin([(0, '#fffefa'), (.6, '#efecf0'), (1, '#c4c0d0')], 0, 0, 0, 1), 1.5, 's')
            S.fill('M -70,-154 C -50,-146 -20,-148 0,-152 C 20,-148 50,-146 70,-154 L 70,-140 L -70,-140 Z', '#8a7a9a', 's', .3, None, S.clip(mus))
            S.line('M -8,-158 C -20,-160 -32,-156 -44,-152 M 8,-158 C 20,-160 32,-156 44,-152 M -14,-154 C -26,-154 -38,-150 -50,-148 M 14,-154 C 26,-154 38,-150 50,-148',
                   .8, '#9a96a8', .8)
            S.fill('M -30,-162 C -22,-164 -14,-164 -6,-161 C -14,-160 -22,-160 -30,-158 Z', '#ffffff', 's', .9)
            # cene alti sakal golgesi
            S.line('M -20,-130 C -8,-126 8,-126 20,-130', 1.0, skd, .5)
            S.cut()
            # --- fes: hafif yana yatik, puskullu
            fez = 'M -40,-220 C -38,-244 -34,-264 -28,-280 C -14,-286 12,-286 26,-280 C 34,-264 38,-244 40,-222 C 20,-214 -20,-214 -40,-220 Z'
            S.shape(fez, S.lin([(0, '#e04a3c'), (1, '#9a2428')], 0, 0, 1, 0), 1.6, 'm')
            cpz = S.clip(fez)
            S.fill('M 10,-286 C 26,-282 34,-264 38,-244 L 40,-214 L 18,-214 C 22,-240 20,-264 10,-286 Z', vg, 's', .45, None, cpz)
            S.fill('M -26,-276 C -30,-258 -32,-240 -32,-226 L -24,-226 C -24,-242 -22,-260 -18,-278 Z', '#ff9a86', 's', .55, None, cpz)
            S.fill('M -42,-232 C -20,-226 20,-226 42,-234 L 42,-214 L -42,-214 Z', '#7a1a22', 's', .55, None, cpz)
            S.line('M -40,-232 C -20,-226 20,-226 40,-234', 1.1, LINE, .7)
            S.kenar_isik(fez, RIM, -3, 1, .5)
            # puskul: tepeden sag yana
            S.line('M 0,-284 C 14,-292 28,-288 32,-272', 1.8, '#2a2030', 1)
            tas = 'M 30,-274 C 36,-270 38,-254 36,-240 L 26,-240 C 25,-254 26,-268 30,-274 Z'
            S.shape(tas, '#2a2030', 1.0, 's')
            S.line('M 28,-262 L 28,-242 M 32,-264 L 32,-242', .7, '#6a5a7a', .8)
