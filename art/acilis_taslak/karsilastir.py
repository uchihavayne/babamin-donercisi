"""Iki acilis varlik klasorunu karsilastirir: PNG'ler PIKSEL icerigiyle (sikistirma baytlari Pillow / zlib surumune gore degisebilir),
acilis.json ayristirilmis haliyle. Fark yoksa cikis 0, varsa 1.

Kullanim:  python3 art/acilis_taslak/karsilastir.py URETILEN_KLASOR DEPODAKI_KLASOR
"""
import json
import os
import sys

from PIL import Image

DOSYALAR = ["arka.png", "dugme.png", "aion.png", "aion_hale.png", "aion_parilti.png", "acilis.json"]


def ayni(yol_a, yol_b):
    if yol_a.endswith(".json"):
        with open(yol_a) as fa, open(yol_b) as fb:
            return json.load(fa) == json.load(fb)
    ia = Image.open(yol_a).convert("RGBA")
    ib = Image.open(yol_b).convert("RGBA")
    return ia.size == ib.size and ia.tobytes() == ib.tobytes()


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    a, b = sys.argv[1], sys.argv[2]
    fark = 0
    for f in DOSYALAR:
        ya, yb = os.path.join(a, f), os.path.join(b, f)
        if not (os.path.exists(ya) and os.path.exists(yb)):
            print("eksik:", f)
            fark += 1
        elif not ayni(ya, yb):
            print("fark:", f)
            fark += 1
    sys.exit(1 if fark else 0)


if __name__ == "__main__":
    main()
