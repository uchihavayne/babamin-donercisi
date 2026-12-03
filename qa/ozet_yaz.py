#!/usr/bin/env python3
"""Kalite kapısı özeti: statik.json + kara_kutu.json (+ testler.json) -> OZET.md ve karar.

Kullanım: python3 qa/ozet_yaz.py [KLASOR] [--yayin]
  KLASOR  varsayılan qa/raporlar/son
  --yayin çıkış kodunu yayın adayı eşiğine (ENGEL=0, YÜKSEK=0) göre verir; yoksa iç deneme eşiğine (ENGEL=0, YÜKSEK<=3)

Kabul edilen bulgular qa/kabul_edilen.json içinde GEREKÇEYLE tutulur (yalnız YÜKSEK ve altı; ENGEL asla kabul edilemez).
Kullanıcı işi olan (sahip=kullanici) statik bulgular kapıyı kapatmaz; "yayından önce senin yapacakların" listesine gider.
"""
import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]
SIRA = ["ENGEL", "YÜKSEK", "ORTA", "DÜŞÜK"]


def oku(yol):
    try:
        return json.loads(Path(yol).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def git_ozet():
    try:
        sonuc = subprocess.run(["git", "log", "-1", "--format=%h %s"], cwd=KOK, capture_output=True, text=True, check=True)
        kirli = subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True, check=True).stdout.strip()
        return sonuc.stdout.strip() + (" (+ commitlenmemiş değişiklik var)" if kirli else "")
    except (OSError, subprocess.CalledProcessError):
        return "git bilgisi yok"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    klasor = Path(args[0]) if args else KOK / "qa" / "raporlar" / "son"
    yayin = "--yayin" in sys.argv
    statik = oku(klasor / "statik.json")
    kara = oku(klasor / "kara_kutu.json")
    testler = oku(klasor / "testler.json")
    kabul = oku(KOK / "qa" / "kabul_edilen.json") or []

    gecerli_kabul = [k for k in kabul if isinstance(k, dict) and k.get("eslesme") and len(str(k.get("gerekce", ""))) >= 25]
    gecersiz_kabul = [k for k in kabul if k not in gecerli_kabul]

    tum = []
    for kaynak, veri in (("statik", statik), ("kara_kutu", kara)):
        if not veri:
            continue
        for b in veri.get("bulgular", []):
            b = dict(b)
            b["kaynak"] = kaynak
            tum.append(b)

    sayilar = {k: 0 for k in SIRA}
    kabul_edildi, kullanici_isi, sayilan = [], [], []
    for b in tum:
        if b.get("sahip") == "kullanici":
            kullanici_isi.append(b)
            continue
        k = next((x for x in gecerli_kabul if x["eslesme"] in b["baslik"] and x.get("kaynak", b["kaynak"]) == b["kaynak"]), None)
        if k and b["ciddiyet"] != "ENGEL":
            kabul_edildi.append((b, k))
            continue
        sayilar[b["ciddiyet"]] = sayilar.get(b["ciddiyet"], 0) + 1
        sayilan.append(b)

    satirlar = ["# Kalite kapısı özeti", ""]
    satirlar.append(f"- Sürüm: {git_ozet()}")
    satirlar.append(f"- Statik denetim: {'çalıştı' if statik else '**ÇALIŞMADI**'}; kara kutu: {'çalıştı' + (' (hızlı mod)' if kara and kara.get('hizli') else '') if kara else '**ÇALIŞMADI**'}")
    if testler:
        satirlar.append(f"- Birim testleri: {testler.get('durum')} {testler.get('kalan', '')}".rstrip())
    else:
        satirlar.append("- Birim testleri: bu koşuda **çalıştırılmadı** (`--tam` ile çalıştırılır)")
    satirlar.append("")
    satirlar.append("| Düzey | Sayı (kabul edilenler ve kullanıcı işleri hariç) |")
    satirlar.append("| --- | --- |")
    for k in SIRA:
        satirlar.append(f"| {k} | {sayilar[k]} |")
    satirlar.append("")

    testler_tamam = bool(testler) and testler.get("durum") == "GECTI"
    otomatik_tamam = bool(statik) and bool(kara)
    ic = otomatik_tamam and sayilar["ENGEL"] == 0 and sayilar["YÜKSEK"] <= 3 and (not testler or testler_tamam)
    yayin_adayi = otomatik_tamam and sayilar["ENGEL"] == 0 and sayilar["YÜKSEK"] == 0 and testler_tamam
    satirlar.append("## Karar")
    satirlar.append("")
    satirlar.append(f"- İç deneme paketi (ENGEL = 0, YÜKSEK ≤ 3): **{'GEÇTİ' if ic else 'KALDI'}**")
    if yayin_adayi:
        satirlar.append("- Yayın adayı (ENGEL = 0, YÜKSEK = 0, birim testleri geçti): **GEÇTİ**")
    else:
        neden = []
        if not otomatik_tamam:
            neden.append("otomatik denetimlerden biri çalışmadı")
        if sayilar["ENGEL"]:
            neden.append("ENGEL var")
        if sayilar["YÜKSEK"]:
            neden.append("YÜKSEK var")
        if not testler_tamam:
            neden.append("birim testleri bu koşuda geçti diye doğrulanmadı")
        satirlar.append(f"- Yayın adayı (ENGEL = 0, YÜKSEK = 0, birim testleri geçti): **KALDI** ({', '.join(neden)})")
    satirlar.append("")

    if sayilan:
        satirlar.append("## Açık bulgular")
        satirlar.append("")
        for b in sorted(sayilan, key=lambda x: SIRA.index(x["ciddiyet"])):
            yer = b.get("dosya", "")
            if b.get("satir"):
                yer += ":%s" % b["satir"]
            satirlar.append(f"- **{b['kimlik']} [{b['ciddiyet']}] {b['kategori']}** ({b['kaynak']}) {b['baslik']}" + (f" — {b['ayrinti']}" if b.get("ayrinti") else "") + (f" `{yer}`" if yer else ""))
        satirlar.append("")
    if kabul_edildi:
        satirlar.append("## Gerekçeyle kabul edilen bulgular")
        satirlar.append("")
        for b, k in kabul_edildi:
            satirlar.append(f"- [{b['ciddiyet']}] {b['baslik']} — gerekçe: {k['gerekce']} ({k.get('tarih', '')})")
        satirlar.append("")
    if gecersiz_kabul:
        satirlar.append("## Geçersiz kabul kayıtları (gerekçe en az 25 karakter olmalı; sayılmadı)")
        satirlar.append("")
        for k in gecersiz_kabul:
            satirlar.append(f"- {k}")
        satirlar.append("")
    if kullanici_isi:
        satirlar.append("## Yayından önce kullanıcının yapacakları (kapıyı kapatmaz)")
        satirlar.append("")
        for b in kullanici_isi:
            satirlar.append(f"- {b['baslik']} — {b.get('ayrinti', '')}")
        satirlar.append("")
    if kara:
        satirlar.append("## Kara kutu kontrolleri")
        satirlar.append("")
        satirlar.append("| Kontrol | Kat. | Süre | Sonuç |")
        satirlar.append("| --- | --- | --- | --- |")
        for k in kara.get("kontroller", []):
            satirlar.append(f"| {k['ad']} | {k['kategori']} | {k['sure_s']} sn | {'geçti' if k['gecti'] else '**KALDI**'} |")
        satirlar.append("")
    (klasor / "OZET.md").write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar[:30]))
    sys.exit(0 if (yayin_adayi if yayin else ic) else 1)


if __name__ == "__main__":
    main()
