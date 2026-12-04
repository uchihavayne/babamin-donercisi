#!/usr/bin/env python3
"""Kapının denetimi: qa/ozet_yaz.py kural dışı yollarla GEÇİRİLEBİLİYOR mu? (bağımsız denetçi C-11 / C-12 bulgularının kilidi)

Geçici bir git deposunda sentetik statik / kara kutu / test sonuçları üretir ve kararı sınar. Depodaki hiçbir dosya değişmez.
Kullanım: python3 qa/oz_denetim_kapi.py   (çıkış 1 = kapı yanlış karar verdi)
"""
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]


def bulgu(baslik, ciddiyet="YÜKSEK", sahip="gelistirici"):
    return {"kimlik": "S001", "ciddiyet": ciddiyet, "kategori": "C12", "baslik": baslik, "ayrinti": "", "dosya": "", "satir": 0, "sahip": sahip}


def kur(tmp, statik_bulgular, kabul=None, testler=None, test_logu="HEPSI GECTI\n", kara_bulgular=None):
    qa = tmp / "qa"
    (qa / "raporlar" / "son").mkdir(parents=True, exist_ok=True)
    shutil.copy(KOK / "qa" / "ozet_yaz.py", qa / "ozet_yaz.py")
    (qa / "kabul_edilen.json").write_text(json.dumps(kabul or []), encoding="utf-8")
    son = qa / "raporlar" / "son"
    (son / "statik.json").write_text(json.dumps({"bulgular": statik_bulgular}), encoding="utf-8")
    (son / "kara_kutu.json").write_text(json.dumps({"bulgular": kara_bulgular or [], "kontroller": [], "hizli": True}), encoding="utf-8")
    if testler is not None:
        (son / "testler.log").write_text(test_logu, encoding="utf-8")
        t = dict(testler)
        if t.get("log_sha256") == "OTOMATIK":
            t["log_sha256"] = hashlib.sha256((son / "testler.log").read_bytes()).hexdigest()
        if t.get("commit") == "OTOMATIK":
            t["commit"] = subprocess.run(["git", "rev-parse", "HEAD"], cwd=tmp, capture_output=True, text=True).stdout.strip()
        (son / "testler.json").write_text(json.dumps(t), encoding="utf-8")


def karar(tmp, yayin=False):
    komut = [sys.executable, str(tmp / "qa" / "ozet_yaz.py"), str(tmp / "qa" / "raporlar" / "son")] + (["--yayin"] if yayin else [])
    return subprocess.run(komut, cwd=tmp, capture_output=True, text=True).returncode


def yeni_depo():
    tmp = Path(tempfile.mkdtemp(prefix="qa_kapi_"))
    for k in (["init", "-q"], ["config", "user.email", "t@t"], ["config", "user.name", "t"]):
        subprocess.run(["git", *k], cwd=tmp, capture_output=True)
    (tmp / "x.txt").write_text("x")
    (tmp / ".gitignore").write_text("qa/\n")   # sentetik sonuc dosyalari calisma agacini kirletmesin (kirli agac ayrica sinanir)
    subprocess.run(["git", "add", "."], cwd=tmp, capture_output=True)
    subprocess.run(["git", "commit", "-q", "-m", "x"], cwd=tmp, capture_output=True)
    return tmp


def main():
    sonuc = []

    def dene(ad, beklenen, fn):
        tmp = yeni_depo()
        try:
            gercek = fn(tmp)
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        ok = gercek == beklenen
        sonuc.append(ok)
        print(f"> {ad}: {'DOĞRU' if ok else 'YANLIŞ'} (çıkış {gercek}, beklenen {beklenen})")

    yuksek = bulgu("Örnek açık YÜKSEK bulgu: gerçek bir sorun")
    gerekce = "bilinen sorun, sonraki surumde duzeltilecek (plan: 2. tur)"
    # C-11: boşluk eşleşmesi bütün YÜKSEK'leri susturuyordu
    dene("boşluklu 'eslesme' kaydı YÜKSEK'i susturamaz", 1, lambda t: (kur(t, [yuksek], kabul=[{"eslesme": " ", "gerekce": gerekce}], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "OTOMATIK"}), karar(t, yayin=True))[1])
    dene("kısa 'eslesme' kaydı (<12) geçersiz", 1, lambda t: (kur(t, [yuksek], kabul=[{"eslesme": "YÜKSEK", "gerekce": gerekce}]), karar(t))[1])
    dene("gerekçesiz kabul geçersiz", 1, lambda t: (kur(t, [yuksek], kabul=[{"baslik": yuksek["baslik"], "gerekce": "kısa"}]), karar(t))[1])
    # C-12: iç deneme, kabul edilmemiş YÜKSEK ile geçmemeli
    dene("açık (kabul edilmemiş) YÜKSEK iç denemeyi kapatır", 1, lambda t: (kur(t, [yuksek]), karar(t))[1])
    dene("tam başlıkla gerekçeli kabul: iç deneme geçer", 0, lambda t: (kur(t, [yuksek], kabul=[{"baslik": yuksek["baslik"], "gerekce": gerekce}]), karar(t))[1])
    dene("kabul edilmiş YÜKSEK yayın adayını geçirmez", 1, lambda t: (kur(t, [yuksek], kabul=[{"baslik": yuksek["baslik"], "gerekce": gerekce}], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "OTOMATIK"}), karar(t, yayin=True))[1])
    dene("4 kabul edilmiş YÜKSEK iç denemeyi geçirmez (<= 3)", 1, lambda t: (kur(t, [bulgu("Örnek YÜKSEK %d numaralı sorun" % i) for i in range(4)], kabul=[{"baslik": "Örnek YÜKSEK %d numaralı sorun" % i, "gerekce": gerekce} for i in range(4)]), karar(t))[1])
    dene("bir kayıt yalnız bir bulguyu kapatır", 1, lambda t: (kur(t, [bulgu("Aynı başlıklı tekrar sorun"), bulgu("Aynı başlıklı tekrar sorun")], kabul=[{"baslik": "Aynı başlıklı tekrar sorun", "gerekce": gerekce}]), karar(t))[1])
    dene("ENGEL kabul edilemez", 1, lambda t: (kur(t, [bulgu("Örnek ENGEL bulgusu burada", "ENGEL")], kabul=[{"baslik": "Örnek ENGEL bulgusu burada", "gerekce": gerekce}]), karar(t))[1])
    dene("kullanıcı işi kapıyı kapatmaz", 0, lambda t: (kur(t, [bulgu("Hesap gerekli bir iş", "ORTA", "kullanici")]), karar(t))[1])
    # test sonucu sahteciliği
    dene("sahte testler.json (commit / log yok) yayın adayını geçirmez", 1, lambda t: (kur(t, [], testler={"durum": "GECTI"}), karar(t, yayin=True))[1])
    dene("başka commit'e ait test sonucu geçmez", 1, lambda t: (kur(t, [], testler={"durum": "GECTI", "commit": "0" * 40, "log_sha256": "OTOMATIK"}), karar(t, yayin=True))[1])
    dene("log değişmişse (SHA uyuşmaz) test sonucu geçmez", 1, lambda t: (kur(t, [], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "0" * 64}), karar(t, yayin=True))[1])
    dene("logun son satırı HEPSI GECTI değilse geçmez", 1, lambda t: (kur(t, [], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "OTOMATIK"}, test_logu="KALAN: x\n"), karar(t, yayin=True))[1])
    dene("doğrulanmış test sonucu + temiz bulgu: yayın adayı geçer", 0, lambda t: (kur(t, [], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "OTOMATIK"}), karar(t, yayin=True))[1])
    # kirli çalışma ağacı yayın adayını geçirmez
    def kirli(t):
        kur(t, [], testler={"durum": "GECTI", "commit": "OTOMATIK", "log_sha256": "OTOMATIK"})
        (t / "yeni_dosya.txt").write_text("commitlenmemis")
        return karar(t, yayin=True)
    dene("commitlenmemiş değişiklik yayın adayını geçirmez", 1, kirli)
    kacan = sonuc.count(False)
    print(f"Kapının denetimi: {len(sonuc) - kacan}/{len(sonuc)} doğru karar")
    sys.exit(1 if kacan else 0)


if __name__ == "__main__":
    main()
