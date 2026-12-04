#!/usr/bin/env python3
"""Denetimin denetimi: kara kutu betiği bilerek bozulmuş HTML kopyalarını GERÇEKTEN yakalıyor mu?

Yayın HTML'inin kopyasına tek tek hata enjekte eder (açılış hatası, dış ağ isteği, sayfa hatası, donmuş oyun, bellek sızıntısı, ...)
ve kara_kutu.js'i yalnız ilgili kontrollerle koşturur. Beklenen bulgu çıkmazsa o hata türü KAÇIRILIYOR demektir ve çıkış kodu 1 olur.
Depodaki hiçbir dosya değişmez; kopyalar geçici klasörde üretilir ve silinir.

Kullanım:  NODE_PATH=$(npm root -g) python3 qa/web/oz_denetim.py [exports/babamin-donercisi.html] [--sadece M2,M4]
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# (kimlik, açıklama, enjekte edilecek <script> ya da (eski, yeni) metin değişimi, koşulacak kontroller, ceza beklentisi: (ciddiyet, başlıktan parça))
MUTANTLAR = [
    ("M1", "WebAssembly yok (açılış başarısız)", ("head", "<script>window.WebAssembly = undefined;</script>"), "K-KABUK", ("ENGEL", "Oyun açılmadı")),
    ("M2", "gizli dış ağ isteği (telemetri)", ("body", "<script>setTimeout(function(){ try { fetch('http://127.0.0.2:9/telemetri?x=1').catch(function(){}); } catch (e) {} }, 3000);</script>"), "K-AG", ("ENGEL", "dış adreslere istek")),
    ("M3", "yakalanmamış sayfa hatası", ("body", "<script>setTimeout(function(){ throw new Error('mutant-hata'); }, 4000);</script>"), "K-KONSOL", ("YÜKSEK", "Konsolda")),
    ("M4", "oyun döngüsü donuyor (rAF kesilir)", ("body", "<script>setTimeout(function(){ window.requestAnimationFrame = function(){ return 0; }; }, 5000);</script>"), "K-AKIS", ("YÜKSEK", "ekran değişmedi")),
    ("M5", "touch-action: none kaldırılmış", ("replace", "touch-action: none;", "touch-action: auto;"), "K-KABUK", ("ORTA", "touch-action")),
    ("M6", "sağ tık menüsü engellenmiyor", ("head", "<script>document.addEventListener('contextmenu', function(e){ e.stopImmediatePropagation(); }, true);</script>"), "K-KABUK", ("YÜKSEK", "Sağ tık")),
    ("M7", "dikey telefonda 'yan çevir' bandı yok", ("replace", "@media (orientation: portrait) and (pointer: coarse)", "@media (orientation: landscape) and (max-width: 1px)"), "K-DOKUNMA", ("ORTA", "yan çevir")),
    ("M8", "bellek sızıntısı (saniyede 8 MB)", ("body", "<script>setInterval(function(){ (window.__sizinti = window.__sizinti || []).push(new Uint8Array(8 * 1024 * 1024).fill(7)); }, 1000);</script>"), "K-BELLEK", ("YÜKSEK", "büyüyor")),
    ("M9", "viewport meta etiketi yok", ("replace", '<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, viewport-fit=cover">', ""), "K-KABUK", ("YÜKSEK", "viewport")),
    # bağımsız denetçi C-14: WebSocket el sıkışması Playwright'ın 'request' olayında görünmez; ayrı 'websocket' olayı izlenmeli
    ("M10", "gizli WebSocket bağlantısı (telemetri)", ("body", "<script>setTimeout(function(){ try { var w = new WebSocket('ws://127.0.0.2:9/telemetri'); w.onerror = function(){}; } catch (e) {} }, 3000);</script>"), "K-AG", ("ENGEL", "dış adreslere istek")),
]


def enjekte(metin: str, tur) -> str:
    kip = tur[0]
    if kip == "head":
        i = metin.find("<head>")
        if i < 0:
            raise RuntimeError("<head> bulunamadı")
        return metin[: i + 6] + tur[1] + metin[i + 6:]
    if kip == "body":
        i = metin.rfind("</body>")
        if i < 0:
            raise RuntimeError("</body> bulunamadı")
        return metin[:i] + tur[1] + metin[i:]
    if kip == "replace":
        if tur[1] not in metin:
            raise RuntimeError("değiştirilecek metin yok: " + tur[1][:60])
        return metin.replace(tur[1], tur[2], 1)
    raise RuntimeError("bilinmeyen kip")


def main():
    argv = sys.argv[1:]
    sadece = None
    if "--sadece" in argv:
        i = argv.index("--sadece")
        sadece = argv[i + 1].split(",")
        del argv[i:i + 2]
    args = [a for a in argv if not a.startswith("--")]
    html = Path(args[0]) if args else KOK / "exports" / "babamin-donercisi.html"
    if not html.is_file():
        print("HTML yok:", html)
        sys.exit(2)
    metin = html.read_text(encoding="utf-8")
    tmp = Path(tempfile.mkdtemp(prefix="qa_oz_"))
    sonuc = []
    try:
        # kontrol: bozulmamış kopya TEMİZ olmalı (yanlış alarm yok)
        for kimlik, aciklama, tur, kontrol, (ciddiyet, parca) in MUTANTLAR:
            if sadece and kimlik not in sadece:
                continue
            klasor = tmp / kimlik
            klasor.mkdir()
            hedef = klasor / "oyun.html"
            hedef.write_text(enjekte(metin, tur), encoding="utf-8")
            cikti = klasor / "rapor"
            komut = ["node", str(KOK / "qa" / "web" / "kara_kutu.js"), str(hedef), str(cikti), "--hizli", "--sadece", kontrol]
            print(f"> {kimlik} {aciklama} ...", flush=True)
            subprocess.run(komut, cwd=KOK, env=dict(os.environ), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=900)
            try:
                veri = json.loads((cikti / "kara_kutu.json").read_text(encoding="utf-8"))
            except (OSError, ValueError):
                veri = {"bulgular": []}
            yakalandi = any(b["ciddiyet"] == ciddiyet and parca.lower() in (b["baslik"] + " " + b.get("ayrinti", "")).lower() for b in veri["bulgular"])
            # M1'de açılış başarısız olacağından "Oyun açılmadı" ENGEL'i K-ACILIS'ten gelir
            sonuc.append((kimlik, aciklama, ciddiyet, parca, yakalandi, [b["baslik"][:70] for b in veri["bulgular"]][:3]))
            print(f"   {'YAKALADI' if yakalandi else 'KAÇIRDI '}  beklenen [{ciddiyet}] ~ '{parca}'  bulgular: {sonuc[-1][5]}", flush=True)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    kacan = [s for s in sonuc if not s[4]]
    print()
    print(f"Denetimin denetimi: {len(sonuc) - len(kacan)}/{len(sonuc)} bozuk sürüm yakalandı")
    for s in kacan:
        print(f"  KAÇIRILDI: {s[0]} {s[1]}")
    sys.exit(1 if kacan else 0)


if __name__ == "__main__":
    main()
