#!/usr/bin/env python3
"""PCK içerik denetimi (Godot'tan bağımsız): pakete ne girmiş, girmemesi gereken bir şey var mı, içinde sır / yerel yol sızmış mı?

Kullanım: python3 qa/paket/pck_denetle.py PAKET [--json]
PAKET şunlardan biri olabilir:
  .pck                       tek başına PCK
  .exe / .x86_64 / ikili     PCK'si içine gömülü çalıştırılabilir dosya (binary_format/embed_pck=true: dosyanın sonunda "boyut + GDPC" izi)
  .zip                       içinde .pck olan arşiv (macOS .app zip'i, web zip'i)
  .apk / .aab                Android paketi: içinde .pck YOKSA project.binary'nin bulunduğu klasör "res://" kökü sayılır (assets/ ya da base/assets/).
                             NOT: Android düzeni bu ortamda gerçek bir derlemeyle doğrulanamadı; yalnız yapay örnekle sınandı (qa/paket/oz_denetim.py).
Denetlenenler:
  1) dosya adları: yasak klasör / uzantı / ad (tests, tools, qa, art, belge, anahtar dosyası, export_presets...), gerekli dosya (project.binary)
  2) dosya İÇERİĞİ (şifreli değilse): özel anahtar, bulut / API belirteci, imzalama şifresi alanı (SORUN); geliştirici makinesi yolu, e-posta (UYARI)
  3) bilgi: en büyük dosyalar, içinde geçen harici adresler (gizlilik beyanıyla karşılaştırılsın)
Çıkış: 0 = temiz (UYARI olabilir), 1 = SORUN var, 2 = dosya okunamadı / tanınmadı / şifreli.
Godot 4.x PCK biçimi (4.7: sürüm 4): başlık + dizin (dir_offset). Başlık alanları sürüme göre değişirse betik açıkça hata verir.
"""
import json
import mmap
import re
import struct
import sys
import zipfile
from collections import Counter

YASAK_ONEKLER = ("tests/", "tools/", "qa/", "source/", "art/", "blender/", "validation/", "artifacts/", "exports/", "web/", ".git/")
YASAK_UZANTILAR = (".md", ".py", ".sh", ".cjs", ".mjs", ".blend", ".aseprite", ".pxo", ".zip", ".keystore", ".jks", ".p12", ".pem", ".mobileprovision", ".p8", ".cmd")
YASAK_ADLAR = ("export_presets.cfg", "export_credentials.cfg", ".env", ".gitignore", ".gitattributes", ".ds_store", "thumbs.db")
GEREKLI = ("project.binary",)   # dışa aktarılan projenin ayar dosyası
BUYUK_DOSYA_MB = 25.0           # tek dosya bu kadarı aşarsa UYARI (mobil indirme boyutu)
TARAMA_ES_MB = 48               # bu boyuttan büyük dosyanın içeriği taranmaz (listelenir)

# içerik kuralları: (kimlik, ciddiyet, açıklama, desen)
KURALLAR = [
    ("S1", "SORUN", "özel anahtar bloğu", re.compile(rb"-----BEGIN (?:RSA |EC |DSA |OPENSSH |ENCRYPTED |PGP )?PRIVATE KEY(?: BLOCK)?-----")),
    ("S2", "SORUN", "AWS erişim anahtarı", re.compile(rb"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b")),
    ("S3", "SORUN", "Google API anahtarı", re.compile(rb"\bAIza[0-9A-Za-z_\-]{35}\b")),
    ("S4", "SORUN", "GitHub / Slack / Anthropic belirteci", re.compile(rb"\b(?:gh[pousr]_[0-9A-Za-z]{36,}|xox[abprs]-[0-9A-Za-z-]{10,}|sk-ant-[0-9A-Za-z_\-]{20,})")),
    ("S5", "SORUN", "imzalama / mağaza şifresi alanı", re.compile(rb"keystore/(?:release|debug)(?:_user|_password)?\s*=")),
    ("U1", "UYARI", "geliştirici makinesi yolu", re.compile(rb"(?:/home/[a-z_][a-z0-9_.\-]*/|/Users/[A-Za-z0-9_.\-]+/|[A-Za-z]:\\\\Users\\\\[A-Za-z0-9_.\-]+|[A-Za-z]:/Users/[A-Za-z0-9_.\-]+|/tmp/claude)")),
    ("U2", "UYARI", "e-posta adresi", re.compile(rb"[A-Za-z0-9._%+\-]{2,}@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.([A-Za-z]{2,10})\b")),
]
# "icon@2x.png" gibi dosya adları e-posta sayılmasın
DOSYA_UZANTILARI = {"png", "jpg", "jpeg", "webp", "svg", "ogg", "wav", "mp3", "gd", "gdc", "tres", "res", "scn", "tscn", "ttf", "otf", "woff", "woff2", "json", "cfg", "txt", "import", "bin", "exe", "dll", "so", "dylib"}
URL_DESENI = re.compile(rb"https?://([A-Za-z0-9.\-]{3,80})")


class Girdi:
    __slots__ = ("ad", "boy", "sifreli", "oku")

    def __init__(self, ad, boy, sifreli, oku):
        self.ad = ad
        self.boy = boy
        self.sifreli = sifreli
        self.oku = oku


class Paket:
    def __init__(self, kaynak, girdiler, motor=None, pck_surumu=None, notlar=None, dogrulama=None):
        self.kaynak = kaynak
        self.girdiler = girdiler
        self.motor = motor
        self.pck_surumu = pck_surumu
        self.notlar = notlar or []
        self.dogrulama = dogrulama   # içerik ofsetleri doğrulandı mı (project.binary "ECFG" imzası): True / False / None


def pck_oku(veri, bas=0):
    """veri: bytes / mmap; bas: PCK'nin veri içindeki başlangıcı (gömülü PCK için sıfırdan farklı)."""
    if bytes(veri[bas:bas + 4]) != b"GDPC":
        raise ValueError("GDPC imzası yok")
    surum, maj, mi, ya, bayrak = struct.unpack_from("<5I", veri, bas + 4)
    if surum < 2 or surum > 4:
        raise ValueError("desteklenmeyen PCK sürümü %d (araç 2-4 biliyor; yeni Godot sürümü için güncelle)" % surum)
    if bayrak & 1:
        raise ValueError("PCK dizini şifreli (encrypt_directory): içerik denetlenemez")
    p = bas + 24
    dosya_tabani = struct.unpack_from("<Q", veri, p)[0]
    p += 8
    dizin_ofset = None
    if surum >= 3:
        dizin_ofset = struct.unpack_from("<Q", veri, p)[0]
        p += 8
    p += 16 * 4
    if dizin_ofset is not None:
        p = bas + dizin_ofset
    sayi = struct.unpack_from("<I", veri, p)[0]
    p += 4
    if sayi > 500000:
        raise ValueError("dosya sayısı akıl dışı (%d): PCK bozuk" % sayi)
    taban = bas + (dosya_tabani if bayrak & 2 else 0)
    girdiler = []
    for _ in range(sayi):
        n = struct.unpack_from("<I", veri, p)[0]
        p += 4
        if n > 4096 or p + n + 36 > len(veri):
            raise ValueError("PCK dizini bozuk (ad uzunluğu %d)" % n)
        ad = bytes(veri[p:p + n]).rstrip(b"\0").decode("utf-8", "replace")
        p += n
        ofs, boy = struct.unpack_from("<QQ", veri, p)
        p += 16 + 16
        ebayrak = struct.unpack_from("<I", veri, p)[0]
        p += 4
        if ebayrak & 2:       # yama dosyasındaki "silinmiş" girdi
            continue
        a, b = taban + ofs, taban + ofs + boy
        girdiler.append(Girdi(ad[6:] if ad.startswith("res://") else ad, boy, bool(ebayrak & 1), (lambda a=a, b=b: bytes(veri[a:b]))))
    dogrulama = None
    for g in girdiler:
        if g.ad == "project.binary" and not g.sifreli and g.boy >= 4:
            dogrulama = g.oku()[:4] == b"ECFG"
            break
    return Paket("pck", girdiler, "%d.%d.%d" % (maj, mi, ya), surum, dogrulama=dogrulama)


def zip_ac(yol):
    z = zipfile.ZipFile(yol)
    bilgiler = [i for i in z.infolist() if not i.filename.endswith("/")]
    pckler = [i for i in bilgiler if i.filename.lower().endswith(".pck")]
    if pckler:
        sec = max(pckler, key=lambda i: i.file_size)
        paket = pck_oku(z.read(sec))
        paket.kaynak = "zip içindeki PCK (%s)" % sec.filename
        if len(pckler) > 1:
            paket.notlar.append("arşivde %d .pck var; en büyüğü denetlendi: %s" % (len(pckler), sec.filename))
        return paket
    # .pck yok: APK / AAB (res:// dosyaları arşivin içinde tek tek durur). project.binary'nin klasörü kök sayılır
    adaylar = [i.filename for i in bilgiler if i.filename.rsplit("/", 1)[-1] == "project.binary"]
    if not adaylar:
        raise ValueError("arşivde ne .pck ne de project.binary var: paket düzeni tanınmadı (Android düzeni gerçek derlemeyle doğrulanmadı)")
    onek = min(adaylar, key=len)[:-len("project.binary")]
    girdiler = []
    digerleri = Counter()
    for i in bilgiler:
        if i.filename.startswith(onek):
            girdiler.append(Girdi(i.filename[len(onek):], i.file_size, False, (lambda i=i: z.read(i))))
        else:
            digerleri[i.filename.split("/")[0]] += 1
    paket = Paket("arşiv ağacı (kök: '%s'; APK/AAB düzeni gerçek derlemeyle doğrulanmadı)" % onek, girdiler)
    if digerleri:
        paket.notlar.append("res:// dışı arşiv girdileri (üst düzey ad: sayı): " + ", ".join("%s: %d" % kv for kv in digerleri.most_common(8)))
    return paket


def ac(yol):
    with open(yol, "rb") as f:
        ilk = f.read(4)
        f.seek(0, 2)
        boyut = f.tell()
        if boyut < 16:
            raise ValueError("dosya çok küçük")
        if ilk[:2] == b"PK":
            return zip_ac(yol)
        mm = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
    if ilk == b"GDPC":
        paket = pck_oku(mm, 0)
        paket._mm = mm   # dosyanın kapanmaması için
        return paket
    # çalıştırılabilir dosyaya gömülü PCK: dosya sonu = [PCK][uint64 PCK boyutu]["GDPC"]
    if bytes(mm[-4:]) == b"GDPC":
        pck_boyutu = struct.unpack_from("<Q", mm, boyut - 12)[0]
        bas = boyut - 12 - pck_boyutu
        if 0 < bas < boyut and bytes(mm[bas:bas + 4]) == b"GDPC":
            paket = pck_oku(mm, bas)
            paket.kaynak = "çalıştırılabilir dosyaya gömülü PCK"
            paket._mm = mm
            return paket
    raise ValueError("GDPC imzası yok: PCK değil; ya da PCK gömülü değil / şifreli. Gömülü değilse yanındaki .pck dosyasını ver")


def maskele(e):
    e = e.decode("ascii", "replace")
    yerel, _, alan = e.partition("@")
    return yerel[:1] + "***@" + alan[:1] + "***" + alan[alan.rfind("."):]


def icerik_tara(paket):
    """(sorunlar, uyarilar, harici_adresler, taranan, taranmayan)"""
    sorunlar, uyarilar = [], []
    adresler = Counter()
    taranan = 0
    taranmayan = []
    for g in paket.girdiler:
        if g.sifreli:
            taranmayan.append(g.ad + " (şifreli)")
            continue
        if g.boy > TARAMA_ES_MB * 1048576:
            taranmayan.append("%s (%.0f MB: çok büyük)" % (g.ad, g.boy / 1048576))
            continue
        veri = g.oku()
        taranan += 1
        for kimlik, ciddiyet, aciklama, desen in KURALLAR:
            bulunan = []
            for m in desen.finditer(veri):
                if kimlik == "U2" and m.group(1).decode("ascii", "replace").lower() in DOSYA_UZANTILARI:
                    continue
                bulunan.append(m)
                if len(bulunan) >= 3:
                    break
            if not bulunan:
                continue
            ornek = ", ".join(maskele(m.group(0)) if kimlik == "U2" else (m.group(0)[:6].decode("ascii", "replace") + "…" if ciddiyet == "SORUN" else m.group(0)[:40].decode("ascii", "replace")) for m in bulunan[:2])
            (sorunlar if ciddiyet == "SORUN" else uyarilar).append("%s %s: %s (%s)" % (kimlik, aciklama, g.ad, ornek))
        for m in URL_DESENI.finditer(veri):
            adresler[m.group(1).decode("ascii", "replace").lower().rstrip(".")] += 1
    return sorunlar, uyarilar, adresler, taranan, taranmayan


def denetle(paket):
    girdiler = paket.girdiler
    sorunlar, uyarilar = [], []
    for g in girdiler:
        ad = g.ad
        taban = ad.rsplit("/", 1)[-1].lower()
        if ad.startswith(YASAK_ONEKLER):
            sorunlar.append("yasak klasör: " + ad)
        elif ad.lower().endswith(YASAK_UZANTILAR):
            sorunlar.append("yasak dosya türü: " + ad)
        elif taban in YASAK_ADLAR:
            sorunlar.append("yasak dosya: " + ad)
    adlar = {g.ad for g in girdiler}
    for g in GEREKLI:
        if g not in adlar:
            sorunlar.append("gerekli dosya yok: " + g)
    icerik_taranabilir = paket.dogrulama is not False
    taranan, taranmayan, adresler = 0, [], Counter()
    if icerik_taranabilir:
        s, u, adresler, taranan, taranmayan = icerik_tara(paket)
        sorunlar += s
        uyarilar += u
    else:
        uyarilar.append("içerik taraması ATLANDI: project.binary 'ECFG' imzasını vermedi (dosya ofsetleri bu PCK sürümüyle doğrulanamadı)")
    for g in girdiler:
        if g.boy > BUYUK_DOSYA_MB * 1048576:
            uyarilar.append("büyük dosya: %s %.1f MB (mobil indirme boyutu)" % (g.ad, g.boy / 1048576))
    return sorunlar, uyarilar, taranan, taranmayan, adresler


def main():
    argv = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not argv:
        print(__doc__)
        sys.exit(2)
    try:
        paket = ac(argv[0])
    except (OSError, ValueError, struct.error, zipfile.BadZipFile) as e:
        print("HATA:", e)
        sys.exit(2)
    try:
        sorunlar, uyarilar, taranan, taranmayan, adresler = denetle(paket)
    except (ValueError, struct.error, KeyError, zipfile.BadZipFile, OSError) as e:
        print("HATA: içerik okunamadı:", e)
        sys.exit(2)
    girdiler = paket.girdiler
    ust = Counter(g.ad.split("/")[0] if "/" in g.ad else "(kök)" for g in girdiler)
    boy_ust = Counter()
    for g in girdiler:
        boy_ust[g.ad.split("/")[0] if "/" in g.ad else "(kök)"] += g.boy
    en_buyuk = sorted(girdiler, key=lambda g: -g.boy)[:5]
    ozet = {"kaynak": paket.kaynak, "motor": paket.motor, "pck_surumu": paket.pck_surumu, "dosya_sayisi": len(girdiler),
            "toplam_mb": round(sum(g.boy for g in girdiler) / 1048576, 2),
            "ust_klasorler": {k: {"dosya": v, "mb": round(boy_ust[k] / 1048576, 2)} for k, v in ust.most_common(12)},
            "en_buyuk": [{"ad": g.ad, "mb": round(g.boy / 1048576, 2)} for g in en_buyuk],
            "taranan_dosya": taranan, "taranmayan": taranmayan[:20], "harici_adresler": dict(adresler.most_common(15)),
            "notlar": paket.notlar, "sorunlar": sorunlar[:40], "uyarilar": uyarilar[:40]}
    if "--json" in sys.argv:
        print(json.dumps(ozet, ensure_ascii=False, indent=1))
    else:
        print("PAKET: %s; motor %s, PCK sürümü %s, %d dosya, %.2f MB; içeriği taranan %d" % (ozet["kaynak"], ozet["motor"] or "-", ozet["pck_surumu"] or "-", ozet["dosya_sayisi"], ozet["toplam_mb"], taranan))
        for k, v in ozet["ust_klasorler"].items():
            print("  %-14s %5d dosya  %7.2f MB" % (k, v["dosya"], v["mb"]))
        print("  en büyük:", ", ".join("%s (%.2f MB)" % (b["ad"], b["mb"]) for b in ozet["en_buyuk"]))
        if adresler:
            print("  içinde geçen harici adresler (gizlilik beyanıyla karşılaştır):", ", ".join("%s×%d" % kv for kv in adresler.most_common(8)))
        for n in paket.notlar:
            print("  NOT:", n)
        for t in taranmayan[:10]:
            print("  TARANMADI:", t)
        for u in uyarilar[:40]:
            print("  UYARI:", u)
        for s in sorunlar[:40]:
            print("  SORUN:", s)
        print("SONUÇ:", ("TEMİZ" if not sorunlar else "%d sorun" % len(sorunlar)) + (" (%d uyarı)" % len(uyarilar) if uyarilar else ""))
    sys.exit(1 if sorunlar else 0)


if __name__ == "__main__":
    main()
