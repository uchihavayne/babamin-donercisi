#!/usr/bin/env python3
"""Turşu simgelerini yeniden çizer.

28. TUR (kullanıcı: "bu pickle iconu olmamış yine hiç pickle gibi değil"): koyu zeytin kornişon (27. tur, --stil kornison) 13x10 mantıksal pikselde
okunmuyordu (koyu bir leke). Yeni varsayılan --stil kavanoz: TURŞU KAVANOZU (altın kapak, açık cam, tuzlu su, içinde dikey tümsekli yeşil turşular).
Gerçek boyutta (2x) ve komşu simgelerle (domates, biber, yoğurt) yan yana denendi; kavanoz biberle karışmıyor ve "turşu" için en çok bilinen işaret.
Üç boyut: büyük (mal / DEPO), orta (sipariş çipi), küçük (halka / mini). Çerçeveler yine komşu yoğurt parçalarından alınır.

27. TUR (kullanıcı: "şu görsel hiç pickle turşuya benzemiyor") — eski kornişon stili:

Eski turşu simgesi taze salatalıktı (parlak yeşil, pürüzsüz, koca bir dilim). Yenisi KORNİŞON turşusudur: koyu zeytin yeşili, tümsekli
kabuk (açık nokta + altında koyu gölge noktası), yuvarlak uçlar, yanında kesilmiş bir dilim (açık sarı-yeşil et, çekirdek halkası).
Atlas parçaları AYNI dikdörtgenlerde ve aynı sabit noktalarla (atlas.json DEĞİŞMEZ) yeniden çizilir; kare / halka çerçeveleri komşu
simgelerden (yoğurt) alınır, böylece Blender gerekmez ve çerçeve piksel piksel aynı kalır:

  assets/remake/ikon/atlas.png
    ikon_mal_pickle       26x21  hazırlık şeridindeki malzeme simgesi (1 px koyu kontur, alfa 140; diğer mal_* gibi)
    ikon_cip_pickle       32x30  sipariş balonundaki "istiyor" çipi (krem kare, konturlu kare, simge konturlu DEĞİL)
    ikon_cip_pickle_yok   32x30  "istemiyor" çipi (pembe kare + kırmızı çapraz çizgi simgenin ÜSTÜNDE)
    ikon_yok_pickle       26x26  eski tip "istemiyorum" halkası (kırmızı halka + çapraz, küçük simge)
    ikon_pickle           25x12  küçük liste / telefon simgesi (1 px koyu kontur)

Kullanım (proje kökünden):  python3 tools/ikon_tursu.py [--stil kavanoz|kornison] [--onizleme DOSYA.png] [--kuru]
Gereken: Pillow. Atlas PNG'sini yerinde günceller; sonra `godot --headless --path . --import` çalıştırın (paketle.sh yapar).
Tekrarlanabilir: aynı girdi -> aynı çıktı (rastgele sayı yok); komşu çerçeve parçalarına (yoğurt) dokunulmaz, bu yüzden betik
istediğiniz kadar çalıştırılabilir. Tasarım için görsel referans: PixelFood (CC0, rakkarage) "Pickle" simgesi — koyu zeytin gövde,
tümsekli doku. Piksel verisi kopyalanmadı; kendi sprite çizim tarzımızda (1 px kontur, 3 bantlı gölge) yeniden çizildi.
"""
import argparse
import json
import math
import os
import sys

from PIL import Image

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ATLAS_PNG = os.path.join(KOK, "assets", "remake", "ikon", "atlas.png")
ATLAS_JSON = os.path.join(KOK, "assets", "remake", "ikon", "atlas.json")

PAL = {
    "k0": (0x1e, 0x14, 0x0c),                                   # kontur (diğer mal_* simgeleriyle aynı)
    "g_isik": (0x8f, 0x9d, 0x3a), "g_orta": (0x68, 0x78, 0x26), "g_koyu": (0x49, 0x58, 0x19), "g_gol": (0x32, 0x3f, 0x10),
    "tum_k": (0x2a, 0x36, 0x0c), "tum_a": (0xb9, 0xc5, 0x5c),
    "rim": (0x4f, 0x5e, 0x1c), "rim_k": (0x36, 0x42, 0x12), "rim_i": (0x86, 0x98, 0x34),
    "et": (0xd2, 0xd9, 0x84), "et_a": (0xe6, 0xea, 0xa6), "tohum": (0xf4, 0xf5, 0xcc),
}

# komşu çerçeveler (yoğurt çipi / halkası) için çerçeve renkleri: bunların DIŞINDAKİ her piksel "simge" sayılıp silinir
KREM_CERCEVE = {(107, 82, 54, 110), (210, 194, 158, 255), (231, 222, 195, 255), (248, 241, 222, 255), (176, 157, 120, 255)}
KREM_DOLGU = (231, 222, 195, 255)
PEMBE_CERCEVE = {(107, 58, 38, 110), (224, 179, 151, 255), (244, 211, 188, 255), (253, 233, 220, 255), (192, 142, 116, 255), (216, 72, 58, 255)}
PEMBE_DOLGU = (244, 211, 188, 255)
HALKA_CERCEVE = {(74, 14, 10, 120), (192, 40, 28, 255), (142, 28, 20, 255), (226, 72, 58, 255), (109, 26, 18, 255), (247, 239, 220, 255)}
HALKA_DOLGU = (247, 239, 220, 255)
KONTUR_ALFA = 140
CAPRAZ_RENK = (216, 72, 58, 255)       # "istemiyor" çipindeki çapraz çizgi (eski turşu çipinden ölçüldü)
MINI_KONTUR = (43, 31, 20, 150)        # eski ikon_pickle'in kontur rengi (liste simgeleri biraz daha koyu / opak)


def kapsul(px, py, yol):
    """(px,py) noktasının kırık çizgi yoluna en yakın uzaklığı, yol boyunca oranı t (0..1) ve yan işareti (-1..1)."""
    en = (1e9, 0.0, 0.0)
    uz = []
    toplam = 0.0
    for i in range(len(yol) - 1):
        l = math.dist(yol[i], yol[i + 1])
        uz.append(l)
        toplam += l
    kat = 0.0
    for i in range(len(yol) - 1):
        (x0, y0), (x1, y1) = yol[i], yol[i + 1]
        dx, dy = x1 - x0, y1 - y0
        l2 = dx * dx + dy * dy
        t = max(0.0, min(1.0, ((px - x0) * dx + (py - y0) * dy) / l2)) if l2 else 0.0
        cx, cy = x0 + t * dx, y0 + t * dy
        d = math.hypot(px - cx, py - cy)
        if d < en[0]:
            yan = (px - cx) * (-dy) + (py - cy) * dx
            en = (d, (kat + t * uz[i]) / toplam, yan / (math.sqrt(l2) or 1.0))
        kat += uz[i]
    return en


def yaricap_t(t, r0):
    """uçlar yuvarlak, orta biraz kalın: sivri uçsuz bir kornişon"""
    return r0 * (0.80 + 0.20 * math.sin(math.pi * min(1.0, max(0.0, t * 0.92 + 0.04))))


def govde(W, H, yol, r0, tum):
    out = {}
    for y in range(H):
        for x in range(W):
            d, t, yan = kapsul(x + 0.5, y + 0.5, yol)
            r = yaricap_t(t, r0)
            if d > r:
                continue
            g = yan / max(r, 0.01)
            kenar = d / r
            if g > 0.30 and kenar > 0.30:
                renk = "g_isik"
            elif g < -0.40 and kenar > 0.45:
                renk = "g_koyu"
            else:
                renk = "g_orta"
            if kenar > 0.88 and g < -0.1:
                renk = "g_gol"
            out[(x, y)] = renk
    for (tx, ty, tur) in tum:
        if (tx, ty) in out:
            out[(tx, ty)] = "tum_k" if tur == "k" else "tum_a"
    return out


def tumsekler(yol, r0, aralik):
    """gövde üstünde düzenli (yarım adım kaydırılmış) tümsek ızgarası: açık nokta + sağ-altında koyu gölge noktası"""
    out = []
    x0 = min(p[0] for p in yol) - r0
    x1 = max(p[0] for p in yol) + r0
    y0 = min(p[1] for p in yol) - r0
    y1 = max(p[1] for p in yol) + r0
    j = 0
    y = y0
    while y < y1:
        x = x0 + (aralik / 2 if j % 2 else 0.0)
        while x < x1:
            d, t, yan = kapsul(x + 0.5, y + 0.5, yol)
            if d < yaricap_t(t, r0) - 1.4:
                ix, iy = int(x), int(y)
                out.append((ix, iy, "a"))
                out.append((ix + 1, iy + 1, "k"))
            x += aralik
        y += aralik * 0.85
        j += 1
    return out


def dilim(cx, cy, R, tohum=True):
    out = {}
    n = int(R) + 2
    for y in range(int(cy - n), int(cy + n) + 1):
        for x in range(int(cx - n), int(cx + n) + 1):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d > R:
                continue
            if d > R - 1.15:
                out[(x, y)] = "rim_k" if (x + y) % 3 else "rim"
            elif d > R - 2.1:
                out[(x, y)] = "rim_i" if (x + 0.5 - cx) + (y + 0.5 - cy) < 0 else "rim"
            else:
                out[(x, y)] = "et"
    if tohum and R >= 4.5:
        for k in range(6):
            a = k * math.pi / 3 + 0.35
            out[(int(cx + math.cos(a) * (R - 3.2)), int(cy + math.sin(a) * (R - 3.2)))] = "tohum"
        for (x, y) in [(int(cx), int(cy)), (int(cx) - 1, int(cy) - 1)]:
            out[(x, y)] = "et_a"
    elif tohum:
        out[(int(cx), int(cy))] = "tohum"
    return out


def boya(W, H, katmanlar):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    for kat in katmanlar:
        for (x, y), ad in kat.items():
            if 0 <= x < W and 0 <= y < H:
                c = PAL[ad]
                px[x, y] = (c[0], c[1], c[2], 255)
    return img


def kontur(img, renk=None, alfa=KONTUR_ALFA):
    W, H = img.size
    src = img.load()
    out = img.copy()
    o = out.load()
    c = renk or (PAL["k0"][0], PAL["k0"][1], PAL["k0"][2], alfa)
    for y in range(H):
        for x in range(W):
            if src[x, y][3] > 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < W and 0 <= ny < H and src[nx, ny][3] > 200:
                    o[x, y] = c
                    break
    return out


def tursu(W, H, olcek=1.0, kontur_var=True, ofs=(1.0, 1.0), aralik=3.0, mini=False):
    """kornişon + kesik dilim. olcek: 1.0 = 24x19 piksellik içerik (26x21 parçada konturla)"""
    if mini:
        yol = [(5.2, 5.0), (9.4, 5.8), (13.4, 6.2)]
        r0 = 3.5
        dil = (18.8, 6.2, 4.5)
    else:
        yol = [(5.2, 5.0), (9.8, 7.4), (14.6, 9.0)]
        r0 = 5.2
        dil = (19.6, 14.4, 5.5)
        yol = [(x * olcek, y * olcek) for x, y in yol]
        r0 *= olcek
        dil = (dil[0] * olcek, dil[1] * olcek, dil[2] * olcek)
    yol = [(x + ofs[0] - 1.0, y + ofs[1] - 1.0) for x, y in yol]
    dil = (dil[0] + ofs[0] - 1.0, dil[1] + ofs[1] - 1.0, dil[2])
    tum = tumsekler(yol, r0, aralik)
    g = govde(W, H, yol, r0, tum)
    # gövde ucunda koyu "çiçek ucu" (kornişon sapı)
    if not mini and olcek >= 0.9:
        x, y = yol[0]
        g[(int(x) - 3, int(y) - 1)] = "g_gol"
        g[(int(x) - 3, int(y))] = "g_gol"
    d = dilim(*dil)
    img = boya(W, H, [g, d])
    return kontur(img, (MINI_KONTUR if mini else None)) if kontur_var else img


KAV = {
    "cam": (0xe2, 0xf1, 0xf2), "cam_k": (0xa9, 0xc9, 0xd2), "cam_i": (0xff, 0xff, 0xff),
    "kap": (0xe2, 0xa9, 0x2f), "kap_k": (0xa0, 0x6c, 0x18), "kap_i": (0xf6, 0xd4, 0x6a), "kap_o": (0xc8, 0x8a, 0x22),
    "sal": (0xe6, 0xee, 0xa8), "sal_k": (0xcb, 0xd8, 0x80),
    "t_isik": (0x86, 0xc9, 0x3c), "t_orta": (0x4f, 0x9a, 0x28), "t_koyu": (0x2f, 0x6a, 0x1a), "t_tum": (0xc8, 0xee, 0x7a),
}


def _kapsul_dikey(p, W, H, x0, x1, y0, y1):
    """dikey kapsül (turşu): sol yarı açık, sağ yarı koyu, ortada tümsek noktaları"""
    r = (x1 - x0) / 2.0
    cx = (x0 + x1) / 2.0
    ya, yb = y0 + r, y1 - r
    for y in range(max(0, int(y0)), min(H, int(y1) + 1)):
        for x in range(max(0, int(x0)), min(W, int(x1) + 1)):
            px, py = x + 0.5, y + 0.5
            if px < x0 or px > x1 or py < y0 or py > y1:
                continue
            t = max(0.0, min(1.0, (py - ya) / (yb - ya))) if yb > ya else 0.0
            cy = ya + t * (yb - ya)
            d = math.hypot(px - cx, py - cy)
            if d > r:
                continue
            yan = (px - cx) / r
            ad = "t_isik" if yan < -0.30 else ("t_koyu" if yan > 0.45 else "t_orta")
            p[x, y] = KAV[ad] + (255,)
    for yy in range(int(y0) + 2, int(y1) - 1, 3):
        xx = int(cx) + (1 if ((yy - int(y0)) // 3) % 2 else 0)
        if x0 <= xx <= x1 and p[xx, yy][3] > 0:
            p[xx, yy] = KAV["t_tum"] + (255,)


def kavanoz(W, H, gw, gh, ofs=(0, 0), kontur_var=True, kontur_alfa=KONTUR_ALFA, kontur_renk=None):
    """Turşu kavanozu. gw: cam gövde genişliği, gh: kapak dahil toplam yükseklik (piksel). W x H tuvale ofs ile yerleşir."""
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    p = img.load()
    ox, oy = ofs
    kap_h = 3 if gh >= 13 else 2
    boyun = 1
    gov_h = gh - kap_h - boyun
    # gövde: dikdörtgen (köşeler 1 px kırık), boyun: 2 px içeride, kapak: boyun genişliğinde
    gx0, gx1 = ox, ox + gw - 1
    gy0 = oy + kap_h + boyun
    gy1 = oy + gh - 1
    for y in range(gy0, gy1 + 1):
        for x in range(gx0, gx1 + 1):
            if (y == gy0 or y == gy1) and (x == gx0 or x == gx1):
                continue
            p[x, y] = KAV["cam"] + (255,)
    for y in range(oy + kap_h, gy0):
        for x in range(gx0 + 1, gx1):
            p[x, y] = KAV["cam"] + (255,)
    for y in range(oy, oy + kap_h):
        for x in range(gx0 + 1, gx1):
            ad = "kap_i" if y == oy else ("kap_k" if y == oy + kap_h - 1 else "kap")
            p[x, y] = KAV[ad] + (255,)
    if kap_h >= 3:
        p[gx0 + 2, oy + 1] = KAV["kap_i"] + (255,)
    # tuzlu su (gövdenin içi, üstte 1 px hava)
    sy0 = gy0 + (2 if gov_h >= 9 else 1)
    for y in range(sy0, gy1):
        for x in range(gx0 + 1, gx1):
            p[x, y] = KAV["sal_k" if y == sy0 else "sal"] + (255,)
    # turşular: dikey, 3 (geniş) ya da 2 (dar); ortadaki biraz kısa
    iw = gx1 - gx0 - 1                      # su genişliği
    n = 3 if gw >= 16 else 2
    pw = max(2, (iw - 2 - (n - 1)) // n)
    ust = sy0 + 1
    alt = gy1 - 1
    toplam = n * pw + (n - 1)
    x = gx0 + 1 + (iw - toplam) // 2
    for i in range(n):
        y0 = ust + (2 if (n == 3 and i == 1) else 0)
        _kapsul_dikey(p, W, H, x, x + pw - 0.01, y0, alt + 0.99)
        x += pw + 1
    # cam parlaması (sol kenar) ve alt kenar gölgesi
    for y in range(gy0 + 1, gy1 - 1):
        if p[gx0 + 1, y][0:3] in (KAV["sal"], KAV["sal_k"]):
            p[gx0 + 1, y] = KAV["cam_i"] + (255,)
    for x in range(gx0 + 1, gx1):
        p[x, gy1] = KAV["cam_k"] + (255,)
    if kontur_var:
        return kontur(img, kontur_renk, kontur_alfa)
    return img


def bbox(img):
    px = img.load()
    xs, ys = [], []
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    return min(xs), min(ys), max(xs), max(ys)


def parca_kes(atlas, adlar, ad):
    x, y, w, h = adlar[ad][:4]
    return atlas.crop((x, y, x + w, y + h)), (x, y, w, h)


def cerceve(atlas, adlar, komsu, cerceve_renkleri, dolgu):
    """komşu parçadaki simgeyi siler (çerçeve rengi olmayan her piksel -> dolgu): geriye yalnız çerçeve / çapraz çizgi kalır"""
    p, _ = parca_kes(atlas, adlar, komsu)
    px = p.load()
    for y in range(p.size[1]):
        for x in range(p.size[0]):
            c = px[x, y]
            if c[3] > 0 and c not in cerceve_renkleri:
                px[x, y] = dolgu
    return p


def capraz_ekle(cerc):
    """32x30 "istemiyor" çipinin çapraz çizgisi (5 px kalınlıkta, sağ-üstten sol-alta): simgenin ÜSTÜNE çizilir. Komşu yoğurt çipinde çizgi
    simgenin ALTINDA kalıp ortadan koptuğu için çerçeveden alınamaz; eski turşu çipindeki bant ölçülüp çözümsel yazıldı:
    29 <= x+y <= 33 ve -17 <= x-y <= 17."""
    cp = cerc.load()
    for y in range(cerc.size[1]):
        for x in range(cerc.size[0]):
            if 29 <= x + y <= 33 and -17 <= x - y <= 17:
                cp[x, y] = CAPRAZ_RENK
    return cerc


def yapistir(cerc, spr, merkez, dolgu):
    """simgeyi çerçevenin DOLGU piksellerine yapıştırır (çapraz çizgi / kenar simgenin üstünde kalır); merkez: simge kutusunun merkezi"""
    bx0, by0, bx1, by1 = bbox(spr)
    w, h = bx1 - bx0 + 1, by1 - by0 + 1
    ox = int(round(merkez[0] - w / 2.0)) - bx0
    oy = int(round(merkez[1] - h / 2.0)) - by0
    cp = cerc.load()
    sp = spr.load()
    for y in range(spr.size[1]):
        for x in range(spr.size[0]):
            c = sp[x, y]
            if c[3] == 0:
                continue
            tx, ty = x + ox, y + oy
            if 0 <= tx < cerc.size[0] and 0 <= ty < cerc.size[1] and cp[tx, ty] == dolgu:
                cp[tx, ty] = (c[0], c[1], c[2], 255)
    return cerc


def uret_kavanoz(atlas, adlar):
    """28. tur: turşu kavanozu (büyük: mal / DEPO, orta: sipariş çipi, küçük: halka / mini)"""
    out = {}
    out["ikon_mal_pickle"] = kavanoz(26, 21, 18, 19, ofs=(4, 1))
    krem = cerceve(atlas, adlar, "ikon_cip_yogurt", KREM_CERCEVE, KREM_DOLGU)
    orta = kavanoz(26, 21, 16, 17, ofs=(5, 2), kontur_var=False)
    out["ikon_cip_pickle"] = yapistir(krem, orta, (15.5, 16.0), KREM_DOLGU)
    pembe = cerceve(atlas, adlar, "ikon_cip_yogurt_yok", PEMBE_CERCEVE, PEMBE_DOLGU)
    out["ikon_cip_pickle_yok"] = capraz_ekle(yapistir(pembe, orta, (15.5, 16.0), PEMBE_DOLGU))
    halka = cerceve(atlas, adlar, "ikon_yok_yogurt", HALKA_CERCEVE, HALKA_DOLGU)
    out["ikon_yok_pickle"] = yapistir(halka, kavanoz(26, 21, 11, 13, ofs=(7, 4), kontur_var=False), (12.5, 14.5), HALKA_DOLGU)
    out["ikon_pickle"] = kavanoz(25, 12, 9, 10, ofs=(8, 1), kontur_renk=MINI_KONTUR, kontur_alfa=150)
    return out


def uret(atlas, adlar, stil="kavanoz"):
    """{parça adı: Image} — yeni turşu parçaları"""
    if stil == "kavanoz":
        return uret_kavanoz(atlas, adlar)
    out = {}
    out["ikon_mal_pickle"] = tursu(26, 21)
    # sipariş çipi: eski simge (5,8)-(25,24) -> merkez (15,16); yeni simge biraz küçük (0.92) ki çerçevede rahat dursun
    krem = cerceve(atlas, adlar, "ikon_cip_yogurt", KREM_CERCEVE, KREM_DOLGU)
    out["ikon_cip_pickle"] = yapistir(krem, tursu(26, 21, 0.92, kontur_var=False), (15.5, 16.0), KREM_DOLGU)
    pembe = cerceve(atlas, adlar, "ikon_cip_yogurt_yok", PEMBE_CERCEVE, PEMBE_DOLGU)
    out["ikon_cip_pickle_yok"] = capraz_ekle(yapistir(pembe, tursu(26, 21, 0.92, kontur_var=False), (15.5, 16.0), PEMBE_DOLGU))
    # eski halka: simge (5,10)-(19,20) -> merkez (12,15)
    halka = cerceve(atlas, adlar, "ikon_yok_yogurt", HALKA_CERCEVE, HALKA_DOLGU)
    out["ikon_yok_pickle"] = yapistir(halka, tursu(26, 21, 0.60, kontur_var=False, aralik=3.0), (12.5, 15.0), HALKA_DOLGU)
    out["ikon_pickle"] = tursu(25, 12, mini=True)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--onizleme", help="yeni parçaların büyütülmüş önizlemesini bu PNG dosyasına yaz")
    ap.add_argument("--kuru", action="store_true", help="atlası yazma, yalnız üret ve (varsa) önizle")
    ap.add_argument("--stil", choices=["kavanoz", "kornison"], default="kavanoz", help="kavanoz (28. tur, varsayılan) ya da kornison (27. tur)")
    a = ap.parse_args()
    adlar = json.load(open(ATLAS_JSON, encoding="utf-8"))["parca"]
    atlas = Image.open(ATLAS_PNG).convert("RGBA")
    yeni = uret(atlas, adlar, a.stil)
    for ad, im in yeni.items():
        w, h = adlar[ad][2], adlar[ad][3]
        if im.size != (w, h):
            sys.exit("%s: boyut %s, atlas.json %dx%d" % (ad, im.size, w, h))
    if a.onizleme:
        Z = 10
        n = len(yeni)
        W = sum(im.size[0] * Z + 2 * Z for im in yeni.values()) + 2 * Z
        H = max(im.size[1] for im in yeni.values()) * Z + 4 * Z
        sayfa = Image.new("RGBA", (W, H), (74, 56, 42, 255))
        x = 2 * Z
        for ad, im in yeni.items():
            sayfa.alpha_composite(im.resize((im.size[0] * Z, im.size[1] * Z), Image.NEAREST), (x, 2 * Z))
            x += im.size[0] * Z + 2 * Z
        sayfa.convert("RGB").save(a.onizleme)
        print("önizleme:", a.onizleme)
    if a.kuru:
        print("kuru çalıştırma: atlas yazılmadı")
        return
    for ad, im in yeni.items():
        x, y, w, h = adlar[ad][:4]
        atlas.paste(im, (x, y))
    atlas.save(ATLAS_PNG, optimize=True)
    print("güncellendi:", ", ".join(yeni))


if __name__ == "__main__":
    main()
