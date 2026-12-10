"""5x7 piksel yazi tipi (buyuk harf + rakam + Turkce) ve buyuk AION harfleri."""
import numpy as np
from arac import K, hexc, shade, mixc

_G = {}


def _def(ch, rows):
    _G[ch] = [r for r in rows.split('/')]


for ch, rows in {
    'A': "01110/10001/10001/11111/10001/10001/10001", 'B': "11110/10001/10001/11110/10001/10001/11110",
    'C': "01110/10001/10000/10000/10000/10001/01110", 'D': "11110/10001/10001/10001/10001/10001/11110",
    'E': "11111/10000/10000/11110/10000/10000/11111", 'F': "11111/10000/10000/11110/10000/10000/10000",
    'G': "01110/10001/10000/10111/10001/10001/01111", 'H': "10001/10001/10001/11111/10001/10001/10001",
    'I': "01110/00100/00100/00100/00100/00100/01110", 'J': "00111/00010/00010/00010/00010/10010/01100",
    'K': "10001/10010/10100/11000/10100/10010/10001", 'L': "10000/10000/10000/10000/10000/10000/11111",
    'M': "10001/11011/10101/10101/10001/10001/10001", 'N': "10001/11001/10101/10011/10001/10001/10001",
    'O': "01110/10001/10001/10001/10001/10001/01110", 'P': "11110/10001/10001/11110/10000/10000/10000",
    'Q': "01110/10001/10001/10001/10101/10010/01101", 'R': "11110/10001/10001/11110/10100/10010/10001",
    'S': "01111/10000/10000/01110/00001/00001/11110", 'T': "11111/00100/00100/00100/00100/00100/00100",
    'U': "10001/10001/10001/10001/10001/10001/01110", 'V': "10001/10001/10001/10001/10001/01010/00100",
    'W': "10001/10001/10001/10101/10101/11011/10001", 'X': "10001/10001/01010/00100/01010/10001/10001",
    'Y': "10001/10001/01010/00100/00100/00100/00100", 'Z': "11111/00001/00010/00100/01000/10000/11111",
    '0': "01110/10001/10011/10101/11001/10001/01110", '1': "00100/01100/00100/00100/00100/00100/01110",
    '2': "01110/10001/00001/00010/00100/01000/11111", '3': "11110/00001/00001/01110/00001/00001/11110",
    '4': "00010/00110/01010/10010/11111/00010/00010", '5': "11111/10000/11110/00001/00001/10001/01110",
    '6': "00110/01000/10000/11110/10001/10001/01110", '7': "11111/00001/00010/00100/01000/01000/01000",
    '8': "01110/10001/10001/01110/10001/10001/01110", '9': "01110/10001/10001/01111/00001/00010/01100",
    '.': "00000/00000/00000/00000/00000/00000/00100", ',': "00000/00000/00000/00000/00000/00100/01000",
    '-': "00000/00000/00000/11111/00000/00000/00000", '!': "00100/00100/00100/00100/00100/00000/00100",
    ':': "00000/00100/00000/00000/00000/00100/00000", '/': "00001/00010/00010/00100/01000/01000/10000",
    ' ': "00000/00000/00000/00000/00000/00000/00000", "'": "00100/00100/00000/00000/00000/00000/00000",
    '©': "01110/10001/10111/10101/10111/10001/01110", '+': "00000/00100/00100/11111/00100/00100/00000", '>': "10000/01000/00100/00010/00100/01000/10000",
    '<': "00001/00010/00100/01000/00100/00010/00001", '*': "00000/10101/01110/11111/01110/10101/00000",
}.items():
    _def(ch, rows)

TR = {'Â': ('A', 'circ'), 'â': ('A', 'circ'), 'Ç': ('C', 'cedil'), 'Ğ': ('G', 'breve'), 'İ': ('I', 'dot'), 'Ö': ('O', 'uml'), 'Ş': ('S', 'cedil'), 'Ü': ('U', 'uml'),
      'ç': ('C', 'cedil'), 'ğ': ('G', 'breve'), 'ı': ('I', None), 'ö': ('O', 'uml'), 'ş': ('S', 'cedil'), 'ü': ('U', 'uml')}


def glyph(ch):
    ch2 = ch
    acc = None
    if ch in TR:
        ch2, acc = TR[ch]
    elif ch.upper() != ch and ch.upper() in _G:
        ch2 = ch.upper()
    rows = _G.get(ch2, _G[' '])
    return rows, acc


def olc(s):
    return s.replace('i', 'İ') if False else s


def text_w(s, scale=1, sp=1):
    return len(s) * (5 + sp) * scale - sp * scale


def tr_ust(s):
    return s.replace('i', 'İ').replace('ı', 'I').upper()


def yaz(k, x, y, s, col, scale=1, sp=1, golge=None, kontur=None, al=255, tr=False):
    """Metni K'ya yazar (y = ust sat 'taban' ilk satir; aksanlar ustte/altta tasar)."""
    s = tr_ust(s) if tr else s.upper()
    # Turkce buyuk harf: i -> İ
    cx = x
    for ch in s:
        rows, acc = glyph(ch)
        def put(gx, gy, c):
            for dy in range(scale):
                for dx in range(scale):
                    k.px(cx + gx * scale + dx, y + gy * scale + dy, c, al)
        # golge / kontur
        if kontur is not None:
            for gy, r in enumerate(rows):
                for gx, b in enumerate(r):
                    if b == '1':
                        for ox in (-1, 0, 1):
                            for oy in (-1, 0, 1):
                                for dy in range(scale):
                                    for dx in range(scale):
                                        k.px(cx + gx * scale + dx + ox, y + gy * scale + dy + oy, kontur, al)
        if golge is not None:
            for gy, r in enumerate(rows):
                for gx, b in enumerate(r):
                    if b == '1':
                        for dy in range(scale):
                            for dx in range(scale):
                                k.px(cx + gx * scale + dx, y + gy * scale + dy + scale, golge, al)
        for gy, r in enumerate(rows):
            for gx, b in enumerate(r):
                if b == '1':
                    put(gx, gy, col)
        if acc == 'dot':
            put(2, -2, col)
        elif acc == 'uml':
            put(1, -2, col); put(3, -2, col)
        elif acc == 'breve':
            put(1, -2, col); put(2, -1, col); put(3, -2, col)
        elif acc == 'circ':
            put(2, -2, col); put(1, -1, col); put(3, -1, col)
        elif acc == 'cedil':
            put(2, 7, col); put(1, 8, col)
        cx += (5 + sp) * scale
    return cx - x


# ---------------------------------------------------------------- AION buyuk harfler
def _kalin_cizgi(k, pts, kal, c):
    for (x0, y0), (x1, y1) in zip(pts[:-1], pts[1:]):
        for ox in range(kal):
            k.line(x0 + ox, y0, x1 + ox, y1, c)


def aion_harf(ch, w=15, h=19, kal=4):
    """Buyuk, kalin piksel harf (beyaz maske) -> K (w x h). Renklendirme disarida."""
    k = K(w, h)
    c = (255, 255, 255)
    if ch == 'A':
        # iki egik bacak + kesik tepe + capraz cubuk
        for yy in range(h):
            t = yy / float(h - 1)
            cx = w / 2.0
            half = 2.2 + t * (w / 2.0 - 2.2)
            left = int(round(cx - half)); right = int(round(cx + half))
            k.hline(left, yy, kal, c)
            k.hline(right - kal, yy, kal, c)
        k.rect(3, int(h * 0.58), w - 6, 3, c)
        k.rect(5, 0, w - 10, 3, c)
    elif ch == 'I':
        k.rect(0, 0, w, 3, c); k.rect(0, h - 3, w, 3, c)
        k.rect((w - kal) // 2, 0, kal, h, c)
    elif ch == 'O':
        k.rect(2, 0, w - 4, h, c)
        k.rect(0, 2, w, h - 4, c)
        k.erase(kal, kal, w - 2 * kal, h - 2 * kal)
        k.erase(kal - 1, kal + 1, w - 2 * kal + 2, h - 2 * kal - 2)
    elif ch == 'N':
        k.rect(0, 0, kal, h, c); k.rect(w - kal, 0, kal, h, c)
        for yy in range(h):
            xx = int(round(kal - 1 + (w - 2 * kal + 2) * yy / float(h - 1)))
            k.hline(xx, yy, kal, c)
    return k


def altin(maske, t_isik=-1.0, ust='#fff4b8', orta='#ffcf4a', alt='#d98a1a', kenar='#6a3a0e', golge='#2a1408'):
    """Beyaz maske K -> altin gradyanli, kabartmali, konturlu K (2px buyur)."""
    h, w = maske.h, maske.w
    out = K(w + 4, h + 5)
    m = maske.a[..., 3] > 0
    # golge
    for yy in range(h):
        for xx in range(w):
            if m[yy, xx]:
                out.px(xx + 2 + 1, yy + 2 + 2, hexc(golge))
    # kontur
    for yy in range(h):
        for xx in range(w):
            if m[yy, xx]:
                for ox in (-1, 0, 1):
                    for oy in (-1, 0, 1):
                        out.px(xx + 2 + ox, yy + 2 + oy, hexc(kenar))
    # dolgu gradyan + kabartma
    for yy in range(h):
        t = yy / float(max(1, h - 1))
        col = mixc(hexc(ust), hexc(orta), min(1, t * 1.6)) if t < 0.5 else mixc(hexc(orta), hexc(alt), (t - 0.5) * 2)
        for xx in range(w):
            if m[yy, xx]:
                c = col
                if xx == 0 or not m[yy, xx - 1] or yy == 0 or not m[yy - 1, xx]:
                    c = shade(col, 1.18)
                if xx == w - 1 or not m[yy, xx + 1] or yy == h - 1 or not m[yy + 1, xx]:
                    c = shade(col, 0.8)
                out.px(xx + 2, yy + 2, c)
    return out
