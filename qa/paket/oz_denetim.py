#!/usr/bin/env python3
"""PCK denetiminin denetimi: yapay PCK dosyalarıyla pck_denetle.py'nin yasak içeriği yakaladığını kanıtlar.
Kullanım: python3 qa/paket/oz_denetim.py   (çıkış 1 = bir hata türü kaçırılıyor)"""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]


def pck_yaz(yol, adlar):
    dizin = struct.pack("<I", len(adlar))
    for a in adlar:
        b = ("res://" + a).encode() + b"\0"
        b += b"\0" * ((4 - len(b) % 4) % 4)
        dizin += struct.pack("<I", len(b)) + b + struct.pack("<QQ", 0, 1) + b"\0" * 16 + struct.pack("<I", 0)
    baslik = b"GDPC" + struct.pack("<5I", 4, 4, 7, 2, 2) + struct.pack("<QQ", 112, 112) + b"\0" * 64
    baslik += b"\0" * (112 - len(baslik))
    yol.write_bytes(baslik + dizin)


VAKALAR = [
    ("temiz", ["project.binary", "scripts/a.gdc", "assets/b.png"], 0),
    ("tests klasörü pakette", ["project.binary", "tests/x.gdc"], 1),
    ("qa klasörü pakette", ["project.binary", "qa/web/kara_kutu.js"], 1),
    ("art klasörü pakette", ["project.binary", "art/konsept.png"], 1),
    ("markdown belgesi pakette", ["project.binary", "NOTLAR.md"], 1),
    ("keystore pakette", ["project.binary", "scripts/yayin.keystore"], 1),
    ("project.binary yok", ["scripts/a.gdc"], 1),
]


def main():
    kacan = 0
    with tempfile.TemporaryDirectory(prefix="qa_pck_") as t:
        for ad, adlar, beklenen in VAKALAR:
            yol = Path(t) / "x.pck"
            pck_yaz(yol, adlar)
            kod = subprocess.run([sys.executable, str(KOK / "qa/paket/pck_denetle.py"), str(yol)], capture_output=True, text=True).returncode
            ok = kod == beklenen
            print(f"> {ad}: {'DOĞRU' if ok else 'YANLIŞ'} (çıkış {kod}, beklenen {beklenen})")
            kacan += 0 if ok else 1
    print(f"PCK denetiminin denetimi: {len(VAKALAR) - kacan}/{len(VAKALAR)} doğru")
    sys.exit(1 if kacan else 0)


if __name__ == "__main__":
    main()
