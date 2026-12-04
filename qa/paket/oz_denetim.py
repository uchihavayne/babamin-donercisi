#!/usr/bin/env python3
"""PCK denetiminin denetimi: yapay PCK / zip / gömülü dosyalarla pck_denetle.py'nin yasak içeriği, sızan sırrı ve bozuk dosyayı gerçekten yakaladığını kanıtlar.
Kullanım: python3 qa/paket/oz_denetim.py   (çıkış 1 = bir hata türü kaçırılıyor)

Sahte sırlar parçalı yazılır (ör. "AK" + "IA..."): bu dosya statik denetimin gizli anahtar taramasına takılmasın.
"""
import struct
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ECFG = b"ECFG" + b"\0" * 12   # project.binary imzası


def pck_yaz(dosyalar, surum=4, bayrak=2):
    """Godot 4.x (sürüm 3/4) düzeninde yapay PCK: başlık (112) | dosya verisi | dizin. dosyalar: [(ad, bayt)]"""
    veri, girdi = b"", []
    for ad, b in dosyalar:
        girdi.append((ad, len(veri), len(b)))
        veri += b + b"\0" * ((4 - len(b) % 4) % 4)
    dizin_ofset = 112 + len(veri)
    dizin = struct.pack("<I", len(girdi))
    for ad, ofs, boy in girdi:
        yol = ("res://" + ad).encode() + b"\0"
        yol += b"\0" * ((4 - len(yol) % 4) % 4)
        dizin += struct.pack("<I", len(yol)) + yol + struct.pack("<QQ", ofs, boy) + b"\0" * 16 + struct.pack("<I", 0)
    baslik = b"GDPC" + struct.pack("<5I", surum, 4, 7, 2, bayrak) + struct.pack("<QQ", 112, dizin_ofset) + b"\0" * 64
    baslik += b"\0" * (112 - len(baslik))
    return baslik + veri + dizin


def temiz():
    return [("project.binary", ECFG), ("scripts/a.gdc", b"GDSC\x01\x02"), ("assets/b.png", b"\x89PNG\r\n")]


def eklenmis(*ek):
    return temiz() + list(ek)


def gomulu(pck):
    """çalıştırılabilir dosyaya gömülü PCK: [ikili][PCK][uint64 PCK boyutu]["GDPC"]"""
    return b"MZ" + b"\0" * 5000 + pck + struct.pack("<Q", len(pck)) + b"GDPC"


# (ad, dosya türü, içerik, beklenen çıkış, çıktıda aranacak parça ya da None, çıktıda OLMAMASI gereken parça ya da None)
def vakalar():
    ozel_anahtar = b"-----BEGIN RSA PRIVATE " + b"KEY-----\nMIIE...\n"
    aws = b"x=" + b"AK" + b"IA" + b"ABCDEFGHIJKLMNOP" + b";"
    imza = b"keystore/release_" + b"password=\"x\""
    yol = b"kayit = /home/" + b"biri/proje/kayit.json"
    eposta = b"iletisim: " + b"biri" + b"@" + b"ornek.com"
    return [
        ("temiz", "pck", temiz(), 0, "TEMİZ", None),
        ("tests klasörü pakette", "pck", eklenmis(("tests/x.gdc", b"1")), 1, "yasak klasör", None),
        ("qa klasörü pakette", "pck", eklenmis(("qa/web/kara_kutu.js", b"1")), 1, "yasak klasör", None),
        ("art klasörü pakette", "pck", eklenmis(("art/konsept.png", b"1")), 1, "yasak klasör", None),
        ("markdown belgesi pakette", "pck", eklenmis(("NOTLAR.md", b"1")), 1, "yasak dosya türü", None),
        ("keystore pakette", "pck", eklenmis(("scripts/yayin.keystore", b"1")), 1, "yasak dosya türü", None),
        ("export_presets.cfg pakette", "pck", eklenmis(("export_presets.cfg", b"1")), 1, "yasak dosya", None),
        (".env pakette", "pck", eklenmis((".env", b"1")), 1, "yasak dosya", None),
        ("project.binary yok", "pck", [("scripts/a.gdc", b"1")], 1, "gerekli dosya yok", None),
        ("içerikte özel anahtar", "pck", eklenmis(("data/x.json", ozel_anahtar)), 1, "S1", None),
        ("içerikte bulut anahtarı", "pck", eklenmis(("data/x.json", aws)), 1, "S2", None),
        ("içerikte imzalama şifresi alanı", "pck", eklenmis(("data/x.cfg", imza)), 1, "S5", None),
        ("içerikte yerel yol: yalnız uyarı", "pck", eklenmis(("data/y.json", yol)), 0, "U1", None),
        ("içerikte e-posta: uyarı ve maskeli", "pck", eklenmis(("data/z.txt", eposta)), 0, "U2", "biri@ornek.com"),
        ("icon@2x.png e-posta sayılmaz", "pck", eklenmis(("data/i.txt", b"icon@2x.png")), 0, "TEMİZ", "U2"),
        ("içerik ofsetleri doğrulanamıyor: tarama atlanır, söylenir", "pck", [("project.binary", b"BOZUKBOZUKBOZUK"), ("data/x.json", ozel_anahtar)], 0, "ATLANDI", None),
        ("gömülü PCK temiz", "gomulu", temiz(), 0, "gömülü PCK", None),
        ("gömülü PCK'de yasak içerik", "gomulu", eklenmis(("tests/x.gdc", b"1")), 1, "yasak klasör", None),
        ("gömülü PCK'de sızan anahtar", "gomulu", eklenmis(("data/x.json", aws)), 1, "S2", None),
        ("zip içinde PCK temiz", "zip_pck", temiz(), 0, "zip içindeki PCK", None),
        ("zip içinde PCK'de yasak içerik", "zip_pck", eklenmis(("qa/x.js", b"1")), 1, "yasak klasör", None),
        ("APK ağacı (assets/) temiz", "apk", temiz(), 0, "arşiv ağacı", None),
        ("AAB ağacı (base/assets/) temiz", "aab", temiz(), 0, "base/assets/", None),
        ("APK ağacında yasak klasör", "apk", eklenmis(("tests/x.gd", b"1")), 1, "yasak klasör", None),
        ("APK ağacında sızan anahtar", "apk", eklenmis(("data/x.json", aws)), 1, "S2", None),
        ("şifreli dizin: denetlenemez (çıkış 2)", "pck_sifreli", temiz(), 2, "şifreli", None),
        ("desteklenmeyen PCK sürümü (çıkış 2)", "pck_surum", temiz(), 2, "desteklenmeyen", None),
        ("kesik dosya (çıkış 2)", "kesik", temiz(), 2, "HATA", None),
        ("PCK olmayan dosya (çıkış 2)", "pck_degil", temiz(), 2, "GDPC imzası yok", None),
        ("içinde ne PCK ne project.binary olan zip (çıkış 2)", "zip_bos", temiz(), 2, "tanınmadı", None),
    ]


def dosya_uret(klasor, tur, icerik):
    yol = klasor / "paket"
    if tur == "pck":
        yol = klasor / "x.pck"
        yol.write_bytes(pck_yaz(icerik))
    elif tur == "gomulu":
        yol = klasor / "oyun.exe"
        yol.write_bytes(gomulu(pck_yaz(icerik)))
    elif tur == "zip_pck":
        yol = klasor / "x.zip"
        with zipfile.ZipFile(yol, "w") as z:
            z.writestr("Oyun.app/Contents/Resources/Oyun.pck", pck_yaz(icerik))
            z.writestr("Oyun.app/Contents/MacOS/Oyun", b"\xcf\xfa\xed\xfe")
    elif tur in ("apk", "aab"):
        yol = klasor / ("x." + tur)
        onek = "assets/" if tur == "apk" else "base/assets/"
        with zipfile.ZipFile(yol, "w") as z:
            z.writestr("AndroidManifest.xml", b"<manifest/>")
            z.writestr("classes.dex", b"dex\n")
            for ad, b in icerik:
                z.writestr(onek + ad, b)
    elif tur == "pck_sifreli":
        yol = klasor / "x.pck"
        yol.write_bytes(pck_yaz(icerik, bayrak=3))
    elif tur == "pck_surum":
        yol = klasor / "x.pck"
        yol.write_bytes(pck_yaz(icerik, surum=9))
    elif tur == "kesik":
        yol = klasor / "x.pck"
        yol.write_bytes(pck_yaz(icerik)[:40])
    elif tur == "pck_degil":
        yol = klasor / "x.bin"
        yol.write_bytes(b"ELF" + b"\0" * 300)
    elif tur == "zip_bos":
        yol = klasor / "x.zip"
        with zipfile.ZipFile(yol, "w") as z:
            z.writestr("readme.txt", b"merhaba")
    return yol


def main():
    kacan = 0
    vaka_listesi = vakalar()
    with tempfile.TemporaryDirectory(prefix="qa_pck_") as t:
        for sira, (ad, tur, icerik, beklenen, parca, olmamali) in enumerate(vaka_listesi):
            klasor = Path(t) / ("v%02d" % sira)
            klasor.mkdir()
            yol = dosya_uret(klasor, tur, icerik)
            sonuc = subprocess.run([sys.executable, "-I", str(KOK / "qa/paket/pck_denetle.py"), str(yol)], capture_output=True, text=True)
            cikti = sonuc.stdout + sonuc.stderr
            ok = sonuc.returncode == beklenen and (parca is None or parca in cikti) and (olmamali is None or olmamali not in cikti)
            print(f"> {ad}: {'DOĞRU' if ok else 'YANLIŞ'} (çıkış {sonuc.returncode}, beklenen {beklenen}" + ("" if ok else f"; aranan {parca!r}, olmaması gereken {olmamali!r}; çıktı: {cikti.strip()[:160]!r}") + ")")
            kacan += 0 if ok else 1
    print(f"PCK denetiminin denetimi: {len(vaka_listesi) - kacan}/{len(vaka_listesi)} doğru")
    sys.exit(1 if kacan else 0)


if __name__ == "__main__":
    main()
