# Bağımsız kalite kontrol (QA)

Bu klasör oyunun **geliştiriciden bağımsız** denetlenmesi içindir. Amaç: "testlerim geçiyor" cümlesine güvenmeden, oyunu oyuncunun gördüğü
biçimde (yayın derlemesi, gerçek tarayıcı, gerçek giriş olayları) ve dışarıdan bir göz gibi (ayrı ölçütler, ayrı araçlar) baştan aşağıya
denetlemek; bulunanları kaydetmek; paketlemeden önce kapıdan geçirmek.

## Neden "bağımsız"

| Mekanizma | Ne sağlar |
| --- | --- |
| **Kara kutu** (`qa/web/`) | Oyunun iç API'lerine hiç dokunmaz: yayın HTML'ini Chromium'da açar, fare / dokunma / klavye olayları gönderir, ekran görüntüsü ve konsol çıktısı toplar. Geliştiricinin yazdığı birim testlerinin görmediği şeyi (derleme, kabuk, tarayıcı, ölçekleme) sınar. |
| **Statik denetim** (`qa/statik/`) | Kaynak ağacını ve ayar dosyalarını dışarıdan tarar: büyük / küçük harf duyarlı `res://` yolları, eksik / kullanılmayan varlıklar, dışa aktarım ön ayarları, sürüm tutarlılığı, ağ / gizlilik, gizli anahtar sızıntısı, geliştirici artıkları. |
| **Ayrı denetçiler** (`qa/DENETCI_GOREVLERI.md`) | Üç ayrı rol (oynanış / animasyon-görsel / kod-platform). Oyunu geliştiren oturumun bağlamını bilmeyen, **yalnız okuyan** denetçiler (bir yapay zekâ ajanı ya da insan) bu görev tanımlarıyla çalışır; bulgularını `qa/raporlar/` altına yazar. Geliştirici bulguları **düzeltir ama silemez**: her bulgu ya düzeltilir (kanıtla) ya da gerekçeli "bilinen sorun" olur. |
| **Kalite kapısı** (`qa/kalite_kapisi.sh`) | Otomatik denetimlerin tamamını koşturur, `qa/raporlar/son/OZET.md` yazar; ENGEL varsa sıfırdan farklı çıkış kodu verir. Paketleme betiği (`tools/paketle.sh`) kapıdan geçmeden paket üretmez. |

## Kullanım

```sh
# 1) yayın derlemesini üret (Godot + web şablonları gerekir)
GODOT=/godot/yolu sh tools/web_derle.sh --tek

# 2) kalite kapısı (hızlı: yalnız statik + kara kutu; --tam: ayrıca tüm birim testleri)
sh qa/kalite_kapisi.sh            # statik + kara kutu
sh qa/kalite_kapisi.sh --tam      # + tests/hepsi (uzun)

# yalnız statik denetim (Godot gerekmez, Python 3)
python3 qa/statik/denetle.py

# yalnız kara kutu (Node + Playwright + Chromium)
node qa/web/kara_kutu.js exports/babamin-donercisi.html qa/raporlar/son
```

Çıktılar `qa/raporlar/son/` altında: `OZET.md` (geçti / kaldı tablosu), `statik.json`, `kara_kutu.json`, ekran görüntüleri
(`ekranlar/`). Denetçi raporları `qa/raporlar/DENETIM-*.md`.

## Bulgu kaydı

Her bulgu: kimlik, ciddiyet (ENGEL / YÜKSEK / ORTA / DÜŞÜK), kategori, ne görüldü, nasıl yeniden üretilir, beklenen, kanıt (ekran görüntüsü /
çıktı / dosya:satır). Ciddiyet ve kategori tanımları [OLCUTLER.md](OLCUTLER.md). Düzeltilen bulgular `qa/raporlar/DUZELTME-KAYDI.md` içinde
kanıtla (test adı / önce-sonra) işaretlenir.

## Kurallar (bağımsızlığı korumak için)

1. Denetçi **kaynak dosyayı değiştirmez**; yalnız `qa/raporlar/` ve geçici klasörlere yazar.
2. Denetçi geliştirici belgelerindeki ("BIRLESIK.md" vb.) "çalışıyor" cümlelerini kanıt saymaz; kendi gözüyle doğrular.
3. Geliştirici kendi bulgusunu "gürültü" diye kapatamaz; kapatmak için gerekçe + (varsa) test gerekir.
4. Kapı eşiği düşürülmez; eşik değişikliği ayrı commit ve gerekçeyle yapılır.
