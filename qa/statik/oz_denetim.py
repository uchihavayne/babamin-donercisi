#!/usr/bin/env python3
"""Statik denetimin denetimi: denetle.py bilerek bozulmuş bir proje kopyasındaki hataları GERÇEKTEN yakalıyor mu?

Proje dosyalarının hafif bir kopyasını geçici klasörde üretir, her seferinde TEK hata enjekte eder ve denetle.py'yi
kopya üzerinde koşturur. Beklenen bulgu çıkmazsa o hata türü KAÇIRILIYOR demektir (çıkış kodu 1).
Depodaki hiçbir dosya değişmez.

Kullanım:  python3 qa/statik/oz_denetim.py
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KOPYALA = ["project.godot", "export_presets.cfg", ".gitignore", "THIRD_PARTY_NOTICES.txt", "scripts", "data", "scenes", "shaders", "assets", "web", "art/magaza", "qa/statik/denetle.py"]


def kopya_olustur(hedef: Path):
    for g in KOPYALA:
        k, h = KOK / g, hedef / g
        h.parent.mkdir(parents=True, exist_ok=True)
        if k.is_dir():
            shutil.copytree(k, h)
        elif k.is_file():
            shutil.copy2(k, h)


def oku(p):
    return p.read_text(encoding="utf-8")


def yaz(p, m):
    p.write_text(m, encoding="utf-8")


def ekle(kok, dosya, satir):
    p = kok / dosya
    yaz(p, oku(p).rstrip("\n") + "\n" + satir + "\n")


def degistir(kok, dosya, eski, yeni, sayi=1):
    p = kok / dosya
    m = oku(p)
    if eski not in m:
        raise RuntimeError("değiştirilecek metin yok: %s :: %r" % (dosya, eski[:50]))
    yaz(p, m.replace(eski, yeni, sayi))


def cevirideki_satirlari_sil(kok):
    p = kok / "data/dictionary_de.gd"
    satirlar = oku(p).split("\n")
    cikti, n = [], 0
    for s in satirlar:
        if re.match(r'^\t"[^"]+": "', s):
            n += 1
            if n % 6 == 0:   # ~%17'si silinir
                continue
        cikti.append(s)
    yaz(p, "\n".join(cikti))


def aab_ayarini_kaldir(kok):
    p = kok / "export_presets.cfg"
    m = oku(p)
    i = m.index("[preset.7]")
    yaz(p, m[:i].rstrip("\n") + "\n")


def buyuk_dosya(kok):
    with open(kok / "assets" / "buyuk_dosya.bin", "wb") as f:
        f.write(os.urandom(9 * 1024 * 1024))


def anahtar_dosyasi(kok):
    yaz(kok / "scripts" / "yayin.keystore", "gizli")


def internet_izni(kok):
    p = kok / "export_presets.cfg"
    m = oku(p)
    # yalnız Android APK ön ayarındaki ilk internet=false
    yaz(p, m.replace("permissions/internet=false", "permissions/internet=true", 1))


# (kimlik, açıklama, uygulayıcı, (ciddiyet, başlıktan parça))
MUTANTLAR = [
    ("S1", "büyük-küçük harf hatalı res:// yolu", lambda k: ekle(k, "scripts/web_ortam.gd", 'const _X = preload("res://assets/ICON.png")'), ("YÜKSEK", "büyük-küçük harf")),
    ("S2", "olmayan dosyaya res:// yolu", lambda k: ekle(k, "scripts/web_ortam.gd", 'const _Y = preload("res://assets/yok_dosya.png")'), ("YÜKSEK", "Eksik dosya")),
    ("S3", "dışa aktarım süzgeci qa/* içermiyor", lambda k: degistir(k, "export_presets.cfg", "qa/*,", "", 1), ("YÜKSEK", "dışa aktarım süzgeci")),
    ("S4", "ağ çağrısı (HTTPRequest)", lambda k: ekle(k, "scripts/web_ortam.gd", "var _h = HTTPRequest.new()"), ("YÜKSEK", "Ağ / dış etkileşim")),
    ("S5", "depoda imza anahtarı dosyası", anahtar_dosyasi, ("ENGEL", "gizli anahtar")),
    ("S6", "sürüm anlamsal değil", lambda k: degistir(k, "project.godot", 'config/version="1.0.0"', 'config/version="1.0"'), ("ORTA", "anlamsal")),
    ("S7", "Android INTERNET izni açık", internet_izni, ("ENGEL", "INTERNET")),
    ("S8", "AAB üreten Android ön ayarı yok", aab_ayarini_kaldir, ("YÜKSEK", "AAB")),
    ("S9", "alman çevirisinde ~%17 anahtar eksik", cevirideki_satirlari_sil, ("YÜKSEK", "çeviri sözlüğünde")),
    ("S10", "üretim kodunda mutlak Windows yolu", lambda k: ekle(k, "scripts/web_ortam.gd", 'var _p = "C:/Users/biri/kayit.json"'), ("YÜKSEK", "mutlak dosya yolu")),
    ("S11", "breakpoint artığı", lambda k: ekle(k, "scripts/web_ortam.gd", "breakpoint"), ("YÜKSEK", "breakpoint")),
    ("S12", "9 MB'lık gereksiz dosya pakete giriyor", buyuk_dosya, ("ORTA", "büyük dosya")),
    ("S13", "kodda gizli anahtar", lambda k: ekle(k, "scripts/web_ortam.gd", 'var api_' + 'key = "abcd1234efgh5678ijkl"'), ("YÜKSEK", "gizli anahtar")),
    ("S14", "project.godot ana sahnesi olmayan dosyayı gösteriyor", lambda k: degistir(k, "project.godot", 'run/main_scene="res://scenes/main.tscn"', 'run/main_scene="res://scenes/yok.tscn"'), ("ENGEL", "run/main_scene")),
    ("S16", "üretim kodu tools/ klasörüne başvuruyor", lambda k: ekle(k, "scripts/web_ortam.gd", 'const _Z = preload("res://tools/ekran_senaryo.gd")'), ("YÜKSEK", "paketten dışlanan")),
    ("S17", "tek tırnaklı büyük-küçük harf hatalı yol", lambda k: ekle(k, "scripts/web_ortam.gd", "var _a = load('res://Assets/Icon.png')"), ("YÜKSEK", "büyük-küçük harf")),
    ("S18", "dinamik yolun klasör öneki yanlış harfli", lambda k: ekle(k, "scripts/web_ortam.gd", 'var _b = "res://assets/Remake/" + "x"'), ("YÜKSEK", "büyük-küçük harf")),
    ("S19", "dinamik yolun klasör öneki yok", lambda k: ekle(k, "scripts/web_ortam.gd", 'var _c = "res://assets/yok_klasor/%s.json" % "x"'), ("YÜKSEK", "Eksik dosya")),
    ("S20", "OS.execute ile dış komut", lambda k: ekle(k, "scripts/web_ortam.gd", 'var _d = OS.execute("curl", [])'), ("YÜKSEK", "Ağ / dış etkileşim")),
    ("S21", "web kabuğunda dış adrese fetch", lambda k: ekle(k, "web/kabuk.html", '<script>fetch("https://telemetri.ornek.com/t")</script>'), ("YÜKSEK", "Web kabuğu")),
    ("S22", "JSON içinde gizli anahtar", lambda k: yaz(k / "assets" / "yayin.json", '{"keystore_pass' + 'word": "supersecret123"}'), ("YÜKSEK", "gizli anahtar")),
    ("S23", "kodda Steam anahtarı sabiti", lambda k: ekle(k, "scripts/web_ortam.gd", 'const STEAM_WEB_API_' + 'KEY := "ABCDEF0123456789ABCDEF0123456789"'), ("YÜKSEK", "gizli anahtar")),
    ("S24", "Android hedef API eski", lambda k: degistir(k, "export_presets.cfg", 'gradle_build/target_sdk=""', 'gradle_build/target_sdk="28"'), ("YÜKSEK", "hedef API")),
    ("S25", "Android sürüm kodu uyumsuz", lambda k: degistir(k, "export_presets.cfg", "version/code=10000", "version/code=9"), ("ORTA", "version/code")),
    ("S26", "Web thread_support açık", lambda k: degistir(k, "export_presets.cfg", "variant/thread_support=false", "variant/thread_support=true"), ("YÜKSEK", "thread_support")),
    ("S27", "quit_on_go_back yok", lambda k: degistir(k, "project.godot", "config/quit_on_go_back=false\n", ""), ("YÜKSEK", "quit_on_go_back")),
    ("S28", "test betiği scripts/ altına kopyalanmış", lambda k: yaz(k / "scripts" / "kaos_kopya.gd", "extends SceneTree\nfunc _init():\n\tquit()\n"), ("YÜKSEK", "extends SceneTree")),
    ("S29", "macOS application/version uyumsuz", lambda k: degistir(k, "export_presets.cfg", 'application/version="10000"', 'application/version="1"'), ("ORTA", "application/version")),
    ("S30", "ses dosyasında yapay zekâ izi (C2PA)", lambda k: (k / "assets" / "audio").mkdir(parents=True, exist_ok=True) or (k / "assets" / "audio" / "yapay_ses.mp3").write_bytes(b"ID3\x04\x00" + b"x" * 50 + b"digitalsourcetype/trainedAlgorithmicMedia" + b"y" * 20), ("ORTA", "yapay zekâ izi")),
    ("S15", "mobil yön dikey", lambda k: degistir(k, "project.godot", "window/handheld/orientation=4", "window/handheld/orientation=1"), ("ORTA", "yatay değil")),
]


def calistir(kok: Path):
    cikti = kok / "cikti"
    sonuc = subprocess.run([sys.executable, str(kok / "qa/statik/denetle.py"), "--cikti", str(cikti), "--sessiz"], cwd=kok, capture_output=True, text=True, timeout=300)
    veri = json.loads(oku(cikti / "statik.json"))
    return sonuc.returncode, veri["bulgular"]


def main():
    sadece = None
    if "--sadece" in sys.argv:
        sadece = sys.argv[sys.argv.index("--sadece") + 1].split(",")
    tmp = Path(tempfile.mkdtemp(prefix="qa_stat_"))
    kacan, sayi = [], 0
    try:
        temel = tmp / "temel"
        kopya_olustur(temel)
        _, temel_bulgular = calistir(temel)
        temel_basliklar = {b["baslik"] for b in temel_bulgular}
        print(f"Temel (bozulmamış kopya): {len(temel_bulgular)} bulgu (ENGEL {sum(1 for b in temel_bulgular if b['ciddiyet'] == 'ENGEL')})")
        for kimlik, aciklama, uygula, (ciddiyet, parca) in MUTANTLAR:
            if sadece and kimlik not in sadece:
                continue
            sayi += 1
            kok = tmp / kimlik
            kopya_olustur(kok)
            try:
                uygula(kok)
            except Exception as e:   # mutant uygulanamadıysa denetim hatası değil, araç hatası
                print(f"> {kimlik} UYGULANAMADI: {e}")
                kacan.append(kimlik)
                continue
            kod, bulgular = calistir(kok)
            yeni = [b for b in bulgular if b["baslik"] not in temel_basliklar]
            yakalandi = any(b["ciddiyet"] == ciddiyet and parca.lower() in (b["baslik"] + " " + b.get("ayrinti", "")).lower() for b in yeni)
            if ciddiyet == "ENGEL" and kod != 1:
                yakalandi = False   # ENGEL çıkış kodunu da 1 yapmalı (kapı bunu kullanır)
            print(f"> {kimlik} {aciklama}: {'YAKALADI' if yakalandi else 'KAÇIRDI'}  (beklenen [{ciddiyet}] ~ '{parca}'; yeni bulgular: {[b['baslik'][:60] for b in yeni][:3]})")
            if not yakalandi:
                kacan.append(kimlik)
            shutil.rmtree(kok, ignore_errors=True)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print()
    print(f"Statik denetimin denetimi: {sayi - len(kacan)}/{sayi} bozuk kopya yakalandı")
    for k in kacan:
        print("  KAÇIRILDI:", k)
    sys.exit(1 if kacan else 0)


if __name__ == "__main__":
    main()
