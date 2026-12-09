# Kalite ölçütleri ve kapı kuralları

Bu belge denetçinin **neye bakacağını**, bir bulgunun **ne kadar ciddi** sayılacağını ve **paketlemeye geçmek için** gereken eşiği tanımlar.
Ölçütler oyunun kendi belgelerinden değil, genel yayın pratiğinden (mağaza gereklilikleri, erişilebilirlik, mobil oyun kalite çıtası) türetilmiştir.

## Ciddiyet

| Düzey | Tanım | Örnek |
| --- | --- | --- |
| **ENGEL** | Oyun açılmıyor / çöküyor / donuyor; ilerleme olanaksız; kayıt kaybı ya da bozulması; mağaza reddi nedeni; hile gerektirmeden kazanılamayan / kaybedilemeyen durum; kişisel veri sızıntısı | Açılışta betik hatası, sonsuz döngü, kayıt dosyası bozulunca oyun açılmıyor, izin beyanı ile gerçek davranış çelişiyor |
| **YÜKSEK** | Sık karşılaşılan işlev / görsel hata ya da oyuncuyu yanıltan şey | Metin taşıyor / kesiliyor, yanlış çeviri, bıçak / nesne yanlış katmanda, dokunma hedefi çalışmıyor, yanlış para hesabı |
| **ORTA** | Nadir ya da kozmetik hata, tutarsızlık | 1 px kayma, nadir titreme, belirsiz ipucu |
| **DÜŞÜK** | Öneri / cila | Daha iyi ses, ek ipucu |

## Kategoriler

| Kimlik | Kategori | Neye bakılır |
| --- | --- | --- |
| C1 | Açılış ve kararlılık | Soğuk açılış süresi, konsol hatası / uyarısı, bellek büyümesi, uzun süreli oyunda çökme, sekme gizlenince / yeniden boyutlanınca davranış |
| C2 | Oynanış akışı | İlk 10 dakikada ne yapılacağı anlaşılıyor mu; gün döngüsü; her istasyon; yükseltmeler; gün sonu; oyun sonu; geri dönülemez durum var mı |
| C3 | Giriş yöntemleri | Fare, dokunma (dokunma hedefi ≥ 9 mm / ≥ 44 css px), klavye, kumanda; yanlış cihaz karışması; sürükle-bırak uç durumları |
| C4 | Okunaklılık | Metin taşması / kesilmesi, kontrast (WCAG AA: 4,5:1 normal, 3:1 büyük metin), en küçük yazı boyutu telefonda okunuyor mu, renk körlüğü (yalnız renkle verilen bilgi) |
| C5 | Yerelleştirme | 6 dilin hepsi: eksik çeviri, çevrilmemiş (Türkçe kalmış) metin, bozuk karakter, uzun dilde taşma, sayı / para biçimi |
| C6 | Görsel / animasyon / katman | Z-sırası (nesne yanlış katmanda mı), kırpma, titreme / zıplama, kare atlama, durum ile görselin uyuşmaması, HD / yedek çizim farkı |
| C7 | Ses | Her ana olayın sesi var mı; ses düzeyi dengesi; tarayıcıda otomatik oynatma kuralı (ilk dokunuşta açılıyor mu); sessize alma kalıcı mı |
| C8 | Performans | Kare süresi (hedef 60 fps masaüstü / 30 fps mobil), yükleme süresi, paket boyutu, bellek |
| C9 | Kayıt / yükleme | Bozuk / eksik / eski sürüm kayıt dosyası, yarım kalan yazma, farklı cihazda devam, gün ortası çıkış (24. tur: o gün sayılmaz, Devam Et günün başından) |
| C10 | Ekonomi / denge | Bot sonuçları makul mü, imkânsız / aşırı kolay aşama, enflasyon, sonsuz para / puan açığı |
| C11 | Platform uyumu | En-boy oranları (4:3 … 21:9), güvenli alan, dikey / yatay, büyük-küçük harf duyarlı dosya yolları, yol ayırıcıları, kullanıcı klasörü yazma izni, geri tuşu, yaşam döngüsü |
| C12 | Paketleme / yayın | Sürüm tutarlılığı, simge / açılış ekranı, izinler (en az), imza ayarları, dışa aktarım süzgeçleri (test / kaynak dosya sızması), lisans / atıf, gizlilik beyanı, mağaza gereklilikleri |

## Kapı kuralları (paketlemeye geçiş)

1. **ENGEL = 0.** Tek bir ENGEL kapıyı kapatır.
2. **YÜKSEK = 0** (yayın adayı için). Geçici olarak ≤ 3 YÜKSEK, hepsi gerekçeli "bilinen sorun" ve plan ile kabul edilebilir (iç deneme paketi için).
3. Otomatik denetimlerin tamamı **GEÇTİ** (statik denetim, kara kutu, birim testleri).
4. Her düzeltilmiş bulgunun bir **kanıtı** olmalı: yeniden üretim betiği / test adı ya da önce-sonra görüntüsü.
5. Kapı eşiği **düşürülmez**; sınır gevşetilecekse ayrı commit ve gerekçe gerekir.

## Otomatik denetimlerin kapsamı (neyi yakalar, neyi yakalamaz)

| Denetim | Yakalar | Yakalamaz (denetçi gözü gerekir) |
| --- | --- | --- |
| `statik/denetle.py` | Büyük-küçük harf hatalı / eksik `res://` yolu, ön ayar eksikleri, sürüm tutarsızlığı, sızan gizli anahtar, ağ çağrısı, test / kaynak dosyalarının pakete girmesi, kullanılmayan büyük varlık | Çizimin güzelliği, oynanış hissi |
| `web/kara_kutu.js` | Açılış hatası, konsol hatası, ölçekleme (çoklu çözünürlük / en-boy), dil değişimi, dokunma / fare akışı, duraklatma, sekme gizleme, yeniden boyutlama, bellek büyümesi, ağ çağrısı | Metnin doğruluğu, animasyon kalitesi (ekran görüntüsünü denetçi inceler) |
| `paket/pck_denetle.py` | Paketin içeriği: yasak klasör / dosya (tests, qa, art, belge, anahtar), içeriğe sızan özel anahtar / bulut belirteci / imza şifresi, geliştirici makinesi yolu, e-posta, harici adres, büyük dosya; ayrı `.pck`, gömülü PCK (exe / ikili), macOS / web zip'i, APK / AAB ağacı | Şifreli PCK'nin içi (denetlenemez, söyler); APK / AAB düzeni gerçek Android derlemesiyle doğrulanmadı (yalnız yapay örnekle); rastgele biçimli şifre / anahtar (yalnız bilinen kalıplar) |
| `tests/hepsi` | Oyun kuralları, ekonomi, çeviri anahtarları, yerleşim, GPU piksel testleri, gerçek kare döngüsü + gerçek girdi hattı (`gercek_kare`) | Gerçek tarayıcı / cihaz farkları |
| Ayrı denetçiler | Anlam, kullanılabilirlik, görsel tutarlılık, mantık hatası, platform riski | — |

### Bu sistemin dürüst sınırları (kapı "geçti" dese bile yapılması gerekenler)

- **Gerçek cihaz yok.** Kara kutu, Chromium + yazılım GL ile web derlemesini dener. Android / iOS / Windows / macOS'ta yerel çalıştırma, gerçek GPU, Safari / WebKit, ses gecikmesi, pil / ısınma, düşük bellekli telefon bu ortamda **sınanmadı**. Paketler yalnız içerik düzeyinde (PCK / zip) denetlenir. Yayın öncesi en az bir gerçek Android telefon ve bir Windows PC'de elle oynama zorunludur (geri tuşu dahil).
- **Oynanış hissi ve denge** otomatik ölçüt değildir: botlar tempoyu ölçer, "eğlenceli mi" sorusunu insan yanıtlar.
- **Hukuki / mağaza kararları** araç işi değildir: ses / görsel telif kaynağı, yapay zekâ içerik beyanı, yaş derecelendirmesi, gizlilik formu, imza / noter onayı `sahip=kullanici` olarak listelenir. Statik denetim yalnız **iz** bulur (ör. dosya üst verisinde üretken yapay zekâ etiketi); hak sahipliğine karar vermez.
- **Kanıtsız "temiz" yoktur:** her denetim aracı `oz_denetim.py` ile bilerek bozulmuş örneklerde sınanır; yeni kural = yeni bozuk örnek. Kara kutunun kayıt sınaması IndexedDB eşzamanlamasının enjekte edilen dosyayı silebileceğini bilir ve enjeksiyonun sürdüğünü doğrular (21. tur dersi: ilk sürüm bunu atlıyordu ve boşa geçiyordu).
