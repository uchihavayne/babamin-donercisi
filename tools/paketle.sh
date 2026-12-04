#!/bin/sh
# Paketleme: kalite kapısı + dışa aktarma + lisans bildirimi + sağlama toplamı + rapor.
# YAYINLAMAZ, İMZALAMAZ, MAĞAZAYA YÜKLEMEZ (hesap / anahtar gerektiren adımlar PAKETLEME.md'de, sende kalır).
#
# Kullanım (proje kökünden):
#   GODOT=/godot/yolu sh tools/paketle.sh [--platform web,linux,windows,macos] [--kapi hizli|tam|atla] [--kirli-izin] [--cikti KLASOR]
#
#   --platform  virgülle: web, linux, linux-arm64, windows, macos, android (APK), aab (Android App Bundle), ios (Xcode projesi)
#               varsayılan: web,linux,windows,macos. android / aab Android SDK + JDK ister; ios yalnız macOS + Xcode'da (PAKETLEME.md).
#   --kapi      hizli (varsayılan): statik + kara kutu (hızlı)   tam: + tüm birim / GPU testleri ve yayın adayı eşiği   atla: kapı yok (ÖNERİLMEZ)
#   --kirli-izin  commitlenmemiş değişiklik varken de paketle (varsayılan: reddeder; paket hangi commit'ten çıktı belli olsun)
#   --cikti     paketlerin yazılacağı klasör (varsayılan exports/paketler/<surum>)
# Önkoşul: Godot 4.7.2 + ilgili dışa aktarma şablonları (python3 tools/web_sablon_indir.py --platform linux,windows,macos).
# Çıkış: 0 = istenen tüm paketler üretildi, 1 = kapı kaldı ya da bir paket üretilemedi, 2 = önkoşul eksik.
set -u
KOK="$(cd "$(dirname "$0")/.." && pwd)"
cd "$KOK" || exit 2
GODOT="${GODOT:-godot}"
PLATFORMLAR="web,linux,windows,macos"
KAPI="hizli"
KIRLI=0
CIKTI=""
while [ $# -gt 0 ]; do
	case "$1" in
		--platform) shift; PLATFORMLAR="$1" ;;
		--kapi) shift; KAPI="$1" ;;
		--kirli-izin) KIRLI=1 ;;
		--cikti) shift; CIKTI="$1" ;;
		*) echo "bilinmeyen secenek: $1" >&2; exit 2 ;;
	esac
	shift
done
PY=python3
command -v python3 > /dev/null 2>&1 || PY=python
SURUM="$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot | head -n 1)"
[ -n "$SURUM" ] || { echo "HATA: project.godot config/version okunamadi" >&2; exit 2; }
COMMIT="$(git rev-parse --short HEAD 2> /dev/null || echo yok)"
[ -n "$CIKTI" ] || CIKTI="exports/paketler/$SURUM"
if command -v sha256sum > /dev/null 2>&1; then HASH="sha256sum"; else HASH="shasum -a 256"; fi

echo "== paketleme: surum $SURUM, commit $COMMIT, platformlar: $PLATFORMLAR, kapi: $KAPI"
if [ "$KIRLI" = "0" ] && [ -n "$(git status --porcelain 2> /dev/null | grep -v ' validation/' | grep -v ' artifacts/' | grep -v ' exports/')" ]; then
	echo "HATA: commitlenmemis degisiklik var; once commit et (paket hangi koddan cikti belli olsun) ya da --kirli-izin ver." >&2
	exit 2
fi
command -v "$GODOT" > /dev/null 2>&1 || [ -x "$GODOT" ] || { echo "HATA: Godot bulunamadi (GODOT=...)" >&2; exit 2; }

# ---- 1) web derlemesi (kalite kapisinin kara kutusu bunu dener) ve kapi
case ",$PLATFORMLAR," in *,web,*) WEB=1 ;; *) WEB=0 ;; esac
if [ "$WEB" = "1" ] || [ "$KAPI" != "atla" ]; then
	echo "== web derlemesi"
	GODOT="$GODOT" sh tools/web_derle.sh --tek --zip || { echo "HATA: web derlemesi basarisiz" >&2; exit 1; }
fi
case "$KAPI" in
	hizli) echo "== kalite kapisi (hizli)"; GODOT="$GODOT" sh qa/kalite_kapisi.sh --hizli || { echo "KAPI KALDI: qa/raporlar/son/OZET.md" >&2; exit 1; } ;;
	tam) echo "== kalite kapisi (tam, yayin adayi esigi)"; GODOT="$GODOT" sh qa/kalite_kapisi.sh --tam --yayin || { echo "KAPI KALDI: qa/raporlar/son/OZET.md" >&2; exit 1; } ;;
	atla) echo "UYARI: kalite kapisi atlandi (onerilmez)" ;;
	*) echo "bilinmeyen --kapi degeri: $KAPI" >&2; exit 2 ;;
esac

rm -rf "${CIKTI:?}"
mkdir -p "$CIKTI"
# ---- 2) lisans bildirimleri (motorun kendi metninden)
"$GODOT" --headless --path . --script tools/lisans_yaz.gd -- --cikti "$CIKTI/LICENSES-FULL.txt" --tam > /dev/null 2>&1 || echo "UYARI: LICENSES-FULL.txt uretilemedi"
cp THIRD_PARTY_NOTICES.txt "$CIKTI/THIRD_PARTY_NOTICES.txt"
"$GODOT" --headless --path . --import > /dev/null 2>&1 || true

ADLAR=""
SONUC=0
# Android SDK: ortam degiskeni YA DA Godot editor ayari (export/android/android_sdk_path). Godot SDK yolunu editor ayarindan okur; yalniz
# ortam degiskenine bakmak SDK kurulu olsa bile paketi atliyordu (bagimsiz denetim C-18).
android_sdk_var() {
	[ -n "${ANDROID_HOME:-}${ANDROID_SDK_ROOT:-}" ] && return 0
	for d in "$HOME/.config/godot" "$HOME/Library/Application Support/Godot" "${APPDATA:-/yok}/Godot"; do
		grep -qs 'export/android/android_sdk_path *= *"[^"]\+"' "$d"/editor_settings-4*.tres 2> /dev/null && return 0
	done
	return 1
}
zip_bildirim_ekle() {   # $1 = zip dosyasi: lisans bildirimlerini zip'in köküne ekler (Godot MIT + üçüncü taraf; dağıtılan pakette bulunmalı)
	"$PY" - "$1" "$CIKTI" <<'PYEOF'
import os, sys, zipfile
hedef, kaynak = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(hedef, "a", zipfile.ZIP_DEFLATED) as z:
    mevcut = set(z.namelist())
    for ad in ("THIRD_PARTY_NOTICES.txt", "LICENSES-FULL.txt"):
        yol = os.path.join(kaynak, ad)
        if os.path.isfile(yol) and ad not in mevcut:
            z.write(yol, ad)
PYEOF
}
dev_arsivi() {   # $1=kaynak arsiv  $2=-DEV hedef arsiv  $3=arsiv icindeki dev.txt yolu: AYNI arsivin kopyasi + dev.txt (gelistirici paneli: T / DEV). TEST ICINDIR, yayinlama.
	"$PY" - "$1" "$2" "$3" <<'PYEOF'
import io, shutil, sys, tarfile, zipfile
kaynak, hedef, ic = sys.argv[1:4]
metin = ("Bu dosya gelistirici panelini acar (T tusu / sag ustteki DEV dugmesi).\n"
         "SADECE test icindir: bu dosyayi iceren arsivi YAYINLAMA; yayin paketlerinde dev.txt yoktur.\n").encode("utf-8")
if kaynak.endswith(".tar.gz"):
    with tarfile.open(kaynak, "r:gz") as g, tarfile.open(hedef, "w:gz") as c:
        for m in g.getmembers():
            c.addfile(m, g.extractfile(m) if m.isfile() else None)
        ti = tarfile.TarInfo(ic); ti.size = len(metin); ti.mode = 0o644
        c.addfile(ti, io.BytesIO(metin))
else:
    shutil.copyfile(kaynak, hedef)
    with zipfile.ZipFile(hedef, "a", zipfile.ZIP_DEFLATED) as z:
        z.writestr(ic, metin)
PYEOF
}
paketle_masaustu() {   # $1=etiket  $2=on ayar adi  $3=cikti klasoru  $4=ana dosya  $5=arsiv turu (zip|tar)
	etiket="$1"; onayar="$2"; klasor="exports/$3"; ana="$4"; tur="$5"
	rm -rf "${klasor:?}"; mkdir -p "$klasor"
	if ! "$GODOT" --headless --path . --export-release "$onayar" "$klasor/$ana" > "$CIKTI/$etiket-derleme.log" 2>&1; then
		echo "   ATLANDI/BASARISIZ: $etiket (bkz. $CIKTI/$etiket-derleme.log; sablon kurulu mu?  python3 tools/web_sablon_indir.py --platform $etiket)"
		SONUC=1; return
	fi
	[ -f "$klasor/$ana" ] || { echo "   BASARISIZ: $etiket ($klasor/$ana yok)"; SONUC=1; return; }
	# paket icerigi: yasak klasor / dosya turu (tests, tools, qa, source, art ...) pakete girmis mi?
	kontrol_dosyasi="$klasor/MyFathersDoner.pck"; [ -f "$kontrol_dosyasi" ] || kontrol_dosyasi="$klasor/$ana"
	if ! "$PY" qa/paket/pck_denetle.py "$kontrol_dosyasi" > "$CIKTI/$etiket-pck.txt" 2>&1; then
		echo "   BASARISIZ: $etiket paket icerigi temiz degil (bkz. $CIKTI/$etiket-pck.txt)"; SONUC=1; return
	fi
	cp "$CIKTI/THIRD_PARTY_NOTICES.txt" "$CIKTI/LICENSES-FULL.txt" "$klasor/" 2> /dev/null
	arsiv="MyFathersDoner-$SURUM-$etiket"
	case "$tur" in
		dosya)   # .apk / .aab: mağazaya olduğu gibi gider, arşive sarılmaz
			cp "$klasor/$ana" "$CIKTI/$arsiv.${ana##*.}" ;;
		zipekle)   # macOS: Godot zaten .app içeren bir zip üretir; ikinci bir zip'e SARMA, bildirimleri aynı zip'in köküne ekle
			cp "$klasor/$ana" "$CIKTI/$arsiv.zip" && zip_bildirim_ekle "$CIKTI/$arsiv.zip" ;;
		*)
			"$PY" - "$klasor" "$CIKTI/$arsiv" "$tur" <<'PYEOF'
import os, sys, tarfile, zipfile
klasor, hedef, tur = sys.argv[1], sys.argv[2], sys.argv[3]
kok = "MyFathersDoner"
if tur == "tar":
    with tarfile.open(hedef + ".tar.gz", "w:gz") as t:
        for ad in sorted(os.listdir(klasor)):
            t.add(os.path.join(klasor, ad), arcname=os.path.join(kok, ad))
else:
    with zipfile.ZipFile(hedef + ".zip", "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for ad in sorted(os.listdir(klasor)):
            yol = os.path.join(klasor, ad)
            if os.path.isfile(yol):
                z.write(yol, os.path.join(kok, ad))
PYEOF
			;;
	esac
	case "$tur" in
		tar) dev_arsivi "$CIKTI/$arsiv.tar.gz" "$CIKTI/$arsiv-DEV.tar.gz" "MyFathersDoner/dev.txt" && echo "   tamam: $etiket (-DEV: test icin dev.txt'li kopya)" ;;
		zip) dev_arsivi "$CIKTI/$arsiv.zip" "$CIKTI/$arsiv-DEV.zip" "MyFathersDoner/dev.txt" && echo "   tamam: $etiket (-DEV: test icin dev.txt'li kopya)" ;;
		zipekle) dev_arsivi "$CIKTI/$arsiv.zip" "$CIKTI/$arsiv-DEV.zip" "dev.txt" && echo "   tamam: $etiket (-DEV: dev.txt .app'in yaninda)" ;;
	esac
	echo "   tamam: $etiket"
}

echo "== paketler"
for p in $(echo "$PLATFORMLAR" | tr ',' ' '); do
	case "$p" in
		web)
			if cp exports/babamin-donercisi.html "$CIKTI/MyFathersDoner-$SURUM-web.html" && cp exports/babamin-donercisi-web.zip "$CIKTI/MyFathersDoner-$SURUM-web.zip"; then
				zip_bildirim_ekle "$CIKTI/MyFathersDoner-$SURUM-web.zip"
				if "$PY" qa/paket/pck_denetle.py "$CIKTI/MyFathersDoner-$SURUM-web.zip" > "$CIKTI/web-pck.txt" 2>&1; then echo "   tamam: web"
				else echo "   BASARISIZ: web paket icerigi temiz degil (bkz. $CIKTI/web-pck.txt)"; SONUC=1; fi
				# test icin: AYNI derleme, yalniz sayfa basina window.DONER_DEV = true (gelistirici paneli: T / DEV). Yayinlama.
				if "$PY" tools/web_tek_dosya.py exports/web "$CIKTI/MyFathersDoner-$SURUM-web-DEV.html" --dev > "$CIKTI/web-dev-derleme.log" 2>&1; then echo "   tamam: web (-DEV: gelistirici paneli acik, test icin)"
				else echo "   UYARI: web -DEV uretilemedi (bkz. $CIKTI/web-dev-derleme.log)"; fi
			else SONUC=1; fi ;;
		linux) paketle_masaustu linux "Linux" linux MyFathersDoner.x86_64 tar ;;
		linux-arm64) paketle_masaustu linux-arm64 "Linux ARM64" linux-arm64 MyFathersDoner.arm64 tar ;;
		windows) paketle_masaustu windows "Windows" windows MyFathersDoner.exe zip ;;
		macos) paketle_masaustu macos "macOS" macos MyFathersDoner.zip zipekle ;;
		android)
			if ! android_sdk_var; then echo "   ATLANDI: android (Android SDK bulunamadi: ANDROID_HOME / ANDROID_SDK_ROOT ya da Godot editor ayari export/android/android_sdk_path; PAKETLEME.md bolum 5)"; SONUC=1
			else paketle_masaustu android "Android" android MyFathersDoner.apk dosya; fi ;;
		aab)
			if ! android_sdk_var; then echo "   ATLANDI: aab (Android SDK bulunamadi: ANDROID_HOME / ANDROID_SDK_ROOT ya da Godot editor ayari export/android/android_sdk_path; PAKETLEME.md bolum 5)"; SONUC=1
			elif [ ! -f android/build/build.gradle ]; then echo "   ATLANDI: aab (android/build yok: Project > Install Android Build Template ya da PAKETLEME.md bolum 5)"; SONUC=1
			else paketle_masaustu aab "Android AAB" android MyFathersDoner.aab dosya; fi ;;
		ios)
			case "$(uname -s)" in
				Darwin) paketle_masaustu ios "iOS" ios MyFathersDoner.zip zip ;;
				*) echo "   ATLANDI: ios (yalniz macOS + Xcode'da; PAKETLEME.md bolum 6)"; SONUC=1 ;;
			esac ;;
		*) echo "   bilinmeyen platform: $p"; SONUC=1 ;;
	esac
done

# ---- 3) saglama toplamlari ve rapor
(cd "$CIKTI" && ls | grep -v -e '\.log$' -e SHA256SUMS -e PAKET-RAPORU | while read -r f; do [ -f "$f" ] && $HASH "$f"; done > SHA256SUMS.txt)
AGAC="temiz"
[ -n "$(git status --porcelain 2> /dev/null | grep -v ' validation/' | grep -v ' artifacts/' | grep -v ' exports/')" ] && AGAC="KIRLI (--kirli-izin: paket commit ile birebir uyusmayabilir)"
[ "$KAPI" != "atla" ] && [ -f qa/raporlar/son/OZET.md ] && cp qa/raporlar/son/OZET.md "$CIKTI/KALITE-OZETI.md"
"$PY" - "$CIKTI" "$SURUM" "$COMMIT" "$PLATFORMLAR" "$KAPI" "$AGAC" <<'PYEOF'
import os, sys, datetime
klasor, surum, commit, platformlar, kapi, agac = sys.argv[1:7]
satir = ["# Paket raporu", "", "- Sürüm: %s" % surum, "- Commit: %s" % commit, "- Platformlar (istenen): %s" % platformlar, "- Kalite kapısı: %s%s" % (kapi, " (özet: KALITE-OZETI.md)" if os.path.isfile(os.path.join(klasor, "KALITE-OZETI.md")) else ""), "- Çalışma ağacı: %s" % agac,
         "- Tarih: %s" % datetime.datetime.now().strftime("%Y-%m-%d %H:%M"), "- İmza: YOK (imzasız paketler; mağaza imzası PAKETLEME.md'de, kullanıcı işi)", "- **-DEV dosyaları yalnız TEST içindir** (aynı derleme + geliştirici paneli: T tuşu / DEV düğmesi); yayınlama", "", "| Dosya | Boyut | SHA-256 |", "| --- | --- | --- |"]
sums = {}
try:
    for s in open(os.path.join(klasor, "SHA256SUMS.txt"), encoding="utf-8"):
        h, _, ad = s.strip().partition(" ")
        sums[ad.strip().lstrip("*")] = h
except OSError:
    pass
for ad in sorted(os.listdir(klasor)):
    yol = os.path.join(klasor, ad)
    if ad.endswith(".log") or ad in ("SHA256SUMS.txt", "PAKET-RAPORU.md") or not os.path.isfile(yol):
        continue
    satir.append("| %s | %.1f MB | `%s` |" % (ad, os.path.getsize(yol) / 1048576, sums.get(ad, "?")[:16] + "…"))
pck = []
for ad in sorted(os.listdir(klasor)):
    if ad.endswith("-pck.txt"):
        sonuc = [s.strip() for s in open(os.path.join(klasor, ad), encoding="utf-8", errors="replace") if s.startswith("SONUÇ")]
        uyari = [s.strip() for s in open(os.path.join(klasor, ad), encoding="utf-8", errors="replace") if s.strip().startswith("UYARI")]
        pck.append("| %s | %s | %d |" % (ad[:-len("-pck.txt")], sonuc[0] if sonuc else "?", len(uyari)))
if pck:
    satir += ["", "## Paket içeriği denetimi (qa/paket/pck_denetle.py)", "", "| Platform | Sonuç | Uyarı |", "| --- | --- | --- |"] + pck
open(os.path.join(klasor, "PAKET-RAPORU.md"), "w", encoding="utf-8").write("\n".join(satir) + "\n")
print("\n".join(satir))
PYEOF
echo
echo "Paketler: $CIKTI  (SHA256SUMS.txt, PAKET-RAPORU.md)"
exit $SONUC
