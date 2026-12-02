# -*- coding: utf-8 -*-
"""Yemek ve esya cizimleri (sulu boya + ince murekkep). Her biri kendi katmaninda, yerel koordinatla: taban/orta noktasi (0,0)."""
from cz import *


def _tf(x, y, s=1.0, rot=0.0, fx=False):
    return f'translate({x},{y}) rotate({rot}) scale({-s if fx else s},{s})'


# ------------------------------------------------------------------------------------------------- yiyecek
def durum(S, x, y, rot=0, s=1.0, fx=False):
    """kagida sarili durum"""
    with S.layer(box=(-90, -50, 180, 100), tf=_tf(x, y, s, rot, fx), ws=1.5):
        body = rrect(-54, -18, 104, 36, 18)
        S.shape(body, S.lin([(0, '#fffaf0'), (.55, '#f2e4c8'), (1, '#d6bf98')], 0, 0, 0, 1), 1.3, 's')
        cp = S.clip(body)
        S.fill(rrect(-16, -20, 14, 40, 0), '#c8453a', 's', .9, clip=cp)
        S.fill(rrect(4, -20, 4, 40, 0), '#c8453a', 's', .6, clip=cp)
        S.line('M -42,-12 L -30,-4 M -44,2 L -32,10 M -26,-16 L -22,-6', .8, op=.5)
        S.hatch(rrect(-54, 6, 104, 14, 0), 20, 3.6, .7, .4, clip_d=body)
        # ac uc: ic
        S.shape(ell(50, 0, 9, 17), '#f0d9a6', 1.2, 's')
        S.fill(ell(51, 1, 6, 13), '#b3612c', 's')
        S.fill('M 46,-12 C 54,-9 49,-3 55,0 C 49,3 54,8 47,12', '#8cc65e', 's', 1.0)
        S.dots([(52, -6, 1), (50, 7, 1)], '#e04a3a', 2.2, .95, 'over')
        S.light(rrect(-46, -14, 70, 6, 3), '#ffffff', body, .55)


def ayran(S, x, y, s=1.0):
    with S.layer(box=(-40, -90, 80, 100), tf=_tf(x, y, s), ws=1.3):
        cup = poly([(-22, -56), (22, -56), (16, 0), (-16, 0)])
        S.shape(cup, S.lin([(0, '#ffffff'), (.6, '#eef1f6'), (1, '#c8d0e0')], 0, 0, 1, 0), 1.3, 's')
        S.fill('M -20,-34 q 6,-6 13,0 t 13,0 t 14,0 L 17,-16 q -6,6 -13,0 t -13,0 t -14,0 Z', '#3f78c8', 's', .92, clip=S.clip(cup))
        S.shape(ell(0, -56, 22, 5.4), '#fffdf8', 1.2, 's')
        S.shape('M -18,-58 C -14,-76 14,-76 18,-58 C 10,-66 -10,-66 -18,-58 Z', '#fffdf8', 1.0, 's')
        S.line('M -15,-50 L -12,-8', 2.4, '#ffffff', .7)


def cay(S, x, y, s=1.0, buhar=True):
    with S.layer(box=(-50, -110, 100, 130), tf=_tf(x, y, s), ws=1.2):
        S.shape(ell(0, 2, 30, 7), '#fff8ea', 1.2, 's')
        S.line(ell(0, 0, 19, 4), .8, op=.6)
        g = curve([(-16, -44), (-12, -30), (-8, -18), (-9, -6), (9, -6), (8, -18), (12, -30), (16, -44)], False) + ' Z'
        S.shape(g, S.lin([(0, '#ffd88a'), (.45, '#ff9a3c'), (1, '#b83a14')], 0, 0, 0, 1), 1.2, 's', op=.95)
        S.shape(ell(0, -45, 16, 3.2), '#ffe8b4', 1.0, 's', op=.7)
        S.line('M -11,-40 C -12,-28 -8,-18 -7,-8', 2.2, '#ffffff', .75)
        S.line('M 21,-8 l 18,-8', 2.2, '#a8afc4', .9)
        if buhar:
            for dx, op in ((-5, .55), (4, .45), (11, .35)):
                S.line(f'M {dx},-52 C {dx - 9},-66 {dx + 8},-76 {dx - 2},-94', 2.6, '#ffffff', op)


def patates(S, x, y, s=1.0):
    R = Rnd(int(x + y) % 97 + 3)
    with S.layer(box=(-45, -90, 90, 100), tf=_tf(x, y, s), ws=1.3):
        for i in range(11):
            fx = -19 + i * 3.8 + R.a(-1, 1)
            top = -56 - R.a(0, 20)
            a = R.a(-12, 12)
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            rot = lambda px, py: (fx + (px - fx) * ca - (py + 22) * sa, -22 + (px - fx) * sa + (py + 22) * ca)
            S.shape(poly([rot(fx - 2.8, top), rot(fx + 2.8, top), rot(fx + 2.8, -22), rot(fx - 2.8, -22)]), '#ffd25a' if i % 3 else '#f0b83e', .9, 's')
            p1, p2 = rot(fx - 1, top + 4), rot(fx - 1, top + 14)
            S.line(f'M {p1[0]:.1f},{p1[1]:.1f} L {p2[0]:.1f},{p2[1]:.1f}', 1.1, '#fff3b0', .8)
        cone = poly([(-30, -28), (30, -28), (22, 8), (-22, 8)])
        S.shape(cone, S.lin([(0, '#e84a3c'), (1, '#b02622')], 0, 0, 1, 0), 1.3, 's')
        S.fill('M -25,-10 q 12,-12 25,0 t 25,0 L 22,5 q -12,-12 -25,0 t -19,0 Z', '#ffd25a', 's', .9, clip=S.clip(cone))
        S.line('M -26,-24 L -20,5', 2, '#ffffff', .5)


def baklava(S, x, y, s=1.0):
    with S.layer(box=(-70, -40, 140, 70), tf=_tf(x, y, s), ws=1.4):
        S.shape(ell(0, 0, 58, 14), S.lin([(0, '#e8c070'), (1, '#b07830')], 0, 0, 0, 1), 1.3, 's')
        S.fill(ell(0, -2, 48, 10), '#f4dca0', 's', .8)
        for i, (px, py) in enumerate([(-26, -4), (-8, -8), (12, -6), (30, -3), (-16, 4), (6, 4), (24, 5)]):
            S.shape(poly([(px, py - 8), (px + 13, py), (px, py + 8), (px - 13, py)]), '#e8a53a', .9, 's')
            S.line(f'M {px - 8},{py - 1} L {px},{py - 5} L {px + 8},{py - 1}', .8, '#ffe08a', .9)
            S.fill(ell(px, py, 2.3, 2), '#78c068', 's', .95)


def sise(S, x, y, renk, s=1.0):
    with S.layer(box=(-30, -90, 60, 100), tf=_tf(x, y, s), ws=1.2):
        d = 'M -8,-48 L -8,-62 L 8,-62 L 8,-48 C 17,-42 17,-22 15,0 L -15,0 C -17,-22 -17,-42 -8,-48 Z'
        S.shape(d, S.lin([(0, acik(renk, .5)), (.5, renk), (1, koyu(renk, .35))], 0, 0, 1, 0), 1.2, 's')
        S.shape(rrect(-8, -70, 16, 9, 2), '#f6f0e4', 1.0, 's')
        S.shape(rrect(-12, -30, 24, 15, 2), '#fff8ec', .9, 's', op=.95)
        S.line('M -9,-22 l 18,0', 1.4, renk, .9)
        S.line('M -11,-42 C -13,-30 -12,-14 -11,-5', 2, '#ffffff', .55)


# ------------------------------------------------------------------------------------------------- doner
def doner(S, cx, base, h=226, wt=64, wb=36):
    """ters koni doner: kat kat et dilimleri, kizarmis kenar, yag damlasi, tepside sis"""
    R = Rnd(9)
    top = base - h
    n = 15
    Ls, Rs = [], []
    for i in range(n + 1):
        t = i / n
        y = base - h * t
        w = wb + (wt - wb) * (t ** .85) + (R.a(-2.6, 2.6) if 0 < i < n else 0) + 3.2 * math.sin(math.pi * t * 5) * (0 if i in (0, n) else 1)
        Ls.append((cx - w, y)); Rs.append((cx + w, y))
    outline = curve(Ls + Rs[::-1], True, k=.55)
    with S.layer(box=(cx - 120, top - 130, 240, h + 160), ws=1.8):
        # damlama tepsisi (arkada)
        tray = ell(cx, base + 6, wt + 36, 13)
        S.shape(tray, S.lin([(0, '#e6eaf4'), (.5, '#a4abc4'), (1, '#5f6682')], 0, 0, 1, 0), 1.3, 's')
        S.fill(ell(cx, base + 3, wt + 22, 8), '#d4d9e8', 's', .8)
        S.fill(ell(cx + 6, base + 4, wt - 6, 5), '#e8903a', 's', .8)   # damlayan yag
        S.cut()
        # ana govde
        body = S.lin([(0, '#efb066'), (.28, '#d98a42'), (.62, '#aa5a2a'), (1, '#6c3322')], 0, 0, 1, 0)
        S.shape(outline, body, 1.7, 'm', pen=True)
        cp = S.clip(outline)
        # et katlari: egri bantlar (hafif asagi yay) + koyu alt golge
        for i in range(1, n):
            t = i / n
            y = base - h * t
            w = wb + (wt - wb) * (t ** .85) + 6
            S.line(f'M {cx - w:.1f},{y:.1f} Q {cx:.1f},{y + 10:.1f} {cx + w:.1f},{y:.1f}', 1.1, '#4a2012', .7, clip=cp)
            S.fill(f'M {cx - w:.1f},{y:.1f} Q {cx:.1f},{y + 10:.1f} {cx + w:.1f},{y:.1f} L {cx + w:.1f},{y + 9:.1f} Q {cx:.1f},{y + 19:.1f} {cx - w:.1f},{y + 9:.1f} Z', '#3a1a2a', 's', .16 + .1 * (i % 2), 'multiply', cp)
            if i % 3 == 0:
                S.line(f'M {cx - w + 6:.1f},{y + 5:.1f} Q {cx:.1f},{y + 15:.1f} {cx + w - 10:.1f},{y + 5:.1f}', .8, '#ffd596', .45, clip=cp)
        # kizarmis koyu lekeler + yagli parlama
        for _ in range(26):
            t = R.a(.05, .95)
            y = base - h * t
            w = wb + (wt - wb) * (t ** .85)
            S.fill(ell(cx + R.a(-w, w) * .85, y, R.a(2, 6), R.a(1.2, 2.6)), '#4a1f10', 's', R.a(.25, .5), None, cp)
        S.light(f'M {cx - wt + 12},{top + 8} C {cx - wt + 4},{top + h * .4} {cx - wb + 4},{base - 60} {cx - wb + 8},{base - 8} L {cx - wb + 15},{base - 10} C {cx - wb + 12},{base - 60} {cx - wt + 18},{top + h * .4} {cx - wt + 20},{top + 10} Z', '#ffe9b4', outline, .55, 's')
        S.hatch(f'M {cx + wt * .35},{top} L {cx + wt + 6},{top} L {cx + wb + 6},{base} L {cx + wb * .35},{base} Z', 55, 4.2, .85, .55, clip_d=outline)
        S.cut()
        # ust kapak ve sis
        S.shape(ell(cx, top - 1, wt + 3, 9), '#a84f28', 1.4, 's')
        S.fill(ell(cx, top - 3, wt - 8, 5.5), '#d98a44', 's', .9)
        S.shape(ell(cx, top - 10, 14, 5), '#d8453a', 1.0, 's')                      # domates dilimi
        S.line(f'M {cx},{top - 12} L {cx},{top - 40}', 4.4, '#9aa2bc', .95)
        S.line(f'M {cx - 1.5},{top - 12} L {cx - 1.5},{top - 38}', 1.2, '#ffffff', .7)
        # alt taban
        S.shape(poly([(cx - 58, base + 12), (cx + 58, base + 12), (cx + 50, base + 30), (cx - 50, base + 30)]), '#a4abc4', 1.3, 's')
        # yag damlalari
        for dx in (-24, 8, 30):
            S.line(f'M {cx + dx},{base + 3} q 2,10 0,15', 3.0, '#d98a45', .9)
        # sicak hava dalgasi + buhar
        for k, dx in enumerate((-30, -6, 20, 40)):
            S.line(f'M {cx + dx},{top - 18} C {cx + dx - 12},{top - 38} {cx + dx + 12},{top - 58} {cx + dx - 2},{top - 84}', 2.4, '#fffaf0', .32 - k * .04)
        S.glow(cx + 18, top + h * .55, 130, '#ff8a3a', .38)


def isitici(S, x, y, h=214):
    """doner arkasi kizgin elektrik izgara (oyundaki gibi dikey, kor parlayan teller)"""
    with S.layer(box=(x - 40, y - 30, 120, h + 60), ws=1.4):
        fr = rrect(x, y, 40, h, 4)
        S.shape(fr, '#3e303c', 1.5, 's')
        S.shape(rrect(x + 5, y + 6, 30, h - 12, 3), S.lin([(0, '#ff6a2a'), (.5, '#ffc45a'), (1, '#ff6a2a')], 1, 0, 0, 0), 1.0, 's')
        for i in range(1, 9):
            yy = y + 6 + i * (h - 12) / 9
            S.line(f'M {x + 5},{yy:.1f} L {x + 35},{yy:.1f}', 3.2, '#3e303c', .9)
        S.light(rrect(x + 9, y + 10, 5, h - 20, 2), '#fff6c8', None, .7)
        S.glow(x + 20, y + h * .5, 110, '#ff8a2a', .6, ry=150)
        S.glow(x + 20, y + h * .5, 50, '#ffd68a', .5, ry=100)


def kilim(S, x, y, w=70, h=96):
    with S.layer(box=(x - 20, y - 20, w + 40, h + 50), ws=1.5):
        S.shape(rrect(x, y, w, h, 2), '#b8362f', 1.4, 's')
        S.shape(rrect(x + 6, y + 6, w - 12, h - 12, 1), '#d65a3a', 1.0, 's')
        cx, cy = x + w / 2, y + h / 2
        for k, c in enumerate(('#f0c25a', '#2f4a82', '#f6e8c8')):
            r = (h * .36) - k * 12
            S.shape(poly([(cx, cy - r), (cx + r * .75, cy), (cx, cy + r), (cx - r * .75, cy)]), c, .9, 's')
        for i in range(8):
            S.line(f'M {x + 4 + i * (w - 8) / 7},{y + h} l 0,10', 1.2, '#e8d9b0', .9)
        S.line(f'M {x + 6},{y + 12} L {x + w - 6},{y + 12} M {x + 6},{y + h - 12} L {x + w - 6},{y + h - 12}', .8, '#f6e8c8', .85)


def kavanoz(S, x, y, s=1.0, tur=0, renk='#78a84a'):
    """raf kavanozu (taban orta x,y)"""
    with S.layer(box=(-30, -80, 60, 90), tf=_tf(x, y, s), ws=1.2):
        h = 34 + (tur % 3) * 8
        w = 12 + (tur % 2) * 4
        d = rrect(-w, -h, 2 * w, h, 5)
        S.shape(d, S.lin([(0, '#f4ead4'), (1, '#d0c4a8')], 0, 0, 1, 0), 1.1, 's', op=.85)
        S.fill(rrect(-w + 2, -h * .7, 2 * w - 4, h * .7 - 2, 3), renk, 's', .92)
        S.shape(rrect(-w - 1, -h - 6, 2 * w + 2, 7, 2), '#c8a05a', 1.0, 's')
        S.line(f'M {-w + 4},{-h + 5} L {-w + 4},{-6}', 1.8, '#ffffff', .6)
        S.shape(rrect(-w + 3, -h * .5, 2 * w - 6, 9, 1), '#fff6e0', .7, 's', op=.9)


# ------------------------------------------------------------------------------------------------- kedi
def kedi(S, x, y, s=1.0, fx=False):
    """tezgahta oturan tekir (tabani y); one bakiyor"""
    with S.layer(box=(-70, -120, 140, 130), tf=_tf(x, y, s, 0, fx), ws=1.5):
        a, b, c = '#f2a44a', '#c26a22', '#fff0d8'
        # kuyruk
        S.shape(tube([(30, -4), (58, -8), (64, -32), (50, -50)], 13, 8), a, 1.2, 's')
        S.line('M 58,-14 l 7,-3 M 61,-28 l 6,1 M 54,-42 l 6,3', 2, b, .9)
        S.cut()
        # govde
        body = curve([(-34, -2), (-40, -30), (-26, -56), (0, -62), (26, -56), (40, -30), (34, -2)], True)
        S.shape(body, S.lin([(0, '#f7b05a'), (1, '#d98a38')], 0, 0, 1, 0), 1.4, 's')
        S.fill(ell(0, -22, 18, 22), c, 's', .95, None, S.clip(body))
        S.line('M -30,-24 l 12,2 M -32,-38 l 12,0 M 30,-24 l -12,2 M 32,-38 l -12,0', 2.2, b, .8, clip=S.clip(body))
        S.cut()
        # on patiler
        for px in (-13, 13):
            S.shape(rrect(px - 8, -22, 16, 22, 8), c, 1.2, 's')
            S.line(f'M {px - 3},-4 l 0,4 M {px + 3},-4 l 0,4', .8, op=.6)
        S.cut()
        # kafa
        S.shape('M -30,-84 L -34,-112 L -12,-98 Z', a, 1.3, 's')
        S.shape('M 30,-84 L 34,-112 L 12,-98 Z', a, 1.3, 's')
        S.fill('M -28,-90 L -30,-104 L -17,-97 Z', '#ffb0b8', 's', .9)
        S.fill('M 28,-90 L 30,-104 L 17,-97 Z', '#ffb0b8', 's', .9)
        S.cut()
        S.shape(ell(0, -76, 38, 28), S.lin([(0, '#f7b05a'), (1, '#e0933e')], 0, 0, 0, 1), 1.4, 's')
        S.line('M -6,-102 l 0,10 M 0,-104 l 0,12 M 6,-102 l 0,10', 2.4, b, .9)
        S.line('M -36,-80 l 9,2 M -36,-70 l 9,-2 M 36,-80 l -9,2 M 36,-70 l -9,-2', 2.2, b, .8)
        S.fill(ell(0, -66, 17, 11), c, 's', .95)
        for sx in (-15, 15):
            S.shape(ell(sx, -80, 9.5, 11), '#fffdf4', 1.1, 's')
            S.fill(ell(sx, -79, 7, 9), '#4a9a5c', 's', 1.0)
            S.fill(ell(sx, -79, 2.8, 7), '#142a1c', 's', 1.0)
            S.fill(ell(sx - 2.4, -83, 2.4, 2.4), '#ffffff', 's', 1.0)
            S.line(f'M {sx - 10},{-84} Q {sx},{-95} {sx + 10},{-84}', 1.5, INK, .95)
        S.shape('M -3.4,-68 L 3.4,-68 L 0,-64 Z', '#ff8f9a', .8, 's')
        S.line('M 0,-64 q -2,5 -7,4 M 0,-64 q 2,5 7,4', 1.1)
        S.line('M -22,-66 l -24,-3 M -22,-62 l -24,5 M 22,-66 l 24,-3 M 22,-62 l 24,5', .9, '#ffffff', .85)
