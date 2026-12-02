# -*- coding: utf-8 -*-
"""Sirtlari donuk musteriler (yuz yok: boyu bosu ve durusu anlatir). Yerel koordinat: ayak tabani (0,0), boy ~300."""
from cz import *

DERI = '#f2c6a2'


def _layer(S, x, y, s, fx=False, ws=1.8):
    return S.layer(box=(-150, -380, 300, 400), tf=f'translate({x},{y}) scale({-s if fx else s},{s})', ws=ws)


def ayakkabi(S, sx, renk='#4a2c38', ters=1):
    sh = curve([(sx - 14 * ters, -1), (sx - 13 * ters, -13), (sx + 3 * ters, -16), (sx + 15 * ters, -8), (sx + 15 * ters, 0)], True)
    S.shape(sh, renk, 1.3, 's')
    S.light(f'M {sx - 9 * ters},-12 L {sx + 6 * ters},-13', '#ffffff', None, .35, 's')


# ------------------------------------------------------------------------------------------------- okullu kiz
def okullu(S, x, y, s=1.0, fx=False):
    with _layer(S, x, y, s, fx):
        for sx in (-17, 17): ayakkabi(S, sx, '#45283a')
        for sx in (-17, 17):
            S.shape(tube([(sx, -12), (sx, -48)], 14, 12), '#f8f2e8', 1.2, 's')
            S.line(f'M {sx - 7},-42 L {sx + 7},-42 M {sx - 7},-38 L {sx + 7},-38', .9, '#c8453a', .75)
            S.shape(tube([(sx, -46), (sx, -92)], 12, 12, cap0=False), DERI, 1.2, 's')
        S.cut()
        # etek (pili, ekose)
        sk = 'M -35,-142 L 35,-142 L 49,-90 Q 37,-82 25,-90 Q 13,-82 0,-90 Q -13,-82 -25,-90 Q -37,-82 -49,-90 Z'
        S.shape(sk, S.lin([(0, '#3c5290'), (1, '#27386e')], 0, 0, 1, 0), 1.5, 's')
        cp = S.clip(sk)
        for yy in (-126, -108): S.line(f'M -50,{yy} L 50,{yy}', 1.6, '#d85a4a', .7, clip=cp)
        for i in range(1, 7): S.line(f'M {-35 + i * 11.7:.1f},-142 L {-49 + i * 16.3:.1f},-88', .8, '#101a3a', .55, clip=cp)
        S.shade('M 8,-142 L 35,-142 L 49,-90 L 22,-90 Z', '#10183a', sk, .3, 's')
        S.cut()
        # govde (kirmizi hirka)
        tr = curve([(-38, -140), (-44, -172), (-42, -204), (-30, -220), (0, -226), (30, -220), (42, -204), (44, -172), (38, -140)], True)
        S.shape(tr, S.lin([(0, '#d9503f'), (1, '#a8302e')], 0, 0, 1, 0), 1.5, 'm')
        S.line('M 0,-224 L 0,-142', .8, '#5a1a2a', .35)
        # sol kol (yanda sarkik)
        S.shape(tube([(-40, -206), (-54, -176), (-56, -146)], 18, 15), '#d9503f', 1.4, 's')
        S.shape(ell(-56, -138, 9, 10), DERI, 1.2, 's')
        S.cut()
        # sirt cantasi
        bp = rrect(-35, -218, 70, 98, 14)
        S.shape(bp, S.lin([(0, '#f7c64a'), (1, '#d59426')], 0, 0, 1, 1), 1.6, 'm', pen=True)
        S.shape(rrect(-26, -146, 52, 32, 8), '#e9a533', 1.3, 's')
        S.line('M -26,-132 L 26,-132 M 0,-146 L 0,-132', .9, '#8a5a1a', .7)
        S.shape(rrect(-5, -236, 10, 22, 5), '#d59426', 1.2, 's')
        S.shade('M 8,-218 L 35,-218 L 35,-120 L 8,-120 Z', '#6a3a1a', bp, .22, 's')
        S.light(rrect(-30, -212, 8, 50, 4), '#fff4c0', bp, .5)
        # anahtarlik
        S.line('M 28,-120 q 6,12 2,22', 1.0)
        S.shape(ell(30, -92, 6, 6), '#8a4a2a', 1.0, 's')
        S.shape(ell(26, -97, 2.6, 2.6), '#8a4a2a', .8, 's')
        S.shape(ell(34, -97, 2.6, 2.6), '#8a4a2a', .8, 's')
        # omuz askilari
        S.line('M -22,-216 C -28,-190 -26,-160 -20,-136 M 22,-216 C 28,-190 26,-160 20,-136', 3.0, '#6a3a1a', .85)
        S.cut()
        # sag kol (yukari: uzaktaki doneri gosteriyor)
        S.shape(tube([(42, -206), (64, -186), (76, -224)], 18, 15), '#d9503f', 1.4, 's')
        S.shape(ell(78, -234, 9, 10), DERI, 1.2, 's')
        S.shape(tube([(80, -240), (84, -256)], 5, 4), DERI, 1.0, 's')
        S.cut()
        # kafa: sac (arkadan), kulak, kirmizi tokalar, atkuyruk
        for sx in (-1, 1):
            S.shape(tube([(sx * 26, -246), (sx * 38, -222), (sx * 40, -190)], 17, 11), '#4b2d2a', 1.3, 's')
            S.shape(ell(sx * 26, -244, 6, 6), '#d9503f', 1.0, 's')
        head = ell(0, -254, 36, 38)
        S.shape(head, S.lin([(0, '#6a4036'), (.6, '#4b2d2a'), (1, '#3a2024')], 0, 0, 1, 1), 1.6, 'm', pen=True)
        S.shape(ell(34, -250, 6.5, 10), DERI, 1.1, 's')
        S.line('M 34,-254 q 2,4 0,8', .8, INK, .6)
        S.shape(rrect(-9, -222, 18, 12, 5), DERI, 1.0, 's')
        S.light('M -26,-280 C -10,-290 14,-288 24,-276 C 8,-282 -10,-280 -24,-268 Z', '#9a6a58', head, .6)
        S.line('M -22,-262 Q -6,-246 -14,-224 M -4,-272 Q 8,-250 2,-226 M 12,-270 Q 20,-250 14,-228', .9, '#1a0a14', .55, clip=S.clip(head))


# ------------------------------------------------------------------------------------------------- yasli teyze
def teyze(S, x, y, s=1.0, fx=False):
    with _layer(S, x, y, s, fx):
        for sx in (-14, 14): ayakkabi(S, sx, '#3a2a30')
        for sx in (-14, 14):
            S.shape(tube([(sx, -10), (sx, -66)], 15, 13), '#d9bc9e', 1.2, 's')
        S.cut()
        # etek ucu
        S.shape(poly([(-57, -74), (57, -74), (55, -56), (-55, -56)]), '#6e3d62', 1.3, 's')
        S.cut()
        # uzun palto: omuz egimli, kalcada genisleyen
        coat = curve([(-40, -198), (-50, -170), (-53, -130), (-58, -92), (-62, -62), (0, -55), (62, -62), (58, -92), (53, -130), (50, -170), (40, -198), (20, -208), (-20, -208)], True, .8)
        S.shape(coat, S.lin([(0, '#e8b64e'), (1, '#b8802c')], 0, 0, 1, 0), 1.6, 'm', pen=True)
        S.shade('M 14,-208 L 40,-198 L 50,-170 L 53,-130 L 58,-92 L 62,-62 L 20,-60 Z', '#5a2a3a', coat, .26, 's')
        S.line('M 0,-210 C 3,-160 -3,-110 0,-58', 1.1, '#6a3a1a', .7)
        S.line('M -30,-168 q 8,22 2,54 M 28,-150 q -8,18 -2,44 M -44,-100 q 6,14 0,34', .9, '#6a3a1a', .45)
        S.hatch('M -62,-92 L 62,-92 L 62,-56 L -62,-56 Z', 62, 4.6, .8, .45, clip_d=coat)
        S.dots([(-12, -170, 1), (-12, -138, 1), (-12, -106, 1)], '#6a3a1a', 3.2, .9)
        S.cut()
        # kollar
        S.shape(tube([(-42, -190), (-62, -150), (-54, -112)], 19, 16), '#e8b64e', 1.4, 's')
        S.shape(ell(-54, -103, 9, 10), DERI, 1.2, 's')
        S.shape(tube([(44, -190), (66, -152), (74, -112)], 19, 16), '#e8b64e', 1.4, 's')
        S.shape(ell(74, -103, 9, 10), DERI, 1.2, 's')
        S.cut()
        # file torba: ekmek, portakal
        S.line('M 74,-96 L 64,-70 M 74,-96 L 88,-70', 1.0, INK, .8)
        bag = curve([(58, -72), (54, -48), (68, -30), (88, -30), (100, -48), (96, -72)], True)
        S.shape(bag, '#d9c8a0', 1.2, 's', op=.45)
        for ox, oy in ((66, -48), (84, -44), (74, -36), (92, -56)):
            S.shape(ell(ox, oy, 9, 9), '#f08a2a', 1.0, 's')
            S.light(f'M {ox - 4},{oy - 3} q 3,-3 6,-1', '#ffe0a0', None, .8, 's')
        S.shape(tube([(82, -66), (94, -96), (102, -126)], 13, 12), '#d8a05a', 1.3, 's')
        S.line('M 86,-78 l 8,-3 M 92,-92 l 8,-3 M 98,-108 l 6,-2', .9, '#8a5a2a', .8)
        S.line('M 58,-72 L 96,-72 M 55,-60 L 99,-60 M 57,-48 L 97,-48 M 64,-72 L 60,-36 M 76,-72 L 76,-30 M 88,-72 L 92,-32', .6, INK, .5, clip=S.clip(bag))
        S.cut()
        # basortusu: omuzlara dokulen arka kuyruk + bas
        tail = curve([(-32, -214), (-38, -192), (-22, -168), (0, -160), (22, -168), (38, -192), (32, -214), (14, -206), (-14, -206)], True)
        S.shape(tail, '#f0e0c2', 1.4, 's')
        S.fill(tail, '#c8453a', 's', .0)
        ctail = S.clip(tail)
        R = Rnd(12)
        for i in range(16):
            S.fill(ell(R.a(-32, 32), R.a(-214, -162), 3.0, 2.1), '#c8453a' if i % 3 else '#4f8a56', 's', .85, None, ctail)
        S.line('M -26,-196 Q 0,-180 26,-196', .9, '#8a6a4a', .5, clip=ctail)
        for sx in (-1, 1):
            S.shape(tube([(sx * 27, -212), (sx * 31, -203), (sx * 26, -197)], 7, 5), '#c8c0cc', .8, 's')
        S.cut()
        hd = ell(0, -238, 34, 35)
        S.shape(hd, S.lin([(0, '#f7ead0'), (1, '#dcc8a0')], 0, 0, 1, 1), 1.6, 'm', pen=True)
        cp = S.clip(hd)
        S.line('M -28,-248 Q 0,-228 28,-248', .9, '#c8453a', .7, clip=cp)
        for i in range(22):
            S.fill(ell(R.a(-30, 30), R.a(-272, -208), 3.2, 2.2), '#c8453a' if i % 3 else '#4f8a56', 's', .85, None, cp)
        S.shape(ell(22, -208, 9, 7), '#f0e0c2', 1.1, 's')
        S.shape(tube([(24, -206), (36, -196), (34, -184)], 9, 5), '#f0e0c2', 1.0, 's')
        S.shade('M 10,-274 L 34,-274 L 34,-204 L 10,-204 Z', '#5a2a4a', hd, .24, 's')
        S.light('M -26,-262 C -22,-272 -6,-278 8,-276 C -8,-272 -20,-266 -24,-252 Z', '#ffffff', hd, .6)


# ------------------------------------------------------------------------------------------------- cocuk
def cocuk(S, x, y, s=1.0, fx=False):
    with _layer(S, x, y, s, fx):
        # parmak ucunda
        for sx in (-14, 14):
            S.shape(tube([(sx, -20), (sx, -62)], 13, 12), DERI, 1.2, 's')
            S.shape(curve([(sx - 13, -3), (sx - 12, -14), (sx + 4, -18), (sx + 13, -10), (sx + 14, -4), (sx + 6, 0)], True), '#f4f4f8', 1.3, 's')
            S.line(f'M {sx - 11},-6 L {sx + 12},-7', 1.2, '#d84a3a', .85)
        S.cut()
        # sort
        S.shape('M -32,-110 L 32,-110 L 34,-60 L 4,-66 L -4,-66 L -34,-60 Z', '#35568a', 1.4, 's')
        S.shade('M 6,-110 L 32,-110 L 34,-60 L 10,-64 Z', '#101a3a', None, .28)
        S.cut()
        # tisort (cizgili)
        tr = curve([(-34, -108), (-38, -140), (-36, -164), (-24, -176), (0, -180), (24, -176), (36, -164), (38, -140), (34, -108)], True)
        S.shape(tr, '#fbf2dc', 1.5, 'm')
        cp = S.clip(tr)
        for i in range(8): S.fill(rrect(-44, -178 + i * 11, 88, 5.6, 0), '#d8453a', 's', .92, None, cp)
        S.shade('M 8,-180 L 38,-170 L 34,-108 L 8,-108 Z', '#3a1a3a', tr, .22, 's')
        S.cut()
        # kollar: ikisi de yukari (tezgaha uzaniyor)
        S.shape(tube([(-32, -164), (-52, -184), (-56, -218)], 16, 13), '#fbf2dc', 1.4, 's')
        S.shape(ell(-57, -228, 8.5, 9), DERI, 1.2, 's')
        S.shape(tube([(32, -164), (56, -176), (74, -204)], 16, 13), '#fbf2dc', 1.4, 's')
        S.shape(ell(76, -214, 8.5, 9), DERI, 1.2, 's')
        S.shape(tube([(77, -220), (80, -236)], 5, 4), DERI, 1.0, 's')
        S.cut()
        # kafa: karisik kisa sac
        hd = ell(0, -204, 32, 34)
        S.shape(rrect(-10, -182, 20, 12, 5), '#e8b58e', 1.0, 's')
        S.shape(hd, S.lin([(0, '#8a5a3a'), (1, '#5a3424')], 0, 0, 1, 1), 1.6, 'm', pen=True)
        for ang, ln in ((-40, 14), (-15, 18), (10, 16), (35, 13), (-62, 10), (58, 10)):
            a = math.radians(-90 + ang)
            bx, by = math.cos(a) * 32, -204 + math.sin(a) * 34
            S.shape(poly([(bx - 5, by + 2), (bx + math.cos(a) * ln, by + math.sin(a) * ln), (bx + 5, by + 2)]), '#6a4228', 1.0, 's')
        S.shape(ell(31, -200, 6.5, 10), '#e8b58e', 1.1, 's')
        S.line('M -22,-214 Q -6,-196 -12,-176 M 2,-222 Q 12,-200 6,-176', .9, '#1a0a14', .5, clip=S.clip(hd))


# ------------------------------------------------------------------------------------------------- is adami (acele musteri)
def memur(S, x, y, s=1.0, fx=False):
    with _layer(S, x, y, s, fx):
        for sx in (-17, 17): ayakkabi(S, sx, '#2a2030')
        for sx in (-17, 17):
            S.shape(tube([(sx, -14), (sx, -152)], 27, 25, cap0=False), '#6a7098', 1.4, 's')
        S.line('M -17,-34 L -17,-140 M 17,-34 L 17,-140', .8, '#1a1a3a', .35)
        S.shade('M 6,-30 L 32,-30 L 32,-150 L 6,-150 Z', '#10183a', None, .26)
        S.cut()
        # ceket: dar omuz, kalcaya kadar
        jk = curve([(-47, -134), (-51, -176), (-50, -226), (-40, -252), (-20, -265), (0, -267), (20, -265), (40, -252), (50, -226), (51, -176), (47, -134)], True, .85)
        S.shape(jk, S.lin([(0, '#939bc4'), (1, '#686f9a')], 0, 0, 1, 0), 1.6, 'm', pen=True)
        S.shade('M 8,-267 L 40,-252 L 50,-226 L 51,-176 L 47,-134 L 12,-134 Z', '#1a2050', jk, .28, 's')
        S.line('M 0,-262 L 0,-134', 1.0, '#1a1a3a', .6)
        S.line('M -3,-134 q 3,12 6,0 M -30,-200 q 8,18 2,44 M 26,-190 q -8,14 -2,38', .9, '#1a1a3a', .45)
        S.hatch('M -52,-170 L 52,-170 L 52,-134 L -52,-134 Z', 70, 5, .7, .3, clip_d=jk)
        S.cut()
        # sol kol + valiz
        S.shape(tube([(-44, -240), (-62, -196), (-58, -152)], 23, 19), '#939bc4', 1.5, 's')
        S.shape(ell(-58, -142, 10, 11), DERI, 1.2, 's')
        S.line('M -58,-132 L -58,-120', 2.0, '#5a3a2a', .95)
        S.shape(rrect(-104, -120, 80, 56, 5), S.lin([(0, '#a8704a'), (1, '#7a4a30')], 0, 0, 0, 1), 1.6, 's')
        S.line('M -84,-120 q 20,-14 40,0', 2.0, '#4a2a1a', .95)
        S.line('M -104,-100 L -24,-100', 1.0, '#3a1a1a', .6)
        S.shape(rrect(-72, -102, 16, 10, 2), '#d8b04a', 1.0, 's')
        S.cut()
        # sag kol: kol saatine bakiyor
        S.shape(tube([(44, -240), (72, -212), (62, -176)], 23, 19), '#939bc4', 1.5, 's')
        S.shape(ell(58, -168, 10, 11), DERI, 1.2, 's')
        S.shape(rrect(48, -186, 20, 9, 3), '#f4f4f8', 1.1, 's')
        S.line('M 58,-184 l 0,-3 M 58,-182 l 3,0', .9, INK, .9)
        S.cut()
        # boyun, yaka, kravat
        S.shape(rrect(-13, -278, 26, 20, 6), '#e0ac84', 1.2, 's')
        S.shape(poly([(-22, -268), (0, -254), (22, -268), (10, -264), (0, -246), (-10, -264)]), '#ffffff', 1.1, 's')
        S.line('M 0,-258 L 0,-212', 3.4, '#c8453a', .95)
        S.cut()
        # kafa: ten + kisa kesilmis sac
        hd = ell(0, -304, 31, 36)
        S.shape(hd, '#ecb890', 1.6, 'm', pen=True)
        S.shade('M 12,-340 L 31,-340 L 31,-268 L 12,-268 Z', '#5a2a3a', hd, .2, 's')
        hair = curve([(-32, -296), (-31, -324), (-17, -339), (0, -343), (17, -339), (31, -324), (32, -296), (25, -289), (13, -297), (0, -293), (-13, -297), (-25, -289)], True, .9)
        S.shape(hair, S.lin([(0, '#3a2c34'), (1, '#1e161e')], 0, 0, 1, 1), 1.5, 's')
        S.light('M -20,-334 C -8,-342 12,-341 20,-331 C 6,-336 -8,-334 -18,-324 Z', '#7a6a7a', hair, .6)
        S.line('M -20,-318 Q -8,-306 -14,-296 M 0,-326 Q 6,-310 2,-296 M 16,-320 Q 20,-308 14,-298', .9, '#0a060a', .5, clip=S.clip(hair))
        S.shape(ell(32, -300, 6, 10.5), '#ecb890', 1.1, 's')
        S.line('M 32,-304 q 2,4 0,8', .8, INK, .6)
        # ter damlalari (aceleci)
        for dx, dy, r in ((47, -332, 4.2), (55, -316, 3.2), (41, -348, 3.2)):
            S.shape(f'M {dx},{dy - r * 1.6} Q {dx + r},{dy} {dx},{dy + r} Q {dx - r},{dy} {dx},{dy - r * 1.6} Z', '#bfe6ff', .9, 's')
