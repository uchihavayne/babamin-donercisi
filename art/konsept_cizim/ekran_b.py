# -*- coding: utf-8 -*-
"""Oyun ekrani (alt yarisi + arayuz): tezgah, tepsiler, fritoz, dolaplar, doner bicagi ve dilimler, HUD."""
from cz import *
import arka, esya, sokak

TOP_Y = 650          # tezgah ust yuzunun baslangici
KABIN_Y = 768        # dolap govdesi


def rdik(cx, cy, w, h, ang):
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    pts = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    return poly([(cx + px * ca - py * sa, cy + px * sa + py * ca) for px, py in pts])


def fasulye(cx, cy, s, ang):
    ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    pts = [(-12, 0), (-5, -5), (9, -4), (14, 1), (5, 5), (-7, 4)]
    return curve([(cx + px * s * ca - py * s * sa, cy + px * s * sa + py * s * ca) for px, py in pts], True)


# ------------------------------------------------------------------------------------------------- tezgah + dolap
def tezgah(S, x0=170, x1=1750):
    with S.layer(box=(x0 - 10, TOP_Y - 14, x1 - x0 + 20, 460), ws=2.0):
        top = poly([(x0 + 26, TOP_Y), (x1 - 26, TOP_Y), (x1, TOP_Y + 92), (x0, TOP_Y + 92)])
        S.shape(top, S.lin([(0, '#a8b0c6'), (1, '#dfe3ee')], 0, 0, 0, 1), 1.8, 'l', pen=True)
        R = Rnd(17)
        for i in range(26):
            xx = x0 + R.a(30, x1 - x0 - 30)
            yy = TOP_Y + R.a(8, 84)
            S.line(f'M {xx:.0f},{yy:.0f} l {R.a(60, 160):.0f},{R.a(-1, 1):.0f}', .8, '#ffffff', .5)
        S.light(poly([(x0 + 30, TOP_Y + 4), (x1 - 30, TOP_Y + 4), (x1 - 34, TOP_Y + 12), (x0 + 34, TOP_Y + 12)]), '#ffffff', top, .55)
        S.shade(poly([(x0, TOP_Y + 70), (x1, TOP_Y + 70), (x1, TOP_Y + 92), (x0, TOP_Y + 92)]), '#3a3a58', top, .28, 's')
        # on kenar: ahsap kalas + pirinc cizgi
        edge = rrect(x0 - 6, TOP_Y + 92, x1 - x0 + 12, 28, 6)
        S.shape(edge, S.lin([(0, '#d8a46e'), (.5, '#b8784a'), (1, '#7a4a34')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        S.light(rrect(x0 + 4, TOP_Y + 94, x1 - x0 - 8, 4, 2), '#fff0c8', edge, .6)
        S.line(f'M {x0},{TOP_Y + 100} L {x1},{TOP_Y + 100}', 1.0, '#4a2a1a', .4)
        # dolap govdesi
        cab = rrect(x0, KABIN_Y, x1 - x0, 1090 - KABIN_Y, 0)
        S.fill(cab, S.lin([(0, '#5a3a3e'), (1, '#2e1e2e')], 0, 0, 0, 1), 'l')
        for i in range(14):
            xx = x0 + R.a(0, x1 - x0 - 200)
            S.line(f'M {xx:.0f},{KABIN_Y + R.a(10, 300):.0f} q {R.a(40, 90):.0f},{R.a(-3, 3):.0f} {R.a(120, 300):.0f},{R.a(-3, 3):.0f}', .9, '#150a16', .45)
        S.line(f'M {x0},{KABIN_Y} L {x1},{KABIN_Y}', 1.6)
        S.fill(cab, S.rad([(0, '#ffb45a', .20), (1, '#ffb45a', 0)], .5, .12, .75), 'l', 1.0, 'screen', to='over')


def oyuk(S, x, y, w, h, kilitli=False):
    """dolap gozu: koyu ic, cerceve"""
    with S.layer(box=(x - 12, y - 12, w + 24, h + 24), ws=1.6):
        rec = rrect(x, y, w, h, 8)
        S.shape(rec, S.lin([(0, '#2a1a26'), (1, '#4a2e34')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.shade(rrect(x, y, w, 26, 0), '#0a0612', rec, .5, 's')
        S.light(rrect(x + 4, y + h - 8, w - 8, 4, 2), '#c8905a', rec, .35)
        S.shape(rrect(x + 10, y + h - 14, w - 20, 10, 3), '#7a4a34', 1.2, 's')    # raf
        S.line(rrect(x - 4, y - 4, w + 8, h + 8, 10), 1.3, '#8a5a44', .75)


def etiket(S, cx, y, yazi, w=118, kilitli=False, boy=36):
    """kâğıt etiket: ip ile asili, el yazisi"""
    x0 = cx - w / 2
    with S.layer(box=(x0 - 20, y - 30, w + 40, boy + 60), ws=1.3):
        S.line(f'M {cx - 14},{y - 22} L {cx - 3},{y + 2} M {cx + 14},{y - 22} L {cx + 3},{y + 2}', 1.1, '#6a4a3a', .9)
        tag = poly([(x0 + 10, y), (x0 + w - 10, y), (x0 + w, y + 10), (x0 + w, y + boy), (x0, y + boy), (x0, y + 10)])
        S.shape(tag, '#efe3c6' if not kilitli else '#c9c0cc', 1.4, 's')
        S.shade(rrect(x0, y + boy - 10, w, 10, 0), '#6a4a5a', tag, .22, 's')
        S.shape(ell(cx, y + 6, 3, 3), '#4a3a3a', .9, 's')
        S.text(cx, y + boy * .76, yazi, 19 if len(yazi) < 9 else 16, '#3a2733' if not kilitli else '#6a6078', '#efe3c6' if not kilitli else '#c9c0cc', .2, style='italic', ls=1.2)


def kilit(S, x, y, s=1.0):
    with S.layer(box=(-30, -40, 60, 70), tf=f'translate({x},{y}) scale({s})', ws=1.2):
        S.line('M -9,-4 L -9,-14 Q -9,-24 0,-24 Q 9,-24 9,-14 L 9,-4', 3.4, '#8a6a2a', 1)
        S.line('M -9,-4 L -9,-14 Q -9,-24 0,-24 Q 9,-24 9,-14 L 9,-4', 1.2, '#f0d890', .9)
        S.shape(rrect(-14, -6, 28, 22, 4), S.lin([(0, '#f0cf66'), (1, '#b88a2a')], 0, 0, 0, 1), 1.4, 's')
        S.shape(ell(0, 3, 2.6, 2.6), '#3a2a1a', .8, 's')
        S.line('M 0,5 l 0,5', 1.6, '#3a2a1a', 1)


def fiyat(S, x, y, yazi):
    with S.layer(box=(x - 50, y - 24, 100, 50), ws=1.1):
        S.shape(rrect(x - 36, y - 13, 72, 26, 6), '#f4ead0', 1.3, 's')
        S.text(x, y + 6, yazi, 17, '#7a2a1a', '#f4ead0', .2, style='normal', ls=.8)


# ------------------------------------------------------------------------------------------------- tepsiler
def tepsi(S, x, y, w, h, tur, seed=1, kilitli=False):
    R = Rnd(seed)
    with S.layer(box=(x - 20, y - 90, w + 40, h + 120), ws=1.6):
        S.fill(ell(x + w / 2, y + h + 5, w * .56, 9), '#1a1a38', 'b4', .55, 'multiply')
        pan = rrect(x, y, w, h, 12)
        S.shape(pan, S.lin([(0, '#e3e7f2'), (.5, '#a3abc2'), (1, '#6c738e')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.shape(rrect(x + 9, y + 9, w - 18, h - 20, 8), S.lin([(0, '#6a7290'), (1, '#9aa2be')], 0, 0, 0, 1), 1.2, 's')
        S.light(rrect(x + 8, y + 3, w - 16, 4, 2), '#ffffff', pan, .7)
    if kilitli: return
    items = []
    cx, cy = x + w / 2, y + h * .46
    n = 38
    for _ in range(n):
        a = R.a(0, math.tau)
        rr = math.sqrt(R.r())
        px = cx + math.cos(a) * rr * (w * .40)
        py = cy + math.sin(a) * rr * (h * .30) - (1 - rr) * 22      # tepe: ortada yuksek
        items.append((py, px))
    items.sort()
    with S.layer(box=(x - 20, y - 90, w + 40, h + 120), ws=1.2):
        for py, px in items:
            if tur == 'et':
                col = R.pick(['#a8582a', '#c27a3a', '#8a4422', '#d89a52'])
                S.shape(fasulye(px, py, R.a(.9, 1.25), R.a(-40, 40)), col, 1.0, 's')
                S.light(f'M {px - 5:.1f},{py - 2:.1f} q 4,-3 9,-1', '#ffe0a8', None, .7, 's')
            elif tur == 'patates':
                col = R.pick(['#f2d878', '#e8c45a', '#f6e49a'])
                S.shape(rdik(px, py, R.a(20, 26), R.a(7, 9), R.a(-50, 50)), col, 1.0, 's')
            elif tur == 'tursu':
                r = R.a(6, 8.2)
                col = R.pick(['#7aa840', '#8cbc4a', '#5e9234'])
                S.shape(ell(px, py, r, r * .86), col, 1.0, 's')
                S.fill(ell(px, py, r * .55, r * .44), '#d8e8a0', 's', .9)
                S.dots([(px - 1.5, py, 1), (px + 1.8, py + 1, 1)], '#7a9a3a', 1.0, .9)
            S.cut()


def kilitli_tepsi_ort(S, x, y, w, h):
    with S.layer(box=(x - 20, y - 40, w + 40, h + 80), ws=1.8):
        cloth = curve([(x + 4, y + h - 4), (x - 6, y + h * .5), (x + w * .1, y + 4), (x + w * .5, y - 14), (x + w * .9, y + 4), (x + w + 6, y + h * .5), (x + w - 4, y + h - 4), (x + w * .5, y + h + 4)], True, .8)
        S.shape(cloth, S.lin([(0, '#9a90b0'), (1, '#6a6286')], 0, 0, 1, 1), 1.6, 'm')
        S.line(f'M {x + w * .2},{y + h * .2} q 14,26 4,56 M {x + w * .5},{y} q 6,30 -4,62 M {x + w * .78},{y + h * .2} q -10,24 -2,54', 1.0, '#2a2240', .5)
        S.shade(f'M {x + w * .55},{y - 12} L {x + w + 6},{y + h * .5} L {x + w - 4},{y + h - 4} L {x + w * .5},{y + h + 4} Z', '#1a1236', cloth, .28, 's')
    kilit(S, x + w / 2, y + h * .44, 1.2)


# ------------------------------------------------------------------------------------------------- fritoz
def fritoz(S, x, y, w=262, h=118):
    cx = x + w / 2
    with S.layer(box=(x - 30, y - 150, w + 60, h + 200), ws=1.8):
        S.fill(ell(cx, y + h + 6, w * .56, 10), '#1a1a38', 'b4', .55, 'multiply')
        body = rrect(x, y + 22, w, h - 22, 14)
        S.shape(body, S.lin([(0, '#e3e7f2'), (.5, '#a3abc2'), (1, '#656c88')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        S.light(rrect(x + 10, y + 28, w - 20, 5, 2), '#ffffff', body, .7)
        S.shade(rrect(x, y + h - 26, w, 26, 0), '#202040', body, .3, 's')
        # yag yuzeyi
        oil = ell(cx - 14, y + 30, w * .40, 24)
        S.shape(oil, S.lin([(0, '#e8a83a'), (.5, '#c27a1e'), (1, '#8a4a10')], 0, 0, 0, 1), 1.5, 's')
        S.light(ell(cx - 40, y + 26, 50, 7), '#ffe9a0', oil, .7)
        R = Rnd(8)
        for _ in range(14):
            S.line(ell(cx - 14 + R.a(-100, 100), y + 30 + R.a(-10, 12), R.a(2.4, 4.6), R.a(2, 3.4)), .8, '#fff0b8', .85)
        S.cut()
        # sepet (tel)
        bk = rrect(cx - 92, y - 22, 156, 56, 8)
        S.shape(bk, '#8a90a8', 1.5, 's', op=.5)
        S.line(''.join(f'M {cx - 88 + i * 12},{y - 20} l 0,52 ' for i in range(13)) + ''.join(f'M {cx - 90},{y - 18 + j * 11} l 152,0 ' for j in range(5)), .8, '#3a3a58', .65)
        S.cut()
        # patatesler (sepet icinde, ustten tasan)
        for _ in range(30):
            px, py = cx - 14 + R.a(-72, 72), y - 16 + R.a(-30, 10)
            S.shape(rdik(px, py, R.a(20, 28), R.a(7, 9), R.a(-55, 55)), R.pick(['#f6d85a', '#ecc440', '#f8e27a']), .9, 's')
            S.cut()
        # sepet tutacagi
        S.shape(tube([(cx + 60, y - 4), (cx + 108, y - 22), (cx + 126, y - 8)], 10, 12), '#2a2230', 1.4, 's')
        S.light('M cx,0'.replace('cx', str(cx + 70)) + f' L {cx + 100},{y - 20}', '#8a7a96', None, .0, 's')
        S.line(f'M {cx + 64},{y - 6} L {cx + 100},{y - 20}', 1.6, '#8a7a96', .7)
        # termometre kadrani
        dx, dy = x + w * .82, y + 74
        S.shape(ell(dx, dy, 25, 25), '#f6f0de', 1.6, 's')
        S.line(ell(dx, dy, 20, 20), .9, INK, .5)
        for k in range(9):
            a = math.radians(200 + k * 17.5)
            S.line(f'M {dx + math.cos(a) * 15:.1f},{dy + math.sin(a) * 15:.1f} L {dx + math.cos(a) * 19.5:.1f},{dy + math.sin(a) * 19.5:.1f}', 1.0, INK, .9)
        a = math.radians(200 + 6.4 * 17.5)
        S.line(f'M {dx},{dy} L {dx + math.cos(a) * 15:.1f},{dy + math.sin(a) * 15:.1f}', 2.2, '#c8301a', 1)
        S.shape(ell(dx, dy, 2.6, 2.6), '#3a2a2a', .8, 's')
        S.text(dx, dy + 14, '180', 8.5, '#3a2733', '#f6f0de', .1, style='normal', ls=.2)
        for i in range(3):
            S.dots([(x + 20 + i * 18, y + 92, 1)], '#7a8098', 3.0, .8)
        S.glow(cx - 14, y + 18, 150, '#ffb040', .38, ry=50)
        for k, dx2 in enumerate((-60, -16, 28)):
            S.line(f'M {cx + dx2},{y - 40} C {cx + dx2 - 12},{y - 66} {cx + dx2 + 12},{y - 90} {cx + dx2 - 2},{y - 120}', 2.6, '#fffaf0', .28 - k * .05)


# ------------------------------------------------------------------------------------------------- sandik / cop / lavas / buzdolabi / tatli
def sandik(S, x, y, w=210, h=96):
    R = Rnd(33)
    with S.layer(box=(x - 20, y - 100, w + 40, h + 130), ws=1.8):
        S.fill(ell(x + w / 2, y + h + 6, w * .56, 9), '#1a1a38', 'b4', .55, 'multiply')
        # urunler
        for i in range(5):
            cx_, cy_ = x + 26 + i * 40 + R.a(-6, 6), y - 6 + R.a(-6, 6)
            S.shape(ell(cx_, cy_, 22, 20), R.pick(['#8cbc4a', '#7aa840']), 1.2, 's')
            S.line(f'M {cx_ - 14},{cy_ + 2} q 14,-12 28,0 M {cx_ - 10},{cy_ - 8} q 10,8 20,0', .8, '#3a5a1a', .6)
            S.cut()
        for i in range(4):
            cx_, cy_ = x + 40 + i * 44, y + 8 + R.a(-3, 3)
            S.shape(ell(cx_, cy_, 14, 12), '#e04a3a', 1.1, 's')
            S.light(f'M {cx_ - 6},{cy_ - 4} q 4,-4 9,-2', '#ffd0c0', None, .8, 's')
            S.cut()
        cr = rrect(x, y + 6, w, h - 6, 6)
        S.shape(cr, S.lin([(0, '#cc9a62'), (1, '#8a5a38')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        for j in range(1, 3): S.line(f'M {x},{y + 6 + j * (h - 6) / 3} L {x + w},{y + 6 + j * (h - 6) / 3}', 1.4, '#4a2a1a', .8)
        S.line(f'M {x + 14},{y + 6} L {x + 14},{y + h} M {x + w - 14},{y + 6} L {x + w - 14},{y + h}', 1.2, '#4a2a1a', .6)
        S.text(x + w / 2, y + h * .74, 'STOK', 30, '#f4e0b0', '#4a2a1a', 1.2, ls=3, style='normal')


def cop_kutusu(S, x, y, s=1.0):
    with S.layer(box=(-70, -150, 140, 170), tf=f'translate({x},{y}) scale({s})', ws=1.8):
        S.fill(ell(0, 2, 56, 9), '#1a1a38', 'b4', .55, 'multiply')
        body = poly([(-46, -112), (46, -112), (40, 0), (-40, 0)])
        S.shape(body, S.lin([(0, '#cfd4e4'), (.5, '#8e95b0'), (1, '#4e5470')], 0, 0, 1, 0), 1.7, 'm', pen=True)
        for i in range(1, 6): S.line(f'M {-46 + i * 15.5},{-110} L {-40 + i * 13.3},-2', .9, '#2a2a48', .4)
        S.shape(rrect(-52, -126, 104, 18, 8), '#a8aec4', 1.6, 's')
        S.shape(ell(0, -134, 12, 6), '#6a7090', 1.2, 's')
        S.shape(rrect(-4, -134, 8, 10, 2), '#6a7090', 1.0, 's')
        S.light(rrect(-36, -100, 8, 90, 4), '#ffffff', body, .5)
        S.shape(rrect(-14, -4, 28, 8, 3), '#3a3048', 1.2, 's')


def lavas(S, x, y):
    R = Rnd(12)
    with S.layer(box=(x - 130, y - 130, 260, 200), ws=1.8):
        S.fill(ell(x, y + 40, 124, 14), '#0a0612', 'b4', .6, 'multiply')
        S.shape(ell(x, y + 28, 118, 28), '#f6f2e8', 1.6, 'm')
        S.line(ell(x, y + 28, 100, 22), 1.0, '#3a6ab8', .8)
        S.shape(ell(x, y + 28, 108, 25), '#fbf8f0', .0, 's', lop=0)
        S.cut()
        for i in range(6):
            cy_ = y + 20 - i * 9
            S.shape(ell(x + R.a(-3, 3), cy_, 92 - i * 1.5, 22), S.lin([(0, '#f7e6c0'), (1, '#e4cc9a')], 0, 0, 0, 1), 1.2, 's')
            for _ in range(5):
                S.fill(ell(x + R.a(-60, 60), cy_ + R.a(-6, 8), R.a(3, 8), R.a(2, 4)), '#b8742e', 's', R.a(.35, .6))
            S.cut()
        for k, dx in enumerate((-30, 6, 38)):
            S.line(f'M {x + dx},{y - 40} C {x + dx - 10},{y - 62} {x + dx + 10},{y - 84} {x + dx - 2},{y - 108}', 2.6, '#fffaf0', .3 - k * .06)


def buzdolabi(S, x, y, w, h):
    with S.layer(box=(x - 20, y - 20, w + 40, h + 40), ws=1.7):
        body = rrect(x, y, w, h, 10)
        S.shape(body, S.lin([(0, '#e8ecf4'), (1, '#a4abc2')], 0, 0, 1, 0), 1.8, 'm', pen=True)
        gl = rrect(x + 14, y + 14, w - 52, h - 28, 6)
        S.shape(gl, S.lin([(0, '#cfeaff'), (1, '#7ab0d8')], 0, 0, 0, 1), 1.5, 's', op=.95)
        S.fill(gl, S.rad([(0, '#ffffff', .8), (1, '#ffffff', 0)], .5, .3, .7), 's', 1.0, 'screen')
        for k in (1, 2):
            S.line(f'M {x + 14},{y + 14 + k * (h - 28) / 3} L {x + w - 38},{y + 14 + k * (h - 28) / 3}', 1.6, '#5a6a8a', .8)
        S.shape(rrect(x + w - 30, y + 30, 8, h - 60, 4), '#6a7090', 1.2, 's')
    for r in range(3):
        for c in range(5):
            esya.ayran(S, x + 44 + c * ((w - 100) / 4.0), y + 14 + (r + 1) * (h - 28) / 3 - 4, .5)
    with S.layer(box=(x, y, w, h), ws=0):
        S.glow(x + w * .4, y + h * .5, 130, '#9fd8ff', .28, ry=110)


def tatli_vitrin(S, x, y, w, h):
    with S.layer(box=(x - 20, y - 20, w + 40, h + 40), ws=1.7):
        S.shape(rrect(x + 8, y + h - 44, w - 16, 44, 8), '#c9a070', 1.7, 'm')
        S.shape(rrect(x + 14, y + 16, w - 28, h - 56, 10), S.lin([(0, '#e8f6ff'), (1, '#b8d8ec')], 0, 0, 0, 1), 1.6, 's', op=.5)
        S.line(f'M {x + 30},{y + 34} L {x + 30},{y + h - 50} M {x + w - 30},{y + 34} L {x + w - 30},{y + h - 50}', 1.2, '#ffffff', .6)
    esya.baklava(S, x + w / 2, y + h - 48, 1.55)
    esya.baklava(S, x + w / 2, y + h - 98, 1.1)


# ------------------------------------------------------------------------------------------------- doner bicagi + dilimler + secim cercevesi
def bicak(S, x, y, rot=-28, s=1.0):
    with S.layer(box=(-40, -240, 80, 330), tf=f'translate({x},{y}) rotate({rot}) scale({s})', ws=1.6):
        bl = curve([(-9, 0), (-12, -90), (-4, -178), (6, -216), (12, -170), (12, -60), (10, 0)], True, .7)
        S.shape(bl, S.lin([(0, '#f6f9ff'), (.55, '#b4bdd6'), (1, '#6e7694')], 0, 0, 1, 0), 1.5, 's')
        S.light('M -4,-8 C -6,-80 0,-150 4,-200 L 6,-196 C 4,-150 -1,-80 0,-8 Z', '#ffffff', bl, .85)
        S.line('M 5,-12 C 6,-70 9,-130 8,-170', .8, '#5a6280', .55)
        S.shape(rrect(-14, 0, 26, 9, 3), '#c8a05a', 1.3, 's')
        S.shape(rrect(-10, 9, 18, 56, 8), S.lin([(0, '#7a4a34'), (1, '#4a2a22')], 0, 0, 1, 0), 1.5, 's')
        S.dots([(-1, 22, 1), (-1, 48, 1)], '#d8c8a0', 2.6, 1)
        S.light(rrect(-8, 12, 4, 46, 2), '#c8906a', None, .6)


def dilim(S, x, y, rot, s=1.0, ton=0):
    cols = ['#b8662c', '#c8803a', '#9a4e24']
    with S.layer(box=(-30, -20, 60, 40), tf=f'translate({x},{y}) rotate({rot}) scale({s})', ws=1.0):
        d = curve([(-20, 2), (-10, -8), (10, -9), (22, 0), (12, 8), (-8, 8)], True)
        S.shape(d, cols[ton % 3], 1.2, 's')
        S.light('M -12,-3 C -4,-8 8,-8 14,-4 C 6,-5 -4,-4 -10,0 Z', '#ffe0a8', d, .85, 's')
        S.line('M -10,3 q 8,3 18,0', .8, '#5a2810', .6)


def secim_cercevesi(S, x, y, w, h):
    with S.layer(box=(x - 20, y - 60, w + 40, h + 80), ws=1.8):
        S.line(rrect(x, y, w, h, 14), 3.2, '#241a38', .55, dash='12 9')
        S.line(rrect(x, y, w, h, 14), 2.0, '#fff4c8', .95, dash='12 9')
        cx = x + w / 2
        S.shape(poly([(cx - 17, y - 40), (cx + 17, y - 40), (cx, y - 14)]), '#ffd84a', 1.5, 's')
        S.light(poly([(cx - 11, y - 36), (cx + 3, y - 36), (cx - 4, y - 26)]), '#fff6c0', None, .85, 's')


def kivilcim(S, x, y, n=9, seed=4):
    R = Rnd(seed)
    with S.layer(box=(x - 80, y - 80, 160, 160), ws=0):
        pts = [(x + R.a(-60, 60), y + R.a(-50, 50), R.a(.6, 1.6)) for _ in range(n)]
        S.dots(pts, '#ffd27a', 1.8, .95, 'over')
        S.glow(x, y, 30, '#ffe4a0', .8)


# ------------------------------------------------------------------------------------------------- HUD
def gun_karti(S, x, y, gun=3):
    with S.layer(box=(x - 20, y - 20, 200, 170), tf=f'rotate(-2.5 {x + 64} {y + 50})', ws=1.5):
        S.fill(rrect(x + 5, y + 8, 130, 112, 6), '#1a1030', 'b4', .5, 'multiply')
        pg = poly([(x, y), (x + 130, y), (x + 130, y + 106)] + [(x + 130 - i * 13, y + 106 + (6 if i % 2 else 0)) for i in range(1, 11)] + [(x, y + 106)])
        S.shape(pg, S.lin([(0, '#fffdf4'), (1, '#efe5cc')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.shape(rrect(x, y, 130, 34, 5), S.lin([(0, '#e8584a'), (1, '#b02e2c')], 0, 0, 0, 1), 1.6, 's')
        for rx in (x + 30, x + 100):
            S.shape(ell(rx, y + 2, 5.5, 8), '#c8ccd8', 1.2, 's')
            S.line(f'M {rx},{y - 6} l 0,16', 1.4, '#4a4a60', .8)
        S.text(x + 65, y + 25, 'GÜN', 21, '#fff4e0', '#5a1018', 1.0, ls=3, style='normal')
        S.text(x + 65, y + 88, str(gun), 64, '#3a2733', '#fffdf4', 1.2, ls=0, style='normal')
        S.shade(poly([(x + 98, y + 106), (x + 130, y + 106), (x + 130, y + 80)]), '#7a5a4a', pg, .22, 's')


def sayac_levha(S, x, y, w, h, yazi, ikon='saat'):
    with S.layer(box=(x - 14, y - 14, w + 28, h + 28), ws=1.5):
        S.fill(rrect(x + 4, y + 7, w, h, 8), '#1a1030', 'b4', .5, 'multiply')
        pl = rrect(x, y, w, h, 10)
        S.shape(pl, S.lin([(0, '#7a4a46'), (1, '#4a2c3a')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        S.line(rrect(x + 5, y + 5, w - 10, h - 10, 7), 1.3, '#f0d890', .85)
        S.light(rrect(x + 8, y + 3, w - 16, 4, 2), '#e8a890', pl, .45)
        for sx, sy in ((x + 9, y + 9), (x + w - 9, y + 9), (x + 9, y + h - 9), (x + w - 9, y + h - 9)):
            S.shape(ell(sx, sy, 2.8, 2.8), '#d8c07a', .8, 's')
        ix = x + 32
        if ikon == 'saat':
            S.shape(ell(ix, y + h / 2 + 2, 15, 15), '#f6f0de', 1.4, 's')
            S.shape(rrect(ix - 4, y + h / 2 - 20, 8, 7, 2), '#d8c07a', 1.0, 's')
            S.line(f'M {ix},{y + h / 2 + 2} l 0,-9 M {ix},{y + h / 2 + 2} l 7,3', 1.6, INK, 1)
            tx = x + w / 2 + 18
        elif ikon == 'fis':
            S.shape(poly([(ix - 14, y + h / 2 - 14), (ix + 14, y + h / 2 - 14), (ix + 14, y + h / 2 + 16)] + [(ix + 14 - i * 7, y + h / 2 + 16 - (3 if i % 2 else 0)) for i in range(1, 5)] + [(ix - 14, y + h / 2 + 16)]), '#fffaf0', 1.3, 's')
            S.line(f'M {ix - 8},{y + h / 2 - 7} l 16,0 M {ix - 8},{y + h / 2 + 1} l 16,0 M {ix - 8},{y + h / 2 + 9} l 10,0', 1.0, '#6a5a5a', .8)
            tx = x + w / 2 + 16
        else:
            S.shape(ell(ix, y + h / 2 + 1, 15, 15), '#f4c84a', 1.5, 's')
            S.line(ell(ix, y + h / 2 + 1, 10, 10), 1.0, '#a87a14', .9)
            S.text(ix, y + h / 2 + 7, '$', 17, '#a87a14', '#f4c84a', .1, style='normal', ls=0)
            tx = x + w / 2 + 16
        S.text(tx, y + h * .72, yazi, 34 if len(yazi) < 5 else 28, '#fbe8b0', '#2a1018', 1.4, ls=1, style='normal')


def borc_etiketi(S, x, y, w=288, h=58):
    with S.layer(box=(x - 40, y - 14, w + 70, h + 36), ws=1.5):
        S.fill(rrect(x + 4, y + 7, w, h, 8), '#1a1030', 'b4', .5, 'multiply')
        tag = poly([(x + 24, y), (x + w, y), (x + w, y + h), (x + 24, y + h), (x, y + h / 2)])
        S.shape(tag, S.lin([(0, '#fffaf0'), (1, '#efe3c6')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.line(poly([(x + 30, y + 6), (x + w - 6, y + 6), (x + w - 6, y + h - 6), (x + 30, y + h - 6), (x + 10, y + h / 2)]), 1.2, '#c8301a', .85)
        S.shape(ell(x + 22, y + h / 2, 5.5, 5.5), '#8a7a6a', 1.1, 's')
        S.line(f'M {x + 22},{y + h / 2} C {x - 10},{y + h / 2 - 14} {x - 22},{y + 4} {x - 34},{y - 8}', 1.8, '#a87a4a', .95)
        S.text(x + 74, y + h * .64, 'BORÇ', 22, '#c8301a', '#fffaf0', .8, ls=2, style='normal')
        S.text(x + w - 92, y + h * .70, '$5.00M', 34, '#7a1a1a', '#fffaf0', 1.0, ls=.5, style='normal')


def seri_etiketi(S, x, y):
    with S.layer(box=(x - 20, y - 20, 200, 100), ws=1.4):
        S.fill(rrect(x + 3, y + 6, 156, 46, 8), '#1a1030', 'b4', .5, 'multiply')
        tag = rrect(x, y, 156, 46, 10)
        S.shape(tag, S.lin([(0, '#fff4d6'), (1, '#f0d89a')], 0, 0, 0, 1), 1.7, 'm', pen=True)
        S.line(rrect(x + 4, y + 4, 148, 38, 7), 1.0, '#c8801a', .8)
        fl = curve([(x + 28, y + 38), (x + 18, y + 28), (x + 24, y + 18), (x + 26, y + 8), (x + 34, y + 18), (x + 40, y + 14), (x + 40, y + 30), (x + 34, y + 38)], True)
        S.shape(fl, S.lin([(0, '#ffd44a'), (1, '#e8501a')], 0, 0, 0, 1), 1.2, 's')
        S.text(x + 100, y + 31, 'SERİ ×6', 24, '#7a2a10', '#fff4d6', .8, ls=1.2, style='normal')


def duraklat(S, x, y, r=32):
    with S.layer(box=(x - r - 10, y - r - 10, 2 * r + 20, 2 * r + 20), ws=1.3):
        S.fill(ell(x + 3, y + 6, r, r), '#1a1030', 'b4', .5, 'multiply')
        S.shape(ell(x, y, r, r), S.rad([(0, '#f6dc8a'), (1, '#b88a2a')], .4, .35, .75), 1.8, 'm', pen=True)
        S.line(ell(x, y, r - 6, r - 6), 1.1, '#6a4a14', .7)
        S.shape(rrect(x - 11, y - 12, 7, 24, 2), '#3a2733', 1.0, 's')
        S.shape(rrect(x + 4, y - 12, 7, 24, 2), '#3a2733', 1.0, 's')


def ipucu(S, x, y, w, h, yazi):
    with S.layer(box=(x - 40, y - 14, w + 80, h + 34), ws=1.6):
        S.fill(rrect(x + 4, y + 8, w, h, 10), '#1a1030', 'b4', .5, 'multiply')
        sc = rrect(x, y, w, h, 12)
        S.shape(sc, S.lin([(0, '#fbf1d4'), (1, '#e8d6a8')], 0, 0, 0, 1), 1.8, 'm', pen=True)
        for sx in (x - 14, x + w + 14):
            S.shape(ell(sx, y + h / 2, 12, h / 2 + 3), '#d8c08a', 1.6, 's')
            S.line(ell(sx, y + h / 2, 5, h / 2 - 8), 1.0, '#8a6a3a', .8)
        S.line(rrect(x + 8, y + 7, w - 16, h - 14, 8), 1.0, '#a87a4a', .55)
        S.shape(ell(x + 34, y + h / 2, 18, 18), '#d8453a', 1.5, 's')
        S.text(x + 34, y + h / 2 + 9, '1', 26, '#fff4e0', '#5a1018', 1.0, ls=0, style='normal')
        S.text(x + w / 2 + 28, y + h / 2 + 9, yazi, 25, '#3a2733', '#fbf1d4', .2, ls=.5, style='italic', weight='bold')


def kart(S, cx, y, yazi, w=104, kilitli=False):
    """tepsinin on yuzune yapistirilmis kucuk kâğıt etiket"""
    with S.layer(box=(cx - w / 2 - 12, y - 12, w + 24, 56), ws=1.1):
        r = rrect(cx - w / 2, y, w, 28, 5)
        S.shape(r, '#efe3c6' if not kilitli else '#cfc6d4', 1.3, 's')
        S.shade(rrect(cx - w / 2, y + 20, w, 8, 0), '#6a4a5a', r, .2, 's')
        S.text(cx, y + 21, yazi, 16 if len(yazi) < 9 else 13.5, '#3a2733' if not kilitli else '#6a6078', '#efe3c6', .2, style='italic', ls=1.0)


def zil(S, x, y, s=1.0):
    with S.layer(box=(-50, -80, 100, 100), tf=f'translate({x},{y}) scale({s})', ws=1.2):
        S.fill(ell(0, 4, 38, 6), '#1a1a38', 'b4', .5, 'multiply')
        S.shape(ell(0, -2, 34, 8), '#b8862a', 1.3, 's')
        S.cut()
        dome = 'M -26,-4 C -26,-36 -12,-46 0,-46 C 12,-46 26,-36 26,-4 Z'
        S.shape(dome, S.lin([(0, '#f6dc8a'), (.5, '#d8a83a'), (1, '#8a6414')], 0, 0, 1, 0), 1.5, 's')
        S.light('M -18,-8 C -18,-30 -10,-38 -4,-40 C -10,-30 -12,-18 -12,-8 Z', '#fff6c8', dome, .85, 's')
        S.shape(ell(0, -50, 5.4, 5.4), '#d8a83a', 1.0, 's')


def bahsis_kavanozu(S, x, y, s=1.0):
    R = Rnd(7)
    with S.layer(box=(-50, -120, 100, 140), tf=f'translate({x},{y}) scale({s})', ws=1.3):
        S.fill(ell(0, 4, 34, 6), '#1a1a38', 'b4', .5, 'multiply')
        jar = rrect(-26, -76, 52, 76, 10)
        S.shape(jar, S.lin([(0, '#eaf7ff'), (1, '#b0cde0')], 0, 0, 1, 0), 1.4, 's', op=.6)
        S.cut()
        for i in range(10):
            S.shape(ell(R.a(-15, 15), -8 - i * 4.4 - R.a(0, 3), 10, 3.8), '#f4c84a', .8, 's')
            S.cut()
        S.light(rrect(-21, -70, 5, 56, 2), '#ffffff', jar, .7)
        S.shape(rrect(-29, -88, 58, 13, 4), '#c8a05a', 1.3, 's')
        S.line('M -10,-82 l 20,0', 2.0, '#3a2a1a', .9)
        S.shape(rrect(-19, -50, 38, 20, 3), '#fff4d6', 1.0, 's')
        S.text(0, -36, 'BAHŞİŞ', 10, '#7a2a1a', '#fff4d6', .1, style='normal', ls=.5)
        S.glow(0, -30, 60, '#ffe08a', .35)


def raf(S, x, y, w=190):
    with S.layer(box=(x - 20, y - 14, w + 40, 50), ws=1.4):
        S.shape(rrect(x, y, w, 9, 2), '#9b6a45', 1.4, 's')
        S.line(f'M {x + 16},{y + 9} l 0,18 M {x + w - 16},{y + 9} l 0,18', 1.6)
        S.fill(ell(x + w / 2, y + 14, w * .5, 8), '#1a1a38', 'b4', .35, 'multiply')
    for dx, t, c in ((26, 0, '#c4452f'), (58, 1, '#78a84a'), (90, 2, '#e8a83a'), (126, 1, '#a85a3a'), (160, 0, '#e8c06a')):
        esya.kavanoz(S, x + dx, y, 1.05, t, c)


def sarimsak(S, x, y, n=7):
    with S.layer(box=(x - 40, y - 10, 80, n * 26 + 50), ws=1.2):
        S.shape(ell(x, y, 3.4, 3.4), '#3a2733', .8, 's')
        S.line(f'M {x},{y} C {x - 4},{y + 40} {x + 4},{y + 80} {x},{y + n * 24}', 2.0, '#8a6a3a', 1)
        S.cut()
        for i in range(n):
            bx = x + (-12 if i % 2 == 0 else 12)
            by = y + 20 + i * 24
            b = curve([(bx, by - 12), (bx + 9, by - 7), (bx + 11, by + 4), (bx, by + 11), (bx - 11, by + 4), (bx - 9, by - 7)], True)
            S.shape(b, '#f6efe0', 1.1, 's')
            S.line(f'M {bx - 3},{by - 10} q -3,10 2,19 M {bx + 4},{by - 9} q 3,9 -1,18', .8, '#b8a888', .8)
            S.shade(f'M {bx + 4},{by - 10} L {bx + 11},{by + 4} L {bx},{by + 11} Z', '#7a6a8a', b, .25, 's')
            S.cut()


def izler(S, yollar):
    with S.layer(box=(300, 400, 260, 340), ws=1.0):
        for (x0, y0, qx, qy, x1, y1) in yollar:
            S.line(f'M {x0},{y0} Q {qx},{qy} {x1},{y1}', 1.8, '#fff4d0', .65, dash='2 7')
