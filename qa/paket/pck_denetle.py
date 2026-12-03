#!/usr/bin/env python3
"""PCK içerik denetimi (Godot'tan bağımsız): pakete ne girmiş, girmemesi gereken bir şey var mı?

Kullanım: python3 qa/paket/pck_denetle.py PAKET.pck|PAKET.zip|PAKET.apk|PAKET.aab [--json]
(zip / apk / aab verilirse içindeki ilk .pck dosyası bulunup denetlenir: macOS .app zip'i, Android apk / aab)
Çıkış: 0 = temiz, 1 = yasak içerik ya da gerekli dosya eksik, 2 = dosya okunamadı.
Godot 4.x PCK biçimi (4.7: sürüm 4): başlık + dizin (dir_offset). Başlık alanları sürüme göre değişirse betik açıkça hata verir.
"""
import io
import json
import struct
import sys
import zipfile
from collections import Counter

YASAK_ONEKLER = ("tests/", "tools/", "qa/", "source/", "art/", "blender/", "validation/", "artifacts/", "exports/", "web/", ".git/")
YASAK_UZANTILAR = (".md", ".py", ".sh", ".cjs", ".mjs", ".blend", ".aseprite", ".pxo", ".zip", ".keystore", ".jks", ".p12", ".pem", ".mobileprovision", ".p8", ".cmd")
GEREKLI = ("project.binary",)   # dışa aktarılan projenin ayar dosyası


def ac(yol):
    """PCK dosyasını ya da zip / apk / aab içindeki ilk .pck'yi dosya benzeri nesne olarak aç."""
    f = open(yol, "rb")
    if f.read(2) == b"PK":
        f.seek(0)
        z = zipfile.ZipFile(f)
        adaylar = [i for i in z.infolist() if i.filename.lower().endswith(".pck")]
        if not adaylar:
            raise ValueError("arşivde .pck yok")
        return io.BytesIO(z.read(adaylar[0]))
    f.seek(0)
    return f


def oku(yol):
    f = ac(yol)
    b = f.read(4)
    if b != b"GDPC":
        raise ValueError("GDPC imzası yok (PCK değil / gömülü PCK olabilir)")
    surum, maj, mi, ya, bayrak = struct.unpack("<5I", f.read(20))
    if surum < 2:
        raise ValueError("desteklenmeyen PCK sürümü %d" % surum)
    dosya_tabani = struct.unpack("<Q", f.read(8))[0]
    dizin_ofset = struct.unpack("<Q", f.read(8))[0] if surum >= 3 else None
    f.read(16 * 4)
    if dizin_ofset is not None:
        f.seek(dizin_ofset)
    sayi = struct.unpack("<I", f.read(4))[0]
    girdiler = []
    for _ in range(sayi):
        n = struct.unpack("<I", f.read(4))[0]
        ad = f.read(n).rstrip(b"\0").decode("utf-8", "replace")
        ofs, boy = struct.unpack("<QQ", f.read(16))
        f.read(16)   # md5
        f.read(4)    # bayraklar
        girdiler.append((ad[6:] if ad.startswith("res://") else ad, boy))
    return {"pck_surumu": surum, "motor": "%d.%d.%d" % (maj, mi, ya), "girdiler": girdiler}


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    try:
        veri = oku(sys.argv[1])
    except (OSError, ValueError, struct.error) as e:
        print("HATA:", e)
        sys.exit(2)
    girdiler = veri["girdiler"]
    sorunlar = []
    for ad, boy in girdiler:
        if ad.startswith(YASAK_ONEKLER):
            sorunlar.append("yasak klasör: " + ad)
        elif ad.lower().endswith(YASAK_UZANTILAR):
            sorunlar.append("yasak dosya türü: " + ad)
    adlar = {a for a, _ in girdiler}
    for g in GEREKLI:
        if g not in adlar:
            sorunlar.append("gerekli dosya yok: " + g)
    ust = Counter(a.split("/")[0] if "/" in a else "(kök)" for a, _ in girdiler)
    boy_ust = Counter()
    for a, b in girdiler:
        boy_ust[a.split("/")[0] if "/" in a else "(kök)"] += b
    ozet = {"motor": veri["motor"], "pck_surumu": veri["pck_surumu"], "dosya_sayisi": len(girdiler), "toplam_mb": round(sum(b for _, b in girdiler) / 1048576, 2),
            "ust_klasorler": {k: {"dosya": v, "mb": round(boy_ust[k] / 1048576, 2)} for k, v in ust.most_common(12)}, "sorunlar": sorunlar[:40]}
    if "--json" in sys.argv:
        print(json.dumps(ozet, ensure_ascii=False, indent=1))
    else:
        print("PCK: motor %s, sürüm %s, %d dosya, %.2f MB" % (ozet["motor"], ozet["pck_surumu"], ozet["dosya_sayisi"], ozet["toplam_mb"]))
        for k, v in ozet["ust_klasorler"].items():
            print("  %-14s %5d dosya  %7.2f MB" % (k, v["dosya"], v["mb"]))
        for s in sorunlar[:40]:
            print("  SORUN:", s)
        print("SONUÇ:", "TEMİZ" if not sorunlar else "%d sorun" % len(sorunlar))
    sys.exit(1 if sorunlar else 0)


if __name__ == "__main__":
    main()
