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
- **Derinlik**: 25 yükseltme hattı / 72 kademe, 9 şehir (her birinin kuralı), Baba'nın Defteri (kayıp tarifler), hikâye sahneleri, dükkân itibarı, 69 başarım.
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

## 8. 27. tur: yapıştırılan "depo raporu"nun kanıtlı incelemesi

Kullanıcı (27. tur): *"sana repo araştır işine yarayacak ne varsa kullan demiştim ama her boku red ettin, kendinden düzgün araştırma yapmadın, bunları da analiz et"* ve başka bir yapay zekânın hazırladığı uzun bir depo raporu yapıştırdı (30'a yakın depo, bir FPS uyarısı, önerilen sahne mimarisi). **Haklıydı:** önceki turlarda bazı önerileri yalnız arama özetlerine bakıp eledim. Bu sefer rapordaki her depo için şunları yaptım:

1. `git ls-remote` ile **gerçekten var mı**; 2. `git clone --depth 1 --filter=blob:none` ile **LICENSE / README / proje dosyaları okundu** (lisans, motor sürümü, son commit, dosya sayısı); 3. sahibi verilmeyen depolar `gh api search/repositories` ile bulundu; 4. bizim kodda karşılığı **dosya adıyla** arandı. Üçüncü taraf kodu çalıştırılmadı; klonlar repo dışında salt okunur veri (`/home/user/arastirma`, repoya girmedi).

**Sonuç:** 30 depo okundu; **4'ü hiç bulunamadı**; 2'si (Hurry Curry, GodotSteam'in asıl deposu) Codeberg'de ve bu oturumun ağ izninde yok (`CONNECT tunnel fail`). Raporun lisans ve sürüm iddialarının **bir kısmı yanlış çıktı** (aşağıda). Bu turda **iki şey gerçekten kullanıldı:** PixelFood (turşu sprite'ına referans) ve Game Feel Lab (sese perde çeşitlemesi). Geri kalanını eleme sebebi artık dosyadan okunmuş bir gerçek, kanaat değil.

| Depo | Doğrulanan (lisans · motor · son commit) | Rapor ne demişti → ne buldum | Bizdeki karşılığı | Karar |
| --- | --- | --- | --- | --- |
| **Restaurant for Monsters** (`remin-dot/restaurant-for-monsters`) | MIT · Godot 4.7 · 2026-08-21 | "9,8/10, bütün döngü" → **rahat (cozy) restoran RPG'si**: canavar müşteriler, kasaba + orman, diyalog, WASD ile yürüyen karakter; tarifler `tags` ile eşleşen JSON. Piksel sanatı `tools/pixelforge.py` (523 satır): "kubbe yükseklik haritası → normal → lambert → 3 düz ton + 1 px koyu kontur" | Sabır, bahşiş, günlük özet, kayıt zaten var (`itibar_system`, `payment_system`, `save_system`); tarif eşleşmesi = Baba'nın Defteri (`tarif_system`) | Kod / mekanik **alınmadı** (tür farklı: biz zamana karşı arcade). `pixelforge` tekniği (MIT, telif notu şart) **yedek araç**: yeni yemek simgesi gerekirse uyarlanabilir |
| **StackQueue Burger Game** (`duonghieu7104/StackQueue-Burger-Game-Godot`) | **LICENSE dosyası YOK** · Godot 4.1.1 · 2025-11-01 | "MIT, 9,7/10" → **lisans doğrulanamadı** (lisanssız = tüm hakları saklı); README: *Veri Yapıları dersi bitirme ödevi* (kuyruk + yığın, "geri al") | Yanlış malzeme bizde bilerek ceza (yarış); çöp kutusu "baştan başla" yolu | Kod **alınamaz**. "Geri al" eklemek zorluğu düşürür → yapılmadı |
| **Cook or Cooked** (`A-Aquiro/Cook-or-Cooked`) | MIT (telif satırı "2024 Bartosz Budnik") · Godot 4.4.1 · 2026-11-16 | Rapor doğru: tuş kombinasyonuyla doğrama, 3 mod. Telif satırı depo sahibinden farklı → **kopya / fork olabilir**, asıl sahip belirsiz | Bizde fareyle kesme + dönerde bıçak (20-22. tur) | Referans; kod alınmadı |
| **Pizza Rush** (`Enderranks/pizza-rush`) | **LICENSE YOK** · Godot 4 · 2026-09-22 | Rapor da lisansı doğrulayamadığını yazmış (**doğru**) → yukarıdan görünümlü işletme simülasyonu (9 oda, franchise, İK, rakip YZ) | Şubeler / şehirler / icra / itibar (`city_system`, `icra_system`, `itibar_system`) | Kod **alınamaz**; ayrı tür |
| **Godot Simulation Plugins** | **BULUNAMADI** (`gh api search`: eşleşme yok; ad / sahip verilmemiş) | Doğrulanamadı | Kuyruk + sabır var (`customer_system`, `acele_system`); **tazelik / bozulma yok** (not) | Kullanılmaz |
| **Polygon2D Fracture** (`SoloByte/godot-polygon2d-fracture`) | MIT · Godot 4.2 · **2024-06-27 (2,5 yıl önce)** | "9,6/10, çok yüksek" → Polygon2D **düğümlerini** böler; bakım yok | Görsel katmanımız düğümsüz piksel tuvali (`gpu_canvas.gd`); kesme efekti özel (şerit + uçan parça; 20-22. tur, test `doner_kesme_fx`) | Uygulanmaz (mimari uyumsuz + bakımsız). Çekirdek `Geometry2D` ile kodsuz yazılabilir (rapor da diyor) |
| **Sprite Slicing** (`lupoDharkael/godot-sprite-slicing`) | MIT · **Godot 3 dönemi · 2019-09-26** | Rapor doğru ("Godot 4'e kurma") | — | Kullanılamaz |
| **SoftBody2D** (`appsinacup/godot-softbody2d`) | MIT · eklenti 1.7.1 · Godot 4.7 · 2026-08-15 | RigidBody2D / Joint2D / Skeleton2D fizik düğümleri; piksel bozulması riski (rapor da söylüyor) | Sprite animasyonları, fizik yok | Uygulanmaz (raporun kendi "öncelik değil" listesinde de) |
| **Drag and Drop** (`cashew-olddew/drag-and-drop`) | **LICENSE dosyası YOK** · Godot 4.6 · 2026-07-07 | "CC0, 9,8/10" → depoda lisans yok (mağaza girdisinde olabilir; **doğrulanamadı**); `Area2D` düğümlerine bağlı | Sürükle-bırak girdimiz özel (`device_input.gd`: elde tut / bırak, çöp kutusu, kumanda hedefleri, dokunma yakalama) | Gerek yok |
| **Hurry Curry** | Codeberg · **ağ izninde yok** (rapor: 3D, çok oyunculu, AGPL) | Okunamadı | — | AGPL ve kapsam dışı: kod alınmaz |
| **Pixelorama** | MIT · Godot 4.7 · bugün commit | Rapor doğru | **Zaten bağlı:** `tools/make_pixelorama.py`, `tools/export_pixelorama.py` | Araç olarak kullanılıyor |
| **BitKiln** (`Reshiramoo/bitkiln`) | MIT · eklenti 0.6.0 · Godot 4.6+ · 2026-12-02 · 218 dosya | Rapor doğru: PNG'ye pişirir, oyun çalışırken eklenti gerekmez. Zengin: kontur, gölge, dither, Scale2x / MMPX / RotSprite, normal harita, bantlı gölgeleme, animasyon, parçacık (ateş / duman / kıvılcım), FX sayfası, palet takası. Dal adları `claude/…` ile başlıyor (yapay zekâ destekli geliştirilmiş olası) | `assets/remake/efekt` (duman, parıltı, damla, para; 42 parça) + pixelfx (altın, konfeti) | **Yedek üretim aracı:** yeni efekt sayfası (ör. ateş) gerekince pişirmek için. Şimdi ihtiyaç yok; kullanmadan önce küçük bir deneme sahnesi şart (olgunluğu kanıtlanmadı) |
| **Juicee** (`Kelpekk/Juicee`) | MIT · 2.0.1 · Godot 4.3+ · 2026-11-13 | Rapor "94 efekt" → güncel sürümde **117**. **Düğüm tabanlı** (Node2D / Control / Kamera üzerinde tween): bizim varlıklarımız düğüm değil, sözlük + kodla çizilen tuval → doğrudan çağrılamaz. README'nin "çakışan efektler" hata listesi iyi bir **denetim listesi** | Sarsıntı `max()` ile birleşir (`effects.f_shake`, tepe 9 px, kendi kendine söner); hit-stop yok | Kod alınmadı; **denetim listesi olarak kullanıldı** (iki sarsıntı çakışması bizde güvenli). Hit-stop **bilerek yok**: zamana karşı yarışta süreyi dondurmak oyuncuya haksızlık |
| **Saltmire Juice** (`saltmire/saltmire-juice`) | MIT · 1.1.0 · Godot 4.6+ · 2026-08-18 · 5 betik | Rapor doğru (sarsıntı, hit-stop, parlama, elastik ölçek, sayı); autoload + düğüm | Sarsıntı / flaş / yüzen yazı var (`effects.gd`); elastik ölçek yok | Kod alınmadı; "elastik ölçek" fikri not |
| **Game Feel Lab** (`CodingQuests/godot-game-feel-lab`) | MIT · Godot 4.7 · 2026-10-13 · 29 dosya | Yedi vuruş katmanı tek tek açılıp kapanır; **"aynı ses aynı perdede kırk kez üst üste çalınca makineli tüfeğe döner, birkaç yüzde yeter"** (`hit_sound.gd`: ±%18) | Bizim sesler (`audio_cues.gd`) **tamamen sabit perdeliydi** (rastgelelik 0) | **KULLANDIK:** tekrar eden kısa sesler ±%4-10 perde çeşitlemesi (aşağıda) |
| **GDQuest godot-shaders** | MIT · Godot 4.7 projesi; README "Godot 4'e taşınma sürüyor" (rapor **doğru**) | `PalettSwap2D`, `dissolve2D`, `outline2D_*`, `stylized_fire`, `shockwave`, `water_2D`… | `sis.gdshader` (sis / buhar) var | Şimdi gerek yok. İleride aday: dissolve (müşteri çıkışı), palet takası |
| **Palette Swap** | Tek bir depo değil: `h8man/Godot.h8.Palette` (MIT, 2024-10) ya da GDQuest `PalettSwap2D` | Rapor adı genel vermiş | Müşteri çeşitliliği `customers/appearance_system.gd` + atlas | Gerek yok |
| **Aseprite Wizard** (MIT, 9.8.0, Godot 4.5) · **Importality** (MIT, 0.3.0) · **GDDraw** (`ArdonyxApps/GDDraw`, MIT, 2026-11) | hepsi var | Aseprite (ücretli program) / Krita / Piskel dosyalarını içe aktarır; GDDraw Godot içinde çizim aracı | Sanatçı iş akışımız yok: sprite'lar kod + Blender + Python (`tools/ikon_tursu.py`, `tools/patates_yenile.py`) | Gerek yok |
| **State Charts** (MIT, 0.22.5) · **Beehave** (MIT, 2.9.4-dev) · **LimboAI** (MIT, 2026-11) | hepsi var | Düğüm / sinyal tabanlı durum makinesi, davranış ağacı | Müşteri durumları `customer_system` içinde; 113 test + usta bot ile kilitli. NPC yok (müşteriler sırayla gelir) | Mimariyi değiştirmek risk, getiri yok → yapılmadı |
| **GLoot** (MIT, 3.0.2) · Expresso Inventory · CodingQuests Inventory | GLoot var; **diğer ikisi BULUNAMADI** | Envanter | 6 kalemlik depo `stock_system.gd` + Yardımcı El | Gerek yok |
| **Dialogue Manager** (MIT, 4.2.0) · **SaveKit** (`fernforestgames/godot-savekit`, MIT, 2026-06) | var | Diyalog dili / kayıt eklentisi | `hikaye_system` + 6 dil çeviri taraması (`ceviri_tarama`); `save_store` + `save_system` + `kayit_tur` / `kayit_yedek` / `kayit_tasi` testleri | İkinci bir diyalog / kayıt katmanı 6 dil ve kayıt göç akışını bozar → yapılmadı |
| **Sound Manager** (MIT, 2.6.2) · **Phantom Camera** (MIT, 0.12) | var | Ses havuzu / müzik geçişi; kamera | Sesler kodla sentezlenir (`native_platform.synth`) + kanallar (`ses_kanallari` testi); sabit kamera | Gerek yok (raporun kendi "öncelik değil" listesi de Phantom Camera'yı eler) |
| **GUT** (MIT, 9.6.1; lisans `addons/gut/LICENSE.md`) · **Panku Console** (MIT, 1.7.9) · **Maaack Template** (MIT, 1.8.0) | var | Test çerçevesi / konsol / menü şablonu | 113 test betiği + kalite kapısı (`qa/`), konsol (T tuşu), menü / ayar / duraklat (`platform_shell.gd`) | Gerek yok |
| **GodotSteam** | GitHub deposu **"Codeberg'e taşındı"** diyor (rapor **doğru**; son GitHub commit 2025-09-22); Codeberg ağ izninde yok | Okunamadı | — | **Steam aşamasında gerekecek** (mobil sonrası); şimdi değil |
| Tweens2D · godotshaders.com · Awesome Godot · Godot Demo Projects · 2D Top-Down Template | Tweens2D **BULUNAMADI**; diğerleri liste / site / ilgisiz | — | — | Okunmadı / gerek yok |

**Raporun yanlış ya da doğrulanamayan iddiaları:** StackQueue "MIT" (LICENSE yok) · Drag and Drop "CC0" (depoda lisans yok) · Juicee "94 efekt" (güncel 117) · Polygon2D Fracture "çok yüksek öncelik" (2,5 yıldır bakımsız ve düğüm tabanlı) · 4 depo bulunamadı · "9,8/10" gibi uygunluk puanlarının **hiçbir yöntemi yok** · "Kasım 2026 forum paylaşımları" (forum bu oturumda okunamadı). **Doğru çıkanlar:** GodotSteam'in taşınması, GDQuest shader'larının Godot 4'e taşınma uyarısı, Sprite Slicing'in Godot 3 olması, Pizza Rush'ın lisanssızlığı, Hurry Curry'nin AGPL'si, BitKiln'in PNG'ye pişirmesi, raporun kendi "öncelikli olmayanlar" listesi (Phantom Camera, pathfinding, büyük envanter, davranış ağacı, SoftBody) — bizim kanıtlarımızla da aynı sonuca vardık.

**Bu turda gerçekten kullanılanlar**

- **PixelFood** (`rakkarage/pixelfood`, sanat **CC0**; rapordaki listede yok, turşu simgesi için kendim aradım): 16×16 "Pickle" (koyu zeytin, tümsekli) bizim turşunun neye benzemesi gerektiğini gösterdi. **Piksel kopyalanmadı**; kendi sprite tarzımızda (1 px kontur, 3 bantlı gölge) yeniden çizildi → `tools/ikon_tursu.py`. Eski simge taze salatalıktı (parlak, pürüzsüz).
- **Game Feel Lab** → `core/audio_cues.gd` `SES_CESIT` + `f_cesitlendir()`: pop, pick, drop, chop, slice, knife, scoop, tick, ui, uiBack, potato, sack, basket, crinkle, squirt, wrap, roll, drawer, plate, footstep her çalışta **1 ± %4-10** perde çarpanıyla çalar (`native_platform.sfx_perde_uygula`, yalnız "sfx" kategorisi). **Müzikal / uyarı sesleri (para, zil, fanfar, uyarı, telefon, korna…) hiç değişmez**; ayrı rastgele üreteç kullanılır, oyunun kendi rastgelesine (müşteri gelişi, sipariş) dokunmaz. Test: `tests/ses_cesit.gd` (14 kontrol).
- **Juicee README** → çakışan efektler denetim listesi (sarsıntı birleşimi bizde güvenli; hit-stop bilerek yok).

**FPS uyarısı ("21 FPS") nereden geliyor — ölçtüm.** Etiket (`platform_shell.gd`) **iki sayı** gösterir: Godot'un FPS'i ve son 0,5 sn'deki **en yüksek betik süresi** (`game.last_frame_ms`, yalnız bizim kodumuzun adım + çizim süresi). "21 FPS · 21,9 ms" ≈ 47 ms'lik kare periyodunda betik süresi tepe 21,9 ms demek: **kalan ~25 ms bizim kodumuzun dışında** (GPU / sunum / yazılımsal GL). Ölçümler (bu oturum, 960×540, tam yükseltmeli, 300 kare ortalaması, yazılımsal GL):

| Sahne | HD çizim | Eski (HD kapalı) çizim |
| --- | --- | --- |
| Oyun (`play`) | **8,9 ms** (tepe 14,1) | 34,2 ms |
| Dükkân (`shop`) | **10,4 ms** (tepe 24,3) | 7,6 ms |
| Başlık (`title`) | **6,5 ms** | 23,3 ms |

Kullanıcının kendi makinesinde (Ryzen 5 3600X + RTX 5060, editör motoru) önceki ölçüm **13,1 ms** (`BIRLESIK.md` ilk bölümler); web release yazılımsal GL'de 16,9 ms. **Hiçbir ortamda 47 ms'lik kare çıkmıyor.** Ekran görüntüsünün nereden alındığını bilmiyorum; en olası açıklama **yazılımsal çizimle** (SwiftShader / llvmpipe: bizim sunucu ekran görüntülerimiz ya da GPU'suz bir tarayıcı) alınmış bir kare olmasıdır. Kesin hüküm vermiyorum: **gerçek telefonda ölçüm hâlâ yapılmadı** (`YAYIN.md` kontrol listesi: 2 Android telefon + 1 tablet). Dikkat edilecek nokta: `f_drawPlay` tek başına 5,5 ms (575 dikdörtgen + 252 doku, 46 grup) ve betik tarafı ~9-10 ms; masaüstünde bol pay var, ama 2-3× yavaş bir telefon işlemcisinde 30 FPS hedefi sınıra yaklaşır. Ayarlarda "30 FPS / daha az güç tüketimi" seçeneği ve "Kare süresini göster" düğmesi var. Önerilen ilk adım rapordaki gibi profil çıkarmak, ama **bizim araçlarımızla** (`tests/hd_profil.gd`, `tests/hd_mikro.gd`) — bu turda çıkarıldı; sıcak nokta yok, spekülatif optimizasyon yapılmadı.

**Önerilen sahne mimarisi (Restaurant ▸ Environment / Customers / Kitchen / …):** bizde zaten **modüler**, ama düğüm sahneleri olarak değil, `scripts/game.gd` altında kayıtlı **modüller** olarak: Environment = `street_draw` / `traffic_system` / `weather_system`; Customers = `customer_system` + `customers/*` (`gelis_system` = spawner, `order_system` = OrderManager); Kitchen = `equipment_system` + `rendering/stations/*` (döner, fritöz, tahta, dürüm, depo `stock_system`, çöp); InteractionSystem = `device_input` + `gameplay_input`; Economy / Upgrade = `payment_system` / `upgrade_system`; HUD = `hud_draw`; AudioManager = `audio_cues` + `native_platform`. Her cihazı ayrı `.tscn`'e çevirmek **113 testi, kayıt akışını ve JS'ten dönüştürülmüş çizim hattını** baştan yazmak demek; getirisi yeni cihaz eklemeyi kolaylaştırmak — ama yeni cihaz (ör. Yardımcı El, 26. tur) zaten tek modül + veri satırıyla eklendi. **Yapılmadı**, gerekçesi bu.

**Geriye kalan (sana bırakılan):** (1) BitKiln'i ileride bir efekt için denemek ister misin (ateş / buhar sayfası)? (2) Gerçek telefonda kare süresi ölçümü senin cihazında gerekiyor (Ayarlar ▸ "Kare süresini göster" açıkken 30 sn oyun, sol üstteki rakamı yaz). (3) Raporda "yüksek öncelik" denen ama bizde **eksik olan tek şey**: stok **tazeliği / bozulması** (Godot Simulation Plugins fikri); zorluğu artırır, isterse bir tur açarız.
