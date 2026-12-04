#!/usr/bin/env python3
"""Kalite kapısı özeti: statik.json + kara_kutu.json (+ testler.json) -> OZET.md ve karar.

Kullanım: python3 qa/ozet_yaz.py [KLASOR] [--yayin]
  KLASOR  varsayılan qa/raporlar/son
  --yayin çıkış kodunu yayın adayı eşiğine göre verir; yoksa iç deneme eşiğine göre.

Eşikler (qa/OLCUTLER.md "Kapı kuralları"):
  iç deneme paketi : ENGEL = 0, AÇIK (kabul edilmemiş) YÜKSEK = 0, kabul edilen YÜKSEK <= 3, otomatik denetimler çalıştı,
                     birim testleri koşulduysa geçti
  yayın adayı      : ENGEL = 0, YÜKSEK = 0 (kabul edilmiş olanlar DAHİL), birim testleri bu commit için GEÇTİ ve çalışma ağacı temiz

Kabul edilen bulgular qa/kabul_edilen.json içinde GEREKÇEYLE tutulur (yalnız YÜKSEK ve altı; ENGEL asla kabul edilemez):
  [{"baslik": "bulgunun TAM başlığı"  (ya da "eslesme": "en az 12 karakterlik parça"), "kaynak": "statik|kara_kutu",
    "gerekce": "en az 25 karakter", "tarih": "YYYY-AA-GG", "en_cok": 1}]
Bir kayıt en çok `en_cok` (varsayılan 1) bulguyu kapatır; boşluktan / kısa parçadan oluşan kayıt geçersizdir.
Kullanıcıya ait işler (sahip=kullanici) kapıyı kapatmaz; "yayından önce senin yapacakların" listesine gider.
Birim testi sonucu (testler.json) yalnız şu koşullarda "geçti" sayılır: commit şimdiki HEAD ile aynı, log dosyası değişmemiş
(SHA-256) ve logun son satırı "HEPSI GECTI".
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]
SIRA = ["ENGEL", "YÜKSEK", "ORTA", "DÜŞÜK"]
ESLESME_MIN = 12
GEREKCE_MIN = 25


def oku(yol):
    try:
        return json.loads(Path(yol).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def git(*arg):
    try:
        return subprocess.run(["git", *arg], cwd=KOK, capture_output=True, text=True, check=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


def git_ozet():
    son = git("log", "-1", "--format=%h %s")
    kirli = bool(git("status", "--porcelain"))
    return (son or "git bilgisi yok") + (" (+ commitlenmemiş değişiklik var)" if kirli else "")


def sha256(yol):
    h = hashlib.sha256()
    with open(yol, "rb") as f:
        for parca in iter(lambda: f.read(1 << 20), b""):
            h.update(parca)
    return h.hexdigest()


def testleri_dogrula(klasor, testler):
    """(gecti_mi, aciklama). testler.json'a körü körüne güvenilmez."""
    if not testler:
        return False, "bu koşuda çalıştırılmadı (`--tam` ile çalıştırılır)"
    if testler.get("durum") != "GECTI":
        return False, "KALDI: " + str(testler.get("kalan", ""))
    head = git("rev-parse", "HEAD")
    if not head or testler.get("commit") != head:
        return False, "sonucu başka bir commit'e ait (testler.json commit=%s, şimdiki HEAD=%s)" % (str(testler.get("commit"))[:8], head[:8])
    log = Path(klasor) / "testler.log"
    if not log.is_file():
        return False, "testler.log yok (sonuç kanıtsız)"
    if sha256(log) != testler.get("log_sha256"):
        return False, "testler.log değiştirilmiş (SHA-256 uyuşmuyor)"
    satirlar = [s for s in log.read_text(encoding="utf-8", errors="replace").splitlines() if s.strip()]
    if not satirlar or satirlar[-1].strip() != "HEPSI GECTI":
        return False, "logun son satırı 'HEPSI GECTI' değil"
    return True, ""


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    klasor = Path(args[0]) if args else KOK / "qa" / "raporlar" / "son"
    yayin = "--yayin" in sys.argv
    statik = oku(klasor / "statik.json")
    kara = oku(klasor / "kara_kutu.json")
    testler = oku(klasor / "testler.json")
    kabul = oku(KOK / "qa" / "kabul_edilen.json") or []

    gecerli_kabul, gecersiz_kabul = [], []
    for k in kabul:
        if not isinstance(k, dict):
            gecersiz_kabul.append(k)
            continue
        tam = str(k.get("baslik", "")).strip()
        parca = str(k.get("eslesme", "")).strip()
        if (tam or len(parca) >= ESLESME_MIN) and len(str(k.get("gerekce", ""))) >= GEREKCE_MIN:
            gecerli_kabul.append(dict(k, _kalan=int(k.get("en_cok", 1))))
        else:
            gecersiz_kabul.append(k)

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
    kabul_yuksek = 0
    for b in tum:
        if b.get("sahip") == "kullanici":
            kullanici_isi.append(b)
            continue
        esles = None
        if b["ciddiyet"] != "ENGEL":
            for k in gecerli_kabul:
                if k["_kalan"] <= 0 or k.get("kaynak", b["kaynak"]) != b["kaynak"]:
                    continue
                tam = str(k.get("baslik", "")).strip()
                ok = (tam == b["baslik"]) if tam else (str(k.get("eslesme", "")).strip() in b["baslik"])
                if ok:
                    esles = k
                    break
        if esles:
            esles["_kalan"] -= 1
            kabul_edildi.append((b, esles))
            if b["ciddiyet"] == "YÜKSEK":
                kabul_yuksek += 1
            continue
        sayilar[b["ciddiyet"]] = sayilar.get(b["ciddiyet"], 0) + 1
        sayilan.append(b)

    testler_tamam, testler_not = testleri_dogrula(klasor, testler)
    kirli = bool(testler and testler.get("kirli")) or bool(git("status", "--porcelain"))
    otomatik_tamam = bool(statik) and bool(kara)
    ic = otomatik_tamam and sayilar["ENGEL"] == 0 and sayilar["YÜKSEK"] == 0 and kabul_yuksek <= 3 and (testler is None or testler_tamam)
    yayin_adayi = otomatik_tamam and sayilar["ENGEL"] == 0 and sayilar["YÜKSEK"] == 0 and kabul_yuksek == 0 and testler_tamam and not kirli

    satirlar = ["# Kalite kapısı özeti", ""]
    satirlar.append(f"- Sürüm: {git_ozet()}")
    satirlar.append(f"- Statik denetim: {'çalıştı' if statik else '**ÇALIŞMADI**'}; kara kutu: {'çalıştı' + (' (hızlı mod)' if kara and kara.get('hizli') else '') if kara else '**ÇALIŞMADI**'}")
    satirlar.append(f"- Birim testleri: {'GEÇTİ (bu commit için doğrulandı)' if testler_tamam else testler_not}")
    satirlar.append("")
    satirlar.append("| Düzey | Açık (kabul edilmemiş, kullanıcı işi hariç) |")
    satirlar.append("| --- | --- |")
    for k in SIRA:
        satirlar.append(f"| {k} | {sayilar[k]} |")
    satirlar.append(f"| (gerekçeyle kabul edilen YÜKSEK) | {kabul_yuksek} |")
    satirlar.append("")
    satirlar.append("## Karar")
    satirlar.append("")
    satirlar.append(f"- İç deneme paketi (ENGEL = 0, açık YÜKSEK = 0, kabul edilen YÜKSEK ≤ 3): **{'GEÇTİ' if ic else 'KALDI'}**")
    if yayin_adayi:
        satirlar.append("- Yayın adayı (ENGEL = 0, YÜKSEK = 0 kabul edilenler dahil, testler bu commit için geçti, ağaç temiz): **GEÇTİ**")
    else:
        neden = []
        if not otomatik_tamam:
            neden.append("otomatik denetimlerden biri çalışmadı")
        if sayilar["ENGEL"]:
            neden.append("ENGEL var")
        if sayilar["YÜKSEK"]:
            neden.append("açık YÜKSEK var")
        if kabul_yuksek:
            neden.append("kabul edilmiş YÜKSEK var (yayın adayında kabul geçmez)")
        if not testler_tamam:
            neden.append("birim testleri bu commit için geçti diye doğrulanmadı")
        if kirli:
            neden.append("çalışma ağacı temiz değil")
        satirlar.append(f"- Yayın adayı (ENGEL = 0, YÜKSEK = 0 kabul edilenler dahil, testler bu commit için geçti, ağaç temiz): **KALDI** ({', '.join(neden)})")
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
        satirlar.append(f"## Geçersiz kabul kayıtları (gerekçe en az {GEREKCE_MIN} karakter, eşleşme tam başlık ya da en az {ESLESME_MIN} karakter olmalı; sayılmadı)")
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
