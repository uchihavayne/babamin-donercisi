# -*- coding: utf-8 -*-
"""Sokak zemini (arnavut kaldirimi), su birikintisi, lamba diregi, siparis balonlari."""
from cz import *
import arka, esya


def zemin(S, y0=913, y1=1060, x0=40, x1=1880):
    R = Rnd(5)
    pal = ['#8f7d9e', '#7d6c90', '#9f8aa4', '#6c5d84', '#a8939c', '#85748c']
    groups = {c: '' for c in pal}
    edges = ''
    hl = ''
    sh = ''
    y = y0
    row = 0
    while y < y1:
        hh = 15 + row * 5.2
        wmin, wmax = 30 + row * 6, 46 + row * 9
        x = x0 - R.a(0, wmax)
        while x < x1:
            ww = R.a(wmin, wmax)
            j = lambda: R.a(-2.2, 2.2)
            pts = [(x + 2 + j(), y + 2 + j()), (x + ww - 2 + j(), y + 1.5 + j()), (x + ww - 1.5 + j(), y + hh - 2 + j()), (x + 2 + j(), y + hh - 1.5 + j())]
            dd = curve(pts, True, .42)
            groups[R.pick(pal)] += dd + ' '
            edges += dd + ' '
            hl += f'M {x + 6:.1f},{y + 3.5:.1f} L {x + ww * .55:.1f},{y + 3:.1f} '
            sh += f'M {x + 4:.1f},{y + hh - 2:.1f} L {x + ww - 4:.1f},{y + hh - 2.5:.1f} '
            x += ww
        y += hh
        row += 1
    with S.layer(box=(x0 - 20, y0 - 20, x1 - x0 + 40, y1 - y0 + 60), ws=2.2):
        base = poly([(x0, y0), (x1, y0), (x1, y1 + 20), (x0, y1 + 20)])
        S.fill(base, S.lin([(0, '#5a4a70'), (1, '#3a2f52')], 0, 0, 0, 1), 'l')
        for c, dd in groups.items():
            S.fill(dd, c, 's', .96)
        # tas kenarlarini ince murekkep
        S.line(edges, .9, INK, .55)
        S.line(hl, 1.3, '#ffe9d0', .38)
        S.line(sh, 1.6, '#150c2a', .32)
        # on yuze dogru kararma + dukkan isiginin vurdugu sicak havuz
        S.shade(poly([(x0, y0 + 70), (x1, y0 + 70), (x1, y1 + 20), (x0, y1 + 20)]), '#241a40', None, .3, 'l')
        S.fill(poly([(640, y0), (1280, y0), (1560, y1), (380, y1)]), S.rad([(0, '#ffb45a', .75), (1, '#ffb45a', 0)], .5, .1, .8), 'b16', 1.0, 'screen', to='over')
        for rx, col, wd in ((760, '#ffd08a', 70), (900, '#fff0b0', 90), (1040, '#ffd08a', 60), (1170, '#ff9a5a', 70), (600, '#5ad0c0', 40), (1330, '#ffa050', 40)):
            S.fill(poly([(rx - wd / 3, y0 + 4), (rx + wd / 3, y0 + 4), (rx + wd, y1 + 10), (rx - wd, y1 + 10)]), col, 'b16', .30, 'screen', to='over')


def basamak(S, x0, x1, y):
    with S.layer(box=(x0 - 20, y - 20, x1 - x0 + 40, 70), ws=2.0):
        st = rrect(x0, y, x1 - x0, 20, 3)
        S.shape(st, S.lin([(0, '#d6c6bc'), (1, '#a8969c')], 0, 0, 0, 1), 1.7, 'm')
        S.light(rrect(x0 + 4, y + 2, x1 - x0 - 8, 4, 2), '#fff4e0', st, .6)
        S.shade(rrect(x0, y + 20, x1 - x0, 14, 0), '#241a40', None, .38, 's')
        for i in range(10):
            xx = x0 + (i + .5) * (x1 - x0) / 10
            S.line(f'M {xx:.0f},{y + 3} l 0,15', .8, INK, .35)


def su_birikintisi(S, cx, cy, rx, ry, seed=3):
    R = Rnd(seed)
    pts = [(cx + math.cos(a) * rx * R.a(.92, 1.06), cy + math.sin(a) * ry * R.a(.9, 1.08)) for a in [k * math.pi / 8 for k in range(16)]]
    pd = curve(pts, True)
    with S.layer(box=(cx - rx - 20, cy - ry - 20, 2 * rx + 40, 2 * ry + 40), ws=1.8):
        S.fill(pd, S.lin([(0, '#f4a6ae'), (.5, '#b69ac8'), (1, '#5f6fb0')], 0, 0, 0, 1), 's', .92)
        S.line(pd, 1.0, INK, .6)
        cp = S.clip(pd)
        S.fill(ell(cx - rx * .15, cy, rx * .3, ry * .55), '#ffe0a0', 'b4', .8, 'screen', cp)
        S.fill(ell(cx + rx * .4, cy + ry * .1, rx * .18, ry * .4), '#8ad8d0', 'b4', .6, 'screen', cp)
        for i in range(3):
            yy = cy - ry * .4 + i * ry * .4
            S.line(f'M {cx - rx * .55:.0f},{yy:.0f} q {rx * .2:.0f},{-ry * .22:.0f} {rx * .4:.0f},0 t {rx * .4:.0f},0', .9, '#ffffff', .6, clip=cp)


def lamba_diregi(S, x, ytab, ytep, s=1.0):
    with S.layer(box=(x - 90, ytep - 120, 180, ytab - ytep + 170), ws=1.9):
        S.glow(x, ytep + 20, 170, '#ffc060', .8)
        S.glow(x, ytep + 20, 60, '#fff0c0', .85)
        # direk
        S.shape(tube([(x, ytab), (x, ytep + 40)], 15, 10), '#3e3446', 1.6, 's')
        S.line(f'M {x - 4},{ytab - 8} L {x - 3},{ytep + 50}', 1.5, '#8a7a96', .6)
        # taban
        S.shape(poly([(x - 20, ytab), (x + 20, ytab), (x + 13, ytab - 40), (x - 13, ytab - 40)]), '#3e3446', 1.5, 's')
        S.shape(rrect(x - 25, ytab - 6, 50, 9, 3), '#2e2636', 1.4, 's')
        # susleme halkalari
        for yy in (ytab - 60, ytep + 70):
            S.shape(rrect(x - 11, yy, 22, 8, 3), '#4e4456', 1.2, 's')
        # fener
        S.shape(poly([(x - 22, ytep + 36), (x + 22, ytep + 36), (x + 15, ytep + 40), (x - 15, ytep + 40)]), '#3e3446', 1.3, 's')
        S.shape(poly([(x - 20, ytep - 20), (x + 20, ytep - 20), (x + 24, ytep + 34), (x - 24, ytep + 34)]), S.lin([(0, '#fff3c0'), (1, '#ffb858')], 0, 0, 0, 1), 1.6, 's')
        S.line(f'M {x},{ytep - 20} L {x},{ytep + 34} M {x - 22},{ytep + 8} L {x + 22},{ytep + 8}', 1.1, '#3e3446', .85)
        S.shape(poly([(x - 28, ytep - 20), (x + 28, ytep - 20), (x + 8, ytep - 44), (x - 8, ytep - 44)]), '#3e3446', 1.5, 's')
        S.shape(ell(x, ytep - 52, 7, 8), '#3e3446', 1.2, 's')
        S.line(f'M {x - 4},{ytep - 52} L {x + 4},{ytep - 52}', .8, '#8a7a96', .7)


def balon(S, cx, cy, w, h, acele=False, seed=1):
    """siparis balonu (kagit gibi krem, el cizimi); acele ise turuncu cerceve + '!' rozeti"""
    R = Rnd(seed)
    n = 56
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        rr = 1 + .035 * math.sin(a * 5 + seed)
        pts.append((cx + math.cos(a) * w / 2 * rr, cy + math.sin(a) * h / 2 * rr))
    # kuyruk: alt ortaya
    bi = min(range(n), key=lambda i: abs(pts[i][0] - (cx - w * .08)) + abs(pts[i][1] - (cy + h / 2)))
    tail = [(cx - w * .1, cy + h / 2 - 3), (cx - w * .02, cy + h / 2 + 30), (cx + w * .12, cy + h / 2 - 5)]
    seq = pts[:bi] + tail[::-1] + pts[bi + 3:] if False else pts
    d = poly(pts)
    with S.layer(box=(cx - w, cy - h, 2 * w, 2 * h + 80), ws=1.6):
        S.fill(poly(tail), '#fbf0d6', 's', 1.0)
        S.fill(d, S.rad([(0, '#fffbf0'), (1, '#f4e2bc')], .5, .35, .75), 's', 1.0)
        S.shade(poly(pts[n // 2 - 4: n // 2 + 8] + [(cx, cy)]), '#8a5a6a', d, .15, 's')
        col = '#f08a3a' if acele else INK
        S.line(d, 2.6 if acele else 1.7, col, 1.0)
        S.line(f'M {tail[0][0]:.1f},{tail[0][1]:.1f} L {tail[1][0]:.1f},{tail[1][1]:.1f} L {tail[2][0]:.1f},{tail[2][1]:.1f}', 2.6 if acele else 1.7, col, 1.0)
        S.fill(poly([(cx - w * .14, cy + h / 2 - 7), (cx + w * .15, cy + h / 2 - 7), (cx + w * .15, cy + h / 2 - 2), (cx - w * .14, cy + h / 2 - 2)]), '#fbf0d6', 's', 1.0)
        S.line(ell(cx, cy, w / 2 - 7, h / 2 - 7), .8, '#c8a878', .6, dash='3 4')
        if acele:
            S.shape(ell(cx + w / 2 - 8, cy - h / 2 + 8, 15, 15), '#f0702a', 1.4, 's')
            S.text(cx + w / 2 - 8, cy - h / 2 + 15, '!', 22, '#ffffff', '#7a2a0a', .8, style='normal', ls=0)
            S.line(ell(cx + w / 2 - 8, cy - h / 2 + 8, 15, 15), 1.0, INK, .8)


def guvercin(S, x, y, s=1.0, fx=False, seed=1):
    """kaldirimda gezen guvercin (taban y): tombul govde, kucuk basli, turuncu bacakli"""
    with S.layer(box=(-60, -80, 120, 90), tf=f'translate({x},{y}) scale({-s if fx else s},{s})', ws=1.1):
        S.line('M -2,-13 L -3,-1 M 5,-13 L 6,-1', 1.3, '#d0644a', 1.0)
        S.line('M -8,0 l 5,0 M 2,0 l 5,0', 1.2, '#d0644a', 1.0)
        S.cut()
        S.shape(poly([(-16, -26), (-40, -14), (-34, -22), (-42, -28), (-30, -30)]), '#6a6a86', 1.0, 's')
        S.cut()
        body = curve([(-22, -20), (-15, -33), (2, -37), (17, -35), (25, -26), (24, -17), (12, -10), (-6, -10)], True)
        S.shape(body, S.lin([(0, '#c4c4d6'), (1, '#80809c')], 0, 0, 0, 1), 1.3, 's')
        S.shape(curve([(-18, -26), (-4, -33), (10, -26), (2, -16), (-12, -17)], True), '#8a8aa8', 1.0, 's')
        S.line('M -12,-24 q 8,-4 18,-1 M -9,-19 q 7,-2 13,0', .7, '#44445e', .7)
        S.cut()
        S.shape(ell(21, -42, 7.2, 6.8), '#a2a2bc', 1.2, 's')
        S.fill(ell(17, -35, 8, 5.4), '#5aa08c', 's', .85)
        S.fill(ell(14, -33, 5, 3.4), '#9a6ab0', 's', .55)
        S.shape('M 27,-43 L 35,-41 L 27,-39.2 Z', '#e8b86a', .9, 's')
        S.fill(ell(23.4, -44, 1.9, 1.9), '#e8742a', 's', 1.0)
        S.dots([(23.4, -44, 1)], INK, .8, 1.0)
