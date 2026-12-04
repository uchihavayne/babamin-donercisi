#!/bin/sh
# Kalite kapısı: statik denetim + kara kutu denetimi (+ --tam: tüm birim testleri). Paketlemeden önce çalıştırılır.
# Kullanım (proje kökünden):
#   GODOT=/godot/yolu sh qa/kalite_kapisi.sh [--derle] [--tam] [--hizli] [--yayin] [--html DOSYA]
#     --derle   önce web sürümünü yeniden derler (tools/web_derle.sh --tek --zip --dev)
#     --tam     tests/hepsi.sh (tüm birim + GPU testleri; uzun) de koşar
#     --hizli   kara kutuyu kısa kipte koşar
#     --yayin   çıkış kodunu yayın adayı eşiğine göre verir (ENGEL=0 ve YÜKSEK=0 ve testler geçti)
#     --html    denetlenecek tek dosya HTML (varsayılan exports/babamin-donercisi.html)
# Çıktı: qa/raporlar/son/ (OZET.md, statik.*, kara_kutu.*, ekranlar/). Çıkış 0 = kapı geçti, 1 = kaldı, 2 = çalıştırılamadı.
# Gereken: python3; kara kutu için Node + Playwright + Chromium (NODE_PATH=$(npm root -g) gerekebilir).
KOK="$(cd "$(dirname "$0")/.." && pwd)"
cd "$KOK" || exit 2
GODOT="${GODOT:-godot}"
HTML="exports/babamin-donercisi.html"
DERLE=0; TAM=0; HIZLI=""; YAYIN=""
while [ $# -gt 0 ]; do
	case "$1" in
		--derle) DERLE=1 ;;
		--tam) TAM=1 ;;
		--hizli) HIZLI="--hizli" ;;
		--yayin) YAYIN="--yayin" ;;
		--html) shift; HTML="$1" ;;
		*) echo "bilinmeyen secenek: $1" >&2; exit 2 ;;
	esac
	shift
done
CIKTI="qa/raporlar/son"
rm -rf "${CIKTI:?}"
mkdir -p "$CIKTI/ekranlar"
PY=python3
command -v python3 > /dev/null 2>&1 || PY=python

if [ "$DERLE" = "1" ]; then
	echo "== web derlemesi"
	GODOT="$GODOT" sh tools/web_derle.sh --tek --zip --dev > "$CIKTI/derleme.log" 2>&1 || { echo "web derlemesi basarisiz (bkz. $CIKTI/derleme.log)"; exit 2; }
fi

echo "== statik denetim"
"$PY" qa/statik/denetle.py --cikti "$CIKTI" --sessiz || true
"$PY" - <<'PYEOF'
import json
d = json.load(open("qa/raporlar/son/statik.json", encoding="utf-8"))
print("   ", d["sayilar"])
PYEOF

echo "== kara kutu denetimi ($HTML)"
if [ ! -f "$HTML" ]; then
	echo "   $HTML yok: once  sh qa/kalite_kapisi.sh --derle  ya da  sh tools/web_derle.sh --tek"
	exit 2
fi
if command -v node > /dev/null 2>&1; then
	NODE_PATH="${NODE_PATH:-$(npm root -g 2>/dev/null)}" node qa/web/kara_kutu.js "$HTML" "$CIKTI" $HIZLI > "$CIKTI/kara_kutu.log" 2>&1
	KK=$?
	echo "$KK" > "$CIKTI/kara_kutu_cikis.txt"
	tail -n 3 "$CIKTI/kara_kutu.log"
	# 0 = temiz, 1 = ENGEL bulundu (rapor yine yazilir), baska = betik coktu / calismadi (rapor yok): nedeni gorunur olsun
	if [ "$KK" != "0" ] && [ "$KK" != "1" ]; then echo "   KARA KUTU CALISMADI (cikis $KK): $CIKTI/kara_kutu.log"; fi
else
	echo "   node yok: kara kutu calistirilamadi"
	exit 2
fi

if [ "$TAM" = "1" ]; then
	echo "== birim ve gorsel testler (tests/hepsi.sh; uzun surer)"
	GODOT="$GODOT" sh tests/hepsi.sh > "$CIKTI/testler.log" 2>&1
	SON="$(tail -n 1 "$CIKTI/testler.log")"
	# sonuc kanitli yazilir: hangi commit, calisma agaci temiz miydi, log degismemis mi (ozet_yaz.py bunlari dogrular)
	"$PY" - "$CIKTI" "$SON" <<'PYEOF'
import hashlib, json, subprocess, sys, datetime
klasor, son = sys.argv[1], sys.argv[2]
def git(*a):
    try:
        return subprocess.run(["git", *a], capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        return ""
h = hashlib.sha256(open(klasor + "/testler.log", "rb").read()).hexdigest()
d = {"durum": "GECTI" if son.strip() == "HEPSI GECTI" else "KALDI", "kalan": "" if son.strip() == "HEPSI GECTI" else son.strip()[:300],
     "commit": git("rev-parse", "HEAD"), "kirli": bool(git("status", "--porcelain")), "log_sha256": h, "zaman": datetime.datetime.now().isoformat(timespec="seconds")}
open(klasor + "/testler.json", "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=1) + "\n")
PYEOF
	echo "   $SON"
fi

echo "== ozet"
"$PY" qa/ozet_yaz.py "$CIKTI" $YAYIN
DURUM=$?
echo "Ayrintilar: $CIKTI/OZET.md"
exit $DURUM
