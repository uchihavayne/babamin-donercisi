#!/usr/bin/env python3
"""Statik kalite denetimi (bağımsız; Godot çalıştırmaz, yalnız dosyalara bakar).

Kullanım:  python3 qa/statik/denetle.py [--cikti KLASOR] [--sessiz]
Çıkış kodu: 0 = ENGEL yok, 1 = en az bir ENGEL (kalite kapısı bunu kullanır).
Çıktı: KLASOR/statik.json ve KLASOR/statik.md  (varsayılan qa/raporlar/son)

Ölçütler qa/OLCUTLER.md içindedir (kategori kimlikleri C1..C12). Bu betik geliştiricinin testlerinden bağımsızdır: oyunun iç API'lerini kullanmaz.
"""
import fnmatch
import json
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF_API_MIN = 35   # Google Play yeni uygulama / güncelleme için en düşük hedef API (yıllık yükselir: gözden geçir)
BULGULAR = []
SAYAC = Counter()


def bulgu(ciddiyet, kategori, baslik, ayrinti="", dosya="", satir=0, sahip="gelistirici"):
    """sahip='kullanici': geliştiricinin kendi başına kapatamayacağı iş (hesap, imza, hukuki karar). Kapıyı kapatmaz, yayın kontrol listesine gider."""
    SAYAC[ciddiyet if sahip == "gelistirici" else "KULLANICI"] += 1
    BULGULAR.append({"kimlik": "S%03d" % (len(BULGULAR) + 1), "ciddiyet": ciddiyet, "kategori": kategori, "baslik": baslik,
                     "ayrinti": ayrinti, "dosya": dosya, "satir": satir, "sahip": sahip})


def metin_oku(yol: Path) -> str:
    try:
        return yol.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def dosyalari_listele():
    """Projedeki dosyalar (göreli, / ayırıcılı, TAM büyük-küçük harf). .git / .godot / exports / artifacts / node_modules hariç."""
    atla = {".git", ".godot", "exports", "artifacts", "node_modules", "__pycache__"}
    sonuc = []
    for kok, klasorler, dosyalar in os.walk(KOK):
        klasorler[:] = [k for k in klasorler if k not in atla]
        for d in dosyalar:
            tam = Path(kok) / d
            sonuc.append(tam.relative_to(KOK).as_posix())
    return sonuc


DOSYALAR = dosyalari_listele()
TAM_KUME = set(DOSYALAR)
KUCUK_HARITA = defaultdict(list)
for _d in DOSYALAR:
    KUCUK_HARITA[_d.lower()].append(_d)
KLASOR_KUME = set()
for _d in DOSYALAR:
    p = _d.split("/")
    for i in range(1, len(p)):
        KLASOR_KUME.add("/".join(p[:i]))
KLASOR_KUCUK = {k.lower(): k for k in KLASOR_KUME}
METIN_UZANTI = {".gd", ".tscn", ".tres", ".cfg", ".godot", ".json", ".gdshader", ".import"}


# ---------------------------------------------------------------- S1: res:// yolları (büyük-küçük harf + eksik dosya)
def res_yollari():
    kalip = re.compile(r"""["'](res://[^"'\n]*)["']""")   # tek ve cift tirnak
    eksik = defaultdict(list)
    harf = defaultdict(list)
    disarida = defaultdict(list)
    PAKETE_GIRMEYEN = ("tools/", "tests/", "art/", "source/", "validation/", "qa/", "blender/")
    taranan = 0
    for g in DOSYALAR:
        if g.startswith(("qa/", "tests/", "tools/", "blender/", "source/", "art/", "web/", "validation/")):
            continue
        uz = os.path.splitext(g)[1]
        if uz not in METIN_UZANTI and g != "project.godot" and g != "export_presets.cfg":
            continue
        if g.endswith(".import"):
            continue
        taranan += 1
        for no, satir in enumerate(metin_oku(KOK / g).splitlines(), 1):
            for m in kalip.finditer(satir):
                yol = m.group(1)[6:]
                if not yol or yol.startswith((".godot", "user:")):
                    continue
                dinamik = yol.endswith("/") or any(c in yol for c in "%{*")
                if dinamik:
                    # biçimli / birleştirilen yol ("res://x/%s/a.json" % ad, "res://x/" + ad): değişken kısım denetlenemez ama SABİT KLASÖR ÖNEKİ denetlenir
                    on = re.split(r"[%{*]", yol, maxsplit=1)[0]
                    on = on if on.endswith("/") else (on.rsplit("/", 1)[0] + "/" if "/" in on else "")
                    yol = on.rstrip("/")
                    if not yol:
                        continue
                if yol.startswith(PAKETE_GIRMEYEN):
                    disarida[yol].append((g, no))   # üretim kodu paketten dışlanan bir klasöre başvuruyor: paketlenmiş oyunda dosya yok
                    continue
                if yol in TAM_KUME or yol in KLASOR_KUME or yol.startswith(("artifacts/", "exports/")):
                    continue   # artifacts/ ve exports/ çalışma anında üretilir (testler / derleme)
                kucuk = yol.lower()
                if kucuk in KUCUK_HARITA or kucuk in KLASOR_KUCUK:
                    harf[yol].append((g, no))
                else:
                    # eksik: uzantılı dosya yolu ya da dinamik yolun sabit klasör öneki
                    if os.path.splitext(yol)[1] or dinamik:
                        eksik[yol].append((g, no))
    for yol, yerler in harf.items():
        bulgu("YÜKSEK", "C11", "Büyük-küçük harf uyumsuz yol: Linux / Android / macOS'ta dosya bulunamaz",
              "res://%s  (gerçekte: %s)" % (yol, ", ".join(KUCUK_HARITA.get(yol.lower(), [KLASOR_KUCUK.get(yol.lower(), "?")]))), yerler[0][0], yerler[0][1])
    for yol, yerler in disarida.items():
        bulgu("YÜKSEK", "C12", "Üretim kodu paketten dışlanan klasöre başvuruyor", "res://%s  (%d yerde): dışa aktarım süzgeci bu klasörü paketlemez, paketlenmiş oyunda dosya bulunamaz" % (yol, len(yerler)), yerler[0][0], yerler[0][1])
    for yol, yerler in eksik.items():
        bulgu("YÜKSEK", "C1", "Eksik dosya: koddaki res:// yolu bulunamıyor", "res://%s  (%d yerde)" % (yol, len(yerler)), yerler[0][0], yerler[0][1])
    return taranan


# ---------------------------------------------------------------- S2/S3: dışa aktarım ön ayarları
def onayar_oku():
    metin = metin_oku(KOK / "export_presets.cfg")
    ayarlar = {}
    bolum = None
    for satir in metin.splitlines():
        m = re.match(r"\[(preset\.\d+)(\.options)?\]", satir)
        if m:
            bolum = (m.group(1), bool(m.group(2)))
            ayarlar.setdefault(m.group(1), {"opt": {}})
            continue
        m = re.match(r'([^=\s]+)=(.*)', satir)
        if m and bolum:
            deger = m.group(2).strip()
            if deger.startswith('"') and deger.endswith('"'):
                deger = deger[1:-1]
            (ayarlar[bolum[0]]["opt"] if bolum[1] else ayarlar[bolum[0]])[m.group(1)] = deger
    return ayarlar


def proje_ayarlari():
    """project.godot -> {'bolum/anahtar': ham_deger}. Bölüm adı anahtarın önüne eklenir (ör. application/config/version)."""
    sonuc = {}
    bolum = ""
    for satir in metin_oku(KOK / "project.godot").splitlines():
        m = re.match(r"\[([^\]]+)\]\s*$", satir)
        if m:
            bolum = m.group(1)
            continue
        m = re.match(r"([^=;\s][^=]*)=(.*)$", satir)
        if m:
            sonuc[(bolum + "/" if bolum else "") + m.group(1).strip()] = m.group(2).strip()
    return sonuc


_PROJE = None


def proje_ayar(anahtar, varsayilan=""):
    global _PROJE
    if _PROJE is None:
        _PROJE = proje_ayarlari()
    d = _PROJE.get(anahtar)
    if d is None:
        return varsayilan
    return d[1:-1] if d.startswith('"') and d.endswith('"') else d


def onayar_denetimi():
    ayarlar = onayar_oku()
    gerekli_dislama = ["tests/*", "tools/*", "art/*", "source/*", "validation/*", "exports/*", "artifacts/*", "qa/*", "blender/*"]
    surum = proje_ayar("application/config/version")
    beklenen_kod = ""
    m = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)", surum or "")
    if m:
        beklenen_kod = str(int(m.group(1)) * 10000 + int(m.group(2)) * 100 + int(m.group(3)))
    aab_var = False
    for kimlik, a in ayarlar.items():
        ad = a.get("name", kimlik)
        plat = a.get("platform", "")
        opt = a["opt"]
        dislama = [x.strip() for x in a.get("exclude_filter", "").split(",") if x.strip()]
        eksik = [g for g in gerekli_dislama if g not in dislama]
        if eksik:
            bulgu("YÜKSEK", "C12", "[%s] dışa aktarım süzgeci geliştirici klasörlerini dışlamıyor" % ad,
                  "Eksik dışlama: %s. Betikler / test / kaynak dosyalar yayın paketine girer (şişme + kaynak sızıntısı)." % ", ".join(eksik), "export_presets.cfg")
        if a.get("export_filter") != "all_resources":
            bulgu("DÜŞÜK", "C12", "[%s] export_filter=%s" % (ad, a.get("export_filter")), "", "export_presets.cfg")
        paket = opt.get("package/unique_name", opt.get("application/bundle_identifier", ""))
        if paket and paket.startswith("com.myfathersdoner"):
            bulgu("ORTA", "C12", "[%s] yer tutucu paket kimliği: %s" % (ad, paket),
                  "Mağazada benzersiz olmalı; KULLANICI KARARI (alan adı / geliştirici adı). Yayından sonra değiştirilemez.", "export_presets.cfg", sahip="kullanici")
        for anahtar in ("application/short_version", "version/name"):
            if anahtar in opt and surum and opt[anahtar] != surum:
                bulgu("ORTA", "C12", "[%s] sürüm uyumsuz: %s=%s, proje=%s" % (ad, anahtar, opt[anahtar], surum), "", "export_presets.cfg")
        if plat == "Android":
            if opt.get("gradle_build/use_gradle_build") == "true" and opt.get("gradle_build/export_format") == "1":
                aab_var = True
            if beklenen_kod and opt.get("version/code", "") != beklenen_kod:
                bulgu("ORTA", "C12", "[%s] version/code=%s, projeden türeyen beklenen=%s" % (ad, opt.get("version/code"), beklenen_kod), "Android sürüm kodu = ana·10000 + ara·100 + yama.", "export_presets.cfg")
            hedef = opt.get("gradle_build/target_sdk", "")
            if hedef.isdigit() and int(hedef) < HEDEF_API_MIN:
                bulgu("YÜKSEK", "C12", "[%s] hedef API %s, Google Play şartı en az %d" % (ad, hedef, HEDEF_API_MIN), "gradle_build/target_sdk güncellenmeli (Play şartı yıllık yükselir; HEDEF_API_MIN sabitini yıllık gözden geçir).", "export_presets.cfg")
            elif not hedef and opt.get("gradle_build/use_gradle_build") == "true":
                bulgu("ORTA", "C12", "[%s] hedef API (gradle_build/target_sdk) boş: Godot şablon varsayılanı kullanılır" % ad, "KULLANICI İŞİ: yükleme sırasında Play Console'un güncel hedef API şartıyla karşılaştır.", "export_presets.cfg", sahip="kullanici")
            if opt.get("architectures/arm64-v8a") != "true":
                bulgu("ENGEL", "C12", "[%s] arm64-v8a kapalı" % ad, "Google Play 64-bit zorunlu.", "export_presets.cfg")
            izinler = [k for k, v in opt.items() if k.startswith("permissions/") and v == "true"]
            if "permissions/internet" in izinler:
                bulgu("ENGEL", "C12", "[%s] INTERNET izni açık" % ad, "GIZLILIK.md 'ağ yok' diyor; izin beyanı ile gerçek davranış çelişir (mağaza formu / gizlilik beyanı).", "export_presets.cfg")
            diger = [k for k in izinler if k not in ("permissions/vibrate", "permissions/internet")]
            if diger:
                bulgu("ORTA", "C12", "[%s] beklenmeyen izinler: %s" % (ad, ", ".join(diger)), "Çevrimdışı oyun: en az izin (yalnız titreşim) beklenir; gizlilik beyanıyla uyumlu olmalı.", "export_presets.cfg")
            if not opt.get("keystore/release", opt.get("keystore/release_user", "")):
                bulgu("ORTA", "C12", "[%s] yayın imzası (keystore) tanımsız" % ad, "KULLANICI İŞİ: keystore üretilip ortam değişkeniyle verilmeli; depoya girmemeli.", "export_presets.cfg", sahip="kullanici")
        if plat == "iOS":
            for anahtar in ("application/app_store_team_id", "application/provisioning_profile_uuid_release"):
                if not opt.get(anahtar):
                    bulgu("ORTA", "C12", "[%s] %s boş" % (ad, anahtar), "KULLANICI İŞİ: Apple geliştirici hesabı; iOS derlemesi yalnız macOS + Xcode'da yapılır.", "export_presets.cfg", sahip="kullanici")
        if plat == "macOS" and opt.get("notarization/notarization") in ("0", None):
            bulgu("ORTA", "C12", "[%s] noter onayı (notarization) kapalı" % ad, "İmzasız / onaysız macOS uygulaması Gatekeeper uyarısı verir; KULLANICI İŞİ (Apple hesabı).", "export_presets.cfg", sahip="kullanici")
        if plat == "Windows Desktop" and not (opt.get("application/product_name") and opt.get("application/file_description")):
            bulgu("DÜŞÜK", "C12", "[%s] exe ürün adı / dosya açıklaması boş (Windows 'Ayrıntılar' sekmesi ve görev yöneticisi boş görünür)" % ad, "application/product_name ve application/file_description doldurulabilir (simge proje simgesinden gelir).", "export_presets.cfg")
        if plat == "Web" and opt.get("variant/thread_support") == "true":
            bulgu("YÜKSEK", "C11", "[%s] thread_support açık" % ad, "Çok iş parçacıklı web derlemesi SharedArrayBuffer + COOP/COEP başlıkları ister; iframe / itch.io gömmesini bozar.", "export_presets.cfg")
        if plat in ("iOS", "macOS") and beklenen_kod and opt.get("application/version", "") != beklenen_kod:
            bulgu("ORTA", "C12", "[%s] application/version=%s, projeden türeyen beklenen=%s" % (ad, opt.get("application/version"), beklenen_kod), "", "export_presets.cfg")
    if any(a.get("platform") == "Android" for a in ayarlar.values()) and not aab_var:
        bulgu("YÜKSEK", "C12", "Android için AAB üreten ön ayar yok",
              "Google Play yeni uygulamalar için AAB ister; gradle_build/use_gradle_build=true + export_format=1 olan bir ön ayar gerekir (derleme: Android SDK + JDK + build template).", "export_presets.cfg")
    return len(ayarlar)


# ---------------------------------------------------------------- S4: proje ayarları
def proje_denetimi():
    surum = proje_ayar("application/config/version")
    if not re.fullmatch(r"\d+\.\d+\.\d+", surum or ""):
        bulgu("ORTA", "C12", "project.godot config/version anlamsal sürüm değil: %r" % surum, "", "project.godot")
    for anahtar in ("application/config/icon", "application/run/main_scene"):
        yol = proje_ayar(anahtar)
        if not yol.startswith("res://") or yol[6:] not in TAM_KUME:
            bulgu("ENGEL", "C1", "project.godot %s geçersiz: %r" % (anahtar, yol), "", "project.godot")
    if proje_ayar("application/config/quit_on_go_back") != "false":
        bulgu("YÜKSEK", "C11", "quit_on_go_back kapalı değil: Android geri tuşu uygulamayı (panel açıkken bile) kapatır", "project.godot application/config/quit_on_go_back=false olmalı; geri tuşunu oyun işler (platform_shell.geri_istegi).", "project.godot")
    yon = proje_ayar("display/window/handheld/orientation")
    if yon not in ("0", "2", "4"):
        bulgu("ORTA", "C11", "Mobil yön ayarı yatay değil: %r (yatay oyun için 0, 2 ya da 4)" % yon, "", "project.godot")
    if proje_ayar("rendering/textures/vram_compression/import_etc2_astc") != "true":
        bulgu("YÜKSEK", "C8", "ETC2/ASTC doku sıkıştırması kapalı", "Mobil cihazlarda bellek / yükleme sorunu çıkarabilir.", "project.godot")
    if proje_ayar("rendering/renderer/rendering_method") != "gl_compatibility":
        bulgu("ORTA", "C11", "Render yöntemi GL Compatibility değil", "Web ve eski mobil cihazlar için Compatibility önerilir.", "project.godot")
    ikon = proje_ayar("application/config/icon")
    if ikon.startswith("res://") and ikon[6:] in TAM_KUME:
        try:
            boy = (KOK / ikon[6:]).stat().st_size
            ust = (KOK / ikon[6:]).read_bytes()[16:24]
            gen, yuk = int.from_bytes(ust[:4], "big"), int.from_bytes(ust[4:], "big")
            magaza = [g for g in DOSYALAR if g.startswith("art/magaza/ikon_")]
            if (gen < 512 or yuk < 512) and not any("1024" in g for g in magaza) :
                bulgu("ORTA", "C12", "Uygulama simgesi küçük: %dx%d ve art/magaza/ içinde 1024'lük büyütülmüş sürüm yok" % (gen, yuk), ikon, "project.godot")
        except (OSError, ValueError):
            pass


# ---------------------------------------------------------------- S5: boyut / sızan dosyalar
def boyut_denetimi():
    ayarlar = onayar_oku()
    dislama = []
    for a in ayarlar.values():
        if a.get("name") == "Windows":
            dislama = [x.strip() for x in a.get("exclude_filter", "").split(",") if x.strip()]
    girenler = []
    for g in DOSYALAR:
        if any(fnmatch.fnmatch(g, p) for p in dislama):
            continue
        if g.endswith((".import", ".uid")) or g.startswith((".gitignore",)):
            continue
        girenler.append((g, (KOK / g).stat().st_size))
    toplam = sum(b for _, b in girenler)
    en_buyuk = sorted(girenler, key=lambda x: -x[1])[:12]
    for g, b in en_buyuk:
        if b > 8 * 1024 * 1024:
            bulgu("ORTA", "C8", "Çok büyük dosya pakete giriyor: %s (%.1f MB)" % (g, b / 1048576), "", g)
    if toplam > 200 * 1024 * 1024:
        bulgu("YÜKSEK", "C8", "Pakete girecek varlık toplamı büyük: %.0f MB" % (toplam / 1048576), "Mobil mağaza sınırları (Android 200 MB taban) ve indirme süresi.")
    # geliştirici türü dosyalar süzgeçten geçip girenler (ör. .py .sh .md zaten kaynak dışı; betik / sahne olanlar pakete girer)
    for g, _ in girenler:
        if g.startswith(("qa/", "blender/", "web/")) and g.endswith((".gd", ".tscn", ".tres")):
            bulgu("YÜKSEK", "C12", "Geliştirici betiği pakete girer: %s" % g, "exclude_filter'a ekle", g)
    return toplam, en_buyuk


# ---------------------------------------------------------------- S6: ağ / gizlilik / gizli anahtar
def agi_ve_gizlilik():
    ag_kalip = re.compile(r"HTTPRequest|HTTPClient|WebSocketPeer|StreamPeerTCP|StreamPeerTLS|PacketPeerUDP|UDPServer|TCPServer|ENetMultiplayerPeer|ENetConnection|WebRTC\w*|UPNP|JavaScriptBridge\.(?:eval|get_interface|create_callback)|OS\.shell_open|OS\.execute|OS\.create_process|OS\.create_instance")
    url_kalip = re.compile(r"https?://[^\s\"')]+")
    ag = defaultdict(list)
    urller = defaultdict(list)
    for g in DOSYALAR:
        if not g.endswith(".gd") or g.startswith(("tests/", "tools/", "qa/")):
            continue
        for no, satir in enumerate(metin_oku(KOK / g).splitlines(), 1):
            if satir.lstrip().startswith("#"):
                continue
            m = ag_kalip.search(satir)
            if m:
                ag[m.group(0)].append((g, no))
            for u in url_kalip.findall(satir):
                urller[u].append((g, no))
    ag_belirteci = re.compile(r"fetch\(|XMLHttpRequest|sendBeacon|WebSocket|document\.cookie|import\(|new Image|\.src\s*=|https?:")
    for ad, yerler in ag.items():
        if ad.startswith("JavaScriptBridge"):
            kotu = []
            for g, no in yerler:
                satir = metin_oku(KOK / g).splitlines()[no - 1]
                if ag_belirteci.search(satir):
                    kotu.append((g, no))
            if not kotu:
                SAYAC["bilgi_js_eval"] += len(yerler)   # yalnız web kabuğuna ait, ağ belirteci yok: bulgu sayılmaz
                continue
            yerler = kotu
        bulgu("YÜKSEK", "C12", "Ağ / dış etkileşim API'si: %s (%d yerde)" % (ad, len(yerler)),
              "Oyun çevrimdışı ve izinsiz olmalı (gizlilik beyanı). İlk: %s:%d" % yerler[0], yerler[0][0], yerler[0][1])
    for u, yerler in urller.items():
        bulgu("ORTA" if u.startswith("http://") else "DÜŞÜK", "C12", "Koda gömülü adres: %s" % u, "Gizlilik beyanıyla uyumlu mu? %s:%d" % yerler[0], yerler[0][0], yerler[0][1])
    # gizli anahtar / imza dosyaları
    yasak_uzanti = (".keystore", ".jks", ".p12", ".pem", ".mobileprovision", ".pfx", ".p8")
    for g in DOSYALAR:
        if g.endswith(yasak_uzanti) or os.path.basename(g) in (".env", "id_rsa", "credentials.json"):
            bulgu("ENGEL", "C12", "İmza / gizli anahtar dosyası depoda: %s" % g, "Depodan çıkarılmalı ve anahtar yenilenmeli.", g)
    gizli = re.compile(r"AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AIza[0-9A-Za-z_\-]{35}|xox[baprs]-[0-9A-Za-z\-]{10,}|sk_live_[0-9A-Za-z]{16,}"
                       r"|(?i:[A-Za-z_]*(?:api[_-]?key|secret|passwd|password|token|keystore)[A-Za-z_]*[\"']?\s*(?::=|=|:)\s*[\"'][^\"'\n]{8,}[\"'])")
    for g in DOSYALAR:
        if os.path.splitext(g)[1] not in (".gd", ".cfg", ".json", ".sh", ".py", ".js", ".cjs", ".md", ".godot"):
            continue
        if g.endswith("package-lock.json"):
            continue
        for no, satir in enumerate(metin_oku(KOK / g).splitlines(), 1):
            if gizli.search(satir):
                bulgu("YÜKSEK", "C12", "Olası gizli anahtar / parola: %s" % g, satir.strip()[:80], g, no)


def web_kabugu_agi():
    """web/kabuk.html ve web/tek_dosya_yukleyici.js oyuncuya giden sayfa kodudur: dış adres / ağ API'si olmamalı (C-13/4)."""
    kalip = re.compile(r"https?://[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)+|XMLHttpRequest|sendBeacon|new\s+WebSocket|EventSource|importScripts")
    for g in ("web/kabuk.html", "web/tek_dosya_yukleyici.js"):
        if g not in TAM_KUME:
            continue
        for no, satir in enumerate(metin_oku(KOK / g).splitlines(), 1):
            m = kalip.search(satir)
            if m:
                bulgu("YÜKSEK", "C12", "Web kabuğu dış adrese / ağ API'sine başvuruyor: %s" % m.group(0)[:60], "Oyun çevrimdışı olmalı (gizlilik beyanı). %s:%d" % (g, no), g, no)


def test_kopyasi():
    """scripts/ ya da data/ altında `extends SceneTree` olan betik test / araç betiğidir (tests/ ve tools/ bunlarla doludur); üretim
    klasörüne kopyalanmışsa pakete girer ve oyunun kendi çalışma zamanında anlamsızdır (bağımsız denetçi C-19)."""
    for g in DOSYALAR:
        if g.endswith(".gd") and g.startswith(("scripts/", "data/", "shaders/", "scenes/")):
            if re.search(r"^extends\s+SceneTree\b", metin_oku(KOK / g), re.M):
                bulgu("YÜKSEK", "C12", "Test / araç betiği üretim klasöründe (extends SceneTree): %s" % g, "tests/ ya da tools/ altında olmalı; burada pakete girer.", g)


# ---------------------------------------------------------------- S7: geliştirici artıkları / platform sabitleri
def gelistirici_artiklari():
    print_say = Counter()
    mutlak = []
    kalip_mutlak = re.compile(r"[\"'](?:[A-Za-z]:[\\/]|/home/|/Users/)")
    for g in DOSYALAR:
        if not g.endswith(".gd"):
            continue
        uretim = not g.startswith(("tests/", "tools/", "qa/"))
        for no, satir in enumerate(metin_oku(KOK / g).splitlines(), 1):
            s = satir.strip()
            if s.startswith("#"):
                continue
            if uretim and re.search(r"(?<![\w.])print\(", s):
                print_say[g] += 1
            if uretim and kalip_mutlak.search(s):
                mutlak.append((g, no, s[:90]))
            if uretim and re.match(r"breakpoint\b", s):
                bulgu("YÜKSEK", "C12", "breakpoint artığı", s, g, no)
    for g, n in print_say.most_common():
        if n >= 1:
            bulgu("DÜŞÜK", "C12", "Üretim betiğinde print() çağrısı: %s (%d)" % (g, n), "Yayın derlemesinde konsolu kirletir / yavaşlatır; yalnız hata ayıklama kancasıyla çağrılmalı.", g)
    for g, no, s in mutlak:
        bulgu("YÜKSEK", "C11", "Üretim kodunda mutlak dosya yolu: %s" % s, "Taşınabilir olmayan yol (Windows / macOS / mobil).", g, no)


# ---------------------------------------------------------------- S8: çeviri sözlüklerinin anahtar eşitliği
def ceviri_denetimi():
    dosyalar = sorted(g for g in DOSYALAR if re.fullmatch(r"data/dictionary_[a-z]{2}\.gd", g))
    if not dosyalar:
        return
    kalip = re.compile(r'"((?:[^"\\\n]|\\.)*)"\s*:\s*"((?:[^"\\\n]|\\.)*)"')
    sozluk = {}
    for g in dosyalar:
        dil = re.search(r"dictionary_([a-z]{2})", g).group(1)
        sozluk[dil] = {m.group(1): m.group(2) for m in kalip.finditer(metin_oku(KOK / g))}
    tum = set()
    for d in sozluk.values():
        tum |= set(d)
    for dil, d in sozluk.items():
        eksik = tum - set(d)
        ayni = [k for k, v in d.items() if v == k and len(k) > 12 and re.search(r"[A-Za-zÇĞİÖŞÜçğıöşü]{4}", k)]
        oran = len(eksik) / max(1, len(tum))
        if oran > 0.02:
            bulgu("YÜKSEK", "C5", "[%s] çeviri sözlüğünde %%%.1f anahtar eksik (%d / %d)" % (dil, oran * 100, len(eksik), len(tum)), "İlk eksikler: " + " | ".join(sorted(eksik)[:4]), "data/dictionary_%s.gd" % dil)
        elif eksik:
            bulgu("DÜŞÜK", "C5", "[%s] %d çeviri anahtarı eksik" % (dil, len(eksik)), " | ".join(sorted(eksik)[:3]), "data/dictionary_%s.gd" % dil)
    return {dil: len(d) for dil, d in sozluk.items()}


# ---------------------------------------------------------------- S9: lisans / atıf
def lisans_denetimi():
    medya = [g for g in DOSYALAR if g.lower().endswith((".ttf", ".otf", ".woff", ".woff2", ".ogg", ".wav", ".mp3", ".m4a"))]
    bildirim = [g for g in DOSYALAR if re.search(r"(^|/)(THIRD[_-]?PARTY[_-]?NOTICES|NOTICES?|COPYRIGHT|LICENSES?)[^/]*\.txt$", g, re.I) and not g.startswith(("qa/", "tests/", "tools/", "art/", "source/"))]
    if not bildirim:
        bulgu("ORTA", "C12", "Godot / üçüncü taraf lisans bildirimi (.txt) yok",
              "Godot (MIT) bildirimi dağıtılan pakette bulunmalı; *.md dışlandığı için ayrı bir .txt gerekir. tools/lisans_yaz.gd ile üretilir.")
    kaynak_belge = [g for g in DOSYALAR if re.search(r"assets/(audio/)?(KAYNAK|SOURCES?|CREDITS|LISANS|LICENSE)[^/]*$", g, re.I)]
    if medya and not kaynak_belge:
        bulgu("ORTA", "C12", "Ses / yazı tipi dosyalarının kaynağı ve lisansı belgelenmemiş (%d dosya)" % len(medya),
              "KULLANICI İŞİ: dosyalar kendi üretimin mi, lisanslı mı doğrula; lisanslıysa assets/audio/KAYNAK.txt içine yaz. Örnek: %s" % ", ".join(medya[:3]),
              sahip="kullanici")


    # 21. tur (bağımsız PCK taraması): ses dosyasının içinde Suno şarkı adresi + C2PA "yapay zekâ ile üretildi" etiketi çıktı. Üretken yapay zekâ
    # izi taşıyan varlık, mağaza beyanını (Steam: yapay zekâ içerik formu) ve üretim planının ticari kullanım hakkını ilgilendirir: KULLANICI KARARI.
    yz_izleri = [(re.compile(rb"trainedAlgorithmicMedia", re.I), "IPTC/C2PA 'yapay zekâ ile üretildi' etiketi"),
                 (re.compile(rb"suno\.com/song/[0-9a-f\-]{8,}", re.I), "Suno şarkı adresi"),
                 (re.compile(rb"(?:udio\.com/songs|midjourney|dall-?e|stability\.ai|adobe firefly|elevenlabs|openai)", re.I), "üretken yapay zekâ servisi adı")]
    for g in DOSYALAR:
        if not (g.startswith("assets/") and g.lower().endswith((".mp3", ".ogg", ".wav", ".m4a", ".png", ".jpg", ".jpeg", ".webp", ".ttf", ".otf"))):
            continue
        try:
            yol = KOK / g
            if yol.stat().st_size > 12 * 1024 * 1024:
                continue
            veri = yol.read_bytes()
        except OSError:
            continue
        izler = [ad for desen, ad in yz_izleri if desen.search(veri)]
        if izler:
            bulgu("ORTA", "C12", "Üretken yapay zekâ izi taşıyan varlık: %s" % g,
                  "Dosyanın üst verisinde: %s. KULLANICI KARARI: (1) üretim hesabının planı ticari kullanımı kapsıyor mu (ör. Suno ücretsiz planda ticari hak yok; plan + üretim tarihi kanıtını sakla), "
                  "(2) Steam mağaza formundaki yapay zekâ içerik beyanını doldur, (3) üst veriyi gizlemek için SİLME (gizleme sayılır; beyan et), (4) assets/audio/KAYNAK.txt içine yaz." % ", ".join(izler),
                  g, sahip="kullanici")


# ---------------------------------------------------------------- S10: depo hijyeni
def depo_hijyeni():
    try:
        izlenen = subprocess.run(["git", "ls-files", "-z"], cwd=KOK, capture_output=True, check=True).stdout.decode("utf-8", "replace").split("\0")
    except (OSError, subprocess.CalledProcessError):
        return
    buyuk = []
    for g in izlenen:
        if not g:
            continue
        try:
            b = (KOK / g).stat().st_size
        except OSError:
            continue
        if b > 20 * 1024 * 1024:
            buyuk.append((g, b))
    for g, b in buyuk:
        bulgu("ORTA", "C12", "Depoda büyük dosya: %s (%.1f MB)" % (g, b / 1048576), "Git geçmişini şişirir; LFS / dış depolama düşünülmeli.", g)
    gitignore = metin_oku(KOK / ".gitignore")
    for gerekli in ("exports", "artifacts", ".godot"):
        if gerekli not in gitignore:
            bulgu("ORTA", "C12", ".gitignore '%s' içermiyor" % gerekli, "", ".gitignore")
    # her .gd icin .uid (Godot 4.4+) ; eksikse yeni makinede uid kayar
    eksik_uid = [g for g in izlenen if g.endswith(".gd") and (g + ".uid") not in izlenen]
    if len(eksik_uid) > 5:
        bulgu("DÜŞÜK", "C12", "%d betiğin .uid dosyası depoda yok" % len(eksik_uid), ", ".join(eksik_uid[:4]))


def main():
    cikti = KOK / "qa" / "raporlar" / "son"
    sessiz = "--sessiz" in sys.argv
    if "--cikti" in sys.argv:
        cikti = Path(sys.argv[sys.argv.index("--cikti") + 1])
    cikti.mkdir(parents=True, exist_ok=True)
    ozet = {}
    ozet["res_taranan_dosya"] = res_yollari()
    ozet["onayar_sayisi"] = onayar_denetimi()
    proje_denetimi()
    ozet["paket_toplam_mb"], en_buyuk = boyut_denetimi()
    ozet["paket_toplam_mb"] = round(ozet["paket_toplam_mb"] / 1048576, 1)
    ozet["en_buyuk"] = [(g, round(b / 1048576, 2)) for g, b in en_buyuk[:8]]
    agi_ve_gizlilik()
    web_kabugu_agi()
    test_kopyasi()
    gelistirici_artiklari()
    ozet["ceviri_anahtar_sayisi"] = ceviri_denetimi()
    lisans_denetimi()
    depo_hijyeni()
    sirali = sorted(BULGULAR, key=lambda b: ["ENGEL", "YÜKSEK", "ORTA", "DÜŞÜK"].index(b["ciddiyet"]))
    sonuc = {"ozet": ozet, "sayilar": dict(SAYAC), "bulgular": sirali}
    (cikti / "statik.json").write_text(json.dumps(sonuc, ensure_ascii=False, indent=1), encoding="utf-8")
    satirlar = ["# Statik denetim sonucu", "", "Sayılar: " + ", ".join("%s %d" % (k, SAYAC.get(k, 0)) for k in ("ENGEL", "YÜKSEK", "ORTA", "DÜŞÜK", "KULLANICI")) + "  (KULLANICI = geliştiricinin tek başına kapatamayacağı iş)", ""]
    satirlar += ["Özet: " + json.dumps(ozet, ensure_ascii=False), ""]
    satirlar += ["| Kimlik | Ciddiyet | Sahip | Kat. | Bulgu | Yer |", "| --- | --- | --- | --- | --- | --- |"]
    for b in sirali:
        yer = ("%s:%d" % (b["dosya"], b["satir"]) if b["satir"] else b["dosya"])
        satirlar.append("| %s | %s | %s | %s | %s %s | %s |" % (b["kimlik"], b["ciddiyet"], b["sahip"], b["kategori"], b["baslik"].replace("|", "/"), ("— " + b["ayrinti"].replace("|", "/").replace("\n", " ")) if b["ayrinti"] else "", yer))
    (cikti / "statik.md").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    if not sessiz:
        print("STATIK DENETIM ", json.dumps(dict(SAYAC), ensure_ascii=False), " -> ", cikti / "statik.md")
        for b in sirali[:40]:
            etiket = "KULLANICI İŞİ" if b.get("sahip") == "kullanici" else b["ciddiyet"]
            print("  [%s] %s %s" % (etiket, b["baslik"], ("(%s:%d)" % (b["dosya"], b["satir"])) if b["dosya"] else ""))
    # çıkış kodu: 1 = ENGEL, 2 = ENGEL yok ama (kullanıcı işi dışında) YÜKSEK var, 0 = temiz (kapı kararını ozet_yaz.py verir)
    sys.exit(1 if SAYAC.get("ENGEL", 0) else (2 if SAYAC.get("YÜKSEK", 0) else 0))


if __name__ == "__main__":
    main()
