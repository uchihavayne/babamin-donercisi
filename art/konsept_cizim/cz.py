# -*- coding: utf-8 -*-
"""Cizim cercevesi: ince murekkep cizgi + sulu boya lekesi + kagit dokusu.
SVG uretir; Chromium (Playwright) cizer. Oyunun dosyalarina dokunmaz."""
import math
from contextlib import contextmanager

W, H = 1920, 1080
INK = '#3a2937'
PAPER = '#f4ead4'


class Rnd:
    def __init__(self, s=1): self.s = s * 2654435761 % 4294967296 or 1

    def r(self):
        self.s = (self.s * 1664525 + 1013904223) % 4294967296
        return self.s / 4294967296

    def a(self, lo, hi): return lo + (hi - lo) * self.r()

    def pick(self, L): return L[int(self.r() * len(L)) % len(L)]


def hexrgb(c):
    c = c.lstrip('#')
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def rgbhex(t): return '#%02x%02x%02x' % tuple(max(0, min(255, int(round(v)))) for v in t)


def mix(a, b, t):
    A, B = hexrgb(a), hexrgb(b)
    return rgbhex([A[i] + (B[i] - A[i]) * t for i in range(3)])


def koyu(c, t=.25, tint='#3a2a5a'): return mix(c, tint, t)    # golge: mor-lacivert tonuna it
def acik(c, t=.3, tint='#fff1d0'): return mix(c, tint, t)     # isik: sicak krem tonuna it


# ------------------------------------------------------------------------------------------------- geometri
def curve(pts, closed=False, k=1.0):
    """noktalardan gecen yumusak (Catmull-Rom) egri; el cizimi organik formlar icin"""
    n = len(pts)
    if n < 3:
        return 'M ' + ' L '.join(f'{x:.1f},{y:.1f}' for x, y in pts)
    P = pts
    d = f'M {P[0][0]:.1f},{P[0][1]:.1f}'
    for i in (range(n) if closed else range(n - 1)):
        p0 = P[(i - 1) % n] if (closed or i > 0) else P[i]
        p1, p2 = P[i], P[(i + 1) % n]
        p3 = P[(i + 2) % n] if (closed or i + 2 < n) else P[(i + 1) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6 * k, p1[1] + (p2[1] - p0[1]) / 6 * k)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6 * k, p2[1] - (p3[1] - p1[1]) / 6 * k)
        d += f' C {c1[0]:.1f},{c1[1]:.1f} {c2[0]:.1f},{c2[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}'
    return d + (' Z' if closed else '')


def poly(pts, closed=True):
    return 'M ' + ' L '.join(f'{x:.1f},{y:.1f}' for x, y in pts) + (' Z' if closed else '')


def rrect(x, y, w, h, r=6):
    r = min(r, w / 2, h / 2)
    return (f'M {x + r:.1f},{y:.1f} L {x + w - r:.1f},{y:.1f} Q {x + w:.1f},{y:.1f} {x + w:.1f},{y + r:.1f} L {x + w:.1f},{y + h - r:.1f} '
            f'Q {x + w:.1f},{y + h:.1f} {x + w - r:.1f},{y + h:.1f} L {x + r:.1f},{y + h:.1f} Q {x:.1f},{y + h:.1f} {x:.1f},{y + h - r:.1f} '
            f'L {x:.1f},{y + r:.1f} Q {x:.1f},{y:.1f} {x + r:.1f},{y:.1f} Z')


def ell(cx, cy, rx, ry):
    return (f'M {cx - rx:.1f},{cy:.1f} A {rx:.1f},{ry:.1f} 0 1 1 {cx + rx:.1f},{cy:.1f} A {rx:.1f},{ry:.1f} 0 1 1 {cx - rx:.1f},{cy:.1f} Z')


def arch(x, y, w, h, r=None):
    """alt tabani y+h olan kemerli acikligin govdesi (ust yari daire/yumusak)"""
    r = r if r is not None else w / 2
    return (f'M {x:.1f},{y + h:.1f} L {x:.1f},{y + r:.1f} C {x:.1f},{y + r * .45:.1f} {x + w * .22:.1f},{y:.1f} {x + w / 2:.1f},{y:.1f} '
            f'C {x + w * .78:.1f},{y:.1f} {x + w:.1f},{y + r * .45:.1f} {x + w:.1f},{y + r:.1f} L {x + w:.1f},{y + h:.1f} Z')


def _dense(pts, n=14):
    """Catmull-Rom'dan gecen yogun nokta dizisi (acik)"""
    P = pts
    out = []
    m = len(P)
    for i in range(m - 1):
        p0 = P[max(i - 1, 0)]; p1 = P[i]; p2 = P[i + 1]; p3 = P[min(i + 2, m - 1)]
        for k in range(n):
            t = k / n
            t2, t3 = t * t, t * t * t
            x = .5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = .5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    out.append(P[-1])
    return out


def tube(pts, w0, w1=None, cap0=True, cap1=True):
    """merkez cizgisinden (yumusak) kalinlikli govde: kol, bacak, kuyruk, hortum ... Kapali yol dondurur."""
    w1 = w0 if w1 is None else w1
    D = _dense(pts)
    n = len(D)
    L, Rr = [], []
    for i, (x, y) in enumerate(D):
        a = D[max(i - 1, 0)]; b = D[min(i + 1, n - 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        ln = math.hypot(dx, dy) or 1
        nx, ny = -dy / ln, dx / ln
        w = (w0 + (w1 - w0) * i / (n - 1)) / 2
        L.append((x + nx * w, y + ny * w)); Rr.append((x - nx * w, y - ny * w))
    def cap(c, p, q, r):   # p: bitis noktasi, kenar noktalari ile yarim daire
        out = []
        ang0 = math.atan2(p[1] - c[1], p[0] - c[0])
        for k in range(1, 6):
            a = ang0 + math.pi * k / 6 * r
            out.append((c[0] + math.cos(a) * math.hypot(p[0] - c[0], p[1] - c[1]), c[1] + math.sin(a) * math.hypot(p[0] - c[0], p[1] - c[1])))
        return out
    pts_out = list(L)
    if cap1: pts_out += cap(D[-1], L[-1], Rr[-1], -1)
    pts_out += Rr[::-1]
    if cap0: pts_out += cap(D[0], Rr[0], L[0], -1)
    return 'M ' + ' L '.join(f'{x:.1f},{y:.1f}' for x, y in pts_out) + ' Z'


# ------------------------------------------------------------------------------------------------- filtre tanimlari
WC = {  # boyut sinifi: (warp frekansi, warp olcegi, pigment frekansi, kenar bulaniklik, tohum, yogunluk carpani, taban)
    's': (.07, 2.4, .12, 1.0, 2, 1.0, .64),
    'm': (.032, 5.0, .055, 1.7, 3, 1.2, .56),
    'l': (.015, 9.0, .024, 3.0, 4, 1.1, .60),
    'xl': (.008, 15.0, .012, 4.5, 5, .8, .72),
}


def filtre_tanimlari(yog=1.0):
    f = ''
    for ad, (wf, ws, pf, rb, sd, mu, fl) in WC.items():
        f += f'''<filter id="wc_{ad}" x="-8%" y="-8%" width="116%" height="116%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="{wf}" numOctaves="2" seed="{sd}" result="wp"/>
<feDisplacementMap in="SourceGraphic" in2="wp" scale="{ws}" xChannelSelector="R" yChannelSelector="G" result="sh"/>
<feTurbulence type="fractalNoise" baseFrequency="{pf}" numOctaves="4" seed="{sd + 7}" result="pg"/>
<feColorMatrix in="pg" type="matrix" values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  {mu:.2f} 0 0 0 {fl + .1 * (yog - 1):.2f}" result="dn"/>
<feComposite in="sh" in2="dn" operator="arithmetic" k1="1" k2="0" k3="0" k4="0" result="pa"/>
<feGaussianBlur in="sh" stdDeviation="{rb}" result="bl"/>
<feComposite in="sh" in2="bl" operator="out" result="ra"/>
<feColorMatrix in="ra" type="matrix" values=".66 0 0 0 0  0 .6 0 0 0  0 0 .68 0 0  0 0 0 1.25 0" result="rm"/>
<feMerge><feMergeNode in="pa"/><feMergeNode in="rm"/></feMerge>
</filter>
'''
    # yumusak (kenarsiz) sulu boya: gokyuzu, sis, isik lekeleri
    f += '''<filter id="sis" x="-10%" y="-10%" width="120%" height="120%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.012" numOctaves="3" seed="31" result="wp"/>
<feDisplacementMap in="SourceGraphic" in2="wp" scale="46" xChannelSelector="R" yChannelSelector="G" result="sh"/>
<feGaussianBlur in="sh" stdDeviation="9" result="bl"/>
<feTurbulence type="fractalNoise" baseFrequency="0.02" numOctaves="3" seed="35" result="pg"/>
<feColorMatrix in="pg" type="matrix" values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  1.9 0 0 0 0.05" result="dn"/>
<feComposite in="bl" in2="dn" operator="arithmetic" k1="1" k2="0" k3="0" k4="0"/>
</filter>
'''
    for b in (2, 4, 8, 16, 30):
        f += f'<filter id="b{b}" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="{b}"/></filter>\n'
    # kagit dokusu: sivama noktalar + lifler (carpma ile en uste)
    f += '''<filter id="kagit" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.75" numOctaves="3" seed="11" result="g"/>
<feColorMatrix in="g" type="matrix" values="0 0 0 0 .40  0 0 0 0 .30  0 0 0 0 .24  -1.9 0 0 0 .98"/>
</filter>
<filter id="lif" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.012 0.22" numOctaves="3" seed="17" result="g"/>
<feColorMatrix in="g" type="matrix" values="0 0 0 0 .48  0 0 0 0 .36  0 0 0 0 .28  -2.0 0 0 0 .98"/>
</filter>
<filter id="leke" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.004 0.006" numOctaves="3" seed="23" result="g"/>
<feColorMatrix in="g" type="matrix" values="0 0 0 0 .62  0 0 0 0 .44  0 0 0 0 .30  -3.4 0 0 0 1.55"/>
</filter>
<filter id="kenar" x="-5%" y="-5%" width="110%" height="110%">
<feTurbulence type="fractalNoise" baseFrequency="0.03" numOctaves="3" seed="21" result="n"/>
<feDisplacementMap in="SourceGraphic" in2="n" scale="30" xChannelSelector="R" yChannelSelector="G" result="d"/>
<feTurbulence type="fractalNoise" baseFrequency="0.35" numOctaves="2" seed="25" result="n2"/>
<feDisplacementMap in="d" in2="n2" scale="7" xChannelSelector="R" yChannelSelector="G"/>
</filter>
'''
    return f


def murekkep_filtresi(fid, box, seed, ws=2.3):
    x, y, w, h = box
    return f'''<filter id="{fid}" filterUnits="userSpaceOnUse" x="{x}" y="{y}" width="{w}" height="{h}" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.045" numOctaves="2" seed="{seed}" result="w"/>
<feDisplacementMap in="SourceGraphic" in2="w" scale="{ws}" xChannelSelector="R" yChannelSelector="G" result="d"/>
<feTurbulence type="fractalNoise" baseFrequency="0.28 0.13" numOctaves="2" seed="{seed + 3}" result="v"/>
<feColorMatrix in="v" type="matrix" values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  1.6 0 0 0 0.22" result="va"/>
<feComposite in="d" in2="va" operator="arithmetic" k1="1" k2="0" k3="0" k4="0" result="dv"/>
<feGaussianBlur in="dv" stdDeviation="0.28"/>
</filter>
'''


# ------------------------------------------------------------------------------------------------- sahne
class Sahne:
    def __init__(self, w=W, h=H, yog=1.0, temiz=False, lw=1.0, bg=PAPER):
        self.temiz = temiz      # temiz mod: titreme/kagit dokusu/sulu boya kenari yok; net cizgi + puruzsuz boya
        self.lw = lw            # temiz modda cizgi kalinligi carpani
        self.bg = bg
        self.w, self.h = w, h
        self.defs = []
        self.out = []
        self.n = 0
        self.cur = None
        self.pat = {}
        self.yog = yog
        self.ek = []      # maske disi (kagit kenari) ham svg: yazi, imza

    def uid(self, p='g'):
        self.n += 1
        return f'{p}{self.n}'

    # ---- gradyanlar
    def lin(self, stops, x1=0, y1=0, x2=0, y2=1, units='objectBoundingBox'):
        i = self.uid('lg')
        s = ''.join(f'<stop offset="{o}" stop-color="{c}"' + (f' stop-opacity="{a}"' if a is not None else '') + '/>' for o, c, a in [(t + (None,))[:3] if len(t) == 2 else t for t in stops])
        self.defs.append(f'<linearGradient id="{i}" gradientUnits="{units}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{s}</linearGradient>')
        return f'url(#{i})'

    def rad(self, stops, cx=.5, cy=.5, r=.5, units='objectBoundingBox', fx=None, fy=None):
        i = self.uid('rg')
        s = ''.join(f'<stop offset="{o}" stop-color="{c}"' + (f' stop-opacity="{a}"' if a is not None else '') + '/>' for o, c, a in [(t + (None,))[:3] if len(t) == 2 else t for t in stops])
        fo = f' fx="{fx}" fy="{fy}"' if fx is not None else ''
        self.defs.append(f'<radialGradient id="{i}" gradientUnits="{units}" cx="{cx}" cy="{cy}" r="{r}"{fo}>{s}</radialGradient>')
        return f'url(#{i})'

    def clip(self, d):
        i = self.uid('cp')
        self.defs.append(f'<clipPath id="{i}"><path d="{d}"/></clipPath>')
        return i

    def hatchpat(self, ang, gap, w, c, op):
        k = (ang, gap, w, c, op)
        if k not in self.pat:
            i = self.uid('ht')
            self.defs.append(f'<pattern id="{i}" patternUnits="userSpaceOnUse" width="{gap}" height="{gap}" patternTransform="rotate({ang})">'
                             f'<line x1="0" y1="0" x2="0" y2="{gap}" stroke="{c}" stroke-width="{w}" stroke-opacity="{op}"/></pattern>')
            self.pat[k] = i
        return self.pat[k]

    # ---- adli grup (Inkscape/Krita'da katman gibi gorunur)
    @contextmanager
    def grup(self, gid):
        self.out.append(f'<g id="{gid}" inkscape:groupmode="layer" inkscape:label="{gid}">')
        yield
        self.out.append('</g>')

    def kenar_isik(self, d, renk='#ffc0d8', dx=-5, dy=1.5, op=.75):
        """arkadan gelen (gokyuzu) kenar isigi: sekil eksi kaydirilmis sekil = ince hilal"""
        i = self.uid('mk')
        self.defs.append(f'<mask id="{i}" maskUnits="userSpaceOnUse" x="-4000" y="-4000" width="8000" height="8000"><path d="{d}" fill="#fff"/><path d="{d}" fill="#000" transform="translate({dx},{dy})"/></mask>')
        self.cur['wash'].append(f'<path d="{d}" fill="{renk}" opacity="{op}" mask="url(#{i})"/>')

    # ---- katman
    @contextmanager
    def layer(self, box=None, tf='', ws=2.3, blend=None, op=None, clip=None, soft=None):
        L = {'wash': [], 'ink': [], 'over': [], 'box': box or (0, 0, self.w, self.h), 'tf': tf, 'ws': ws, 'blend': blend, 'op': op, 'clip': clip, 'soft': soft}
        prev = self.cur
        self.cur = L
        yield L
        self._flush(L)
        self.cur = prev

    def _flush(self, L):
        if not (L['wash'] or L['ink'] or L['over']): return
        fid = self.uid('ik')
        if not self.temiz:
            self.defs.append(murekkep_filtresi(fid, L['box'], 3 + (self.n * 7) % 40, L['ws']))
        st = ''
        if L['blend']: st += f"mix-blend-mode:{L['blend']};"
        if L['op'] is not None: st += f"opacity:{L['op']};"
        sf = f' filter="url(#b{L["soft"]})"' if L.get('soft') else ''
        g = '<g' + (f' transform="{L["tf"]}"' if L['tf'] else '') + (f' style="{st}"' if st else '') + sf + '>'
        g += ''.join(L['wash'])
        if L['ink']:
            g += ''.join(L['ink']) if self.temiz else f'<g filter="url(#{fid})">' + ''.join(L['ink']) + '</g>'
        g += ''.join(L['over']) + '</g>'
        if L.get('clip'): g = f'<g clip-path="url(#{L["clip"]})">{g}</g>'
        self.out.append(g)

    def cut(self):
        """katman icinde simdiye kadar cizilenleri bitir: sonrakinin boyasi bunlarin murekkebini ortsun (arkada kalan cizgi gorunmesin)"""
        L = self.cur
        self._flush(L)
        L['wash'], L['ink'], L['over'] = [], [], []

    # ---- cizim ilkelleri (gecerli katmana)
    def fill(self, d, color, size='m', op=1.0, blend=None, clip=None, to='wash'):
        st = ''
        if blend: st += f'mix-blend-mode:{blend};'
        cp = f' clip-path="url(#{clip})"' if clip else ''
        if self.temiz and size in WC:
            # temiz mod: boya puruzsuz (filtresiz); buyuk golge/isik lekeleri yumusak kalir
            fid = 'b8' if (size in ('l', 'xl') and blend in ('multiply', 'screen')) else None
        else:
            fid = ('wc_' + size) if size in WC else size
        fa = f' filter="url(#{fid})"' if fid else ''
        self.cur[to].append(f'<path d="{d}" fill="{color}" opacity="{op}"{fa}{cp}' + (f' style="{st}"' if st else '') + '/>')

    def line(self, d, w=1.3, c=INK, op=1.0, dash=None, cap='round', clip=None, pen=False):
        cp = f' clip-path="url(#{clip})"' if clip else ''
        if self.temiz:
            w = w * self.lw
            pen = False
        if pen:
            self.cur['ink'].append(f'<path d="{d}" fill="none" stroke="#7d6c86" stroke-width="{max(.6, w * .55):.2f}" stroke-opacity=".42" stroke-linecap="round" transform="translate(1.1,-.9) rotate(.18)"/>')
        da = f' stroke-dasharray="{dash}"' if dash else ''
        self.cur['ink'].append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-opacity="{op}" stroke-linecap="{cap}" stroke-linejoin="round"{da}{cp}/>')

    def shape(self, d, color, w=1.3, size='m', op=1.0, c=INK, lop=1.0, pen=False):
        self.fill(d, color, size, op)
        self.line(d, w, c, lop, pen=pen)

    def shade(self, d, color, clip_d=None, op=.4, size='s', blend='multiply'):
        cp = self.clip(clip_d) if clip_d else None
        self.fill(d, color, size, op, blend, cp)

    def light(self, d, color='#fff3d6', clip_d=None, op=.55, size='s', blend=None):
        cp = self.clip(clip_d) if clip_d else None
        self.fill(d, color, size, op, blend, cp)

    def hatch(self, d, ang=40, gap=5, w=.9, op=.5, c=INK, clip_d=None):
        if self.temiz: return       # temiz modda tarama cizgisi yok
        pid = self.hatchpat(ang, gap, w, c, op)
        cp = f' clip-path="url(#{self.clip(clip_d)})"' if clip_d else ''
        self.cur['ink'].append(f'<path d="{d}" fill="url(#{pid})"{cp}/>')

    def text(self, x, y, s, size=40, fill='#f7e7c0', stroke=INK, sw=1.4, anchor='middle', rot=0, weight='bold', fam='Liberation Serif, DejaVu Serif, serif', ls=2, style='italic', to='ink'):
        t = f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="{fam}" font-weight="{weight}" font-style="{style}" font-size="{size}" letter-spacing="{ls}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" paint-order="stroke" stroke-linejoin="round"' + (f' transform="rotate({rot} {x} {y})"' if rot else '') + f'>{s}</text>'
        self.cur[to].append(t)

    def glow(self, cx, cy, r, color='#ffb45a', op=.7, blend='screen', ry=None):
        g = self.rad([(0, color, 1), (.45, color, .35), (1, color, 0)], .5, .5, .5)
        ry = ry or r
        self.cur['over'].append(f'<ellipse cx="{cx}" cy="{cy}" rx="{r}" ry="{ry}" fill="{g}" opacity="{op}" style="mix-blend-mode:{blend}"/>')

    def dots(self, pts, color=INK, r=1.2, op=.8, to='ink'):
        self.cur[to].append(''.join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r * s:.2f}" fill="{color}" opacity="{op}"/>' for x, y, s in pts))

    def raw(self, svg, to='over'):
        self.cur[to].append(svg)

    # ---- cikti
    def svg(self, cerceve=True, kenar=(70, 56, 1780, 984)):
        d = filtre_tanimlari(self.yog)
        d += '<radialGradient id="vin" cx=".5" cy=".5" r=".75"><stop offset=".55" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#6a4a66" stop-opacity=".42"/></radialGradient>'
        d += '\n'.join(self.defs)
        body = ''.join(self.out)
        x, y, w, h = kenar
        mk = (f'<mask id="cerceve" maskUnits="userSpaceOnUse" x="0" y="0" width="{self.w}" height="{self.h}"><rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#fff" filter="url(#kenar)"/></mask>' if cerceve else '')
        paper = (f'<rect width="{self.w}" height="{self.h}" fill="{PAPER}"/>'
                 f'<rect width="{self.w}" height="{self.h}" filter="url(#leke)" style="mix-blend-mode:multiply" opacity=".35"/>')
        tex = (f'<rect width="{self.w}" height="{self.h}" filter="url(#kagit)" style="mix-blend-mode:multiply" opacity=".36"/>'
               f'<rect width="{self.w}" height="{self.h}" fill="url(#vin)" style="mix-blend-mode:multiply"/>')
        if self.temiz:
            return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}">'
                    f'<defs>{d}</defs><rect width="{self.w}" height="{self.h}" fill="{self.bg}"/>' + body + ''.join(self.ek) + '</svg>')
        return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}">'
                f'<defs>{d}{mk}</defs>{paper}' + (f'<g mask="url(#cerceve)">{body}</g>' if cerceve else body) + ''.join(self.ek) + tex + '</svg>')
