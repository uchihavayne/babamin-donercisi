"""Baslik / acilis arayuz varliklari (kodla cizilmis): dugme cerceveleri (dugme.png) + AION logosu (aion*.png).

Hepsi mantik cozunurlukte cizilir, 2 kat buyutulur (en yakin komsu): oyunun ve sahnenin piksel izgarasina birebir uyar.
Logo harfleri icin sistem fontu (DejaVu Serif Bold) yalnizca sekil kalibi olarak kullanilir; cikti yumusatmasiz (1 bit) maskedir,
altin dolgu, kabartma, kontur ve golge bu dosyada cizilir.
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from piksel import yazi_maske

FONT_SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"


def _c(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


# ------------------------------------------------------------------ dugme
KIRMIZI_TON = {
    "kontur": _c("#2a0810"), "ic_cizgi": _c("#3c0a14"),
    "govde": _c("#b02a38"), "ust": [_c("#f0605a"), _c("#d8404a"), _c("#c23440")], "alt": [_c("#6a1422"), _c("#7e1a28")],
    "altin_ust": [_c("#ffe9a0"), _c("#f2bb42")], "altin_alt": [_c("#b8741a"), _c("#8c5412")], "altin_yan": [_c("#f6c850"), _c("#d29428")],
    "suslu": _c("#f6c850"), "suslu_ic": _c("#8a1c2a"), "suslu_orta": _c("#ffe9a0"),
}
KOYU_TON = {
    "kontur": _c("#120c1a"), "ic_cizgi": _c("#0e0a18"),
    "govde": _c("#2b2646"), "ust": [_c("#4a4170"), _c("#3a3360"), _c("#322c52")], "alt": [_c("#1d1a33"), _c("#221e3a")],
    "altin_ust": [_c("#e8c870"), _c("#c8983a")], "altin_alt": [_c("#8a6020"), _c("#6a4818")], "altin_yan": [_c("#d8b058"), _c("#b08030")],
    "suslu": _c("#c8983a"), "suslu_ic": _c("#1a1630"), "suslu_orta": _c("#e8c870"),
}


def dugme_ciz(w, h, ton, susluluk, kose=3):
    """w x h mantik px RGBA. Son satir yumusak golge. Yatay: orta sutun tek renk (oyun gererek cizer), kose / uc bolgeler suslenebilir.
    Dikey: ust 7 / alt 7 satir ayrintili, aradaki bant duz (oyun 9 dilim gererek cizer)."""
    g = np.zeros((h, w, 4), np.uint8)
    h2 = h - 1   # gorunur yukseklik (son satir golge)
    for y in range(h2):
        for x in range(w):
            d = min(x, y, w - 1 - x, h2 - 1 - y)
            d = min(d, x + y - kose, (w - 1 - x) + y - kose, x + (h2 - 1 - y) - kose, (w - 1 - x) + (h2 - 1 - y) - kose)
            if d < 0:
                continue
            ust_yarim = y < h2 / 2
            if d == 0:
                c = ton["kontur"]
            elif d in (1, 2):
                dy_ust, dy_alt = y, h2 - 1 - y
                if min(x, w - 1 - x) < min(dy_ust, dy_alt) and d <= 2 and min(x, w - 1 - x) == d:
                    c = ton["altin_yan"][d - 1]
                elif ust_yarim:
                    c = ton["altin_ust"][d - 1]
                else:
                    c = ton["altin_alt"][d - 1]
            elif d == 3:
                c = ton["ic_cizgi"]
            else:
                dalt = h2 - 1 - y
                if y == 4:
                    c = ton["ust"][0]
                elif y == 5:
                    c = ton["ust"][1]
                elif y == 6:
                    c = ton["ust"][2]
                elif dalt == 4:
                    c = ton["alt"][0]
                elif dalt == 5:
                    c = ton["alt"][1]
                else:
                    c = ton["govde"]
            g[y, x] = (*c, 255)
    # kose perçinleri (altin)
    for (px, py) in ((5, 5), (w - 6, 5), (5, h2 - 6), (w - 6, h2 - 6)):
        g[py, px] = (*ton["altin_ust"][0], 255)
    # golge satiri (altta, yari saydam)
    for x in range(kose, w - kose):
        g[h - 1, x] = (10, 4, 8, 120)
    if susluluk:
        r = 4 if h >= 30 else 3
        cy = h2 // 2
        for cx in (11, w - 12):
            for dy in range(-r, r + 1):
                for dx in range(-r, r + 1):
                    m = abs(dx) + abs(dy)
                    if m == r:
                        g[cy + dy, cx + dx] = (*ton["suslu"], 255)
                    elif m <= r - 2:
                        g[cy + dy, cx + dx] = (*ton["suslu_ic"], 255)
            g[cy, cx] = (*ton["suslu_orta"], 255)
    return g


def dugme_atlasi():
    """(116 x 101 mantik px) atlas ve oyunun bekledigi HD yerlesimi: kirmizi 0,0 / kirmizi_sade 0,66 / koyu 0,132 / koyu_sade 0,182"""
    at = np.zeros((116, 101, 4), np.uint8)

    def koy(y, g):
        at[y:y + g.shape[0], 0:g.shape[1]] = g

    koy(0, dugme_ciz(101, 32, KIRMIZI_TON, True))
    koy(33, dugme_ciz(101, 32, KIRMIZI_TON, False))
    koy(66, dugme_ciz(94, 24, KOYU_TON, True))
    koy(91, dugme_ciz(94, 24, KOYU_TON, False))
    return at


# ------------------------------------------------------------------ AION logosu
LW, LH = 341, 170


def _metin_maske(metin, font, takip=0, x_orta=LW // 2, y_ust=0):
    """yumusatmasiz harf maskesi, harfler arasi takip px"""
    im = Image.new("L", (LW, LH), 0)
    d = ImageDraw.Draw(im)
    d.fontmode = "1"
    gen = [d.textlength(ch, font=font) for ch in metin]
    toplam = sum(gen) + takip * (len(metin) - 1)
    x = x_orta - toplam / 2
    for ch, gw in zip(metin, gen):
        d.text((round(x), y_ust), ch, font=font, fill=255)
        x += gw + takip
    return np.asarray(im) > 0


def _kaydir(mk, dx, dy):
    o = np.zeros_like(mk)
    ys = slice(max(0, dy), LH + min(0, dy))
    yd = slice(max(0, -dy), LH + min(0, -dy))
    xs = slice(max(0, dx), LW + min(0, dx))
    xd = slice(max(0, -dx), LW + min(0, -dx))
    o[ys, xs] = mk[yd, xd]
    return o


def _genislet(mk, n=1):
    g = mk.copy()
    for _ in range(n):
        k = g.copy()
        k[1:] |= g[:-1]
        k[:-1] |= g[1:]
        k[:, 1:] |= g[:, :-1]
        k[:, :-1] |= g[:, 1:]
        g = k
    return g


ALTIN_BANT = [(0.00, _c("#fff4c0")), (0.12, _c("#ffd860")), (0.42, _c("#eeaa2c")), (0.52, _c("#a86a18")), (0.60, _c("#f4bc44")), (0.86, _c("#d08a22")), (1.01, _c("#a86a18"))]


def _altin_boya(rgba, mk):
    """mk bolgesini metalik altin bantlariyla boyar (ust acik, ortada koyu cizgi, alta dogru turuncu), kabartma kenarlariyla"""
    ys, xs = np.nonzero(mk)
    if len(ys) == 0:
        return
    top, bot = ys.min(), ys.max()
    for y, x in zip(ys, xs):
        t = (y - top) / max(1, bot - top)
        for lim, col in ALTIN_BANT:
            if t < lim:
                c = col
                break
        rgba[y, x] = (*c, 255)
    # kabartma: ust-sol kenar aydinlik, alt-sag kenar koyu
    sol = mk & ~_kaydir(mk, 1, 0)
    ust = mk & ~_kaydir(mk, 0, 1)
    sag = mk & ~_kaydir(mk, -1, 0)
    alt = mk & ~_kaydir(mk, 0, -1)
    for kenar, kat in ((sol | ust, 1.0), (sag | alt, 0.0)):
        yy, xx = np.nonzero(kenar)
        for y, x in zip(yy, xx):
            r, g, b, a = rgba[y, x]
            if kat:
                rgba[y, x] = (min(255, int(r * 1.12 + 22)), min(255, int(g * 1.12 + 22)), min(255, int(b * 1.1 + 22)), 255)
            else:
                rgba[y, x] = (int(r * 0.72), int(g * 0.7), int(b * 0.62), 255)


def logo_ciz():
    """(LH x LW x 4) uint8 -- AION madalyonu + laurel + AION + GAME STUDIO"""
    rgba = np.zeros((LH, LW, 4), np.uint8)
    gol = np.zeros((LH, LW), bool)
    # ---- harf maskeleri
    f_aion = ImageFont.truetype(FONT_SERIF, 54)
    f_a = ImageFont.truetype(FONT_SERIF, 30)
    aion = _metin_maske("AION", f_aion, takip=7, y_ust=62)
    # ---- madalyon
    cx, cy, R = LW // 2, 36, 25
    yy, xx = np.mgrid[0:LH, 0:LW]
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    dis = d <= R
    halka = (d <= R) & (d > R - 4)
    ic_cizgi = (d <= R - 5) & (d > R - 6)
    govde = d <= R - 6
    # ---- laurel dallari (sol / sag): madalyonun altindan iki yana kivrilan sap + alternatif yapraklar
    imL = Image.new("L", (LW, LH), 0)
    dL = ImageDraw.Draw(imL)
    Rl = 33.0

    def nokta(phi, yon):
        ar = np.radians(phi)
        return cx + yon * Rl * np.cos(np.radians(180 - phi)) * -1 * -1 if False else (cx + (Rl * np.cos(ar)) * (1 if yon < 0 else -1) * (1 if yon < 0 else -1), cy + Rl * np.sin(ar))

    for yon in (-1, 1):
        def ayna(px):
            return px if yon < 0 else 2 * cx - px
        pts = [(ayna(cx + Rl * np.cos(np.radians(p))), cy + Rl * np.sin(np.radians(p))) for p in np.linspace(98, 192, 40)]
        dL.line([(float(a_), float(b_)) for a_, b_ in pts], fill=255, width=1)
        for i, p in enumerate(np.linspace(104, 190, 9)):
            ar = np.radians(p)
            P = np.array([cx + Rl * np.cos(ar), cy + Rl * np.sin(ar)])
            n = np.array([np.cos(ar), np.sin(ar)])
            tg = np.array([-np.sin(ar), np.cos(ar)])
            for yuz in (1, -1):
                dr = n * yuz * np.cos(np.radians(40)) + tg * np.sin(np.radians(40))
                dr = dr / np.linalg.norm(dr)
                pp = np.array([-dr[1], dr[0]])
                L_, w_ = 7.0, 2.4
                tip = P + dr * L_
                orta = P + dr * L_ * 0.5
                poly = [P, orta + pp * w_, tip, orta - pp * w_]
                dL.polygon([(float(ayna(q[0])), float(q[1])) for q in poly], fill=255)
    laurel = np.asarray(imL) > 0
    laurel &= ~(d < R + 2)
    # ---- GAME STUDIO (yazi_maske, 5x7 yazi tipi, olcek 2)
    gs = yazi_maske("GAME STUDIO", olcek=2, aralik=1)
    gh, gw = gs.shape
    gs_mk = np.zeros((LH, LW), bool)
    gx = LW // 2 - gw // 2
    gy = 134
    gs_mk[gy:gy + gh, gx:gx + gw] = gs
    cizgi = np.zeros((LH, LW), bool)
    for y in (gy + 9, gy + 10):
        cizgi[y, gx - 52:gx - 8] = True
        cizgi[y, gx + gw + 8:gx + gw + 52] = True
    # ---- boyama sirasi: golge -> kontur -> altin
    hepsi = aion | halka | ic_cizgi | laurel | gs_mk | cizgi
    golge = _kaydir(hepsi, 2, 3) & ~hepsi
    rgba[golge] = (8, 4, 4, 150)
    kont = _genislet(aion | halka | laurel, 2) & ~(aion | halka | laurel | govde)
    rgba[kont] = (*_c("#2a1206"), 255)
    kont2 = _genislet(gs_mk | cizgi, 1) & ~(gs_mk | cizgi)
    rgba[kont2] = (*_c("#2a1206"), 255)
    # madalyon ici
    ys, xs = np.nonzero(govde)
    t = np.clip(d[ys, xs] / (R - 6), 0, 1)
    ic_ren = np.array([(0x30, 0x22, 0x58), (0x24, 0x18, 0x44), (0x16, 0x0e, 0x2c)], np.float32)
    idx = np.clip((t * 2.99).astype(int), 0, 2)
    rgba[ys, xs, :3] = ic_ren[idx].astype(np.uint8)
    rgba[ys, xs, 3] = 255
    _altin_boya(rgba, halka)
    rgba[ic_cizgi] = (*_c("#a86a18"), 255)
    _altin_boya(rgba, laurel)
    # madalyondaki A
    a_mk = _metin_maske("A", f_a, y_ust=cy - 20)
    _altin_boya(rgba, a_mk & govde)
    _altin_boya(rgba, aion)
    # GAME STUDIO: duz acik krem-altin
    rgba[gs_mk] = (*_c("#ffe9a8"), 255)
    gs_alt = gs_mk & ~_kaydir(gs_mk, 0, -1)
    rgba[gs_alt] = (*_c("#e8b84a"), 255)
    rgba[cizgi] = (*_c("#e8b84a"), 255)
    return rgba


def logo_dosyalari(cikti):
    """aion.png (682x340), aion_hale.png (762x420, 40 px pay), aion_parilti.png (682x340)"""
    rgba = logo_ciz()
    im = Image.fromarray(rgba, "RGBA").resize((LW * 2, LH * 2), Image.NEAREST)
    im.save(os.path.join(cikti, "aion.png"), optimize=True)
    # hale: alfa -> bulaniklastir -> altin renkli yumusak isik
    pay = 40
    al = np.zeros((LH * 2 + 2 * pay, LW * 2 + 2 * pay), np.float32)
    al[pay:pay + LH * 2, pay:pay + LW * 2] = (np.asarray(im)[..., 3] > 0).astype(np.float32)
    ai = Image.fromarray((al * 255).astype(np.uint8))
    b1 = np.asarray(ai.filter(ImageFilter.GaussianBlur(16)), np.float32) / 255.0
    b2 = np.asarray(ai.filter(ImageFilter.GaussianBlur(6)), np.float32) / 255.0
    a = np.clip(b1 * 1.5 * 0.55 + b2 * 0.45 * 0.5, 0, 0.8)
    hale = np.zeros(al.shape + (4,), np.uint8)
    hale[..., 0] = 255
    hale[..., 1] = 188
    hale[..., 2] = 70
    hale[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(hale, "RGBA").save(os.path.join(cikti, "aion_hale.png"), optimize=True)
    # parilti: ayni sekil, beyaza yakin
    pr = np.asarray(im).copy().astype(np.float32)
    pr[..., :3] = pr[..., :3] * 0.35 + 255 * 0.65
    Image.fromarray(pr.astype(np.uint8), "RGBA").save(os.path.join(cikti, "aion_parilti.png"), optimize=True)
    return rgba


def dugme_dosyasi(cikti):
    at = dugme_atlasi()
    Image.fromarray(at, "RGBA").resize((at.shape[1] * 2, at.shape[0] * 2), Image.NEAREST).save(os.path.join(cikti, "dugme.png"), optimize=True)
