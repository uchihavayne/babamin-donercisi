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
- **Derinlik**: 24 yükseltme hattı / 70 kademe, 9 şehir (her birinin kuralı), Baba'nın Defteri (kayıp tarifler), hikâye sahneleri, dükkân itibarı, 69 başarım.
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

### F5 — Eleştirmen müşteri (`scripts/systems/customers/elestirmen_system.gd`, çizim `scripts/rendering/ui/elestirmen_draw.gd`) — 16. tur

Acele **hızı** sınar, eleştirmen **kusursuzluğu**: sabır normal, ama hata kabul etmez. Balonu mor çerçeve + yıldız rozeti alır; gelince zil + "ELEŞTİRMEN!" + ilk seferde ipucu.

- **İyi yorum** (tüm sipariş kusursuz): satış değerinin **+%150'si** ve **kalan gün bahşişler +%25**. **Kötü yorum** (hata yaparsan ya da sabrı biterse): kalan gün bahşişler **-%25**. Etki yalnız **sonraki** müşterileri etkiler, gün sonunda sıfırlanır; HUD'da seri plakasının altında "YORUM +25% / -25%" plakası.
- Gün ≥ 8, günde ≤ 1, iki eleştirmen arası ≥ 6 müşteri, uygun müşteri için %7; tarifli sipariş / evsiz / Demirkent / kesinti / lider / kapanış yakını değil; **aynı anda tek özel müşteri** (acele ile birlikte olmaz). Sipariş en çok 3 ürün (fazlası kısaltılır).
- Başarım **Yıldızlı Yorum** (5 iyi yorum; `ACH_ELESTIRMEN_5`).

### F6 — Küçük cilalar (16. tur)

- **Özel karakter tanışması** (`systems/customers/tanisma_system.gd`): kuzeyli, kimyager, çırak, kraliçe ve bilge (günde ≤ 1, birkaç günde bir gelen özel müşteriler) tezgâha ilk geldiğinde esprili repliği bir kez gösterilir. Bu satırlar 6 dilde çevrilmişti ama **hiç görünmüyordu**: müşteri konuşma satırlarını çizen tek kod, kullanılmayan `legacy_order_draw`'taydı. Gizli başarım **Tanıdık Yüzler** (5 karakterin hepsi).
- **Seri ipucu:** seri plakası ilk göründüğünde (öğretici günü hariç) bir kez ne olduğunu söyler.
- **Ölü ses kaydırıcısı düzeltildi:** ayarlardaki MÜZİK kaydırıcısı hiçbir şey yapmıyordu (prosedürel müzik motoru, örnekli sokak sesi varken zorla kapatılıyor: `native_platform.f_musSet`). Sokak / yağmur / cam yağmuru ortam döngüleri artık "mus" kanalında ve etiket **MÜZİK VE ORTAM**; kızartma / para / korna efekt kanalında kaldı. (Müzik motoru hâlâ kapalı: bkz. aşağıda öneri.)

### F7 — Dükkân itibarı (`scripts/systems/itibar_system.gd`) — 17. tur

İşletme oyunlarının "yıldız puanı" döngüsü: dükkânın son günlerde ne kadar iyiyse o kadar. Gün notu (S/A/B/C) o günün damgasıydı ve yarına bir şey bırakmıyordu; itibar bunu uzun vadeli bir hedefe çevirir.

- **Nasıl çalışır:** 0-5 yıldız (yeni oyunda 2,5 = nötr). Her gün sonunda not itibarı bir **hedefe** doğru %20 yürütür: **S → 5, A → 3,5, B → 2, C → 0,5** (üssel ortalama). Hep A alan oyuncu 3,5'a oturur; **5. yıldız (≥ 4,75) ancak üst üste 11 S günüyle dolar** ve tek bir kusurlu gün onu düşürür; sürekli kötü oynayan dibe gömülmez (hedefi 0,5), toparlayınca geri çıkar.
- **Etki (küçük, nötrden simetrik):** müşteri gelme aralığı × (1 − 0,03 × (itibar − 2,5)) → 5 yıldızda **+%8**, 0 yıldızda **-%7** müşteri; bahşiş × (1 + 0,05 × (itibar − 2,5)) → **±%12,5**. Ceza kuralları (icra, ihtar, mühür, sabır) **değişmedi**; itibar yalnız beceriye bağlı bir çarpan ve iyi oyuncuya ödül olduğu kadar **tempo baskısı** (aynı sürede daha sık müşteri).
- **Gösterge:** gün ≥ 3'te gün giriş kartında yıldızlar + "müşteri %+4 • bahşiş %+6"; gün sonunda "İTİBAR +0,5" (altın) / "İTİBAR -0,4" (kırmızı) uçan yazısı; ilk ödemede tek seferlik ipucu; başarım **Beş Yıldız** (`ACH_ITIBAR_5`).
- **Neden toplamalı değil:** ilk taslak günlük ± puandı. Usta bot ölçümünde becerili oyuncu birkaç haftada 5'e yapışıp orada sabit kalıyordu: beceri ölçüsü değil ilerleme çubuğu olurdu. Üssel ortalama sınırlı, kendini dengeleyen ve anlaşılır.
- **Ayar kolları:** `HEDEF`, `ADIM`, `MUSTERI`, `BAHSIS`, `YILDIZ_PAY`; ölçüm ve gerekçe: [ECONOMY.md](ECONOMY.md) "17. tur".

### Doğrulama

- `tests/seri.gd` (118 kontrol): prim oranı / yuvarlama / tavan, eşikler, gerçek teslim akışında zincir + muhasebe (`kazanç = satış + bahşiş + prim`, bahşiş primden bağımsız), kusurlu teslim ve sabrı biten müşteri ile kopma, evsiz misafirin zinciri etkilememesi, gün notu sınırları, 6 dilde çeviri, HUD plakası (görünürlük, `x7`, `+5%`), gün sonu damgası.
- `tests/yazi_tasma.gd`: gün sonu senaryosuna büyük sayılı `seriEn` / `musteri` eklendi (6 dilde taşma ölçümü).
- Ekran görüntüleri: `tools/ekran_senaryo.gd` — `seri`, `seri_kirik`, `seri_kutla`, `gun_notu`.

## 5. Bilerek yapılmayanlar

- **Reklam, elmas, günlük ödül döngüsü, internet gereksinimi**: rakiplerin en çok eleştirilen yönleri; bizde olmayacak (mağaza formunda "veri toplanmıyor" vaadi de buna bağlı).
- **Görsel dile dokunma**: yeni gösterge mevcut paletle ve mevcut yazı tipiyle çizildi; hiçbir sprite / HD katman değişmedi.
- **Cezayı yumuşatma**: icra, ihtar, kepenk mührü, sabır süreleri aynı. Seri primi yalnız beceriye ödül; kopunca prim kaybolur, başka bir ceza eklenmedi.

## 6. Sıradaki öneriler (karar senin)

Bu turda ve öncekinde yapılanlar (seri, gün notu, acele, eleştirmen, tanışma, dükkân itibarı) hızlı arcade ritmini oturttu. Kalan adaylar (değer / risk sırasıyla):

1. **Hızlı Oyun (arcade) modu** — kampanyadan bağımsız 90-120 sn'lik tur: borç yok, seri + acele + eleştirmen ile puan, yerel en yüksek skor, kısa oturum için telefonda ideal; mağaza sayfasında "arcade modu" olarak güçlü bir satır. **Büyük** (durum yalıtımı, başlık menüsü, sonuç ekranı): önce senin onayın.
2. ~~Dükkân itibarı (yıldız)~~ — **yapıldı: 17. tur, bkz. F7** (gün notlarını izleyen 0-5 yıldız; ±%8 müşteri, ±%12,5 bahşiş).
3. **Müzik** — prosedürel müzik motoru kodda var (`native_platform.f_musTick`, tempo / dizi verisi `j_SCALE`, `j_MEL`) ama kapalı. Açıp "süre azaldıkça tempo artsın" yapmak yarış hissini en çok güçlendirecek tek şey; **ben duyamadığım için** kulakla senin onayın şart (telefonda dene, MÜZİK VE ORTAM kaydırıcısı artık çalışıyor).
4. **Zor mod / Oyun+** (borç bitince): daha sert sabır, daha sık acele / eleştirmen, ek hedefler.
5. **Müşteri albümü**: özel karakter koleksiyonu için küçük bir panel (şu an yalnız ipucu + gizli başarım).
6. **Mağaza görselleri paketi**: 6 dil × yatay telefon ekran görüntüleri (araç hazır: `tools/ekran_senaryo.gd`), özellik grafiği.
7. **Gerçek cihazda 20 dakikalık serbest oyun** ve **kapalı test** (seri / acele / eleştirmen ayarları: `ORAN`, `SABIR`, `ODUL`, `YORUM`).

## 7. 26. tur: ek araştırma ve bizdeki karşılıkları

Kullanıcı yine "Shawarma Legend'a ve benzer yemek oyunlarına bak, sistemlerinden öğren" dedi (kademeli doldurma, yardımcı el, müşteri geliş ritmi için). **Kaynak notu:** `grindnstrat.com`, Steam ve PlateUp wiki sayfaları bu oturumun ağ izninde yok (okuma ajanı alan adı çözümleme hatası aldı, hiçbir şey uydurmadı); aşağıdakiler yalnız **arama sonuçlarının özetlerinden**; ayrıntı için mağaza / topluluk sayfaları açılmalı. Ağ izni istenmedi (araştırma isteğe bağlı ek).

| Kaynak (arama özeti) | Bulgu | Bizdeki karşılığı |
| --- | --- | --- |
| [Shawarma Legend yükseltme rehberi](https://grindnstrat.com/shawarma-legend-upgrades) (hayran rehberi) | Otomatikleşme gelmeden bazı yükseltmeler tık sayısını çok artırır ve günlük geliri düşürebilir; yükseltmeler fiyatlı ve sıralı | Doldurma tık tık geri geldi, **Servis Maşası tık başına 1 / 2 / 3 / 4 birim** (son seviyede tek tık); Yardımcı El de depo tıklamasını otomatikleştirir: "önce emek, sonra yükseltmeyle rahatlama" |
| [Shawarma Legend Steam tartışması](https://steamcommunity.com/app/3036080/discussions/0/4843148394001449862) (oyuncu görüşü) | Geliri doğrudan artıran yükseltmeler önce, verimlilik yükseltmeleri darboğazda alınır | Yükseltme sırası oyuncuya bırakıldı; Yardımcı El ucuz (450) ama yalnız konfor, gelir artırmaz |
| [PlateUp müşteriler](https://wiki.plateupgame.com/gameplay/Customers) / [ayarlar](https://wiki.plateupgame.com/gameplay/Restaurant/RestaurantSettings) | Müşteriler 1-2 kişilik **gruplar** halinde gelir; sabır grup başına; sabah / öğle / akşam **yoğunluk dalgaları**; yağmur / kar sabrı hızlandırır, çarpanlar birbirini çarpar | Gelişte **ikili** (iki müşteri neredeyse birlikte) + **nefes** (uzun ara) + gün başı seyreltme; hava çarpanı aralığı uzatır (zaten vardı, ritimle uyumlu) |
| Genel tasarım yazıları ([itch.io tartışması](https://itch.io/post/1934792), [bir başkası](https://itch.io/post/1931445), [kuyruk sınırı](https://cxntrxl.itch.io/cook-anything/comments), [Time management game](https://en.wikipedia.org/wiki/Time_management_game)) | Zorluk yavaş ve **sınırlı** artmalı; boğulan oyuncuya yavaş başlangıç önerilir; sıra sınırı olmazsa gelenler birikir; aralığı kısaltarak zorlaştırmak **yığılma** yaratabilir | Gün başı betiği (4-6 sn / +3-4,5 / +3,5-5,5) ve 30 sn seyreltme; yer yoksa müşteri hiç gelmez (18. tur kuralı korundu); en yoğun günlerde yığılma %92 → %44 |

**Dürüst sınırlar:** (1) Hiçbir kaynakta "şu kadar saniyede bir müşteri" gibi bir sayı bulunamadı; ritim sabitleri **bizim tasarımımızdır** (Monte Carlo + usta bot ile kalibre edildi, `ECONOMY.md` "26. tur"). (2) Shawarma Legend'ın kendi doldurma mekaniği (tek dokunuş mu, çok dokunuş mu) arama özetlerinde yok; kademeli doldurma **kullanıcının eski oyun hatırasına** dayanır, rakipten kopya değildir. (3) Yukarıdaki özetler pazarlama / topluluk sayfalarıdır, doğrulanmış tasarım belgesi değildir.
