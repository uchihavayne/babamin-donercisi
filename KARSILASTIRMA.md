# Karşılaştırma — Babamın Dönercisi ve yemek standı / hazırlama oyunları

Bu belge, "yemek standı ve yemek hazırlama oyunlarına, özellikle **Shawarma Legend**'a bak, karşılaştır, daha güzel bir şeyler yap" isteğinin sonucudur: ne bulundu, bizde ne var / yok, bu turda ne yapıldı, ne bilerek yapılmadı.

> **Kaynak notu (dürüst olalım).** Steam, App Store ve itch.io mağaza sayfaları bu ortamdan doğrudan açılamadı (ağ erişimi kısıtlı; alan adları çözülemedi, doğrudan indirme denemesi de izin verilmedi, çözmeye çalışmadım). Rakip bilgileri **web araması özetlerinden** (mağaza metni parçaları, yorum özetleri, oyun rehberleri) ve tür bilgisinden derlendi. Yorum sayıları / oranlar arama özetinde yazanlardır, **doğrulanmadı**. Rakipleri bizzat oynayarak çıkarılmış bir gözlem **yok**; aşağıdaki "rakipte var" satırları bu yüzden "özetlere göre" okunmalı.

## 1. Bakılan oyunlar

| Oyun | Çekirdek döngü (özetlere göre) | Öne çıkanlar | Eleştirilenler |
| --- | --- | --- | --- |
| **Shawarma Legend** (Patates Games, Steam, Temmuz 2024) | Şiş dönerden gerçekçi kesim + sarma, özelleştirilebilir siparişler, sonsuz çeşitli müşteri; para ile malzeme / tarif / dekor / ekipman yükseltmesi | Çizgi film animasyonu, müzik, mizah; kesme ve sarma "hissi"; yükseltmelerin görünür etkisi (patates kızartması yükseltmeyle gelir); Steam Deck uyumlu | Tekrarlayan "öğütme" hissi; sık reklam ve internet gereksinimi |
| **Cooking Fever** (mobil) | Çok sayıda restoran, süreye karşı sipariş, kombo | Anında geri bildirim, bol dekor, günlük ödül | Elmas / reklam baskısı, ödül döngüsü |
| **Papa's (Freezeria vb.)** | İstasyon sırası ile hazırlama, müşteri başına yıldız / puan | Müşteri başına puan göstergesi (≥%80), 5 yıldızda ödül, puana bağlı bahşiş, başarımlar | — |
| **Diner Dash / kombo pişirme oyunları** | Sabır göstergesi (kalpler), hız ödüllendirilir, ardışık servis çarpanı | Kombo sayacı, bozulunca kayıp hissi, "hızlı arcade" ritmi | — |

## 2. Bizim oyun nerede güçlü

- **Borç + icra baskısı**: 5 milyon dolarlık borç, haftalık taksit, ihtar, kepenk mührü — rakiplerin "rahat öğütme"sinden bilinçli olarak farklı, "süreye karşı yarış" tonu.
- **Derinlik**: 24 yükseltme hattı / 70 kademe, 9 şehir (her birinin kuralı), Baba'nın Defteri (kayıp tarifler), hikâye sahneleri, 66 başarım.
- **Tezgâh işi**: et kesme, ızgara, fritöz, sos, iskender, tatlı, telefon siparişi — hazırlık sırası gerçekten oynanıyor.
- **Sahiplik**: internet gerekmez, reklam yok, uygulama içi satın alma yok, veri toplanmıyor; 6 dil; dokunmatik / fare / klavye / oyun kolu.

## 3. Boşluk analizi (rakipte var, bizde eksikti)

| # | Rakip özelliği | Bizde durum (bu tur öncesi) | Karar |
| --- | --- | --- | --- |
| 1 | **Görünür kombo / seri** (Diner Dash, kombo oyunları, Cooking Fever) | Sayaç (`stat.seri`) ve 3 başarım **vardı ama ekranda hiçbir yerde görünmüyordu**, ödülü ve efekti yoktu | **YAPILDI** (F1, aşağıda) |
| 2 | **Gün sonu notu / puan** (Papa's yıldızı, Diner Dash hedef skoru) | Gün sonu kartı yalnız döküm (adet, kaçan, kazanç) | **YAPILDI** (F3: S/A/B/C damgası + "en uzun seri") |
| 3 | **Kilometre taşı sevinci** ("ALEV ALDI!" gibi) | Yok | **YAPILDI** (5 / 10 / 20 / 35) |
| 4 | **Zincir bozulunca belirgin kayıp** | Yalnız müşteri öfkesi sesi | **YAPILDI** (gri alev + "SERİ BOZULDU") |
| 5 | **VIP / acele müşteri** (özel, süreli, yüksek ödüllü) | Yok | **YAPILDI** (F4: acele müşteri; kullanıcı onayıyla, 15. tur ikinci yarısı) |
| 6 | **Günlük görev / ödül** (Cooking Fever) | Borç taksiti, icra, rakip bahsi zaten günlük hedef işi görüyor | **Yapılmadı**: ödül-döngüsü / reklam kokusu istemiyoruz |
| 7 | **Dekor yükseltmesi** (Shawarma Legend) | KİŞİSELLEŞTİR menüsü + boyalar var | Var |
| 8 | **Müzik / mizah** (Shawarma Legend övgüsü) | 7 ses dosyası, karakter replikleri | Müzik çeşitliliği az: **açık risk** (YAYIN.md'de lisans notu) |

## 4. Bu turda yapılanlar

### F1 — Seri (kombo) sistemi (`scripts/systems/seri_system.gd`, çizim `scripts/rendering/ui/seri_draw.gd`)

Kural **değişmedi**: kusursuz teslim (öfkelenmeyen müşteri) zinciri +1 uzatır; sabri biten müşteri ya da kusurlu teslim zinciri sıfırlar; her gün 0'dan başlar. Yeni olan:

- **Gösterge**: para plakasının altında, sağ kenara hizalı küçük plaka: titreyen alev + `SERİ x7` + prim yüzdesi (`+5%`) + sıradaki eşiğe ilerleme çubuğu. Zincir 2'den küçükken görünmez; yalnız oyun / mola sahnesinde çizilir.
- **Prim**: 3. temiz müşteriden itibaren satış değerinin **%1'i / basamak, tavan %10** (12+). **Bahşişten sonra eklenir** (bahşişe binmez), tam dolara yuvarlanır; küçük siparişte yuvarlama sıfıra düşer (erken oyun korunur), geç oyunda sipariş büyüdükçe büyür. Müşteri başında kısa "SERİ x5 +$2" yazısı.
- **Kilometre taşları** (5 `ISINIYOR!`, 10 `ALEV ALDI!`, 20 `DURDURULAMAZ!`, 35 `EFSANE!`): büyük yazı, yıldız patlaması, hafif parıltı, ses (`levelup`; son eşikte `fanfare`).
- **Bozulma**: zincir ≥ 3 iken kopunca plaka 1,4 sn gri alev + kırmızı "SERİ BOZULDU" olarak sarsılıp söner. Kısa zincirlerde bildirim yok.
- Sabitler tek yerde (`ESIK`, `ADIM`, `TAVAN`, `ASAMA`, `GOSTER`, `BOZ_GOSTER`).

### F3 — Gün notu ve "en uzun seri" (gün sonu kartı)

- Not: **S** = kayıpsız + cezasız + en az 10 müşteri; **A** = kayıp ≤ %10; **B** = ≤ %25; **C** = daha kötü. Panelin sağ üst köşesinde damga gibi iner (S'de altın parıltı; S / A'da kısa ses, B / C'de ses yok). Ekonomiye etkisi **yok** — yalnız geri bildirim.
- Bahşiş satırının soluna "en uzun seri N" (en az 3; iki yazı sığmıyorsa gösterilmez).

### F4 — Acele müşteri (`scripts/systems/customers/acele_system.gd`, çizim `scripts/rendering/ui/acele_draw.gd`) — kullanıcı onayıyla

Bazen gelen "özel müşteri": **sabrı normalin %55'i**, en çok 2 ürün ister. Sipariş balonu turuncu nabız çerçevesi + kırmızı "!" rozeti alır, sabır çubuğunda **yarım işareti** vardır. Tezgâha ulaşınca zil sesi + "ACELE!" yazısı; ilk acele müşteride bir kez kısa ipucu ("yarı süre dolmadan servis et: çift ödeme").

- **Ödül:** sabrının **yarısı dolmadan** servis edersen satış değerinin **+%100'ü** (iki kat), geç kalırsan **+%50'si**; bahşiş bu artırılmış değerden hesaplanır; seri primi de. Kusurlu teslimde ödül yok.
- **Kaçırırsan yeni ceza yok:** mevcut kural (kaçan müşteri + seri kopar). "Ceza yumuşatılmaz" ilkesi korundu; acele, beceriye açık ek risk / ödül.
- **Ne zaman çıkar:** gün ≥ 4 (öğrenme günleri ve ilk icra öncesi korunur); sırada bekleyen, evsiz, iskender / tarif siparişli, Demirkent (ferman), elektrik kesintisi, lider bekleme, gün bitimine 25 sn kala değil; aynı anda tek; iki acele arası en az 4 müşteri; günde en çok 4; uygun her yeni müşteri için %10 olasılık.
- **Kayıt:** gün sonu kartında sol üstte `ACELE n/m` (servis edilen / gelen); iki yeni başarım: **Yetiştirdim** (5 acele müşteri) ve **Sürat Ustası** (30) — `ACH_ACELE_5`, `ACH_ACELE_30`.
- Sabitler tek yerde (`ILK_GUN`, `ORAN`, `ARA`, `GUN_MAX`, `SON_SN`, `SABIR`, `URUN_MAX`, `HIZLI_ESIK`, `ODUL`, `ODUL_HIZLI`).
- **Bilerek yapılmayan:** müşteri repliği (acele repliği dâhil): mevcut arayüz müşteri konuşma satırlarını zaten çizmiyor (yalnız eski `legacy_order_draw` çiziyordu), bu yüzden eklenmedi.

### Doğrulama

- `tests/seri.gd` (118 kontrol): prim oranı / yuvarlama / tavan, eşikler, gerçek teslim akışında zincir + muhasebe (`kazanç = satış + bahşiş + prim`, bahşiş primden bağımsız), kusurlu teslim ve sabrı biten müşteri ile kopma, evsiz misafirin zinciri etkilememesi, gün notu sınırları, 6 dilde çeviri, HUD plakası (görünürlük, `x7`, `+5%`), gün sonu damgası.
- `tests/yazi_tasma.gd`: gün sonu senaryosuna büyük sayılı `seriEn` / `musteri` eklendi (6 dilde taşma ölçümü).
- Ekran görüntüleri: `tools/ekran_senaryo.gd` — `seri`, `seri_kirik`, `seri_kutla`, `gun_notu`.

## 5. Bilerek yapılmayanlar

- **Reklam, elmas, günlük ödül döngüsü, internet gereksinimi**: rakiplerin en çok eleştirilen yönleri; bizde olmayacak (mağaza formunda "veri toplanmıyor" vaadi de buna bağlı).
- **Görsel dile dokunma**: yeni gösterge mevcut paletle ve mevcut yazı tipiyle çizildi; hiçbir sprite / HD katman değişmedi.
- **Cezayı yumuşatma**: icra, ihtar, kepenk mührü, sabır süreleri aynı. Seri primi yalnız beceriye ödül; kopunca prim kaybolur, başka bir ceza eklenmedi.

## 6. Sıradaki öneriler (onay bekliyor)

1. **Acele müşteri ayarı (kapalı test):** `ORAN`, `SABIR`, `ODUL` insan oyuncuyla izlenmeli (çok sık / çok zor / çok cömert mi?).
2. **Seri başarımlarının tekrar tasarımı** (10 / 30 / 75): artık görünür olduğu için eşikler yeniden gözden geçirilebilir.
3. **Müzik / ambiyans çeşitliliği** ve ses lisanslarının doğrulanması (YAYIN.md bölüm 4).
4. **Gerçek cihazda 20 dakikalık serbest oyun**: seri göstergesinin telefonda boyutu / okunurluğu gerçek parmak ve ekranla teyit edilmeli (masaüstü benzetiminde plaka 15 mantıksal piksel yüksekliğinde).
