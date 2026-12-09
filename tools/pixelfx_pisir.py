#!/usr/bin/env python3
"""pixelfx efektlerini oyunun paletiyle PISIRIP assets/remake/pixelfx/atlas.{png,json} uretir (25. tur).

pixelfx (https://github.com/patch-gg/pixelfx, MIT, Copyright (c) 2026 Patch ve Hugo Duprez) kodla uretilen piksel sanat efektleri kutuphanesidir.
Efektler kare dizisi (sprite sheet) olarak pisirilir; oyun yalnizca bu atlasi okur, Node / JavaScript calismaz (web + mobil derlemeyi etkilemez).

    python3 tools/pixelfx_pisir.py --pixelfx /yol/pixelfx            (depo: git clone --depth 1 https://github.com/patch-gg/pixelfx)
    python3 tools/pixelfx_pisir.py --pixelfx /yol/pixelfx --cikti /gecici/klasor     (onizleme)

Gerekenler: node >= 18, PIL (python3 -m pip install pillow). Cikti belirlenimlidir: ayni pixelfx surumu + ayni ayarlar = ayni bayt.
Her efekt icin `EFEKTLER` satirinda: pixelfx kimligi, secenekler (palet: koyudan aciga renk dizisi, tohum), olcek (efekt pikseli -> atlas pikseli;
atlas hd = 2 oldugundan olcek 2 = 1 efekt pikseli 1 mantik piksel), adim (her adim'inci kareyi al: bellek), capa (efekt pikseli; oyun (x, y)'yi buraya koyar).
Atlas parca adlari "<ad>_<kare>"; atlas.json "efekt" tablosu kare sayisi / fps / sure / dongu tasir (scripts/rendering/ui/pixelfx_hd.gd okur).
"""
import argparse, json, os, subprocess, sys, tempfile
from PIL import Image

# oyunun sicak paleti: altin patlama (koyudan aciga), kutlama konfetisi (7 renk)
ALTIN = ["#2b1008", "#5a2010", "#a04a14", "#e08a1c", "#ffc23a", "#ffe48a", "#fff4c8", "#ffffff"]
KONFETI = ["#e8482f", "#ff9a2a", "#ffd23c", "#6cc04a", "#3f8fd6", "#8a5fd0", "#e85aa0"]

# ad, pixelfx kimligi, secenekler, olcek, adim, capa (efekt pikseli; None = efektin kendi capasi)
EFEKTLER = [
    ("altin", "pickups/collect-burst", {"palette": ALTIN, "seed": 3}, 2, 1, (56, 64)),     # patlamanin MERKEZI (kendi capasinin 30 px ustu)
    ("altin_k", "pickups/collect-burst", {"palette": ALTIN, "seed": 3}, 1, 1, (56, 64)),   # yari boy (HUD / rozet olcegi)
    ("konfeti", "ui/confetti", {"palette": KONFETI, "seed": 11}, 2, 2, None),               # iki patlak: zeminde, ortada
]
HD = 2
GENISLIK = 2048


def pisir(pixelfx: str, gecici: str, ad: str, kimlik: str, secenek: dict) -> tuple:
    komut = ["node", os.path.join(pixelfx, "tools", "render.mjs"), kimlik, "--sheet", "--no-actor", "--opts", json.dumps(secenek), "--out", gecici]
    r = subprocess.run(komut, cwd=pixelfx, capture_output=True, text=True, timeout=600)
    if r.returncode != 0:
        sys.exit("pixelfx pisirme HATASI (%s): %s" % (kimlik, r.stderr[-500:] or r.stdout[-500:]))
    isim = kimlik.split("/")[1]
    klasor = os.path.join(gecici, kimlik)
    return Image.open(os.path.join(klasor, isim + ".png")).convert("RGBA"), json.load(open(os.path.join(klasor, isim + ".json"), encoding="utf-8"))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--pixelfx", required=True, help="pixelfx deposunun yolu")
    ap.add_argument("--cikti", default=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "remake", "pixelfx"))
    a = ap.parse_args()
    os.makedirs(a.cikti, exist_ok=True)
    parcalar = []      # (ad, imge, dx, dy)
    efekt = {}
    with tempfile.TemporaryDirectory() as gecici:
        for ad, kimlik, secenek, olcek, adim, capa in EFEKTLER:
            sheet, js = pisir(a.pixelfx, gecici, ad, kimlik, secenek)
            m = js["meta"]["pixelfx"]
            w, h = m["frameSize"]
            px, py = capa if capa is not None else m["pivot"]
            secilen = list(range(0, m["frames"], adim))
            for sira, i in enumerate(secilen):
                f = js["frames"][i]["frame"]
                kare = sheet.crop((f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"]))
                if olcek != 1: kare = kare.resize((w * olcek, h * olcek), Image.NEAREST)
                kutu = kare.getbbox()
                if kutu is None:
                    # tamamen bos kare: 1x1 saydam parca (kare sayisi / sure bozulmasin)
                    parcalar.append(("%s_%d" % (ad, sira), Image.new("RGBA", (1, 1), (0, 0, 0, 0)), 0.0, 0.0)); continue
                kes = kare.crop(kutu)
                # capaya gore konum (mantik pikseli): atlas pikseli / HD
                parcalar.append(("%s_%d" % (ad, sira), kes, (kutu[0] - px * olcek) / HD, (kutu[1] - py * olcek) / HD))
            efekt[ad] = {"kare": len(secilen), "fps": round(m["fps"] / adim, 4), "sure": round(len(secilen) * adim / m["fps"], 4),
                         "dongu": bool(m["loop"]), "kaynak": kimlik, "olcek": olcek}
    # raf (shelf) yerlesimi: yukseklige gore sirala, satirlari doldur
    sirali = sorted(parcalar, key=lambda p: (-p[1].height, p[0]))
    yer = {}
    x = y = satir_h = 0
    for ad, im, dx, dy in sirali:
        if x + im.width + 2 > GENISLIK:
            x = 0; y += satir_h + 2; satir_h = 0
        yer[ad] = (x, y)
        x += im.width + 2
        satir_h = max(satir_h, im.height)
    H = y + satir_h + 2
    atlas = Image.new("RGBA", (GENISLIK, H), (0, 0, 0, 0))
    parca = {}
    for ad, im, dx, dy in sirali:
        ax, ay = yer[ad]
        atlas.paste(im, (ax, ay))
        parca[ad] = [ax, ay, im.width, im.height, dx, dy]
    atlas.save(os.path.join(a.cikti, "atlas.png"), optimize=True)
    veri = {"hd": HD, "parca": {k: parca[k] for k in sorted(parca)}, "efekt": efekt, "kaynak": "pixelfx 0.3.1 (MIT), commit 5294518"}
    with open(os.path.join(a.cikti, "atlas.json"), "w", encoding="utf-8") as fp:
        json.dump(veri, fp, indent=1)
    boyut = os.path.getsize(os.path.join(a.cikti, "atlas.png")) / 1024
    print("PIXELFX atlas: %d parca, %dx%d, %.1f KB; efektler: %s" % (len(parca), GENISLIK, H, boyut,
          ", ".join("%s %dk %.2fs" % (k, v["kare"], v["sure"]) for k, v in efekt.items())))


if __name__ == "__main__":
    main()
