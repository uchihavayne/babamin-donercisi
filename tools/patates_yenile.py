#!/usr/bin/env python3
"""Patates dokularini yeniden uretir (22. tur, kullanici: "patates hic patates gibi degil, uclari cok sivri").

Eski patates (Blender renderi) iki ucu sivri, limon / rugby topu gibiydi. Bu betik atlas parcalarini AYNI dikdortgenlerde ve ayni
sabit noktalarla (atlas.json DEGISMEZ) yeniden cizer: yumurta (hafif bobrek) govdeli, kahverengi-altin kabuklu, gozlu, parlak noktali, koyu
konturlu patates; kesilen parcalarda kesik yuz krem renkli, kabuk halkali bir elips.

  tezgah/atlas.png   patates_2 ... patates_11 (kesme tahtasindaki patates; kesildikce kisalir; ucan patates de patates_11)
  tezgah2/atlas.png  patates_butun (bos tahtadaki soluk iz + yedek)

Kullanim (proje kokunden):  python3 tools/patates_yenile.py [--onizleme KLASOR]
Gereken: Pillow + numpy. Atlas PNG'lerini yerinde gunceller; sonra `godot --headless --path . --import` calistirin (paketle.sh yapar).
Tekrarlanabilir: ayni girdi -> ayni cikti (sabit tohumlu sin-hash; rastgele sayi uretecine dokunulmaz).
"""
import argparse
import json
import math
import os
import sys

import numpy as np
from PIL import Image

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# kabuk tonlari (koyu -> acik) ve kontur
KABUK = ["#5e3b1b", "#83562a", "#a8773a", "#c6944f", "#deb36e"]
KONTUR = "#4a2e15"
GOZ = "#573718"
GOZ_ISIK = "#dcb878"
NOKTA = "#98693a"
PARLAK = "#f0d49a"
# kesik yuz
YUZ_ORTA = "#ecdca6"
YUZ_ISIK = "#f8eecb"
YUZ_GOLGE = "#d9c685"
YUZ_HALKA = "#c2a65f"
YUZ_KABUK = "#8a6232"
NISASTA = "#fffbe6"


def renk(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64)


def h01(a, b, c=0.0):
    """sabit tohumlu sin-hash (0..1)"""
    return np.mod(np.sin(a * 12.9898 + b * 78.233 + c * 37.719) * 43758.5453, 1.0)


# ---- yumurta (hafif bobrek) govde. Hesap u (-1..1 boyunca) ve v (yukseklik orani) uzayinda; parcaya gore olceklenir.
def profil(u):
    """u (-1..1): govdenin yari yukseklik orani (0..1.05). Sol uc dolgun, sag uc biraz dar, kenar duzensiz."""
    uu = np.clip(np.abs(u), 0.0, 1.0)
    n = 2.35
    taban = np.where(np.abs(u) < 1.0, np.power(np.maximum(1.0 - np.power(uu, n), 0.0), 1.0 / n), 0.0)
    asim = 1.0 - 0.10 * np.clip((u - 0.05) / 0.95, 0.0, 1.0)
    dalga = 1.0 + 0.05 * np.sin(u * 3.1 + 0.4) + 0.028 * np.sin(u * 6.7 + 2.0)
    return taban * asim * dalga


def uret(W, H, kesik, tohum):
    """W x H piksellik parca.
    kesik=False: tum patates W x H kutusuna sigdirilir.
    kesik=True : 48 x 30'luk tam patatesin SOL kapi; sagda kesik yuz (elips). Kapin yuksekligi dikdortgene sigmiyorsa dikeyde kisilir."""
    yy, xx = np.mgrid[0:H, 0:W]
    x = xx + 0.5
    y = yy + 0.5
    oc = H / 2.0
    if kesik:
        a_t, b_t, xc = 23.2, 13.6, 24.0
        fw = max(6.0, 0.22 * W)
        xk = (W - 1.0) - fw
        ud = np.clip((np.arange(0, int(xk) + 1) + 0.5 - xc) / a_t, -1.0, 1.0)
        hmax = float(np.max(profil(ud))) * b_t
        olc = min(1.0, (H / 2.0 - 1.0) / max(hmax, 1.0))
        b = b_t * olc
    else:
        a_t, b, xc = W / 2.0 - 0.7, H / 2.0 - 0.7, W / 2.0
        xk = fw = 0.0
    u = (x - xc) / a_t
    pr = profil(u)
    hh = b * pr
    cy = oc + 0.07 * b * np.sin(u * 1.6 + 0.3)
    govde = (np.abs(y - cy) <= hh)
    if kesik:
        govde &= (x <= xk + 0.5)
        ky = oc + 0.07 * b * math.sin(((xk - xc) / a_t) * 1.6 + 0.3)
        kh = min(float(profil(np.array((xk - xc) / a_t))) * b, H / 2.0 - 0.8) * 0.97
        ux = (x - xk) / fw
        uy = (y - ky) / kh
        r2 = ux * ux + uy * uy
        yuz = r2 <= 1.0
        sil = govde | yuz
    else:
        sil = govde
        yuz = np.zeros_like(sil)
        r2 = np.zeros_like(x)
        ux = uy = x * 0.0

    # kabuk yuksekligi: yumurta + birkac yumusak yumru (capraz cizgi olusturan yuksek frekans yok)
    gx = np.clip(u, -1.0, 1.0)
    gy = np.clip((y - cy) / np.maximum(hh, 1.0), -1.0, 1.0)
    yuk = np.sqrt(np.maximum(0.0, 1.0 - gx * gx * 0.5 - gy * gy))
    for k in range(5):
        px = (h01(tohum, k * 2.0 + 1.0)) * W
        py = oc + (h01(tohum, k * 2.0 + 2.0) - 0.5) * b * 1.4
        sg = (0.10 + 0.08 * h01(tohum, k + 9.0)) * max(W, 20)
        yuk = yuk + (h01(tohum, k * 4.0 + 5.0) - 0.45) * 0.20 * np.exp(-(((x - px) ** 2) + ((y - py) ** 2)) / (2.0 * sg * sg))
    dx = np.gradient(yuk, axis=1)
    dy = np.gradient(yuk, axis=0)
    nx, ny, nz = -dx * 3.0, -dy * 3.0, np.ones_like(yuk)
    nn = np.sqrt(nx * nx + ny * ny + nz * nz)
    L = np.array([-0.50, -0.72, 0.48])
    L = L / np.linalg.norm(L)
    lam = (nx * L[0] + ny * L[1] + nz * L[2]) / nn
    t = 0.46 + 0.70 * lam - 0.30 * (1.0 - np.clip(yuk, 0, 1)) ** 1.7
    if kesik:
        t = t + 0.10 * np.exp(-np.maximum(xk - x, 0.0) / 6.0) * (x < xk)
    sev = np.clip((t * 5.0).astype(int), 0, 4)
    rgb = np.zeros((H, W, 3))
    for i in range(5):
        rgb[sev == i] = renk(KABUK[i])

    # gozler: yumurta icinde sabit konumlar; koyu cukur + alt-sagda acik dudak
    gr = [(0.18, -0.22), (-0.42, 0.20), (0.58, 0.28), (-0.10, 0.50), (0.36, -0.58), (-0.64, -0.28), (0.02, 0.02)]
    for i, (gu, gv) in enumerate(gr):
        j = (h01(tohum, i * 3.1) - 0.5) * 0.10
        ex = int(round(xc + (gu + j) * a_t))
        yy0 = float(profil(np.array(gu + j)))
        ey = int(round(oc + gv * b * yy0 * 0.85))
        if kesik and ex >= xk - 4:
            continue
        if 1 <= ex < W - 2 and 1 <= ey < H - 2 and sil[ey, ex] and sil[ey + 1, ex + 1] and sil[ey, ex + 1]:
            rgb[ey, ex] = renk(GOZ)
            rgb[ey, ex + 1] = renk(GOZ)
            if sil[ey + 1, ex]:
                rgb[ey + 1, ex] = renk(GOZ_ISIK)
    nok = h01(xx * 1.0 + tohum * 3.0, yy * 1.0, 5.0)
    rgb[(nok > 0.945) & sil] = renk(NOKTA)
    prl = h01(xx * 1.0 + tohum * 5.0, yy * 1.0, 9.0)
    rgb[(prl > 0.982) & sil & (t > 0.66)] = renk(PARLAK)

    if kesik:
        yz = rgb.copy()
        yz[yuz] = renk(YUZ_ORTA)
        yon = ux * -0.5 + uy * -0.8
        acik = yuz & (r2 < 0.66) & (yon > 0.05)
        golge = yuz & (r2 < 0.66) & (yon < -0.40)
        yz[acik] = renk(YUZ_ISIK)
        yz[golge] = renk(YUZ_GOLGE)
        yz[yuz & (r2 >= 0.66) & (r2 < 0.84)] = renk(YUZ_HALKA)
        yz[yuz & (r2 >= 0.84)] = renk(YUZ_KABUK)
        ns = h01(xx * 1.0, yy * 1.0 + tohum, 13.0)
        yz[yuz & (r2 < 0.55) & (ns > 0.94)] = renk(NISASTA)
        rgb = yz

    p = np.pad(sil, 1, constant_values=False)
    ic = p[1:-1, 1:-1] & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
    kenar = sil & ~ic
    rgb[kenar] = renk(KONTUR)
    if kesik:
        p2 = np.pad(yuz, 1, constant_values=False)
        ic2 = p2[1:-1, 1:-1] & p2[:-2, 1:-1] & p2[2:, 1:-1] & p2[1:-1, :-2] & p2[1:-1, 2:]
        rgb[(yuz & ~ic2) & ~kenar] = renk("#6a4a24")
    out = np.zeros((H, W, 4), dtype=np.uint8)
    out[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    out[..., 3] = np.where(sil, 255, 0)
    return Image.fromarray(out, "RGBA")


def yaz(atlas_yol, json_yol, ad, kesik, tohum):
    a = json.load(open(json_yol, encoding="utf-8"))
    x, y, w, h = a["parca"][ad][:4]
    img = uret(w, h, kesik, tohum)
    atlas = Image.open(atlas_yol).convert("RGBA")
    bos = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    atlas.paste(bos, (x, y))
    atlas.alpha_composite(img, (x, y))
    atlas.save(atlas_yol, optimize=True)
    return img


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--onizleme", help="parcalarin buyutulmus onizlemesini bu klasore yaz (atlasi DEGISTIRMEZ)")
    a = ap.parse_args()
    t1 = os.path.join(KOK, "assets", "remake", "tezgah")
    t2 = os.path.join(KOK, "assets", "remake", "tezgah2")
    adlar = [("patates_%d" % n, n < 11) for n in range(2, 12)]
    if a.onizleme:
        os.makedirs(a.onizleme, exist_ok=True)
        j = json.load(open(os.path.join(t1, "atlas.json"), encoding="utf-8"))
        satirlar = []
        for ad, kesik in adlar:
            x, y, w, h = j["parca"][ad][:4]
            satirlar.append((ad, uret(w, h, kesik, 1.7)))
        jb = json.load(open(os.path.join(t2, "atlas.json"), encoding="utf-8"))
        x, y, w, h = jb["parca"]["patates_butun"][:4]
        satirlar.append(("patates_butun", uret(w, h, False, 1.7)))
        olcek = 8
        W = sum(i.width for _, i in satirlar) + 6 * (len(satirlar) + 1)
        H = max(i.height for _, i in satirlar) + 12
        sayfa = Image.new("RGBA", (W, H), (96, 80, 66, 255))
        cx = 6
        for ad, im in satirlar:
            sayfa.alpha_composite(im, (cx, 6))
            cx += im.width + 6
        sayfa = sayfa.resize((W * olcek // 2, H * olcek // 2), Image.NEAREST)
        sayfa.save(os.path.join(a.onizleme, "patatesler.png"))
        print("onizleme:", os.path.join(a.onizleme, "patatesler.png"), sayfa.size)
        return 0
    for ad, kesik in adlar:
        yaz(os.path.join(t1, "atlas.png"), os.path.join(t1, "atlas.json"), ad, kesik, 1.7)
    yaz(os.path.join(t2, "atlas.png"), os.path.join(t2, "atlas.json"), "patates_butun", False, 1.7)
    print("tamam: patates_2..11 (tezgah) + patates_butun (tezgah2) yeniden cizildi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
