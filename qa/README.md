# Bağımsız kalite kontrol (QA)

Bu klasör oyunun **geliştiriciden bağımsız** denetlenmesi içindir. Amaç: "testlerim geçiyor" cümlesine güvenmeden, oyunu oyuncunun gördüğü
biçimde (yayın derlemesi, gerçek tarayıcı, gerçek giriş olayları, gerçek paket içeriği) ve dışarıdan bir göz gibi (ayrı ölçütler, ayrı araçlar,
ayrı denetçiler) baştan aşağıya denetlemek; bulunanları kaydetmek; paketlemeden önce kapıdan geçirmek.

## Neden "bağımsız"

| Mekanizma | Ne sağlar |
| --- | --- |
| **Kara kutu** (`web/kara_kutu.js`) | Oyunun iç API'lerine hiç dokunmaz: yayın HTML'ini Chromium'da açar, fare / dokunma / klavye olayları gönderir, ekran görüntüsü, konsol çıktısı, ağ istekleri ve bellek toplar. Geliştiricinin birim testlerinin görmediği şeyi (derleme, kabuk, tarayıcı, ölçekleme, kayıt bozulması) sınar. |
| **Statik denetim** (`statik/denetle.py`) | Kaynak ağacını ve ayar dosyalarını dışarıdan tarar: büyük / küçük harf duyarlı `res://` yolları, paketten dışlanan klasöre başvuru, dışa aktarım ön ayarları (süzgeç, izin, sürüm, AAB), ağ / gizlilik, gizli anahtar, çeviri anahtar eşitliği, lisans. |
| **Paket denetimi** (`paket/pck_denetle.py`) | Üretilen paketin içine bakar (Godot'tan bağımsız PCK ayrıştırıcı): `tests/`, `tools/`, `qa/`, `art/`, belge, anahtar dosyası pakete girmiş mi. |
| **Denetimin denetimi** (`statik/oz_denetim.py`, `web/oz_denetim.py`, `paket/oz_denetim.py`) | Araçların kendisi sınanır: bilerek bozulmuş kopyalara hata enjekte edilir, araç yakalamazsa "KAÇIRDI" der. "Bulgu yok" cümlesinin boş olmadığının kanıtı budur. |
| **Ayrı denetçiler** (`DENETCI_GOREVLERI.md`) | Üç ayrı rol (oynanış / animasyon-görsel / kod-platform). Oyunu geliştiren oturumun bağlamını bilmeyen, **yalnız okuyan** denetçiler (bir yapay zekâ ajanı ya da insan) bu görev tanımlarıyla çalışır; bulgularını `raporlar/DENETIM-*.md` altına yazar. Geliştirici bulguları **düzeltir ama silemez**: her bulgu ya düzeltilir (kanıtla) ya da gerekçeli "bilinen sorun" olur. |
| **Kalite kapısı** (`kalite_kapisi.sh`, `ozet_yaz.py`) | Otomatik denetimlerin tamamını koşturur, `raporlar/son/OZET.md` yazar; ENGEL varsa sıfırdan farklı çıkış kodu verir. Paketleme betiği (`tools/paketle.sh`) kapıdan geçmeden paket üretmez. |

## Kullanım

```sh
# 1) yayın derlemesini üret (Godot + web şablonları gerekir)
GODOT=/godot/yolu sh tools/web_derle.sh --tek

# 2) kalite kapısı (hızlı: statik + kısa kara kutu; --tam: ayrıca tests/hepsi.sh; --yayin: yayın adayı eşiği)
GODOT=/godot/yolu sh qa/kalite_kapisi.sh [--derle] [--hizli] [--tam] [--yayin]

# yalnız statik denetim (Godot gerekmez, Python 3)
python3 qa/statik/denetle.py
# yalnız kara kutu (Node + Playwright + Chromium; NODE_PATH=$(npm root -g) gerekebilir)
node qa/web/kara_kutu.js exports/babamin-donercisi.html qa/raporlar/son [--hizli] [--sadece K-AG,K-KONSOL]
# bir paketin içeriği (pck, zip, apk, aab)
python3 qa/paket/pck_denetle.py exports/macos/MyFathersDoner.zip

# denetimin denetimi (araçlar bozuk sürümleri yakalıyor mu?)
python3 qa/statik/oz_denetim.py          # 30 bozuk proje kopyası
python3 qa/paket/oz_denetim.py           # 30 yapay PCK / zip / gömülü dosya (sızan sır, bozuk, şifreli dahil)
NODE_PATH=$(npm root -g) python3 qa/web/oz_denetim.py exports/babamin-donercisi.html   # 10 bozuk HTML (~7 dk)
```

Çıktılar `raporlar/son/` altında (Git'e girmez, her koşuda yeniden üretilir): `OZET.md` (geçti / kaldı), `statik.*`, `kara_kutu.*`,
`ekranlar/`. Denetçi raporları `raporlar/DENETIM-*.md`, düzeltme kaydı `raporlar/DUZELTME-KAYDI.md` (Git'e girer).

## Bulgu kaydı

Her bulgu: kimlik, ciddiyet (ENGEL / YÜKSEK / ORTA / DÜŞÜK), kategori, ne görüldü, nasıl yeniden üretilir, beklenen, kanıt (ekran görüntüsü /
çıktı / dosya:satır). Ciddiyet ve kategori tanımları [OLCUTLER.md](OLCUTLER.md). Düzeltilen bulgular `raporlar/DUZELTME-KAYDI.md` içinde
kanıtla (test adı / önce-sonra) işaretlenir.

**Kabul edilen bulgular** (`kabul_edilen.json`): bir YÜKSEK ya da altı bulgu düzeltilmeyecekse buraya `{"eslesme": "başlıktan parça", "kaynak": "statik|kara_kutu", "gerekce": "en az 25 karakter", "tarih": "YYYY-AA-GG"}` olarak yazılır; gerekçesiz kayıt sayılmaz, ENGEL asla kabul edilemez. Kullanıcıya ait işler (hesap, imza, lisans kaynağı) statik denetimde `sahip=kullanici` işaretlidir ve kapıyı kapatmaz; `OZET.md` "Yayından önce kullanıcının yapacakları" listesinde görünür.

## Kurallar (bağımsızlığı korumak için)

1. Denetçi **kaynak dosyayı değiştirmez**; yalnız `raporlar/` altına ve geçici klasörlere yazar.
2. Denetçi geliştirici belgelerindeki ("BIRLESIK.md" vb.) "çalışıyor" cümlelerini kanıt saymaz; kendi gözüyle doğrular.
3. Geliştirici kendi bulgusunu "gürültü" diye kapatamaz; kapatmak için gerekçe + (varsa) test gerekir.
4. Kapı eşiği düşürülmez; eşik değişikliği ayrı commit ve gerekçeyle yapılır.
5. Her yeni denetim kuralı için `oz_denetim.py` içine bir "bozuk örnek" eklenir (yoksa kural kanıtsız sayılır).
