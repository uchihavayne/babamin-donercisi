# Babamın Dönercisi — Birleşik Sürüm

Bu klasör iki çalışmanın birleşimidir:

| Kaynak | Ne alındı |
| --- | --- |
| `kebap-shop-main` v0.7.2 (taban) | Modüler kod yapısı (`scripts/systems`, `scripts/rendering`, ~100 modül), onaylı yeni tezgâh yerleşimi (`counter_design.gd`), sipariş akışı (`order_flow.gd`), platform kabuğu, dokunma/kumanda girişi, testler |
| `Babamin_Donercisi_Remake` | 2x HD görsel katman: GPU tuvali, Blender atlasları, shader'lar, HD kancaları, animasyon iyileştirmeleri, keskin ölçekleme |

İki kaynak klasör de **dokunulmadan** duruyor. Oynanış, kurallar ve ekonomi tabandakiyle aynı.

## Görsel katman nasıl bağlandı

```
pixel_primitives -> native_platform -> remake_gorsel -> core/game_state -> game
  -> game_sprites -> counter_design -> counter_design_hd -> order_flow -> platform_game
```

- `native_platform.gd`: `OLCEK = 2`; GPU kipinde `gpu_canvas.gd` (remake sürümü) 960x540 çizer. Testlerdeki CPU tuvali (varsayılan `--test`) değişmedi: HD kancaları yalnız GPU tuvalinde çalışır, piksel anlık görüntüleri aynı kalır.
- `platform_shell.gd`: oyun 960x540 alt görünümde; pencereye `shaders/keskin_olcek.gdshader` ile basılır (kesirli ölçekte eşit piksel). Girdi yine 480x270 mantık biriminde.
- `remake_gorsel.gd`: bütün HD çizimler. Oyun fonksiyonlarına `_c("f_x", ...)` ile erişir (önce oyun nesnesi, sonra modüller).
- Modüllerdeki kancalar: `if game.f_hdX(...): return null` — remake'teki 104 kanca otomatik taşındı (aynı aktarım kaynağı, hizalama ile).
- `game_sprites.gd`: HD açıkken HD parçası olan çağrılar önce HD'yi dener; HD karşılığı olmayan boyutlarda PNG önbelleği kalır (performans).
- `counter_design_hd.gd`: yeni tezgâhın HD gövdeleri. Onaylı yerleşim ve durum mantığı (LED, doluluk, kayma, sallanma) aynı; HD kapalıysa `counter_design.gd` çizer.
- `rendering/order_draw.gd`: yeni sipariş balonu 9 dilim HD balon + HD malzeme çipleri.

F2: HD aç/kapat (karşılaştırma).

**Oynamak:** `Oyna.cmd` (çift tıkla). Kayıt klasörü ayrı: `%APPDATA%\Babamin_Donercisi_Birlesik` (remake ve kebap-shop aynı `My Father's Kebab Shop` klasörünü paylaşıyor; ilk açılışta oradaki kayıt yalnız okunup kopyalanır, oraya yazılmaz).

## Blender parçaları (yeni tezgâh)

| Dosya | Atlas | İçerik |
| --- | --- | --- |
| `blender/models/tezgah2_hd.py` | `tezgah2` | tezgâh yüzeyi (tema rengiyle modülate), raf, damlama tepsisi, soğuk ray, çekmeceler, servis bölmesi, hazırlık tahtası 150x48, fritöz, ızgara, kesme tahtası + satır + patates, içecek dolabı + musluk panelleri, kâğıt makinesi/yığını, stok çekmecesi, patates kasası, çöp, ekmek altlığı, sos şişeleri, 46'lık kutu rafı |
| `blender/models/tepsi_hd.py` | `tepsi` | + 44x32 / 44x27 / 34x27 küvetler, 44x32 yoğurt (küvet holdout ile) |
| `blender/models/dayi_hd.py` (`DAYI_OLCEK=0.82`) | `dayi82` | servis bölmesindeki 0.82 ölçekli Dayı |
| `blender/models/afis_olcekli.py` | `afis64` | 0.64 ölçekli duvar afişleri |
| `blender/models/ikon_hd.py` | `ikon` | + sipariş balonu malzeme çipleri (istenen / istemiyor), hazırlık şeridi ikonları |
| `blender/models/sargi_hd.py` | `sargi` | açık dürümün et/patates/turşu/yoğurt/sos katmanları (oyundaki `f_hash1` yerleşimi, 4 seviye × 4 ölçek) |
| `durum_hd.py`, `yiyecek_hd.py`, `pide_hd.py` | `durum`, `yiyecek`, `pide` | + yeni tahtanın 1.8 / 1.22 / 0.9 ölçekleri |
| `blender/models/dolgu_hd.py` + `blender/dolgu_birlestir.py` | `dolgu180`, `dolgu122`, `dolgu90`, `dolgu100` | açık dürüm dolgusu: et × patates × turşu (0–4) her birleşimi lavaşla TEK sahnede (parçalar birbirine karışır, gölge düşürür); yoğurt ve sos etin yığın seviyesine göre üste dökülür |

Birleşik yerleşimin ölçüleri (pencere 300×103, cam 292×95, döner şişi) `blender/models/yerlesim.py` içinde; `vitrin_hd.py`, `sokak_arka_hd.py` ve `arac_hd.py` (otomatik kesim rayı) buradan okur.

Kullanıcı geri bildirimiyle gelen düzenlemeler (2026-09-23):

| Konu | Çözüm |
| --- | --- |
| Arabalar/insanlar duvarın üstünden geçiyordu | Pencere çerçevesi, kepenk ve sokak arka planı yeni cam boyunda |
| Kedi geri geri yürüyordu | Kedi hep sola yürür; yürüyüş kareleri aynalı |
| Rakibin adamı tezgâhın üstüne çıkıyordu | Raf hizasında kırpılır; model yenilendi |
| Dayı sağa sola kayıp titriyordu | Ayaklar sabit, nefes/ağırlık yalnız üst gövdede, yarım piksel |
| Oto kesim rayı Dayı'nın üstündeydi, alt ucu yarımdı | Dayı şişten sonra çizilir; ray uzadı, cıvatalı ayak |
| Fritöz, patates sepeti | Remake (önceki) tasarımları yeni yuva ölçüsünde |
| Patates doğrama düzdü | Patates kısalır, dilimler birikir, satır iner-kalkar, kırıntı, bıçak izi |
| Soslar yarım/kesik | Dolu gövdeli sıkma şişe, ortada etiket |
| Ekmekler altlığa oturmuyordu | Tabaksız yığınlar altlığın üstünde |
| Açık dürümde turşu fazla/büyük, yoğurt şerit | 2–4 küçük turşu, kaşık yoğurt damlaları, ince sos |
| Balonda sıra numaraları, "!" işareti | Numaralar kaldırıldı; sos rozeti (acı biber / sarımsak) |
| Balondaki içecek ≠ makinedeki bardak | İkon makinedeki cam bardak modelinden |
| Domates/biber bitmiyor gibi | Tepside tane tane azalır |
| Depo çekmecesinde yalnız 2 kavanoz | Açık tüm stok türlerinin ikonu |
| Tatlı tepsisi | Bakır baklava tepsisi + 0–6 dilim |
| Elektrik kesintisi ışığı kare kare | `shaders/kesinti.gdshader`: karanlık + ocaktan yumuşak sıcak hale |
| "MAÇ ÇIKIŞI" yazısı | Kaldırıldı; müşteriler ve yayalar takım atkılı |

İkinci tur:

| Konu | Çözüm |
| --- | --- |
| Dürümdeki turşu ve yoğurt olmamış | Turşu: yassı, ince oval dilimler (kabuk kenarı + çekirdekler); yoğurt: dürüme sürülmüş düzensiz kenarlı ince lekeler |
| "Sossuz isteniyor" diye dürüm katlatılmıyordu | Engel kaldırıldı: dürüm başka bir bekleyen siparişe uyuyorsa ona bağlanır, hiçbirine uymuyorsa serbest dürüm olarak katlanır |
| Lavaş ucundan katlanmış gibi | Açık lavaş yeniden modellendi (ön kıvrım yok, kenar halkası, kızarma lekeleri) |
| Kedi modeli zayıf | Tekir kedi: göğüs/kalça hatlı gövde, beyaz patiler, kıvrık kuyruk, badem gözler, pembe iç kulak |
| Rakip çıkarken içecek makinesinin üstünden geçiyordu | Rakibin gövdesi müşterilerle aynı katmanda çizilir (balonu en üstte kalır) |
| Yüzlerde ip gibi çizgi | Kuryenin çene kayışı kaldırıldı, kask alnın üstüne alındı; HD yüzde "çene" ayrıntısının (koyu elips + çizgi) çenenin tamamını kesen şeridi çizilmez |
| Dayı'nın elleri top gibi | Avuç + dört parmak + başparmaklı eller; dirsekte hafif kırılan, bileğe incelen yen; kısa boyun, çene gölgesi, dik gömlek yakası |

Üçüncü tur:

| Konu | Çözüm |
| --- | --- |
| Dayı hiç olmamış | Model baştan: yumurta yüz, kapaklı gözler, gür kaşlar, pala bıyık, konik fes + kordonlu püskül, eğimli omuz + göbek, işlemeli bordo yelek, çizgili kuşak, kıvrımlı şalvar, yemeni, kabarık yenler (katman adları aynı) |
| Ekmek kesik/yarım | Açık dürüm sarma animasyonu için alttan kırpılıyordu; sarma başlamamışken HD'de kırpma yok |
| Döner keserken Dayı anlamsız hareket ediyor | Döneri oyuncu keser; Dayı kesimde bekleme pozunda durur, şişe bakar |
| Dolgu katman katman, karışmıyor | `dolgu_hd.py`: 125 birleşim tek 3B sahnede; yoğurt/sos yığının üstüne dökülür |
| Lavaş tahtada durmuyor, havada gibi | Tek üründe (1.8) lavaş tahtanın ön kenarına taşıyordu ve eski gölge elipsi aşağı düşüp kenardan sarkıyordu: çizim 3.5 px yukarı (hedef noktası aynı), HD'de lavaşa yapışık temas gölgesi, lavaş alttan inceltildi (2.1 → 1.35 px) |
| Sarılı dürümün ucu kapalı | Kamera hafif sağdan (x += y·0.42, `durum_hd.x_egim`): sağ uç açık, dış kat + sarmal iç kat + uçtan taşan et/patates/turşu/sos; sol uç kıvrık kapalı; kağıt aynı açıyla; uçtaki piksel işaretleri HD'de yok; gölge gövdeye yapışık |
| Lavaş pizza hamuruna benziyor | Kabarık kenar halkası ve kusursuz elips kaldırıldı: düzensiz kenarlı ince yufka, yumuşak dalgalı yüzey, soluk kızarma benekleri + un tozu (dolgu yeniden render) |
| Açık uç görseli iyi değil | Uç baştan: gölgeli iç yüzey (derinlik), ince dalgalı açılmış lavaş ağzı, uçtan kabarık taşan döner talaşları, üç patates çubuğu, yüzü görünen iki turşu dilimi, beyaz sos + kısa damla |

Dördüncü tur:

| Konu | Çözüm |
| --- | --- |
| Bahis penceresi ne kabul ne ret | Düğmeler müşteri tıklama alanına düşüyordu; panel açıkken panel içi tıklama istasyonlara/oyun girdisine gitmez (`tests/bahis_input.gd`) |
| Dayı motorla ters gidiyor | Çıkışta (sola) model aynalanır |
| Izgara birden fazla dürüm almıyor | Tek tıkta boş göz kadar sarılı dürüm girer; dar ızgarada 1 / 2 satır / 2x2 yerleşim |
| Tahtada bölüm seçip malzeme eklemek saçma | `wrap_system.f_malzemeHedefi`: malzeme ona ihtiyacı olan ürüne gider (seçili → seçili siparişe bağlı → en eski; sipariş istemiyorsa gitmez); seçili ürün ayrılınca sıradakine geçilir (`tests/akilli_hedef.gd`) |
| Standart dürümde malzeme çipleri gereksiz | Balonda yalnız istenmeyen malzemeler (üstü çizili) satır açar |
| Turşu vb. ikonlar kötü | `ikon_hd.malzeme_model`: kornişon+dilim, çanakta yoğurt, kapta patates, talaş et, domates, biber, tereyağı |
| İskender tabağında ne eksik görünmüyor | Hazırlık şeridi tabak için: et, yoğurt, tereyağı (+ domates, biber); pide için DOĞRA n/N |
| İskender pidesi (yığın ≠ tahta) | `pide_hd.pide_mesh`: tırnaklı oval pide hem yığında hem tahtada |
| Şemsiyeler yetersiz | Dilimli HD şemsiye (kubbe + sap); yağmurda yürüyenlerin %80'i şemsiyeli |
| Hırsız modeli zayıf | Bere, göz maskesi, çizgili kazak, çuval |
| Yükseltmeler ucuz | Fiyatlar 0.7.0 ile remake arasına çekildi (ECONOMY.md) |

Beşinci tur (cila):

| Konu | Çözüm |
| --- | --- |
| Pide yığınının üstü kesik | Tuval üstten büyüdü; katmanlar hafif dönük (paralel çizgi gibiydi) |
| Moto siparişinde sos ikonları farklı | `phone_draw` yeni fişi modülde arıyordu (hep eski fiş); fiş balonla aynı HD ikonlar, ölçeksiz |
| Balonda patates dürümden büyük, üst üste | Ürün başına eşit 20 px hücre, tek tip `sip_*` ikonlar, satırda en fazla 3 ürün |
| Gün sonu / rekor listesinde ikonlar taşıyor | Küçük tek tip `lst_*` ikonlar |
| Hava rozeti telefonun üstünde | Üst satırda borç kutusunun yanında |
| "BOZUK" moto etiketi Dayı'nın üstünde | Bölmenin altında |
| Hata taraması | `tests/kaos.gd` (HD, rastgele eylem + olaylar): 4 tur, 29.000 kare, 0 betik hatası; bozuk üç test onarıldı |

Önizleme: `python blender/tezgah2_onizleme.py` (parçaları oyundaki yerlerine dizer).

**Atlas yeniden paketlenince Godot içe aktarması şart**:

```sh
python blender/hd_atlas.py tezgah2_hd tezgah2
godot --headless --path . --import
```

Dürüm dolgusu (4 ölçek × 155 render, ölçek başına ~1 dk; ölçekler paralel çalıştırılabilir):

```sh
blender --background --factory-startup --python blender/models/dolgu_hd.py -- 180   # 122 90 100
python blender/dolgu_birlestir.py
python blender/hd_atlas.py dolgu180_hd dolgu180    # her ölçek için
```

Yoksa `atlas.json` yeni koordinatları gösterir ama doku eski kalır; parçalar karışık görünür.

`blender/out/` git dışı (yeniden üretilebilir); remake'in çıktıları buraya kopyalandı, paketleyici tüm katmanları buradan okur.

## Doğrulama

```sh
sh tests/kontrol.sh                                   # tüm betikler ayrıştırılır (tek Godot açılışı)
sh tests/hepsi.sh                                     # ayrıştırma + tabanın tüm testleri + görsel testler (~3 dk)
godot --path . --resolution 960x540 --script tests/hd_sahne.gd -- --test --gpu-test --full [--sahne shop|title|dayend]
godot --path . --resolution 960x540 --script tests/hd_sahne.gd -- --test --gpu-test --full --kedi gelis|bekle|yiyor --rakip 330 --kalip kurye
godot --path . --resolution 960x540 --script tests/hd_sahne.gd -- --test --gpu-test --dolgu 4,3,2,3 --sos garlic   # tek dürüm (1.8 ölçek)
godot --path . --resolution 960x540 --script tests/hd_musteri_dizi.gd -- --test --gpu-test --adet 32 [--kalip kurye]   # yüz yüz müşteri ızgarası
godot --path . --resolution 960x540 --script tests/hd_profil.gd -- --test --gpu-test
godot --path . --resolution 960x540 --script tests/kaos.gd -- --test --gpu-test --kare 9000 --tohum 7   # rastgele oyun turu, hata avı
godot --headless --path . --script tests/module_snapshot.gd --quit-after 3000 -- --test
```

Tabanın bütün testleri geçiyor (sipariş akışı, kesim, istasyonlar, girişler, ekonomi, anlık görüntü 6/6). Anlık görüntü referansında tek değişiklik `upgraded-shop`: taban projede boyalı duvar siyah çiziliyordu (`js_compat` `toString(16)` tabanı yok sayıyordu), birleşik sürümde doğru renk.

Kare süresi (tam yükseltmeli oyun, 300 kare ortalaması, editör motoru, Ryzen 5 3600X + RTX 5060): 13,1 ms; başlık 14 ms. Ölçüm: `hd_sahne.gd --full --kare 60 --olc 300`, ayrıntı `tests/hd_profil.gd`, tek çağrı maliyetleri `tests/hd_mikro.gd`.

## Yapılacaklar (6. tur analizi, 2026-09-24)

Kullanıcının sırası: **1, 2, 9 → 15, 18 → 10 → kalanlar**. Biten madde `[x]`.

- [x] 1 Sarma animasyonu CPU piksel tüp → Blender tüpü (durum_tup_<1..10>, benekler dönerek)
- [x] 2 İskender tabağı → iskender_hd.py (tabak+pide+et+sos+yoğurt tek sahne; biber, közlenmiş domates katman)
- [x] 9 Oyun sonu: kutlama → 5 sahnelik kapanış hikâyesi (ÖDENDİ damgası, baba, dolu dükkân, kepenk, SON kartı) → serbest oyun (tests/kapanis.gd)
- [x] 15 Performans: oyun karesi 14,4 → 13,1 ms, başlık 19,6 → 14,0 ms (uçan et talaşı, elips, çerçeveli yazı, yaya kimliği, sokak ölçüsü önbellekte; başlık vinyetinin görünmeyen 52 çerçevesi kesildi). Mobil zaten 30 FPS. Release masaüstü 11,5 ms (hata ayıklama 15,6). Android APK: exports/android (ETC2/ASTC açıldı); telefonda Ayarlar → "Kare süresini göster". Ölçüm modu: `-- --olcum 300`
- [—] 18 Ses: fiziksel modelle sentezlenmiş örnekler denendi, kullanıcı beğenmedi ("eski sesler daha iyiydi") → kaldırıldı, eski sesler duruyor
- [x] 10 Tempo ölçüldü (tests/tempo.gd, ECONOMY.md): ilk şube 21-35. gün, borç 78-107. gün; borç ilk 60 günde neredeyse erimiyor (karar kullanıcıda)
- [—] 3 Yazıya Scale2x denendi, kullanıcı beğenmedi ("yazı kalitesini niye böyle yaptın") → eski piksel yazı
- [x] 4 Parçacık: konfeti dönen kâğıt, büyük benek yuvarlak, hızlı kıvılcım/kırıntı kısa izli
- [x] 5 Müşteri ifadesi okunur: sabırsız (0,55 altı) ter damlası, kızgın öfke damarı + kırmızı yanak, mutlu pembe yanak (hd_musteri_dizi --ruh)
- [x] 6 Dayı: üçüncü jest çay yudumu (ince belli bardak, 8 kare, yudumda gözler yarı kapalı, kol yüzün önüne geçer); mevcut: nefes, fes/bıyık jesti, kırpma, sevinç
- [x] 7 Gece hırsızı: sinsi parmak ucu yürüyüş, kasada çömelip iki elle karıştırma + çuvala uçan banknotlar, kaçışta toz (süsler saat+hash)
- [x] 8 Dükkân: alınan istasyon gri sahnede renkli belirir + altın çerçeve, 1,6 sn'de griye döner (gpu_canvas mono_kar)
- [—] 11 İtibar sistemi önerildi, kullanıcı seçmedi
- [x] 12 Toplu sipariş (kullanıcı seçimi): 5. günden sonra telefon %22 "x4/x5" çalar, 4-5 standart dürüm (+ bazen içecek), ürün başı paket ücretinin 1,4 katı, fiş "TOPLU" iki sütun (tests/toplu_siparis.gd); acele/müdavim istenmedi
- [x] 13 Ertesi gün başında "YENİ: Fritöz 6.5sn > 4.8sn" bildirimi + istasyon parlaması
- [x] 14 Olay dengesi ölçüldü: bahis panelinde geri sayım zaten var; gece hırsızı borç bitişini 2-4 gün geciktiriyor, güvenlik azaltıyor (tempo.gd --hirsiz) → değişiklik gerekmedi
- [—] 16 Eski piksel yolu bilinçli kalıyor (testler + ölçekli çizim yedeği)
- [x] 17 (tr, en) çiftleri localization.cift ile sözlükten; 93 metin 4 dile çevrildi (tests/dil_cift.gd)
- [x] 19 İstasyon adı etiketi fare 0,45 sn durunca belirir (çerçeve hemen)
- [x] 20 Öğretici/onay mesajları oyun başına ilk 3 kez; hata ve olaylar her zaman
- [x] 21 Mobil: telefon oranında (2,17:1) kesilme/çakışma yok; Android yatay kilitli (dikey hiç oluşmaz)

## Yedinci tur (2026-09-24)

| Kullanıcı | Yapılan |
| --- | --- |
| Yazı kalitesi/tipi kötü | Scale2x kaldırıldı, eski piksel yazı |
| Yeni sesler kötü | Sentez sesler kaldırıldı, eski sesler |
| Toplu sipariş | 5. günden sonra telefonun %22'si "x4/x5": 4-5 standart dürüm, ürün başı paket ücretinin 1,4 katı (`tests/toplu_siparis.gd`) |
| Dürüm tahtaya geri konmuyor, bazen | Elde ürünle BOŞ tahtaya tıklamak hiçbir şey yapmıyordu; artık bırakır |
| Hazır İskender teslim edilemiyor | Tabak ancak tamamen dolunca alınabiliyordu; seçili tahtada ikinci tıklamada eksik tabak da alınır |
| Eksik malzemeyle verilebilsin, ücret ona göre | Müşteri ve paket eksik/fazla malzemeli dürümü kabul eder; en iyi uyan kaleme gider; ücret çarpanı et .40 + patates .28 + turşu .16 + yoğurt .16 (istenmeyen konmamışsa tam). Sarılmamış/kâğıtsız/ızgarasız/yanık yine verilmez (`tests/eksik_teslim.gd`; tabanın order_flow testi karara göre güncellendi) |

## Sekizinci tur (2026-09-25)

| Kullanıcı / oyuncu | Yapılan |
| --- | --- |
| "En basit şey için 7-8 tur; aynı şeye defalarca bastırarak keyif olmaz" | Tek tık tam porsiyon; maşa artık 2-3 ürüne birden koyar (son seviye yan malzeme seti); ilk seviye fiyatları 0.7.0; ilk günlerde müşteri daha sık; borç taksiti 6. günden. Önce/sonra tablosu ECONOMY.md. Taban testleri "tık başına 1 birim" varsayımından tam porsiyona güncellendi; anlık görüntüde yalnız rastgele sayı durumu kaydı (daha az parçacık), tahta/stok/para aynı (`tests/tek_tik.gd`) |

## Dokuzuncu tur: genel test (2026-09-25)

Araçlar: `tests/usta_bot.gd` (oyunu 1. günden insan hızında oynayan bot; her karede durum denetimi, gün gün ölçüm; `--gecikme 0.4/0.6/0.9`, `--up`, `--ilk`, `--iz`), `tests/fare_akisi.gd` (öğreticinin yolu gerçek fare olaylarıyla + klavye kısayolları).

Sonuç: ~70 bot günü + kaos + tüm testler: 0 betik hatası, 0 durum ihlali. Düzeltilen: öğretici "4 porsiyon" diyordu (tek tık sonrası), fare ipuçları DE/FR/ES/PT'de İngilizceydi, OKU_BENI'de Tab/Q yanlış anlatılmıştı (oyun içi yardım doğru: "tahta değiştir").

Bot ölçümleri (onay bekleyen tasarım konuları):

| Konu | Ölçüm |
| --- | --- |
| Gün sonu ani kapanış | Müşteri süre bitmeden 2 sn öncesine kadar gelir; süre dolunca sıradakiler sayılmadan kaybolur, yarım ürün boşa gider (her gün 1-2 müşteri) |
| Yer dolunca müşteri doğmaz | Gelme denemelerinin %45-50si, Tabela sonrası %70-75i sessizce düşer; Tabela (daha çok müşteri) Dükkânı Büyüt olmadan etkisiz, oyuncu kaçırdığını görmez |
| Kimse kızıp gitmez | 3 hızda ~70 günde kaçan müşteri yalnız elektrik kesintisi / ızgara sıkışması günlerinde |
| Izgara tek tahtayla | Tahtadaki dürüm patates beklerken pişen dürüm alınamaz, bekledikçe yanar (bot 9 gün kilitlendi; insan sarıp takas edebilir) |
| Her sabah stok sıfır | İlk günlerde hamlelerin %26-35'i hazırlık (stok doldurma, et, patates) |
| Bahis hedefleri | "Müşteri kaçırırsın" bahsi bedava kazanç; bahşiş hedefi (30+6·gün) orta/hızlı oyuncuda ulaşılamaz; ödül (200+34·gün) 2 günlük kazanç. **11. turda çözüldü:** hedefler oyuncunun son 3 gününe bağlandı |

Kullanıcının seçtiği 1 ve 2 yapıldı (`tests/kapanis_sira.gd`):

| Konu | Çözüm |
| --- | --- |
| Gün ani bitiyor | Son 15 sn yeni müşteri gelmez (`game_loop.SON_MUSTERI`). Süre dolunca "SON MÜŞTERİLER", saat 0:00 kırmızı yanıp söner; içerideki müşteriler servis edilene ya da sabrı tükenene kadar gün sürer (en fazla 45 sn, `KAPANIS_SINIR`). Geliştirici "GÜN BİT" beklemez |
| Yer yokken müşteri doğmuyordu | Camın önündeki yakın kaldırımda, kapı tarafında en fazla 3 kişilik sıra (sokak yayası olarak, kapıya dönük, başında sabır çubuğu). Yer açılınca sıranın ilki kapıdan (sağ kenar) girer; 10 sn (boya ile uzar) dolunca "YER YOK" deyip kaldırımdan uzaklaşır. Kaçan sayılmaz; gün sonunda "Kaçan müşteri" satırında "kapıdan dönen N" |

Ayrıca bulundu (henüz yapılmadı): birleşik sürümün yeni sipariş balonu müşteri konuşma satırlarını (`line`/`lineT`: bekleme, kızgın, eksik, aç misafir sözleri) hiç çizmiyor; yalnız eski balonda (`legacy_order_draw`) vardı.

## Onuncu tur (2026-09-27)

| Kullanıcı | Yapılan |
| --- | --- |
| "Müşteri kaçtı vs diye yazı çıkmasın ekrana" | Sıradan ayrılan müşteri için "YER YOK" yazısı ve sesi kaldırıldı (içeride sabrı biten müşteri zaten yazı çıkarmıyordu). Ayrılış yalnız görsel: sıranın arkasındaki kaldırım şeridine geçip sola yürür, camın dışına çıkınca silinir. Kapanışta ve lider gelince dağılan sıra da yazısız |
| "Camın dışında yakında müşteriler sıralansın" | Sıra bordürden camın dibine alındı (bisiklet / çöp kutusuyla aynı hiza), kapıya dönük ayakta bekler (adım ortasında donmuş kare yerine bacaklar bitişik, arada bir ağırlık değiştirir). Gelen, sıradakilerin arkasındaki şeritten yürüyüp yerine geçer; sıra ilerleyince bir adım öne yürür; yer açılınca ilk sıradaki kapıya yürür ve kapıda içeri girer (kapı sesi o an çalar, sıraya girerken çalmaz) |
| Dükkânı Büyüt son seviyesinde sıra görünmüyordu | 5. yerin müşterisi camın sağ ucunu örtüyordu; sıra tam doluyken gizliydi. Sıra artık son iki müşteri yerinin arasındaki, hiçbir yer düzeninde örtülmeyen boşlukta (`customer_system.sira_x`); oradaki sokak çöp kutusu orta bölmeye alındı (`street_draw.COP_X`, 236 → 170). Anlık görüntü referansında yalnız 5 sahnenin piksel özeti değişti (kutunun yeri), oyun durumu ve kayıt aynı |
| "Yer yoksa ayrılsınlar" | Kural aynı: sıra (3 kişi) doluyken gelen girmez; sıradaki 10 sn (boya ile uzar) bekler, yer açılmazsa gider; gün sonunda "kapıdan dönen N" |
| Lider gelince sıra içeri giriyordu | Lider gelince içeridekilerle birlikte kapıdaki sıra da dağılır (kapıdan dönen sayılmaz); lider varken boşalan yere kimse girmez |
| Sırada bekleyen aç misafir | "Aç bir misafir geldi…" duyurusu kapıda beklerken değil, içeri girince çıkar |

Durumlar: `sira` (bekliyor / yerine yürüyor), `sira_gir` (yeri ayrıldı, kapıya yürüyor; kapanış onu da bekler ya da gönderir), `sira_git` (sessizce gidiyor). Üçü de sokakta yaya olarak çizilir (`customer_system.sokakta`). Test: `tests/kapanis_sira.gd` (geliş şeridi, cam hizası, kapıya yürüyüp girme, yazısız ayrılış, kapanışta kapıya yürüyen, lider, 5 yerde görünürlük).

## On birinci tur (2026-11-10 → 2026-11-14): yayın öncesi tarama

Kullanıcının yönü: oyun **cozy olmayacak** — biraz zorlayıcı, süreye karşı yarış ("bir dürüm daha yetişir mi?"); hedef **önce mobil, sonra Steam**, kalite "gold+"; **büyük değişikliklerde önce danışılacak**. Bu tur kurallara dokunmadı; ekran/dil/cihaz taraması yapıldı, bulunan her kusur teste bağlandı. Başlıca bulgular ve düzeltmeler:

| Bulgu | Düzeltme |
| --- | --- |
| Şubeler penceresinde açıklama gelir yazısına biniyordu; Fransızca'da üst satırdaki iki yazı üst üste (8 şube açıkken) | Panel 392 → 432 px; açıklama `maxw` ile sığar; gelir yan yana sığmazsa kısa biçim ($1,62M) |
| Başarım bildirimi pencerelerin düğmesini ve alttaki ipucu satırını örtüyordu | Şubeler/Borç/Kişisel/Ev pencereleri açıkken bekler; ipucu satırının üstünde durur |
| Gün başı kartında hava/maç satırı karttan taşıyordu; KARLI GÜN okunmuyordu | Kart genişliği en uzun satıra göre; `maxw`; renk |
| Başarım rozetleri: HD simgeler 14×14 hücreden taşıyordu; Almanca "MEISTERSCHAFT" ilk rozete biniyordu | `rozet_ikon` hücreye kırpar / küçük simge; rozet sütunu en geniş grup etiketine göre kayar |
| Rekorlar: günlük kaçan ortalaması tam sayıya yuvarlanıyordu (29 günde 12 kaçan → "0"); etiket değere değiyordu | Tek ondalık ("0,4"); etiket `maxw` ile değerin soluna sığar |
| Telefon fişi başlığı Almanca/Fransızca'da fişten taşıyordu | KURIER / LIVREUR + `maxw` |
| Müfettiş bazı dükkân boylarında müşterinin üstüne biniyordu | `event_system.mufettis_x` (iki yer arası / boş yer) |
| Yeni Oyun tabelayı `null` bırakıyordu (Kişiselleştir "null" gösterdi) | İlk açılış varsayılanı (`varsayilan_tabela`) |
| Çöp kutusu etiketi gerçek işi söylemiyordu | Etiket `cop_eylemi()` ile aynı sırayı izler (Eldekini at / Yanmış dürümü at / Tezgâhtakini at / Çöpü boşalt) |
| Molada saat 0:00 görünüyordu | Kalan süre görünür |
| Demirkent'te kapıdaki sorgulanan müşteri eski yerini tutuyordu | Sorgudaki müşteri yer tutmaz |
| Sayı biçimi her dilde Türkçeydi ("$5.000.000" İngilizce'de, "5.00M") | Dile göre binlik/ondalık ayracı; yüzde işareti Türkçe'de önce, diğerlerinde sonra |
| Öğretici/ipuçları telefonda bile "Turşuya tıkla" diyordu | `localization.girdi`: fare "tıkla", dokunmatik "dokun", kol/klavye yalın söz; 6 dilde |
| Yardım/ayar penceresinde düğmeler kaydırma alanının içindeydi (kısa telefon ekranında görünmüyordu) | Düğmeler alt şeritte sabit |
| Yardım metni de/fr/es/pt'de İngilizce kalıyordu | 4 dile çevrildi |
| Ses panelinde etiket hoparlör çarpısına yapışıyordu; gece başlığı tabela yazısıyla karışıyordu; "DAYI x4" etiketini döner rayı kesiyordu; Rekorlar borç çubuğu yazısı okunmuyordu | Etiketler kaydırıldı; şerit koyulaştı; etiket ray çizildikten sonra çizilir; beyaz + gölge |
| Windows/Android/iOS dışa aktarma ayarları eski "0.2.0" sürümüyle çıkacaktı | Proje sürümü 0.7.2 (Android kodu 702); `cila` testi eşitliği kilitler |

**Süreye karşı yarış (küçük dokunuş, yalnız görsel):** son 10 saniyede ve kapanışta (saat 0:00 iken içerideki müşteriler bitirilirken) saat kutusundan her saniye dışa doğru kırmızı halka yayılır (`hud_draw.son_saniye_halkasi`). Süre, kural ve ses aynı. Zaten vardı: 20 sn altında kırmızı yanıp sönen saat, son 10 sn tik, son 5 sn uyarı sesi, "SON MÜŞTERİLER" yazısı.

**Yeni testler / araçlar**

- `tests/cila.gd`: yukarıdaki kusurların geri gelmemesi (12 madde: tabela varsayılanı, müfettiş konumu, çöp etiketi, `maxw`, sorgu, bildirim, fiş başlığı, rozet sütunu, rekor satırı, sayı biçimi, girdi sözü, sürüm eşitliği)
- `tests/ceviri_tarama.gd`: koddaki 78 (tr, en) çifti ve 501 oyun verisi metni 4 dilde çevrili mi
- `tests/yazi_tasma.gd`: 6 dilde ~7.400 yazı ölçülür (ekran, pencere, düğme, üst üste binme, çevrilmemiş harf); kasıtlı bozuk çeviriyle denendi
- `tests/kapanis_sira.gd` baştan yazıldı (kapıdaki sıra, yazısız ayrılma, kapanış, lider, yerleşim)
- `tests/cop_kutusu.gd` (çöp kutusu: dokun / sürükle / basılı tut; fare, dokunma, kumanda), `tests/gun_ici_kayit.gd` (gün içi anlık görüntü, 14 kontrol grubu; 24. turda kalktı, yerine `gun_ortasi_cikis`), `tests/bahis_hedef.gd` (bahis hedefleri: son 3 gün ortalaması, tabanlar, kayıt/yükleme, "kaçırırsın" süzgeci)
- `tests/usta_bot.gd`: `--tam` (tüm geliştirmeler), `--sehir N`, `--tohum`
- `tools/ekran_senaryo.gd`: istenen ekranı istenen dilde / telefon boyunda PNG olarak kaydeder; `tools/snapshot_tabanini_guncelle.py`: anlık görüntü tabanını yalnız piksel farkı varsa (bilinçli yeni kayıt alanında `--kayit` ile kayıt referansını da) günceller
- [REHBER.md](REHBER.md): kısa yol haritası

**Ölçüm:** tam yükseltmeli oyun karesi (debug, llvmpipe) bu turdan önceki ağaç 10,21 ms, sonraki 10,17 ms (5'er ölçüm, fark −%0,4). Gün içi anlık görüntü (40. gün, tüm geliştirmeler, 7 müşteri): ~19 KB, yazma dahil ortalama 3,5 ms (20 ölçüm) ve 12 sn'de bir yazılır; 30 FPS kare bütçesinin (33 ms) çok altında. Bot taramaları (taze 24 gün, tam geliştirme, İstanbul/Berlin/Demirkent, kaos tohumu 7): betik hatası 0, kural ihlali 0.

**Kullanıcıya danışılıp yapılanlar** (kuralı değiştirdikleri için önce soruldu; kullanıcının seçimi → yapılan):

| Konu | Seçim | Yapılan |
| --- | --- | --- |
| Çöp kutusu | "Ayrı hedefler" | Kutuya dokunmak **hep çöpü boşaltır**; ürünü atmak için tutup kutuya sürükle (fare / dokunma). Kumanda ve klavyede "al" tuşunu 0,6 sn basılı tutmak tezgâhtakini atar. 10 px'ten kısa hareket, kutu dışında bırakma ve erken bırakma atmaz. Boş kovaya dokununca ipucu: "Ürünü atmak için çöp kutusuna sürükle". `event_system.f_trashClick / f_dropOnTrash`, `station_actions`; `tests/cop_kutusu.gd` |
| "Kapıdan dönen" | "Yalnız sıraya girip giden" | Sıra doluyken kapıdan dönen sayılmaz (tam geliştirmede günde 60–230 görünmeyen "kayıp" yazıyordu). Sayılanlar: sırada bekleyip sabrı biten ya da kapanışta dağılan müşteri; lider gelince dağılan sıra yine sayılmaz. `customer_system`; `tests/kapanis_sira.gd` |
| Rakip bahisleri | "Hedefler son 3 güne göre" | Hedef = oyuncunun **son 3 gündeki ortalamasının %110'u**; kazanç/ceza miktarı aynı (200 + 34·gün). Dürüm 1, para 10, bahşiş 5'lik adıma yuvarlanır; en düşük hedef 4 dürüm / $100 / $10. Gün sonunda `rival_system.f_bahisGunuKaydet` günün sayılarını `G.bahisGecmis`'e yazar (ilerleme kaydında saklanır, Yeni Oyun siler). Geçmiş yoksa (yeni oyun, eski kayıt) eski gün formülleri geçerli. "Müşteri kaçırırsın" bahsi, son günlerde hiç müşteri kaçmadıysa (bedava para olurdu) diğer üç türden birine eşit şansla kayar (aynı rastgele sayının kesirli kısmıyla seçilir, yeni rastgele sayı tüketmez). `tests/bahis_hedef.gd` |
| Mobil: gün içi kayıt | "Gün içini de kaydet" | Oyun sürerken her 12 sn'de, arka plana alırken ve ana menüye dönerken gün içi anlık görüntü ayrı bir anahtara (`doner_efsanesi_v1_gunici`) yazılır. Uygulama işletim sistemince kapatılırsa Devam Et günü **molada, kalınan yerden** açar (para, süre, müşteriler, tahtadaki ürün, izgara, el, telefon siparişi; sipariş sahibi aynı müşteri nesnesidir). Gün bitince, Yeni Oyun'da, öğreticide silinir; bozuk, başka güne ya da eski sürüme ait kayıt yok sayılır. İlerleme kaydı şeması değişmez. `save_system.gunici_*`; `tests/gun_ici_kayit.gd` | **(24. turda KALDIRILDI: kullanıcı kararı tersine döndü; gün ortasında kayıt yok, Devam Et günün başından başlar. Bkz. "Yirmi dördüncü tur".)**

**Hâlâ açık (insan oyuncu testi gerekir; sayı ayarı yapılmadı):**

1. Bot hızında hiç müşteri kaçmıyor (sabır dişsiz): "bir dürüm daha yetişir mi" gerilimi şimdilik süreden ve sıra sınırından geliyor; sabır / yoğunluk ayarı gerçek oyuncuyla denenmeli. (Bahsin "müşteri kaçırırsın" türü de bu yüzden yalnız müşteri kaçmış oyuncuya çıkar.)
2. Tek tahta + dolu ızgara sıkışması: tahtadaki dürüm patates beklerken pişen dürüm alınamıyor, bekledikçe yanıyor; insan sarıp takas edebilir, kural olarak bırakıldı.

## On ikinci tur (2026-11-15): görsel geri bildirimi

Kullanıcı: "görsel anlamda yetersiz; fritöze patates atıyorsun, patates her şeyin layer olarak önünde kalıyor; smooth güzel bir oyun değil." Gönderdiği ekran görüntüsü 1. günü **HD kapalı (eski çizim)** kipinde gösteriyordu (gri fritöz, çizgili döner, gürültülü duvar); benim görüntülerim HD açıktı ve 22. gündü, bu yüzden "aynı oyun değil" dedi.

| Bulgu | Düzeltme |
| --- | --- |
| Eski çizimde (HD kapalı) kızaran/pişmiş patates çubukları yağ penceresinin dışına taşıp fritözün çerçevesini ve kapağını ortuyordu (`counter_design.f_drawFryer`) | Çubuklar yalnız yağ penceresinin içine kırpılır (`j_ctx.clip`); aynı kırpma HD tezgâhın yedek yoluna da eklendi. `tests/fritoz_katman.gd` eski kodda 42 taşan piksel yakalar |
| **Asıl neden (kullanıcıda HD kapalıydı):** proje Godot'ta hiç içe aktarılmamıştı (taze ZIP); `Oyna.cmd` oyunu doğrudan açınca HD dokuları yüklenemiyor, oyun sessizce eski çizime düşüyor (721 script hatası). Temiz klasörde doğrulandı: içe aktarma yok → HD kapalı, var → açık | `Oyna.cmd` her açılışta önce `--headless --path . --import` çalıştırır; `hd_acik` = istek VE dokular (`remake_gorsel._dokular_var`): dokular yoksa HD tek merkezden kapalı, konsola bir kez uyarı, debug'da ekranda neden; yüklenemeyen sprite sayfası/zemin dokusu script hatası vermez (`tests/ice_aktarma.gd`) |
| Oyuncu F2 ile (ya da bir arızayla) sessizce eski çizime düşebiliyordu | F2 yalnız debug derlemesinde; debug'da HD kapalıyken üst ortada kırmızı etiket nedenini yazar (`remake_gorsel.hd_durum_metni`, `interface_draw.hd_uyari`) |

Burada açık kalan iki akıcılık işi (uçan patatesin düz disk görünmesi, "fritöze koy"un anlık geçmesi) ve kullanıcının eklediği haptik, aşağıdaki **Akıcılık cilası** bölümünde kapandı. Hâlâ açık olan tek şey görsel dil seçimi (Yön A / Yön B): kullanıcı "görsel dile dokunma şimdilik" dedi, bu yüzden hiçbir sanat dosyası ya da çizim stili değiştirilmedi.

### Kayıp tarifler — "Baba'nın Defteri" (kullanıcı kararı: "kayıp tarifler olsun, sadece")

"Bir dürüm daha yetişir mi" döngüsüne uzun vadeli bir hedef: babanın defterinin kayıp sayfaları. Her sayfa, müşterinin **adıyla** istediği bir sipariş şablonudur (sos × istenmeyen malzeme × ek ürün). Yeni bir makine ya da tuş yok; mevcut hazırlık akışı aynen çalışır, yalnız doğru yapılınca daha çok ödenir.

| # | Tarif | Bulunduğu gün (gün sonu) | Gereken geliştirme | Çarpan | Menü bonusu |
| --- | --- | --- | --- | --- | --- |
| 1 | Baba'nın Acılısı | 3 | Sos Standı | ×1,6 | — |
| 2 | Annenin Sarımsaklısı | 8 | Sos Standı | ×1,6 | — |
| 3 | Turşusuz Sade | 14 | Malzeme Seçimi | ×1,7 | — |
| 4 | Yoğurtsuz Acı | 21 | Sos + Malzeme Seçimi | ×1,8 | — |
| 5 | Hafif Dürüm (sarımsaklı, patatessiz) | 30 | Sos + Malzeme Seçimi | ×1,8 | — |
| 6 | Efsane Menü (dürüm + patates porsiyon + ayran) | 42 | Sos + Patates Porsiyon + Ayran Kazanı | ×1,5 | +%20 |
| 7 | Çifte Sade (turşusuz + yoğurtsuz) | 56 | Sos + Malzeme Seçimi 2 | ×2,0 | — |
| 8 | Gece Menüsü (dürüm + porsiyon + ayran + tatlı) | 72 | Sos + Porsiyon + Ayran + Tatlı Tepsisi | ×1,6 | +%25 |

- **Bulma:** `session_system.f_endDay` → `tarif_system.f_sayfaBul`. Gün sonu ekranında "Yeni sayfa bulundu!" kartı çıkar; **TAMAM'a basılana kadar "DÜKKÂNA GİT" yok**. Eski kayıtla açılan oyun atlanan sayfaları ilk gün sonunda sırayla (kart ardına kart) alır.
- **Sipariş:** `recipe_system.f_makeOrder` sonunda `tarif_system.f_siparisKarisitir`: bulunmuş **ve ekipmanı olan** tariflerden biri, normal müşterinin dürümünü %14 olasılıkla adıyla ister (iskender tabağı olan ilk kalemde karışmaz). Menü tarifinde rastgele eklemeler yerine tarifin kendi kalemleri gelir. Ekipmanı olmayan tarif hiç istenmez ve bu durumda rastgele sayı **tüketilmez** (eski akışlar, testler, referans görüntüler değişmez). Balonda ve hazırlık şeridinde altın yıldız, kumanda etiketinde tarif adı.
- **Ödül:** doğru sos + doğru malzeme + tam kalite teslimde dürüm fiyatı × çarpan (`customer_system.f_deliver` → `tarif_system.f_odul`). Her tarifin kendi servis sayacı vardır: **5 / 15 / 40 serviste usta seviyesi, her seviye +%10**. Menü tarifleri tüm sipariş **kızdırmadan** bitince toplama bonus verir (`f_payCustomer`). Eksik / yanlış teslimde prim yok, mevcut indirim ve kızma kuralları aynen; evsiz misafir tarif istemez.
- **Arayüz:** dükkân çubuğunda (para yazısı ile BORÇ ÖDE arası) defter simgesi; ilk sayfa bulunana kadar yok, okunmamış sayfa varken kırmızı "!" . Panel: 8 sekme (numara + usta yıldızları, kilit), seçili sayfada ad, kalemler, Baba'nın notu, "Hazır / Gerekli: …", fiyat, servis, usta çubuğu; kilitli sayfada "Bulunacağı gün: N". Geri tuşu / kumanda paneli kapatır.
- **Kayıt:** `G.tarif = {bulunan, yeni, gorulen, servis}` ilerleme kaydında ve gün içi anlık görüntüde. Yükleme `tarif_system.f_yukle` ile ayıklanır: bilinmeyen / tekrarlı kimlik, bozuk tür, eksi sayaç atılır; eski kayıtta alan yoksa boş defter.
- **Veri:** `data/tarif.gd` (kimlik değişmez; gün, çarpan, gerekenler düzenlenebilir). **Kod:** `systems/events/tarif_system.gd`, `rendering/ui/tarif_draw.gd`. **Çeviri:** 8 ad + 8 not + 14 arayüz metni × 5 sözlük (30 girdi).
- **Test:** `tests/tarif.gd` (veri, sayfa bulma, ekipman, sipariş dağılımı, eşleşme, fiyat / usta / menü bonusu, kayıt-yükleme-bozuk kayıt, düğme / panel / kart tıklama akışı; kasıtlı bozmalarla doğrulandı); `tests/yazi_tasma.gd` defteri ve yeni sayfa kartını 6 dilde ölçer; ekran görüntüsü senaryoları: `tools/ekran_senaryo.gd --senaryo defter | yeni_sayfa | dukkan_defter | tarif_balon`.
- **Doğrulama:** tam test seti 41/41; usta bot: doğal ilerleme 14 gün (sayfalar 3 / 8 / 14. gün sonunda geldi, ilk tarifli sipariş Sos alınınca 13. günde, 5 servis) ve geç oyun 45-52. gün tam geliştirmeli (23 tarif servisi) — ikisinde de `IHLAL {}`, betik hatası yok; kaos turu defter paneli ve yeni sayfa kartını rastgele durumlara sokar.
- **Elle deneme (Windows, `Oyna.cmd`):** oyunda **T** (geliştirici paneli) → HEPSİ MAX → **GÜN +1** ile 3. güne gel → **GÜN BİT**: gün sonunda ilk sayfa kartı çıkar. Daha çok sayfa için GÜN +1'e basarak 8 / 14 / 21 … günlerine ilerle.
- **Sahne kuralı:** defter yalnız dükkânda açık kalabilir (`platform_game.advance`): gün sonuna / güne / mola geçilirse kapanır; geri tuşu da kapatır.
- **Ekonomi:** sipariş başına gelir ~%9-12 artar (hepsi bulunmuş, ustalıksız); tüm tarifler usta olunca ~%13-20. Ayrıntı: [ECONOMY.md](ECONOMY.md).


### Akıcılık cilası: uçan patates, "fritöze koy", haptik (kullanıcı: "devam et bunları yap, görsel dile dokunma şimdilik")

Üç iş de mevcut sanatı değiştirmeden **hareket ve geri bildirim** ekler. Oyun kuralları, süreler, ekonomi ve kayıt biçimi aynı; yeni çizimler mevcut sprite'larla yapıldı (yeni görsel dosya yok).

| Alan | Önce | Sonra |
| --- | --- | --- |
| Uçan patates (HD) | Çuvaldan tahtaya 6×4 pikselik düz bir elips uçuyordu; tahtadaki patatesle hiç benzemiyordu | Tahtadaki patatesin **aynı sprite'ı** (`patates_11`) uçar: yay üzerinde -7°'den 0°'ye döner, hafif büyür, iniş noktasında büyüyen gölge ve kısa iz bırakır; tahtaya inince alt kenarı sabit ezilir (0,2 sn) ve toz çıkar |
| "Fritöze koy" | Çubuklar tahtadan anında kaybolur, fritözde anında belirirdi | Çubuklar 0,30 sn'de tahtadan sepete uçar; inince yağ sıçrar, cızırtı çalar, sepetteki patates 0,14 sn'de belirginleşir. **Kızartma süresi tıkladığın andan sayılır, değişmedi** |
| Haptik | Yoktu | Her ses olayı kendi titreşim desenini de tetikler: telefonda titreşim, oyun kolunda motor; masaüstünde fareyle hiçbir şey. Ayarlardan kapatılır |

**Uçan patates.** Çizim `remake_gorsel.f_hdUcanPatates` (+ saf fonksiyonlar `ucan_aci`, `ucan_olcek`); GPU tarafında `GpuCanvas.texture_hd_donuk` (döndürülmüş / ölçeklenmiş dokulu dörtgen). Kanca adı `ucan_patates` (`HD_KAPALI=ucan_patates` ortam değişkeniyle tek başına kapanır); HD yoksa eski çizim yedeği de iyileştirildi (iniş noktasına büyüyen gölge, yuvarlanan elips). Bu çalışma gerçek bir hata da buldu: uçan patatesin varış noktası, tahtadaki patatesten 11 piksel solda ve yukarıdaydı (iniş anında sıçrama); `potato_system.f_inisNoktasi()` artık ikisinin tek kaynağı. İniş ezilmesi `G.cut.land` (0,2 sn'de söner), toz `f_burst` ile (rastgele sayı yalnız iniş anında tüketilir).

**Fritöze koy.** Mantık aynı: tıklayınca kızartma o an başlar (`t = 0`), süre ve yük sayısı değişmez, tahta stoğu hemen azalır, `basket` sesi tıklamada çalar. Görsel ayrı bir katmandır: `G.flyF` (`potato_system.FRITOZ_UCUS = 0,30`), çubuklar tahtadaki yığından (`f_cubukBaslangic`) sepete (`f_sepetNoktasi`) uçar; inince `f_fritozInis` 9 yağ damlası (sabit desen, **rastgele sayı tüketmez**) sıçratır, `sizzle` çalar ve `fryer.gir = 1` olur (0,14 sn'de 0'a iner, patates o sürede belirginleşir). Çubuklar uçarken sepet boş çizilir (HD, HD yedeği ve eski çizim üçünde de); çubuklar yağ penceresine kırpılıdır (önceki fritöz katman düzeltmesi korunur). `flyF` gün içi anlık görüntüde taşınır, yeni gün temizler.

**Haptik** (`scripts/core/haptics.gd`).

- **Tek bağlantı noktası:** `game_setup` SFX tablosunu kurunca `haptics.bagla(j_SFX)` her desenli sesi "önce titreşim, sonra eski ses" olacak biçimde sarar; oyun kodundaki yüzlerce `J.method(game.j_SFX, "ad")` çağrısı ve seslerin dönüş değeri aynen kalır. `DESEN` tablosu 38 sesi eşler: `ad → [[süre ms, genlik 0..1], ...]`, negatif süre boşluktur. Titreşimler olayın ağırlığına göre: arayüz / tutma 5-10 ms ve 0,12-0,3; teslim ve çan 14 ms; para `cash` çift vuruş; seviye atlama / fanfare üç vuruş yükselen; hatalı teslim `bad` ve uyarı `warn` çift sert vuruş; `fail`, `slam`, `fine`, `stamp`, `angry` uzun ve güçlü.
- **Bilerek sessiz:** ambiyans sesleri (yağmur, motor, korna, geçen araba, buhar, ayak sesi, kızartma döngüsü): sürekli titreşim yorucu olur ve pil yer.
- **Aygıt:** telefon / tablet (`OS.has_feature("mobile")` ya da dokunmatik kip) → `Input.vibrate_handheld(ms, genlik)` (en az 10 ms); oyun kolu seçiliyse `Input.start_joy_vibration` (zayıf motor = genlik × 0,5, güçlü motor = genlik, en az 40 ms); **fare / klavyede hiçbir şey yapılmaz** (masaüstü bilgisayarda titreşim yok).
- **Fırtına önleme:** aynı ses adı en çok 0,09 sn'de bir titretir; darbeler 25 ms arayla sıraya girer, 0,30 sn'den fazla geriye giden darbe atılır (gecikmiş titreşim olmaz); uygulama arka plana gidince bekleyenler iptal edilir (`sustur`). Zaman oyun zamanıdır (`platform_game.advance` → `tick`), saat okunmaz, rastgele sayı tüketilmez.
- **Ayar:** Mola → Yardım → Ekran ayarları → "Titreşim (telefon ve oyun kolu)" (varsayılan açık; açınca çift vuruşluk deneme darbesi verir). `user://device_settings.cfg` içinde `controls/haptics`. 5 sözlükte çevirisi var.
- **Android izni:** `export_presets.cfg` Android profiline `permissions/vibrate=true` eklendi. **Bu olmadan telefon titreşimi sessizce hiçbir şey yapmaz** (Godot `vibrate_handheld` bu izni ister); `tests/haptik.gd` izni kilitler.
- **Doğrulanmadı:** gerçek telefon, gerçek oyun kolu ve iOS cihazı yok. Darbe süreleri / genlikleri modern titreşim motorları (LRA) için akılla ayarlandı; eski motorlarda en kısa darbeler (5-8 ms) hissedilmeyebilir. Ayar tek tablodadır (`DESEN`), gerçek cihazda denenip değerler oradan değiştirilir.

**Testler.** `tests/ucan_patates.gd` (mantık: uçuş süresi, iniş, ezilme, kayıt, eski çizim yedeği), `tests/ucan_patates_visual.gd` (GPU pikselleri: gerçek sprite, dönüş, gölge, iz, iniş; açı / ölçek saf fonksiyonları ve doğrudan `texture_hd_donuk` en-boy oranı), `tests/fritoze_koy.gd` (mantık değişmedi: `t`, süre, yük, stok; uçuş 0,30 sn; `sizzle` bir kez; `gir` tek yönlü), `tests/fritoze_koy_visual.gd` (GPU: çubuklar yolda, uçarken sepet boş, inince belirginleşir, HD kapalı yedek), `tests/haptik.gd` (sahte arka uçla: aygıt yokken sessiz, sarmalayıcı sesi aynen çalıştırır, ambiyans sessiz, desen zamanlaması, hız sınırı, kuyruk tavanı, ayar kapalı, gerçek teslim akışında `serve` + `cash`, ayarın diske yazılıp okunması, arka plana gidince iptal, Android izni). Hepsi kasıtlı bozmalarla (süre, tavan, ayar, izin, açı, ölçek...) doğrulandı. Ekran görüntüsü senaryoları: `tools/ekran_senaryo.gd --senaryo patates_ucus | fritoze_koy` (`--adim N --say M`, `--eski 1` = eski çizim).

**Doğrulama:** tam test seti 46/46 (ayrıştırma + 36 mantık / ayar testi + 9 GPU görsel test) ve usta bot: doğal ilerleme 12 gün (`--tohum 7`) ile geç oyun 46-48. gün tam geliştirmeli, ikisinde de `IHLAL {}` ve betik hatası yok. **Elle deneme (Windows, `Oyna.cmd`):** oyunu aç, kesilmiş patatesi fritöze koy (çubuklar sepete uçar, yağ sıçrar); çuvaldan patates al (tahtaya dönerek iner). Titreşim yalnız telefonda / oyun kolunda hissedilir: kolu tak, oyunu aç, hatalı bir teslim yap (çift sert vuruş) ve Mola → Yardım → Ekran ayarları'ndan "Titreşim"i kapat / aç (açarken çift vuruş verir).

### Web (HTML5) sürümü (kullanıcı: "bunun web versiyonunu da yap, html oynanılabilir bir sayfaya gömdüreceğim, denemesi için")

Oyun artık tarayıcıda çalışır ve başka bir sayfaya `<iframe>` ile gömülür. **Oyun kodu, kurallar, ekonomi, kayıt biçimi ve sanat değişmedi**; yalnız tarayıcıya özgü üç küçük uyarlama ve bir derleme hattı eklendi. Ayrıntı ve komutlar: [PLATFORMLAR.md](PLATFORMLAR.md) → Web.

| Konu | Karar / sonuç |
| --- | --- |
| Çizim ve iş parçacığı | Proje zaten GL Compatibility kullanıyordu: WebGL 2 ile aynen çalışır (HD çizim dahil). Derleme **tek iş parçacıklı**: SharedArrayBuffer / COOP / COEP istemez, bu yüzden başka kökenli bir sayfanın iframe'ine özel sunucu ayarı olmadan gömülür |
| Çıktı | `exports/web` (+ `exports/babamin-donercisi-web.zip`, 14 MB): oyun, `embed-ornek.html`, `OKU-BENI.txt`, `web_sunucu.py`. Motor 38 MB (gzip ile ~10 MB), oyun verisi 5 MB |
| Açılış ekranı | Özel kabuk `web/kabuk.html`: Godot'un beyaz logo ekranı yerine oyunun renklerinde yükleme çubuğu, 6 dilde metin, WebGL 2 yoksa nedenini yazar, telefon dikeyken "yan çevir" önerisi |
| Telefon tarayıcısı | `OS.has_feature("mobile")` tarayıcıda hep false'tur, bu yüzden telefon tarayıcısı masaüstü gibi açılırdı. `scripts/web_ortam.gd` CSS `pointer: coarse` ile algılar → dokunmatik kip, büyük düğmeler, 30 FPS hedefi (masaüstü ve yerel mobil derlemede etkisiz) |
| Dil | Oyun ilk açılışta İngilizce açılıyordu. **Yalnız web'de:** kayıtlı seçim → `?dil=xx` adres parametresi (gömen sayfa seçer) → tarayıcı dili → İngilizce. Masaüstü davranışı aynı (testler ve görüntü referansları kayıtlı dile bağlı) |
| Kayıt | `user://` tarayıcıda IndexedDB'ye yazılır, adrese özeldir, sayfa yenilenince kalır (farklı kökenli iframe'de de denendi). Gizli sekme / site verisini engelleme kaydı kalıcı yapmaz |
| Ses ve titreşim | Ses ilk dokunuşta açılır (tarayıcı kuralı; `AudioContext` dokunuştan önce `suspended`, sonra `running`). Titreşim yalnız Vibration API olan tarayıcılarda (Android Chrome); iPhone Safari desteklemez |
| Şablonlar | Editörün şablon paketi 1,3 GB; web için iki küçük zip yeter. `tools/web_sablon_indir.py` yalnız onları HTTP Range ile çeker (~20 MB), Windows / macOS / Linux'ta doğru klasöre koyar |
| **Tek dosya** (kullanıcı: "direkt html olarak ver") | `exports/babamin-donercisi.html` (19 MB): motor + oyun verisi gzip + base64 ile HTML'in içine gömülür, `web/tek_dosya_yukleyici.js` Godot'un `fetch` ve `AudioWorklet.addModule` isteklerini gömülü veriden karşılar. Çift tıklamayla (`file://`), sunucuda ya da `<iframe>` ile açılır; sayfanın kendisi dışında ağ isteği yoktur. Üretici `tools/web_tek_dosya.py` (Godot'suz `--sina` kendi kendine sınaması var) |
| Düz http:// | **Açılmaz, bilerek:** Godot'un ses motoru güvenli bağlam ister (denendi: `audioWorklet` olmayan sayfada motor açılışta `TypeError` verip takılır). Godot'un denetimi korundu; kabuk nedenini 6 dilde yazar. HTTPS, localhost ve `file://` çalışır |
| Dışa aktarma klasörü | `exports/` içindeki PNG'leri Godot projeye ice aktarıyordu (`.import` dosyaları, önbellek kirliliği). `exports/.gdignore` eklendi (`.gitignore` yalnız onu izler) |

**Ölçüm** (`--olcum 300`, tam geliştirmeli dükkân + 3 müşteri, aynı sunucu CPU'su, yazılımsal GL): web release **16,9 ms** / kare, web debug 18,3 ms, yerel debug 11,0 ms; yani web ~1,5× yavaş. Gerçek GPU'lu masaüstünde 60 FPS beklenir; telefonda uygulama 30 FPS hedefine iner.

**Tek dosya doğrulaması:** gerçek Chromium'da `file://` (çift tıklama), `http://127.0.0.1`, başka kökenli `<iframe>`, `file://` içinde `<iframe>`, telefon emülasyonu (yatay + dikey); açılış ~2,8 sn (yerel disk); sayfa dışında ağ isteği yok; konsolda hata yok; dil seçimi sayfa yenilenince kaldı (`file://` ve iframe'de de IndexedDB çalışıyor). İki şey sınama sırasında bulunup düzeltildi: `file://` sayfalarında ses işleyicisi `blob:` adresiyle yüklenmiyor (`data:` adresine geçildi, `blob:` yedek) ve Godot'un açılıştaki ServiceWorker denetimi `file://`'da yakalanmamış hata veriyordu (yutuldu). Düz `http://` için motorun denetimini gevşetmeyi de denedim, ses motoru açılışta çöktüğü için geri aldım.

**Doğrulama:** tam test seti 47/47 (yeni `web_ortam` dahil; masaüstü davranışı değişmedi). `tools/web_dene.js` gerçek Chromium'da (yazılımsal WebGL 2) açılış, WebGL 2 + Compatibility, tek iş parçacığı, canvas'ın pencereyi doldurması, BAŞLA, konsolda hata yok (6/6; ZIP temiz klasöre açılıp kendi `web_sunucu.py`'si ile sunularak denendi). Ayrıca elle: Türkçe tarayıcı → Türkçe, `?dil=de` → Almanca; telefon emülasyonu (yatay: dokunmatik prolog; dikey: yan çevir önerisi); başka kökenli iframe + `allow="fullscreen"`; dil seçimi sayfa yenilenince kaldı (IndexedDB'de `records.json`). `tests/web_ortam.gd` yapılandırmayı kilitler (tek iş parçacıklı profil, GL Compatibility, kabuk yer tutucuları ve 6 dil, iframe izinleri; kasıtlı bozmalarla doğrulandı) ve tarayıcı yardımcılarının masaüstünde etkisiz olduğunu gösterir.

**Doğrulanmadı:** gerçek telefon, iPhone Safari (bellek sınırı), Firefox / Safari, gerçek GPU hızı, sesin kulakla duyulması, uzun oturum. Bunlar gömen sayfada ilk denemede görülmeli; sorun çıkarsa `?dil=` dışında hiçbir ayar gerekmediği için düzeltme oyun tarafında yapılır.

### Patates doğrama tahtası: daha geniş, düzenli, hiçbir geliştirmeyle üst üste binmeyen yerleşim (kullanıcı: "patates kesme tahtasını ve yerini daha düzgün yap, daha büyük olsun, biraz daha anlaşılabilir, geniş olsun ama diğer upgradeler geldiğinde vs üst üste binmesinler")

**Oyun kuralları, süreler, ekonomi, kayıt biçimi ve geliştirme ağacı değişmedi; yeni sanat dosyası yok** (çelik kap ve çiğ çubuk mevcut `tezgah` atlasından). Değişen: tahtanın dokunma alanı / boyu, iç yerleşimi ve onu kuşatan iki istasyonun (sos standı, kâğıt makinesi) yeri. Sorun şuydu: sağ-alt şerit (sos + kâğıt + tahta + kızarmış patates kutusu) piksel piksel doluydu; tahta 51 piksellik alana patates, satır ve çubuk yığınını sıkıştırıyordu ve **büyütmek için yer yoktu**. Her istasyonun alanı (`j_ST`) geliştirmelerden bağımsız **sabit** olduğundan (kilitli yer tutucular ve kâğıt yığını da hep kendi alanında çizilir), çözüm de sabit bir düzen: kimse tahtaya yaklaşamaz, hangi geliştirme gelirse gelsin.

| Alan (mantık piksel, 480×270) | Önce | Sonra |
| --- | --- | --- |
| Patates tahtası | x 336, **51** × 37 | x 326, **63** × 37 (HD'de 102 → 126 piksel) |
| Sos standı | x 288, **44** (şişe başına 14,7) | x 286, **38** (şişe başına 12,7; tıklama indisi aynı `w / 3` kuralı) |
| Kâğıt makinesi | x 308 | x 298 |
| Komşular arası boşluk | sos → tahta 4 px, tahta → kutu 4 px (büyütecek yer yoktu) | sos → tahta **2 px**, kâğıt → tahta 4 px, tahta → kutu **2 px**, fritöz → tahta 2 px, tahta alt kenarı 235 (tezgâh kenarı 236) |
| HD tahta çizimi | 102 piksellik tek sprite | iki uç 1:1, aradaki **düz** 1 piksellik sütun yatay uzatılır (`_kesme_tahtasi`); çizik / gölge uzamaz |
| Tahtanın içi | patates, satır ve çubuklar aynı küçük alanda; çubuklar sağda başıboş yığın (en çok 12); boş tahtada ne beklendiği belli değil | soldan sağa **üç bölge:** [patates + dilimler] [satır] [**çelik kap** + çiğ çubuklar (3 × 5'e kadar) + **sayaç**]; boş tahtada patatesin geleceği yerde **soluk iz** |

**Neden bu çözüm:** tahtayı 51'den 63'e çıkarmak için şeritte 12 piksel açmak gerekiyordu. Seçenekler: (a) tahtayı yukarı almak (fritözle çakışır), (b) kutuyu sağa itmek (tatlı rafı ve çöp kutusu sütunuyla çakışır), (c) bu çözüm: sos standını 6 piksel daraltıp (şişe sprite'ı 11 piksel; şişe başına ≥ 12 piksel bırakıldı) kâğıt makinesiyle birlikte sola almak, hazırlık tahtasıyla arası hâlâ 6 piksel (280 → 286). Daha cesur bir seçenek **uygulanmadı, kararını sana bırakıyorum:** sos standını (35 piksele sıkıştırılmış hâliyle) sol boşluğa (x 44-80) taşımak sütunu tamamen açar; tahta ~76-80 piksele çıkabilir. Bu, tezgâhın görsel düzenini değiştireceği için danışmadan yapmadım.

**Sabit noktalar (`systems/equipment/potato_system.gd`, `KESME_*`):** çizim, uçan patatesin iniş noktası (`f_inisNoktasi`), bıçak izlerinin yatay merkezi (`f_kesikX`) ve çubukların kalkış noktası (`f_cubukBaslangic` → `f_kapNoktasi`) **aynı sabitleri** kullanır; böylece tahta yeniden boyutlanırsa bunlar birbirinden kopmaz (uçan patates çalışmasında bulunan 11 piksellik iniş sapması tam böyle bir kopukluktu). `counter_design.f_drawCutBoard`'un eski (HD kapalı) yedeği değişmedi, tahta genişliğine kendiliğinden uyar; yalnız `f_kesikX` iki yolu ayırır.

**Boş tahta ipucu:** patates yokken tahtada patatesin geleceği yerde soluk bir patates izi çizilir (dil gerektirmez: "patates buraya"). Kanca adı `kesme_iz` (`HD_KAPALI=kesme_iz` ile tek başına kapanır; piksel ölçen `ucan_patates_visual` referansı izsiz almak için kapatır). Uçan patates yoldayken iz çizilmez.

**Testler (ikisi de kasıtlı bozmalarla doğrulandı).**

- `tests/tezgah_yerlesim.gd` (mantık; 23 istasyon): hiçbir iki istasyonun dokunma alanı üst üste binmez (tek bilinçli istisna: içecek makinesi + takılı ayran kazanı); hepsi oyun alanının içinde; tahta ≥ 60 × 36, fritözün altında, alt kenarı tezgâh kenarını aşmaz; sos / kâğıt / kutuyla arası ≥ 2 px; sos şişesi başına ≥ 12 px; **HD'de çizilen parçaların gerçek kutuları** (atlas ölçüleriyle: sos şişeleri, kâğıt makinesi ve yığını, kutu rafı, fritöz, ızgara) tahta sprite'ıyla kesişmez; iç yerleşim (patates, satır, çelik kap, çubuklar) tahtanın içinde ve birbirine binmez; tüm geliştirmeler açılınca da alanlar aynı. Bozma: tahta x=316 (sos + kâğıtla çakışır), sos standı 44, kâğıt x=308, tahta 51 px, tahta 4 px sağa (kutuya dayanır): **beşi de** yakalandı.
- `tests/patates_tahtasi_visual.gd` (GPU, **gerçek HD pikselleri**; oyun donuk, otomatik doğrayıcı / fritöz tahtayı değiştirmez): (1) tahta sprite'ı kutunun tamamını (126 piksel) kaplar; (2) **hiçbir geliştirme** (24 geliştirmenin her biri tek tek ve hepsi birden) tahtanın kutusuna tek piksel koymaz; (3) tahta (patates, dilim, çelik kap, sayaç, ilerleme çubuğu) kendi kutusunun dışına taşmaz; (4) dolu tahtada çelik kapta çubuklar çizilir; (5) aynı durum iki kez aynı pencere görüntüsünü verir. Bozma: genişletme çizilmezse (100 / 126), çelik kap kutunun dışına kayarsa (kutu dışında 166 × 48 fark), kutu rafı 6 piksel sola çizilirse (tahtanın içinde 36 piksel): **üçü de** yakalandı. Son sürümü 12 ardışık koşuda aynı ölçümleri verdi.
- Ölçüm penceresi **bilerek dardır** (HD x 560-960, y 300-540): döner (`shaders/sis.gdshader` motorun `TIME`'ını parıltı / titreme için kullanır) ve pencerenin dışındaki sokak sahnesi oyun durmuşken de kareler arasında değişir (aynı durumdaki iki karede bile ~170 bin piksel; döner tabanı y ≥ 315'e iner). Bu, testin ilk sürümünde **kendiliğinden** ve ara sıra bir "tahta dışına taştı" yanlış alarmı verdi; kaynağı bulunup pencere daraltıldı ve ölçümün kararlı olduğu ayrıca (`tekrar_fark == 0`) test edildi. Girdi de kapatıldı (xvfb'de pencere açılırken gelen ilk fare hareketi imleci oynatabilir).
- `tests/ucan_patates_visual.gd`: boş tahta izi için `kesme_iz` kancası kapatıldı ve sınır ölçümü yalnız ≥ 5 piksellik sütun / satırları sayacak biçimde sağlamlaştırıldı (tek tük toz pikselleri sınırı genişletiyordu).
- `tests/hepsi.sh`: ikisi de listeye eklendi; `module_snapshot` referansında **yalnız 5 sahnenin piksel özeti** bilinçle güncellendi (`new-game-intro`, `packed-wrap`, `prepared-order`, `title`, `upgraded-shop`; hepsi tezgâhı çizer; oyun durumu ve kayıt referansı aynı kaldı).

**Ekran görüntüleri:** `tools/ekran_senaryo.gd --senaryo patates_tahta [--durum bos|patates|kesim|dolu] [--seviye N]` (oyun donuk; `--seviye` verilmezse tüm geliştirmeler tam). Önce / sonra karşılaştırması seviye 0 ve tüm geliştirmelerle, boş / patatesli / kesim sırasında / 14 çiğ çubuklu durumlarda ve eski (HD kapalı) çizimle denendi: sos şişeleri, kâğıt makinesi ve kutu rafı tahtaya değmiyor, çelik kap ve sayaç tahtanın içinde.

**Doğrulama:** tam test seti 49/49 (ayrıştırma + 38 mantık / ayar testi + 10 GPU görsel test; yeni: `tezgah_yerlesim`, `patates_tahtasi_visual`) ve usta bot: doğal ilerleme 12 gün (`--tohum 7`) ile geç oyun 46-48. gün tam geliştirmeli Demirkent (`--tam --sehir 8 --ilk 46 --gun 3`), ikisinde de `IHLAL {}` ve betik hatası yok. **Elle deneme:** oyunu aç (`Oyna.cmd`), çuvaldan patates al (tahtanın solunda, soluk izin üstüne iner), kes (bıçak izleri patatesin üstünde, çubuklar sağdaki çelik kaba düşer, sayaç artar), fritöze koy (çubuklar çelik kaptan uçar). Sos standından sos seç: şişeler daha dar ama tıklama alanı aynı üç eşit parça.

**Doğrulanmadı:** gerçek telefon ekranında yeni boyun dokunma hissi (tahta ve sos şişeleri küçük ekranda daha büyük ya da daha küçük mü hissedilir); 20:9 telefon ve 4:3 tablet pencerelerinde yerleşim (dönüşüm oranı değişir, alanlar aynı oranda ölçeklenir, ayrıca görülmedi); sos şişesi başına 12,67 pikselin parmakla rahat basılıp basılmadığı (önce 14,67'ydi). Sorun çıkarsa sos standını sol boşluğa taşımak (yukarıdaki cesur seçenek) tek yer değişikliğidir.

### Patates kesme efekti: bütün patates havada asılı kalıp doğranır, dilimler havaya uçar (kullanıcı: "patatesi keserken patates havaya mı uçsun, böyle güzel kesilme efekti ve animasyonu vs olsa, göze güzel gelen" + "bütün patateste animasyon var mıydı, havaya uçsun, havada keselim")

**Salt görsel katman:** oyun kuralları, süreler (`cutTime` 3,2 → 0,7 sn), verim (`cutYield` 26 → 62 porsiyon), ekonomi, **rastgele sayı akışı** ve kayıt biçimi aynı; yeni sanat dosyası yok (mevcut `patates_dilim`, `kesme_kap`, `satir` parçaları). Efekt durumu `G`'de değil `potato_system`'in kendi alanlarında (`kd_*`) durur: gün içi kayda girmez, `module_snapshot` durum referansı dokunulmadan kaldı, hiçbir yerde oyunun rastgele üreticisi çağrılmaz (sabit desenler).

| An | Önce | Sonra |
| --- | --- | --- |
| **Bütün patates** | Çuvaldan tahtaya **uçuş** ve iniş ezilmesi vardı (uçan patates işi); doğranırken patates tahtada **yerinde duruyordu**, yalnız kısalıyordu | İlk bıçak vuruşu patatesi **havaya fırlatır** (~9 px); vuruşlar sürdükçe her vuruş küçük bir tekmedir ve patates **havada asılı kalıp** (6-9 px) hafifçe sallanır (vuruş yönüne göre eğilir), **altında gölge** kalır, bıçak ve bıçak izleri patatesin yüksekliğinde iner (yani gerçekten *havada* doğranır). Vuruşlar bitince (0,2 sn) iner ve ezilir |
| Bıçak vuruşu | Bıçak, gerçek vuruştan bağımsız sabit 0,2 sn'lik ayrı bir tempoda iniyordu (ses 0,17 sn'de bir, görüntü 0,2 sn'de bir: kayıyordu) | Bıçak **gerçek vuruşla aynı karede** iner (ses + bıçak + kırıntı + ezilme birlikte); patates vuruşta alt kenarı sabit kalıp ezilir (%14), yarım piksel yana sarsılır, toparlanır (0,2 sn) |
| Yeni dilim | Dilim, `floor(prog × 7)` artınca bir anda belirirdi | Dilim kesik yüzden **zıplar** (8-11 piksel yay, 0,24 sn, takla atarak), sıradaki yerine iner; havadayken yerinde çizilmez, hedef canlıdır (patates kısaldıkça kesik yüz kayar, dilim yine tam yerine oturur) |
| Patates bitince | Sayaç bir anda tam değere sıçrardı; çiğ çubuklar kapta aniden belirirdi | Yedi dilim kesik yüzün yanından **havaya fırlar** (13-18 piksel yay, 0,34 sn, 35 ms arayla, dönerek, iz bırakarak), bıçağın üstünden aşıp **çelik kaba yağar**; her iniş kabı sallar, parıltı çıkarır, **sayaç porsiyon porsiyon yukarı sayar** (0 → 40 gibi, her dilim ~ 1/7'sini ekler) |
| Kalkış | Tozlu 8 parçacık kabın yanında | Aynı parçacıklar + dilimlerin kalktığı yerde parıltı ve nişasta tozu |

**Havada doğrama (bütün patates).** Fizik yalnız görseldir: her vuruş `kd_pv = max(kd_pv, KD_KALDIR × (1 − yükseklik / KD_TAVAN))` (tekme yükseldikçe zayıflar: simülasyonda ilk fırlatma tepesi ~8,9 px, vuruş ritminde (0,17 sn) ~6-9 px'de asılı kalır), yerçekimi `KD_YER` = 520 px/sn², tavan 14 px; eğim yay + sönüm (`KD_SALLA`). Dokunma alanı (tahta dikdörtgeni), ilerleme ve süre **aynı**: kesim hâlâ fare tahtanın üstündeyken zamanla ilerler, patatesin havada olması bir şeyi değiştirmez. Bıçağın üst sınırı `y − 4`'te kesilir: yoksa havadaki patatesi izleyen bıçak fritözün sayaç ekranını (tahtanın 6-14 px üstü) kapatıyordu (ilk denemede görüldü, düzeltildi). Havadaki patatesin altındaki gölge yükseldikçe küçülür ve silikleşir; inerken `kd_inis` ezilmesi; eğik çizim için `texture_hd_donuk` (tam dururken ve dinlenmede eski `hd_ciz` yolu: **dinlenme görüntüsü birebir aynı**).

**Nasıl çalışır.** Üç olay `potato_system`'e bağlandı (`f_slashAt` → `f_kesimVurus`, tamamlanma → `f_kesimTamam(verim)`, her kare → `f_kesimEfektGuncelle(dt)`; `game_loop` oyun karesinde çağırır, yeni gün `f_kesimEfektTemizle`). Saf yardımcılar: `f_kesimEzilme` (0 → 1 → 0), `f_bicakFazi`, `f_dilimKonum` (yay + dönüş; zıplayan dilimde hedef canlı), `f_dilimHavada`, `f_sayacPorsiyon(raw)` (= `raw − yoldaki porsiyon`; çizimin sayacı ve çelik kaptaki çubuk sayısı bunu kullanır), `f_kapSallanma`; patates durumu `kd_py` / `kd_pv` / `kd_pa` / `kd_pw` / `kd_inis`. Güvenlikler: yükleme / yeni patateste **zıplama yok** (`kd_n = -1` ilk görüşte senkronlar); havadaki dilim tavanı 28 (güncelleme durup art arda bitse birikmez, atılan dilimin payı sayaçtan düşülür); yoldaki dilim kalmayınca sayaç tam (kayan nokta artığı yok); **dükkân ekranı** sahte durumla çizdiği için efekt yalnız oyunun kendi tahtasında (`is_same(state, j_G.cut)`).

**Çizim.** HD (`counter_design_hd.f_drawCutBoard`): `patates_dilim` sprite'ı `texture_hd_donuk` ile döner, yay üzerinde iri (kameraya yakın) başlar, kaba inerken küçülüp solar, iki silik iz bırakır; yarım piksele yuvarlanır. Eski (HD kapalı) çizim de aynı efekti piksel dilimlerle gösterir (`counter_design.f_drawCutBoard`; hedef çelik kap yerine tahtanın sağı, yedek olduğu için sade). **Kanca adı `kesme_efekt`** (`HD_KAPALI=kesme_efekt` çizimi, parıltı parçacıklarını ve bıçağın vuruşa bağlanmasını tek başına kapatır; eski sabit tempo geri gelir).

**Testler** (ikisi de kasıtlı bozmalarla doğrulandı).

- `tests/kesme_efekt.gd` (mantık): **saflık** (aynı betikli kesim oturumu efektli ve efektsiz oynanınca `G` durumu birebir aynı, kesim boyunca rastgele sayı akışı aynı, raw aynı); vuruş / ezilme eğrileri; **bütün patates** (ilk vuruş fırlatır, vuruşlar sürerken hiç tahtaya inmez ve 6-9 px'de asılı kalır, tavanı aşmaz, vuruşlar bitince iner, ezilir ve eğim dahil tamamen durur, patates yokken vuruş bir şey kaldırmaz, bitince havadaki patates gider ve kalan kısım havadaki yüksekliğinden kalkar); dilim zıplaması (yükleme ve yeni patateste yok, 14 karede hâlâ havada, 15'te inmiş, yere tam oturur, dik iner, yay yüksekliği); tamamlanma (7 dilim, `raw` tam `cutYield` kadar, sayaç monoton ve ara değerli, hepsi inince tam); yeni gün temizliği; tavan ve takılı kalmama; 4. kademe otomatik doğrayıcıda sınırlı kalma. Bozma: kancada rastgele sayı tüketmek, efektin `raw`'ı değiştirmesi, zıplama süresini yarıya indirmek, tavanı kaldırmak, sayacı sona sıçratmak, yükleme senkronunu kaldırmak, **tekmeyi kaldırmak, yerçekimini 5 katına çıkarmak, eğimin tam durmasını kaldırmak, bitişte havadaki patatesi sıfırlamamak**: **onu da** yakalandı. *Bulunan test zaafı:* rastgele sayı akışını oturum sonunda karşılaştırmak bozmayı gizliyordu (oyun akışı ~50 kare sonra kendiliğinden yeniden eşitliyor); artık kesim biter bitmez karşılaştırılır.
- `tests/kesme_efekt_visual.gd` (GPU, **gerçek pikseller**, HD ve eski çizimde ayrı ayrı; 53 kontrol): dinlenme karesi efektle / efektsiz aynı; ezilme dinlenmeden farklı ve tahtanın kutusunda; **havadaki patates**: dinlenme konumunun üstünde de çizilir, dinlenmedeki **alt kısmı boşalır** (yani gerçekten yukarı çıkmış, yalnız eğilmemiş), altında gölge var, bıçak havadaki patatesin yüksekliğinde iner, inip durunca kare dinlenmeye birebir döner; zıplayan dilim **havadaki konumunda çizilir** ve **tahtadaki yeri boş kalır**; yere inince ve bitince kare dinlenme karesine **birebir** döner (tek piksel artık yok: dilim, sayaç, kap); havaya fırlayan dilimler konumlarında çizilir ve tahtanın üst yarısına kadar yükselir; kanca kapalıyken aktif efekt durumu bile görünmez; aynı durum aynı görüntü. Bozma: yoldaki dilimi yerinde de çizmek, sayacı kaydırmak, kancayı yok saymak, ezilmeyi çizmemek, havadaki dilimi çizmemek, eski çizimde dilimi çizmemek, **patatesi yükseltmeden çizmek, gölgeyi çizmemek, bıçağı patatesle birlikte yükseltmemek, eğimi sıfırlamamak**: **onu da** yakalandı (ikisi ilk sürümde kaçıyordu: havadaki dilimi hiç çizmemek ve patatesi yükseltmeden çizmek; "havadaki konumda çizilir" ve "alt kısmı boşalır" kontrolleri bu yüzden eklendi).
- `tests/hepsi.sh` ve `module_snapshot`: iki test listeye eklendi; piksel referansı **değişmedi** (efekt dinlenme görüntüsüne dokunmaz).

**Ekran görüntüsü / video karesi:** `tools/ekran_senaryo.gd --senaryo kesme_efekt [--seviye N] [--adim N] [--say N] [--fare 1]` (varsayılan: basılı fareyi taklit eder, imleç ve ipucu görüntüyü kapatmaz; `--fare 1` gerçek fare yolu; `--eski 1` eski çizim). 2. kademede 0,5 sn'lik bir bitişin kare kare dökümü incelendi (vuruş, zıplama, kalkış, uçuş, iniş, sayaç sayımı); 4. kademede (otomatik doğrayıcı + otomatik fritöz) efekt okunaklı kalıyor.

**Doğrulama:** tam test seti 51/51 (ayrıştırma + 39 mantık / ayar testi + 11 GPU görsel test; yeni: `kesme_efekt`, `kesme_efekt_visual`) ve usta bot: doğal ilerleme 12 gün (`--tohum 7`) ile geç oyun 46-48. gün tam geliştirmeli Demirkent (`--tam --sehir 8 --ilk 46 --gun 3`), ikisinde de `IHLAL {}` ve betik hatası yok; `module_snapshot` piksel referansı **değişmedi** (efekt dinlenme görüntüsüne dokunmaz). **Elle deneme:** oyunu aç (`Oyna.cmd`), çuvaldan patates al, tahtada basılı tutarak kes: bıçak sesle aynı anda iner, patates ezilir, dilimler zıplayıp sıraya iner; patates bitince dilimler havaya fırlayıp çelik kaba yağar, sayaç yukarı sayar. Fritöze koy: çubuklar kaptan fritöze uçar (önceki iş, değişmedi).

**Doğrulanmadı:** gerçek telefon / dokunmatik ekranda hissi (hızlı art arda vuruşta dilimler üst üste biner; 0,7 sn'lik 4. kademede yoğun ama okunaklı); **ses eşlemesi yok** (iniş için yeni ses eklenmedi: mevcut `potato` / `drop` sesleri aynen), istenirse iniş başına yumuşak bir "tık" eklenebilir (haptik tablosuna da işlenmeli); uzun oturumda performans (efekt yalnız bir avuç sprite çizer, ölçülmedi).

### Genel animasyon / görünüm taraması: panel ve mola geçişleri ile reddedilen işlem geri bildirimi (kullanıcı: "genel olarak animasyon ve görüntüde eksik olan şeyleri bul ve düzelt, daha iyi animasyon ve göze güzel görünme yap")

**Tarama.** Oyunun ekranları, istasyonları ve geçişleri tek tek gözden geçirildi; ayrıca bir **geçiş sınayıcı** yazıldı (gerçek oyunu GPU'da sürer, bir arayüz durumu değişince **değişimin ne kadarının ilk karede göründüğünü** ölçer: %100 = sert kesme, %0 = tam yumuşak). Oyun zaten yoğun animasyonlu (para uçuşu, müşteri nefesi / göz kırpma, fritöz kabarcıkları, gün sonu / gazete / kepenk sahneleri, uçan patates, kesme efekti...); **gerçek eksik** iki yerde bulundu:

1. **Mola menüsü ve bütün paneller sert kesmeyle açılıp kapanıyordu** (SES, REKOR, BAŞARIM, şubeler, kişiselleştirme, borç ödeme; değişimin %94-100'ü ilk karede görünüyordu).
2. **Oyunun reddettiği işlemlerde** (tezgâh dolu, lavaş yok, et yetmiyor, fritöz kapalı...) yalnız `bad` sesi + alttaki yazı vardı; **nerede ve neden reddedildiği** gözden kaçıyordu (koddaki ~100 `bad` çağrısının 67'si yazıyla birlikte).

Bilerek dokunulmayanlar: eldeki / sürüklenen ürünün imleci rijit izlemesi (yumuşatmak ürünün elde nerede olduğunu bulanıklaştırır ve kontrol hissini bozar, hızlı oyunda risk), depo çekmecesi (zaten kısmen animasyonlu), gün sonu (zaten kademeli ve yumuşak), global vinyet / ışık (görsel dil kararı bekliyor: "görsel dile dokunma şimdilik").

**Salt görsel katman:** oyun kuralları, süreler, ekonomi, **rastgele sayı akışı**, kayıt biçimi ve **girdi** (düğme / tıklama dikdörtgenleri, hedefler) aynı; yeni sanat dosyası yok. Durum `G`'de değil iki modülün kendi alanlarında durur (kayda girmez). Her ikisinin de **kanca adı** var (`HD_KAPALI=panel_gecis,ret_fx` eski davranışı geri getirir) ve **dinlenme görüntüsü eskiyle birebir aynı** (testle kilitli).

| Geçiş | İlk karede görünen değişim: açılış (Önce → Sonra) | Kapanış (Önce → Sonra) |
| --- | --- | --- |
| Mola menüsü | %96 → **%12** | %95 → %25 |
| Mola → SES paneli | %100 → **%3** | %98 → %36 |
| Mola → REKOR paneli | %100 → **%0** | %99 → %67 |
| Mola → BAŞARIM paneli | %100 → **%2** | %98 → %66 |
| Dükkân → ŞUBELER | %100 → **%22** | %94 → %18 |
| Dükkân → KİŞİSELLEŞTİR | %99 → **%0** | %99 → %10 |
| Dükkân → BORÇ ÖDE | %98 → **%0** | %98 → %15 |
| Dükkân → REKORLAR | %99 → **%1** | %99 → %22 |

(Ölçüm `+4. karede` açılışın ~%70'ini, `+8. karede` ~%92'sini gösterir: panel 0,2 sn'de yerine oturur.)

**1. Panel / mola geçişleri — `rendering/ui/modal_fx.gd`.** (a) **Karartma** (panelin arkasındaki koyulaştırma): her panel kendi `f_fr(0, 0, W, H)` satırını çiziyordu (mola 0,62; ses / şube / başarım 0,84; rekor / defter 0,82; kişiselleştirme 0,8; başlık tabanı 0,52); hepsi artık `modal_fx.f_dim(alfa, renk)` üzerinden çizilir. Görünen opaklık hedefe **sabit sürede yumuşak** varır (açılış 0,16 sn, sönme 0,12 sn, ease-out); **paneller arası geçişte eski değerden yenisine** gider (mola 0,62 → SES 0,84: arada parlak kare **yok**, test: asla 0,62'nin altına düşmez); kapanışta `f_son()` karartmayı soldurur. Sahne değişince (mola ↔ oyun hariç) karartma sıfırlanır ve ilk çizim anlık oturur (başlık ekranı açılırken fade yapmaz). (b) **Panel gövdesi** (`f_basla` ... `f_bitir`): açılışta **ustten 14 px süzülüp** (ease-out-back: hafif asma, ≤2 px) ve **beliriverir** (0,15 → 1 opaklık, 0,12 sn). Yalnız **öteleme** kullanılır (HD parçalar, yazı, düğmeler tek parça kayar; ölçek yok → HD / eski çizim karışması yok), kayma **tam sayı px**; yalnız **çizim** kayar: tıklama / hedef dikdörtgenleri değişmez, yani girdi hemen son konumundadır (test: `izle` listesi geçiş sırasında dinlenmeyle birebir). Belirme, `GpuCanvas.grup_basla(a)` / `grup_bitir()` ile paneli kendi çizim öğelerine koyup **öğenin modulate'ini** düşürür (panel içindeki kodlar `globalAlpha`'yı sık sık 1'e geri yazdığı için onunla yapılamıyordu); opaklık 1 iken hiçbir şey yapılmaz (çizim birebir aynı), sonraki karenin `begin_frame`'i modulate'i sıfırlar. Panel kimliği değişince (mola → ses) ya da panel ≥2 kare çizilmeyip yeniden açılınca giriş baştan başlar; aynı karede iki kez çizilen panel (başlıkta `f_drawTitle` + `f_drawTitleBasarim`) tek karelik ilerler. **Bağlantılar:** gerçek mola menüsü `platform_game.f_drawPause`'dur (`interface_draw.f_drawPause` taban sürümdür, ikisi de bağlandı), panel işlevleri `settings_draw` / `branch_draw` / `achievement_draw` / `tarif_draw`, başlık tabanı `title_draw.f_drawTitle`, kare başı / sonu `core/game_loop.f_frame`. **Bilinen sınır:** panelin KENDİSİ kapanırken hâlâ anında kaybolur (karartma ve alttaki panel yumuşak; kapanış tablodaki %60'lar bundan): kapanan panelin hayalini soldurmak için panelin son karesini saklamak gerekirdi, bu da çizim öğesi sırasına dokunur (risk / kazanç dengesi kötü). Çıkış hızlı olmalı: kabul edildi.

**2. Reddedilen işlem geri bildirimi — `rendering/ui/ret_fx.gd`.** Oyun işlemi reddederken (`bad` sesi + `f_say(...)` uyarı yazısı) artık (a) işlem noktasının **11 px üstünde kırmızı ✕ belirir** (mevcut HD `carpi` simgesi + koyu kontur; yatay sallanıp 6 px yükselerek 0,55 sn'de solar), (b) alttaki **uyarı yazısı iki yana sallanır** (0,32 sn, ±3 px, "hayır" hareketi). Tetik, **`bad` sesi ile `f_say`'in aynı karede çağrılması** (iki sırayla da; işlemi reddeden 67 satır böyle yazılmış) ve yalnız oyun sahnesinde: **ferman cezası, kedi, lider gibi OLAY cezaları `f_say` çağırmadığı için tetiklemez** (imlecin altında anlamsız ✕ çıkmasın). Yazı göstermeyen 6 ret satırı (`assembly_system` ×3, `drink_system`, `paper_system`, `stock_system`) `game.ret_fx.f_ret()` ile yalnız ✕ çıkarır. Konum `j_IN` (fare / dokunma; kol / klavyede `stations.select()` imleci seçili istasyona taşıdığı için de doğru), ekrana kırpılır. **Tekrar sınırı:** sallanma sürerken (0,25 sn) yeni tetik yok sayılır (basılı tutulan / peş peşe reddedilen işlem ✕'i yerinde dondurmaz). Ses AYNEN çalışır (sarmalayıcı eski sesi çağırır, dönüş değeri korunur; haptik sarmalayıcısıyla aynı kalıp).

**Testler (4 yeni; tam set 55 → hepsi geçti):**
- `tests/modal_fx.gd` (mantık, 50 kontrol): **saflık** (aynı betikli mola / panel oturumu geçişli ve geçişsiz oynanınca `G` ve rastgele sayı birebir aynı; her oturum yepyeni oyunla: trafik / sokak sayaçları önceki koşudan artık taşımaz) ve modül çağrıları rastgele sayı çekmez; mola karartması 0'dan artar, ilk kare hedefin yarısından az, `DIM_ACIL` içinde **tam 0,62**; mola ↔ ses karartması **asla 0,62'nin altına düşmez**; kapanış monoton söner ve **tam 0**; başlık tabanı ilk karede anlık, panel açılınca 0,52 → 0,84; sahne değişimi (mola → başlık anlık; giriş / gün sonu karartma sızdırmaz); panel girişi ilk karede -14 px, tam sayı adım, asma ≤2 px, tam 0'a oturur, `save` / `restore` dengeli; `izle` dikdörtgenleri geçişte dinlenmeyle aynı; kanca (`kapali_zorla` ve `HD_KAPALI=panel_gecis`); tick yokken her şey anlık; iç içe `f_basla`; aynı panelin ara panelsiz kapanıp açılması; **dinlenme pikselleri** kanca kapalıyla birebir.
- `tests/modal_fx_visual.gd` (GPU, **gerçek pikseller**, 32 kontrol): 9 panelin (mola, ses, rekor, başarım, başlık+başarım, şube, kişiselleştirme, borç, defter) **dinlenme karesi kanca kapalı (eski sert kesme) kareyle birebir** (karartma + HD parçalar + yazı + düğmeler); panel girişi pikselleri dinlenmeye azalan farkla yaklaşır ve **gerçekten solukken başlar** (parlaklık testi); asma evresinde panel dinlenme karesinin **2 HD piksel aşağı kaymışı ile aynı** (HD parçalar tek parça kayar); geçiş karesinden sonra iz yok; karartma artarken sahne parlaklığı tek yönlü azalır; **`GpuCanvas.grup_basla` ilkeli**: grup içi %30, grup dışı tam, **sonraki karede aynı çizim öğesine sızmaz**.
- `tests/ret_fx.gd` (mantık, 35 kontrol): `bad` + `f_say` iki sırayla tetikler, ✕ imlecin 11 px üstünde ve ekrana sığar (köşelerde); yalnız `bad`, yalnız `f_say`, farklı karelerdeki ikisi, mola sahnesi **tetiklemez**; **gerçek akışlar** ("Önce lavaş al", "Tezgâh dolu", doluyor olan musluğa tekrar basmak = yazısız ret → yalnız ✕); başarılı eylem tetiklemez; **ferman ihlali tetiklemez**; ömür, tekrar sınırı; **saflık** (G, rastgele sayı ve ses çağrıları aynı; tetik ve çizim rastgele sayı çekmez); kanca; sarmalayıcı eski sesi aynen çalıştırır; ✕ CPU tuvalinde çizilir, ömrü bitince kare tetiklenmemişle **birebir** aynı.
- `tests/ret_fx_visual.gd` (GPU, HD ve eski çizimde ayrı ayrı; 35 kontrol): ✕ küçük bir kutuda, imlecin üstünde, **kırmızı**, yükselir, soluklaşır, yatay sallanır, farkı yalnız kendi kutusunda; ömrü bitince iz yok; **toast desen kadar yana kayar (HD'de tam 2 × dx piksel, boyut aynı)**, yalnız toast kutusu değişir, toast kayarken ✕ **kaymaz**; kanca ikisini de kapatır; aynı durum aynı görüntü.

**Bozma denemeleri (yalıtılmış kopyalarda, 26 bozma; hepsi yakalandı):** karartmayı anlık yapmak, dinlenme değerini 0,97 yapmak, `restore`'u kaldırmak, **modulate sıfırlamayı kaldırmak, kaymayı ters yönlü yapmak**, sönmeyi kaldırmak, başlık tabanını eski satırlara döndürmek, **sahne değişiminde anlık oturmayı kaldırmak, ara panelsiz yeniden açılışı yok saymak**, belirmeyi kaldırmak, karartmayı ilerleyen değerle çizmemek, çift çizimde ilerlemeyi iki saymak; `bad` yerine her şeyde tetiklemek, `f_say` bağını kaldırmak, **✕ konumunu imleç hizasına almak**, ✕'i çizmemek, tekrar sınırını kaldırmak, kancayı yok saymak, sarmalayıcının eski sesi çağırmamasını, kırpmayı kaldırmak, tick'i bağlamamak, yazısız ret satırını silmek, **tetikte rastgele sayı çekmek**, toast kaymasını geri almamak, ✕'in rengini bozmak, ✕ çizim satırını silmek: hepsi ilgili testte kaldı. *Bulunan test zaafları (üçü ilk sürümde kaçıyordu, düzeltildi):* (1) **modulate sıfırlamayı kaldırmak** geçti: panelden sonra aynı çizim öğesini kullanan bir şey yoktu → `GpuCanvas.grup_basla` için doğrudan ilkel testi eklendi (ikinci karede aynı öğe yeniden kullanılır); (2) **ara panelsiz yeniden açılışı yok saymak** geçti: mola menüsü araya hep başka bir panel koyduğundan kare boşluğu kontrolü hiç devreye girmiyordu → modüle doğrudan ayrı test; (3) **✕'in imleç üstü ofsetini 0 yapmak** geçti: test sabiti kendisinden okuyordu (totoloji) → bağımsız 11 px beklenen değer; ayrıca bir test başarısızken `dx[-1]` ile çöküyordu (çıkış kodu 0 kalıyordu) → korumalı. Eşdeğer bozma: `f_son`'daki "yalnız oyun / dükkân sahnesinde sön" koruması `f_tick`'in sahne değişiminde zaten yaptığı sıfırlamayla aynı sonucu veriyordu → koddan silindi.

**Elle denemek için:** oyunda `Esc` / mola düğmesi: ekran ışığı kısılırken menü yukarıdan süzülüp belirir; "SES AYARLARI" / "REKOR" / "BAŞARIM": panel değişirken ekran parlamaz, yeni panel yumuşakça gelir; dükkânda ŞUBELER / KİŞİSELLEŞTİR / BORÇ ÖDE / REKORLAR aynı şekilde; devam edince ışık yumuşakça açılır. Tezgâhı doluyken lavaş almaya ya da lavaşsız et eklemeye çalış: imlecin üstünde kırmızı ✕ çıkar, alttaki yazı iki yana sallanır.

**Doğrulama:** tam test seti 55/55 (ayrıştırma + 41 mantık / ayar testi + 13 GPU görsel test; yeni: `modal_fx`, `modal_fx_visual`, `ret_fx`, `ret_fx_visual`). İlk koşuda 54/55'ti: `module_snapshot` üç durumda (`prepared-order`, `packed-wrap`, `upgraded-shop`) piksel farkı verdi, çünkü betikli akışlar fazla malzeme ekleyerek reddedilen işlem üretiyor ve ✕ / toast kayması reddin hemen ardından çekilen karelerde görünüyor (beklenen, istenen görsel). Neden `ret_fx` olduğu **ölçüldü**: `HD_KAPALI=ret_fx` ile 6/6 birebir, `panel_gecis` o karelere hiç dokunmuyor. Referans 0.5.4 modül eşdeğerliğini ölçtüğü için test `ret_fx`'i kapalı alır (`tests/module_snapshot.gd`), **referans dosyası değişmedi**; ✕ / toast kendi testlerinde. Usta bot: doğal ilerleme 12 gün (`--tohum 7`) ve geç oyun 46-48. gün tam geliştirmeli Demirkent (`--tam --sehir 8 --ilk 46 --gun 3`), ikisinde de `IHLAL {}` ve betik hatası yok. **Tarayıcıda (tek dosyalık HTML, gerçek Chromium / WebGL 2):** açılış denemesi 8/8; Playwright videosundan: mola açılırken karartma ve panel kare kare belirir, SES / REKOR panelleri düşerek gelir, REKOR kapanıp mola geri gelirken panel yumuşakça belirir, devam edince ekran ışığı yumuşakça açılır, konsol hatası yok (GL Compatibility'de `canvas_item_set_modulate` ile panel belirmesi de çalışıyor).

**Ekran görüntüsü / video karesi:** `tools/ekran_senaryo.gd --senaryo panel_gecis --panel mola|ses|rekor|basarim|sube|kisisel|borc [--say N] [--adim N]` (panel açılış geçişi kare kare) ve `--senaryo ret [--x N --y N --say N]` (reddedilen işlem); eski hal için `HD_KAPALI=panel_gecis` / `HD_KAPALI=ret_fx` ile aynı komut. Önce / sonra kare dizileri (yan yana GIF + kontak şeridi) bu iki kancayla çekildi.

**Doğrulanmadı:** gerçek telefon / dokunmatik ekranda hissi (parmak ✕'in üstünü kapatmasın diye 11 px yukarıda çıkıyor; küçük ekranda ✕ ufak kalabilir: mevcut HD `carpi` simgesi büyütülmedi); **kol / klavye kipinde ✕ konumu** (kodla doğrulandı: `stations.select()` imleci seçili istasyonun merkezine taşıyor ve ✕ `j_IN`'den okunuyor; oyunda kolla denenmedi); süzülme sırasında kol ile gezinirken odak halkası (kol kipinde imleç / vurgu düğmenin kendisi olduğundan düğmeyle birlikte kayar, ama yalnız gözle değil bu ortamda ölçülmedi); **panelin kendisinin kapanışı hâlâ anlık** (yukarıda).

### Tempo güncel kodla yeniden ölçüldü (kullanıcı: "tempoyu güncel kodla yeniden ölç")

`tests/tempo.gd` yeniden koşturuldu (`--gun 200 --hirsiz`) ve yeni bir `--gunluk` seçeneği eklendi (elle kazanç / şube geliri / kasa gün gün, şube performans çarpanı eğrisi). Sonuç: tempo 8. tur ölçümüyle **±1 gün aynı** (borç bitişi en ucuz alımda 99 / 87 / 78, şubeye biriktirirken 86 / 80 / 72. gün); asıl yeni bulgu gelirin yapısı: elle kazanç 30. günden sonra ~$10 bin/gün'de tavan yapıyor, şube geliri 50. günde %64, 60. günde %90, 80. günden sonra %99 pay alıyor; şube çarpanı gelenlerin %35'ine yetişince doyuyor. Ayrıntı ve tablo: [ECONOMY.md](ECONOMY.md) "12. tur: tempo güncel kodla yeniden ölçüldü". Oyun kodu değişmedi (yalnız ölçüm aracı ve belge).

## On üçüncü tur (2026-11-21): mekanik ve hikâye derinliği

Kullanıcı: "önerdiğin şeyleri uygula" — önceki turdaki dürüst eleştirinin dört maddesi: **icra gerçek bir mekanik olsun**, **geç oyunda beceri geri gelsin ve para sinki olsun**, **her şehrin metnindeki vaat bir kural olsun**, **hikâye yayılsın ve epilog Demirkent seçimlerine bağlansın**. Ayarlanabilir her sabit tek yerde, tempo modeli (`tests/tempo.gd`) ile ölçüldü; cezalar yumuşatılmadı.

### İcra (1/4): birikir, sabah memur gelir, kasada yoksa ihtar → kepenk mühürü

Eskiden borç taksiti (kazancın %18'i) her gün kasadan otomatik kesiliyordu: borç hiçbir zaman "tehdit" değildi. Şimdi oran **aynı**, zamanlama değişti:

- **Taksit birikir** (6. günden itibaren, `G.icra.birikim`); **her 7 günde bir sabah** (ilk: 13. günün sabahı) icra memuru kapıda bekler ve birikeni **kasadan** alır. Memur, dükkân çubuğundaki "GÜN N" düğmesine basınca gelir (gece olayından / hırsızdan **önce**): gün sonunun kazancı o akşam harcandıysa kasa boştur.
- **Kasa yeter** → HESAP TAMAM, ihtar silinir. **Yetmez** → kasadaki kadar alınır, kalan + **%50** gecikme zammı birikmeye devam eder (borç tutarını aşmaz); **1. kusur İHTAR**, **ardışık 2. kusur KEPENK MÜHÜRÜ**: **2 / 3 / 4** gün (her mühürde bir uzar) gelirsiz kaybedilir, takvim ilerler, sonraki icra tam bir hafta sonra. Oyun bitmez (icradan satış yok): ceza kaybedilen günler ve gelirdir. İstenenin %2'sinden az eksik (yuvarlama payı) kusur sayılmaz.
- **Arayüz:** yaklaşırken (en çok 2 sabah) dükkân çubuğunun altında "İCRA YARIN SABAH — kasada kalmalı: $X" (kasa yetmiyorsa kırmızı, yarınsa titrer); oyun içinde borç kutusunun altında küçük etiket; gün sonu kartında "TAKSİT BİRİKTİ +$ · icra N gün sonra: $"; BORÇ ÖDE panelinde **TAKSİT** düğmesi (birikeni hemen öder; elle ödeme zaten önce birikenden düşer). Memur kartı: İstenen / Kasadan alınan / Eksik / Gecikme zammı / Kalan borç + durum şeridi (HESAP TAMAM, İHTAR!, sarı-siyah şeritli KEPENK MÜHÜRLENDİ) + memurun sözü; TAMAM'a basılana kadar gün başlamaz.
- **Son taksit** beklemez: borcun tamamı birikmiş ve kasadaysa gün sonunda hemen tahsil edilir (kutlama eskisi gibi). Oynanan şehir **Demirkent (ferman)** ise ya da borç bittiyse icra yoktur.
- **Kayıt:** `G.icra` ilerleme kaydında (eski kayıtta taze durum, ilk ziyaret yüklemeden en erken 1 hafta sonra); kart (`sonuc`) kayda girmez. `validation/module-snapshot-baseline.json` içinde yalnız `save` satırı yeni alan için güncellendi (5 piksel / durum anlık görüntüsü aynı).
- **Tempo modeli** (`tests/tempo.gd --rezerv`, 200 gün, yetişme %40…%100): "icra sabahı için rezerv ayıran" dikkatli oyuncu **0 ihtar / 0 mühür**; "harcayabildiğini harcar" savurgan oyuncu (kasa her akşam boş) en ucuz alımda %55 / %70 / %85 için **7 / 5 / 5 ihtar, 3 / 2 / 2 mühür (9 / 5 / 5 gün kayıp)** ve borcu **113 / 84 / 75**. günde bitirir (dikkatli: 103 / 82 / 72); düşük beceride (%40) fark büyük: 171 (17 gün mühürlü) ↔ 153. **Ceza ayarı ölçümle sertleştirildi:** ilk sürüm (%20 zam, mühür 1 / 2 / 3 gün) savurganı neredeyse hiç yavaşlatmıyordu (110 / 82 / 73); %50 ve 2 / 3 / 4 günle 113 / 84 / 75, %100 zamla 126 / 88 / 76 (yalıtılmış kopyada; yeni oyuncuya orantısız bulunup seçilmedi). **Dürüst not:** "şubeye biriktir" oynayan savurgan oyuncu cezadan **kaçıyor** (91 / 73 / 65; dikkatli 90 / 75 / 68): birikmiş taksiti ayırmak şube alımını geciktirdiği için bir İHTAR iyi optimize eden için ucuz bir kısa vadeli kredi gibi çalışıyor. Yani ceza gerçek oyuncuda hissediliyor ama "şubeye gözünü dikmiş" oyuncuyu caydırmıyor; daha sert ayarlar [ECONOMY.md](ECONOMY.md) "13. tur" içinde listeli, karar kullanıcıda. Sistematik vergi yok (aynı %18, yalnız zamanlama).
- **Test:** `tests/icra.gd` (69 denetim: birikim, vade, tamam / ihtar / mühür ve süreleri, tolerans, elle ödeme, son taksit, Demirkent, kayıt / bozuk kayıt, düğme → kart → TAMAM akışı, çizimler) + `tests/yazi_tasma.gd`'ya icra ekranları (6 dilde taşma yok) + 30 bozma denemesi (`tests/icra.gd` hepsini yakaladı). `economy` / `kapanis` testleri yeni anlama güncellendi.

### Geç oyunda beceri + para sinki (2/4): şube geliri artık NET, performans geç oyunda daha çok hizmet ister

Ölçüm (12. tur tempo): 50. günden sonra gelirin %90'ından fazlası şubelerdendi ve şube çarpanı çabuk doyuyordu (gelenlerin %35'ine yetişmek 0,92, %100'ü 1,15) — geç oyunda beceri neredeyse hiçbir şey değiştirmiyor, kasa ise anlamsızlaşıyordu.
- **Hacim hedefi yükselir:** gelen müşterinin %35'i (≤ 20. gün) → **%75'i** (≥ 70. gün), arası doğrusal (`progression_system.BR_HEDEF_*`, `f_branchHedefOran`). `BR_MAX` 1,15 → **1,35**. Geç oyunda gelenlerin %40 / %55 / %70 / %85'ine yetişen 0,74 / 0,93 / 1,16 / 1,28 çarpan alır (eskiden hepsi ~1,0).
- **Zincir gideri** (kira + maaş + malzeme): `gider = taban gelir × (0,30 + 0,18 × performans)` (`BR_GIDER_SABIT`, `BR_GIDER_DEGISKEN`, `f_branchGider`); sabit kısım performanstan bağımsız, değişken kısım malzeme. Performans ~%37'nin altına düşünce şube kâr etmez (net 0; para eksiye düşmez). Gün sonu kartında "N ŞUBE GELİRİ +$net" ve altında "gider $X · performans %Y"; `stat.branch` NET, `stat.branchBrut` / `stat.branchGider` ayrıca. Demirkent'te ne gelir ne gider.
- **Şube tablosu ×1,6** (`inc`: 1.000 / 3.100 / 8.700 / 15.700 / 28.000 / 90.000 / 288.000 / 912.000 / 1.250.000): ortalama oyuncunun (%70) net geliri ve borç bitiş günü (82) korunur, **beceri aralığı açılır**: dikkatli oyuncuda %40 / %50 / %55 / %70 / %85 / %100 yetişme için borç **153 / 118 / 103 / 82 / 72 / 66**. günde biter (eski eğri, %55 / %70 / %85 için 95 / 83 / 76). Şube panelinde üst satır "Günlük **brüt** gelir", alt not "gider düşülür" der.
- **Test:** `tests/sube_ekonomi.gd` (31 denetim: hedef eğrisi, uçlar, beceri ayrımı, gider formülü, net ≥ 0, gün sonu muhasebesi, Demirkent, ölü gün, tablo) + 12 bozma denemesi (hepsi yakalandı) + `yazi_tasma` (şube giderleri satırı, 6 dil).

### Şehir kuralları + ziyaret primi (3/4): metindeki vaat artık bir kural

Eskiden şehir yalnız görseldi (sokak, hava, müşteri görünümü); "Burada iddia büyük", "kuyruk hiç bitmez" gibi açıklamalar boş vaatti. Şimdi her şube şehri, oynanan şehir olduğu gün geçerli **bir kural** taşır (Babanın Dükkânı ve Demirkent kuralsız). Kurallar mevcut ayar katmanına (`j_TUN`) ve birkaç noktaya bağlıdır; hiçbir yeni mekanik / çizim gerekmedi.

| Şehir | Kural (rozet) | Ne yapar |
| --- | --- | --- |
| İstanbul | KUYRUK · MÜŞTERİ +%25 | müşteri akışı ×1,25, sabır ×0,92 |
| Berlin | İDDİA ×2 | rakip bahsinin kazancı ve cezası ×2 |
| Londra | KAPANMAYAN KÖŞE · GÜN +%25 | gün süresi ×1,25 |
| Manila | BİTMEYEN KUYRUK · MÜŞTERİ +%40 | akış ×1,4, sabır ×0,85 |
| Paris | KÜÇÜK VE TİTİZ · YER −1 • CEZA ×2 | sıradaki yer −1 (en az 2), hijyen cezası ×2, fiyat ×1,15 |
| Dubai | TURİST AKINI · BAHŞİŞ +%80 | bahşiş ×1,8, sabır ×0,85 |
| Tokyo | KUSURSUZLUK · KUSURSUZ +%25 | kusursuz teslim (tam kalite + istenen seçim + doğru sos) ×1,25, kusurlu ×0,8; evsize bedava yemek aynı |
| New York | UYUMAYAN ŞEHİR · GÜN VE MÜŞTERİ +%15 | süre ×1,15, akış ×1,15 |

- **Ziyaret primi:** açık bir şube şehrinde çalışılan gün o şubenin **taban geliri %50 artar** (`city_rules.ZIYARET_PRIM`; gider de buna göre). Gün sonu kartında şube satırında altın ★. Böylece şehir seçmek gerçek bir karar: zor kural ↔ prim; ev dükkânı her zaman kuralsız, primsiz taban (tempo modelinin ölçtüğü). Aynı hizmetle başka şubede çalışmak net geliri artırır; ama kural yoğunluğu artırıyorsa (İstanbul / Manila / New York) hedef de büyür ve çarpan düşebilir — beceri yoksa prim yetmez.
- **Arayüz:** şube panelinde her açık / sıradaki şehirde amber rozet; panel altında prim notu; gün giriş kartında "ŞEHİR KURALI: …" + açıklama + prim satırı (hava / maç satırlarıyla birlikte, kart genişliğe göre ayarlanır); giriş kartı artık "Kalan borç … • N şube" satırına göre de genişler (Fransızca / İspanyolcada 1-3 px taşıyordu).
- **Çeviri:** 27 metin × 5 dil (8 ad, 8 rozet, 8 açıklama, 3 genel). **Test:** `tests/sehir_kural.gd` (202 denetim: veri + çeviri, her kuralın etkisi evle karşılaştırmalı, Paris cezası aralığı, Tokyo teslim, evsiz, prim, gün sonu, çizimler) + 20 bozma denemesi (hepsi yakalandı) + `yazi_tasma`'ya 8 şehir × 4 hava giriş kartı.

### Hikâye yayıldı + kapanış Demirkent'e bağlandı (4/4)

Eleştiri: hikâye iki yerde duruyordu (açılış ve kapanış); aradaki 80 gün sessizdi, Baba / icra / rakip yalnız etiketti, Demirkent hiçbir şeye bağlı değildi. Şimdi gün sonunda, koşul **ilk** sağlandığında bir kez, 8 kısa yazı kartı çıkar (TAMAM'a kadar "DÜKKÂNA GİT" yok):

| Kart | Ne zaman | Ton |
| --- | --- | --- |
| İCRA DAİRESİ | 6. gün sonu (taksit birikmeye başlar) | resmi; icra kuralının anlatımı (ilk ziyaret 13. sabah, ihtar → mühür) |
| KARŞIDAKİ DÜKKÂN | rakip ilk göründüğünde | Kâmil Usta: babamın eski çırağı, küsmüştü, şimdi bahse tutuşuyor |
| BABA'NIN SÖZÜ | ilk şube açılınca | "Bir tezgâh mahalleyi doyurur, iyi bir ad şehirleri." |
| HAMDİ BEY | 3. icra ziyaretinden sonra | memurun insan yüzü: "Kural kural. Ama ben senin yanındayım." |
| KÂMİL USTA | rakip kepenk indirince | "Baban haklıydı, usta." |
| YARI YOL | borç yarıya inince | "Yarı yol, yol sayılmaz." |
| DEMİRKENT'TEN MEKTUP | 8. şube açılınca | devlet mührü; ferman, 2,5 milyon |
| DEMİRKENT'İN İLK GÜNÜ | Demirkent'te ilk gün sonu | ev kirası, yemek, ısınma, ilaç: dükkân kazanırsa sofra kurulur |

- **Arayüz:** üç görünüm (resmi gri-mavi + kırmızı mühür, mektup krem + zarf, Baba parşömen + altın yıldız); satırlar sırayla belirir, karta basmak hepsini gösterir (aynı basış TAMAM'a basmaz). Ayrı kart olmadığı için `modal_fx` panel geçişi ve karartması aynen kullanılır; kartın yeri alttaki başarım bildiriminin üstünde kalacak şekilde seçildi.
- **Kayıt:** `G.hikaye = {gorulen, sira}` ilerleme kaydında. **Eski kayıtta** o an sağlanan koşullar "görüldü" sayılır (eski oyuncuya bir anda kart yığını gösterilmez). Bu iş sırasında **bulunan hata:** `rakipTanisti` yeni oyunda sıfırlanmıyordu (önceki oyundan kalıyor, rakibin ilk selamı / bu kart ikinci oyunda hiç çıkmıyordu) → `f_resetProgress` artık sıfırlıyor.
- **Kapanış → Demirkent:** Demirkent'e gidilmişse (`stats.fgunEn > 0` ya da şehir listesinde 8) kapanış hikâyesine, son iki sahnenin önüne, oyuncunun orada **ne yaptığına göre** bir sahne eklenir: kapıya **mühür yedi** (`stats.muhur ≥ 1`: "Kepengi yine kaldırdım; o şehirde ısrar şart"), **5+ aç doyurdu** (`stats.fed ≥ 5`: "Ferman ne derse desin, Baba'nın sözü eskidir") ya da **fermana uydu**; üçüncü satır **ailenin** durumu (`G.hane`: hepsi yaşıyorsa "Sofra eksiksiz", biri gittiyse "Ama sofrada boş sandalyeler kaldı"). Resim: tek tip gri gökdelenler, kırmızı ferman bayrağı; mühür yiyende kepenkte sarı-siyah şerit, aç doyurmuşsa pencerede buharlı kase. Hiç gitmemişse kapanış eskisi gibi 5 sahne (`j_EPI_TEMEL`).
- **Çeviri:** 49 metin × 5 dil. **Test:** `tests/hikaye.gd` (352 denetim: veri + çeviri, 8 koşulun sınırları, sıra / tekrar, gün sonu akışı ve tıklama, kayıt / bozuk / eski kayıt, kapanış varyantları ve çizimleri, `rakipTanisti` sıfırlama) + 22 bozma denemesi (hepsi yakalandı) + `yazi_tasma` (8 kart + 3 kapanış varyantı, 6 dil; kısaltma yok).


### Teslim ölçümleri (13. tur)

- **Ceza ölçümle sertleştirildi:** ilk sürümde savurgan oyuncu neredeyse hiç yavaşlamıyordu; `GECIKME` 0,20 → **0,50**, `MUHUR_GUN` [1, 2, 3] → **[2, 3, 4]** (`icra_system.gd`). Varyantlar ve tablolar: [ECONOMY.md](ECONOMY.md) "13. tur". `tests/icra.gd` beklentileri (zam 350, mühür 2 / 3 / 4 / 4, bozuk kayıtta üst sınır 4) ve 30 bozma denemesi güncellendi.
- **Tam test seti: 64 / 64** (sözdizimi denetimi, mantık testleri, **6 dilde ayrı** yazı taşması, GPU testleri; `tests/hepsi.sh` listesiyle aynı). Ayrıca `tests/yazi_tasma.gd` dil başına ~20 sn; tek koşuda hepsini çalıştırmak 15 dk'yı aşıyor, bu bir hata değil.
- **Botlar** (`tests/usta_bot.gd`, insan hızı): 26 günlük doğal oyun (13. gün ihtar → 20. gün **2 günlük mühür** → ihtar akışı gerçekten yaşandı), 40. günden 9 gün, tüm yükseltmelerle 10 gün, Demirkent (ferman; icra yok): **0 betik hatası, 0 değişmezlik ihlali**.
- **Bozma denemeleri:** icra 30, şube ekonomisi 12, şehir kuralları 20, hikâye 22 = **84; hepsi yakalandı**.
- **Bu turda bulunan gerçek hatalar:** (1) `rakipTanisti` yeni oyunda sıfırlanmıyordu (önceki oyundan kalıyor); (2) gün giriş kartı borç / şehir kuralı satırı uzayınca Fransızca / İspanyolcada 1-3 px taşıyordu. İkisi de düzeltildi ve testle kilitlendi.
- **Bilinen sınırlar (dürüst liste):**
  - *Şubeye biriktiren* savurgan oyuncu icradan kaçıyor (ihtar = ucuz kısa vadeli kredi); daha sert kaldıraçlar ECONOMY.md'de, karar kullanıcıda.
  - İlk ihtar erken (13. gün) gelebilir: yeni oyuncu 6. gün kartını okumadıysa (zarf) memuru sürpriz yaşar; "İCRA YARIN SABAH" uyarısı en fazla 2 sabah önceden çıkar.
  - Şehir primi ve şehir kuralları tempo modeline **girmiyor** (model ev dükkânında oynar); yoğun şehirde (İstanbul, Manila, New York) hedef de büyüyeceği için prim her zaman kâr getirmeyebilir. Gerçek oyuncuyla ölçülmeli.
  - Para sinki yalnız şube gideri; borç bittikten sonra kasa hâlâ boşta birikiyor (ayrı karar).
  - Yeni oyun metinleri (icra, şehir kuralı, hikâye: 27 + 3 + 27 + 49 giriş × 5 dil) elle çevrildi; yazım / üslup bir anadil okuyucusundan geçmeli.

## On dördüncü tur (2026-11-30): yayın öncesi toparlama

Kullanıcı: "şu oyunu iyice toparla, güzel keyifli, insanların upgrade yapmak istediği, oynamak istediği, hatasız bugsuz bir hale getir… bir an önce yayınlayalım". Kural, ekonomi ve sanat **değişmedi**; yalnız yayını engelleyecek ya da ilk izlenimi bozacak kusurlar düzeltildi ve doğrulama araçları genişletildi. Yayın işleri (hesap, imza, gerçek cihaz): [YAYIN.md](YAYIN.md); gizlilik taslağı: [GIZLILIK.md](GIZLILIK.md).

| Bulgu (nasıl bulundu) | Etki | Düzeltme |
| --- | --- | --- |
| Arayüz düğmeleri 15-17 mantıksal piksel (telefonda ~3-4 mm); dokunuş yalnız düğmenin içinde sayılıyordu (kod okuma + ölçü hesabı) | mobilde boşa giden dokunuşlar (dükkân çubuğu, "SATIN AL", "GÜN N") | `device_input.snap_touch`: arayüz sahnelerinde bir hedefin 7 mantıksal piksel dışındaki dokunuş en yakın hedefin içine yapışır (en yakın kazanır). Oyun sahnesi, prolog, giriş kartı, yazı girişi, fare / kol / klavye değişmez |
| Dükkândaki yükseltme rozetleri gezinme hedefi değildi | kol / klavye yön tuşları rozetlere atlamıyordu (Steam / Steam Deck) | rozetler `add_target(…, "upgrade")` ile kayıtlı; D-pad aşağı gün düğmesinden rozete iner |
| **Başarım bildirimi alttaki yükseltme kartının üstüne biniyordu** (ekran görüntüsü taraması) | "İlk Yatırım" satın alma anında açılır; sıradaki kademenin fiyatı / etkisi 3,4 sn gizli | kart açıkken bildirim üst ortada durur (`j_SHOP.kartAcik`); kartsız ve diğer sahnelerde altta |
| Yerel derlemede (masaüstü / mobil) ilk açılış dili hep İngilizce | Türkçe telefonda, Almanca bilgisayarda yanlış dil | `localization.f_sistemDili`: kayıtlı seçim yoksa aygıt dili (tr en de fr es pt, olmayan İngilizce); testlerde (`--test`) kapalı |
| Bozuk ana kayıt dosyası sessizce atılıyordu | ilerleme sıfırlanırdı | `save_store`: her yazmadan önce önceki sağlam kayıt `records.json.bak` olur; ana kayıt okunamazsa yedekten dönülür; bozuk dosya yedeğin üstüne kopyalanmaz; ana kayıt hiç yoksa (kullanıcı sildi) yedek canlanmaz |
| 13. turun hikâye metinleri 5 dilde ham "Demirkent" yazıyordu; önceki turlar şehri "Ironhold" diye çeviriyordu | altı satırda şehir adı tutarsız | hepsi "Ironhold" |
| İngilizce sözlükte British (colour, neighbour, programme, Instalment) ve American (installment, neighborhood, customize) yazım karışıktı | kusurlu görünüm | Amerikan yazıma birleştirildi; bir hikâye alıntısı akıcı İngilizceye çevrildi |
| **Defter sayfası sosu "yeni bulunmuş" gibi anlatıyordu** (kullanıcı: "sos standını açıyoruz sarımsaklı geliyor, sonra annenin tarifi sarımsaklı sos açıldı diyor") | Sos Standı sarımsaklı sosu zaten verir; gün 8'de çıkan "Annenin Sarımsaklısı" sayfasının notu ("Annenin sosu. Dükkânı bununla kurdum.") sosu sonradan açılan bir şey gibi gösteriyordu | Sayfa **sosu değil dürümü** anlatır: not "Annenin tarifi. Dükkânı bununla kurdum; sarımsağı esirgeme. — Baba" (6 dil); FR / ES / PT adı malzeme değil yemek biçiminde ("Le Dürüm à l'ail de Maman", "El Dürüm de ajo de Mamá", "O Dürüm de alho da Mãe"). Mekanik aynı: sayfa adıyla istenen siparişe ×1,6 öder, kartta "Hazır" / "Gerekli: Sos Standı" gösterir. `tests/tarif.gd` notu kilitler |
| `tests/kaos.gd` (menü maymunu) paylaşılan `artifacts/platform-settings.cfg` dosyasına "doğrudan dokunma kapalı" yazıp sonraki kabuk testlerini (`counter_design_visual`, `ingredient_input_visual`) sessizce bozdu (tam takımda 2 test kaldı; ikili arama + tanı betiğiyle bulundu) | oyun hatası **değil**, test ortamı kirlenmesi | kaos testi kendi ayar dosyasını kullanır; `tests/hepsi.sh` her koşuda dosyayı siler |

**Yeni testler / araçlar**

- `tests/soak.gd`: 6 kişilik × 250 gün (en ucuz alım + dikkatli, şubeye biriktir + savurgan, rastgele alım + elle borç, şehir gezgini (Demirkent dahil), düşük / yüksek beceri); gerçek gün sonu, alım, şube, şehir, icra, hikâye kartları, **3 günde bir kayıt-yükleme gidiş-dönüşü**; her gün para / borç / gün / şube / şehir / icra değişmezlikleri, hikâye ve bahis geçmişi sınırı, kayıt boyutu (~2,5 KB), bellek (250 günde +0,2 MB). Tüm kişiliklerde ihlal 0 (~30 sn).
- `tests/kaos.gd` genişledi: `--gec 1` (gün 2-130, 0-9 şube, rastgele şehir, borç / icra / hikâye durumu), `--menu 1` (başlık, giriş, dükkân, gün sonu, kartlar, paneller: rastgele fare / **dokunma** / tuş, bilinen düğme bölgelerine yönelik tıklama, takılma ve değişmezlik denetimi). 7 tohum × 9000 kare: betik hatası 0, ihlal 0.
- `tests/dokunma_yakala.gd` (21 denetim), `tests/ilk_dil.gd` (14), `tests/kayit_yedek.gd` (11), `tests/bildirim_kart.gd` (11). Bozma denemeleri: dokunma 10 (9 yakalandı; kaçan eşdeğer: "zaten içinde" erken dönüşü), ilk dil 5/5, kayıt yedeği 8 (7; kaçan eşdeğer: yedekte "sözlük mü" süzgeci iki kez uygulanıyor), bildirim 5/5, soak 5 (4; kaçan: yeni oyunda icra sıfırlaması, `tests/icra.gd` yakalıyor).
- `tools/ekran_senaryo.gd`: `yeni_alim` (gün başı "YENİ" alım plakası).

**Doğrulama**

- **Tam test seti 69 / 69** (sözdizimi denetimi, mantık testleri, 6 dilde ayrı yazı taşması, 13 GPU testi; yeni: dokunma_yakala, ilk_dil, kayit_yedek, soak, bildirim_kart).
- Usta bot: 78 takvim günü (65 oynanan; 4 kepenk mührü, 13 gün kayıp; her şeyi harcayan "savurgan" oyuncu) + 4 kısa koşu (26 gün doğal, geç oyun, tam geliştirme, Demirkent): betik hatası 0, ihlal 0.
- Web: tek dosyalık HTML yeniden derlendi ve Chromium'da açıldı (konsolda hata yok); sürüm **1.0.0** (Android kodu 10000).

**Bilerek yapılmayanlar (karar / veri gerekir)**

- Oyun sahnesinde başarım bildirimi hâlâ altta, tezgâhın alt yarısını ~3 sn örter (üstte rakip bahis paneli ve sipariş balonları var; bilinçli yer seçimi, 11. tur). İnsan oyuncu "çok örtüyor" derse süreyi kısaltmak ya da köşeye almak tek satır.
- Çift dokunuşla iki kademe satın almaya karşı bekleme süresi eklenmedi (geri alma yok; mobilde bir kapalı testte izlenmeli).
- İlk icra / şubeye biriktiren oyuncu / müşteri sabrı gibi **insan oyuncu ölçümü** gerektiren ayarlar [YAYIN.md](YAYIN.md) bölüm 7'de tablo halinde.

## On beşinci tur (2026-12-02): yemek standı oyunlarıyla karşılaştırma, arcade geri bildirimi

Kullanıcı: "yemek stand yemek hazırlama oyunlarına bak karşılaştır, Shawarma Legend oyununa bak karşılaştır ve daha güzel bir şeyler yap" (ve önceki mesajda: "hızlı arcade yemek oyunları gibi güzel bir oyun olmalı"). Karşılaştırma, gerekçe ve öneriler: **[KARSILASTIRMA.md](KARSILASTIRMA.md)**. Dürüst not: Steam / App Store / itch.io sayfaları bu ortamdan doğrudan açılamadı; rakip bilgisi web araması özetlerinden ve tür bilgisinden derlendi (bizzat oynanmadı).

| Bulgu (nasıl bulundu) | Etki | Düzeltme |
| --- | --- | --- |
| **Seri sayacı vardı ama hiçbir yerde görünmüyordu** (kod okuma: `stat.seri` yalnız 3 başarım koşulunda kullanılıyordu; ekranda, ödülde, efektte yok) | Türün çekirdek geri bildirim döngüsü (Diner Dash kalpleri, kombo sayaçları) eksik; "hızlı arcade" ritmi hissedilmiyor | `systems/seri_system.gd` + `rendering/ui/seri_draw.gd`: HUD plakası (alev + `SERİ xN` + prim % + eşik çubuğu), prim (%1 / basamak, tavan %10, bahşişe binmez), eşiklerde (5 / 10 / 20 / 35) yazı + yıldız + parıltı + ses, ≥ 3 zincir kopunca gri alev + "SERİ BOZULDU". Kural aynı: kusurlu teslim / sabrı biten müşteri zinciri sıfırlar |
| Gün sonu kartı yalnız döküm (rakiplerde müşteri / gün başına not ya da puan var) | Skor kovalama hissi yok | Gün notu **S** (kayıpsız + cezasız + ≥ 10 müşteri) / **A** (kayıp ≤ %10) / **B** (≤ %25) / **C**, panelin sağ üst köşesinde damga; bahşiş satırının soluna "en uzun seri N". Ekonomiye etkisi yok |
| Uzun etiketli dilde (PT "SEQUÊNCIA") plaka ortadaki rakip bahis paneline binebilirdi (ekran görüntüsü taraması) | Bahis sorusu açıkken plakanın sol ucu örtülür | Plaka sağ kenarı mola düğmesinin sağ kenarına (HUD kenar boşluğu) hizalandı; 16:9'da en uzun dil bile x ≥ 360 |
| Bozulma / atma zaman damgaları ilk sürümde oyun durumunda (`G`) duruyordu; yeni gün başında önceki günün bozulma göstergesi sızabiliyordu (test yakaladı: "kısa zincirde bildirim yok") | Gün başında kısa süre eski "SERİ BOZULDU" | Damgalar günlük `stat` içine taşındı (gün değişince kendiliğinden silinir; kayıt sonrası saat sıfırlansa bile negatif süre "bitmiş" sayılır) |

**Ekonomi (usta bot, insan hızı 0,6 sn; ayrıntı [ECONOMY.md](ECONOMY.md) "15. tur"):** erken oyun (gün 1-14, 6-10 müşteri / gün) seri primi günlük kazancın **%0,7-3,0**'ı ($3-17); geç oyun, tüm yükseltmeler (gün 60-64, 29-40 müşteri / gün) **%3,4-6,5**'i ($156-295). Bot hiç müşteri kaçırmadığı için bunlar üst sınırdır; ceza kuralları (icra, ihtar, mühür, sabır) değişmedi. `tests/tempo.gd` bahşiş / bonus saymadığı için tempo tablosu aynı.

**Yeni testler / araçlar**

- `tests/seri.gd` (119 kontrol, `tests/hepsi.sh`'te): prim oranı / yuvarlama / tavan, eşikler, gerçek teslim akışında zincir ve muhasebe (`kazanç = satış + bahşiş + prim`, bahşiş primden bağımsız), kusurlu teslim ve sabrı biten müşteri ile kopma, kopma sonrası en iyi değerlerin düşmemesi, evsiz misafirin zinciri etkilememesi, gün notu sınırları, 6 dilde çeviri, HUD plakası (görünürlük, `x7`, `+5%`), gün sonu damgası ve "en uzun seri". Bozma denemeleri: **29 / 29 yakalandı** (`mut_seri.py`).
- `tests/yazi_tasma.gd`: gün sonu senaryosuna büyük sayılı `seriEn` / `musteri` eklendi (6 dilde taşma ölçümü).
- `tests/usta_bot.gd` gün satırına `seri_en`, `seri_prim`, `musteri`, `not` alanları.
- `tools/ekran_senaryo.gd`: `seri`, `seri_kirik`, `seri_kutla`, `gun_notu`.

**Doğrulama**

- **Tam test seti 70 / 70** (yeni: seri); usta bot 14 gün (erken) + 5 gün (tam yükseltme, gün 60): betik hatası 0, ihlal 0.
- Kaos botu (`--gec 1 --menu 1`, tohum 7 ve 23, 9000 kare, gerçek kabuk + HD): betik hatası 0, ihlal 0.

**Bilerek yapılmayanlar (karar / veri gerekir)**

- **VIP / "acele" müşteri**: arcade ritmini en çok hareketlendirecek ek, ama gün başına yoğunluk / sabır dengesini etkiler; tempo modeliyle ölçülüp kullanıcıyla konuşulmadan eklenmedi ([KARSILASTIRMA.md](KARSILASTIRMA.md) bölüm 6).
- Günlük görev / ödül döngüsü, reklam, elmas: bilerek yok (rakiplerin en çok eleştirilen yönleri; mağaza formundaki "veri toplanmıyor / reklam yok" vaadi).
- Seri başarımlarının (10 / 30 / 75) eşikleri değişmedi; artık görünür olduğu için kapalı testte yeniden bakılabilir.
- Plaka telefonda gerçek parmak / ekranla denenmedi (masaüstü benzetimi: 15 mantıksal piksel yüksekliğinde).

### On beşinci tur, ikinci yarı: acele müşteri (kullanıcı: "acele müşteriyi ekle, tavan %10 kalsın deneyelim")

Kullanıcı seri primi tavanını %10'da bıraktı ve [KARSILASTIRMA.md](KARSILASTIRMA.md)'deki öneriyi (VIP / acele müşteri) onayladı. Ayrıntılı kural ve gerekçe KARSILASTIRMA.md F4; ölçümler [ECONOMY.md](ECONOMY.md) "15. tur".

| Bulgu (nasıl bulundu) | Etki | Çözüm |
| --- | --- | --- |
| Arcade türünün "özel müşteri" ritmi yok (rakip karşılaştırması) | Tüm müşteriler aynı sabırda / aynı değerde; "şimdi bırak, bunu yetiştir" kararı yok | `systems/customers/acele_system.gd` + `rendering/ui/acele_draw.gd`: sabrı %55, ≤ 2 ürün; balonda turuncu nabız çerçevesi + "!" rozeti + sabır çubuğunda yarım işareti; sabrın yarısı dolmadan servis **+%100**, geç **+%50** (bahşiş ve seri primi artırılmış değerden); kaçırınca ek ceza yok (kaçan müşteri + seri kopar). Tezgâha ulaşınca zil + "ACELE!" yazısı, ilk acele müşteride bir kez ipucu; gün sonu kartında sol üstte `ACELE n/m`; 2 başarım (`acele_5` "Yetiştirdim", `acele_30` "Sürat Ustası"; Steam kimliği `ACH_ACELE_5` / `ACH_ACELE_30`) |
| **İlk ölçümde acele neredeyse hiç çıkmadı** (usta bot: 24 uygun günde 4 acele): üretim kancası yalnız kapıdan doğrudan giren müşteriyi görüyordu; kalabalıkta müşteriler önce sıraya giriyor | Acele tam da yoğun anlarda (anlamlı oldukları yerde) çıkmıyordu | Aynı deneme `kapidan_gir`'de de yapılıyor: sıradan içeri giren müşteri de acele olabilir; ölçüm: erken ~0,6, geç ~1 acele / gün |
| Müşteri konuşma satırları (`j_LINES_*`) mevcut arayüzde hiç çizilmiyor (yalnız eski `legacy_order_draw` çiziyordu; `order_flow` yenisini kullanıyor) — acele için yazılan 6 replik + 30 çeviri ölü veri olacaktı (ekran görüntüsünde satır görünmedi) | Boşa çeviri / ölü veri | Acele repliği kaldırıldı (`j_LINES_ACELE` yok); geliş duyurusu yüzen "ACELE!" yazısı, zil ve ilk-sefer ipucu |

**Yeni testler / araçlar**

- `tests/acele.gd` (113 kontrol, `tests/hepsi.sh`'te): ödül kuralı (hızlı / geç / tam yarım / kusurlu / yuvarlama), tüm uygunluk koşulları (gün, evsiz, sıra, iskender, tarif, Demirkent, kesinti, lider, kapanış, günlük tavan, aynı anda tek, aralık), sabır ve ürün kısaltma, gerçek üretim ve sıradan giriş (sabit zarla), varış (yazı + ilk-sefer ipucu bir kez), ödeme muhasebesi (`kazanç = satış + acele ödülü + bahşiş + seri primi`, bahşiş bonus dâhil değerden), seri ile birlikte çalışma, kaçırma (tek kaçan + seri kopar + yazı), balon rozeti, gün sonu etiketi (TR / DE), başarımlar, 6 dilde çeviri, tasarım sabitlerinin kilidi. Bozma denemeleri: **33 / 33 yakalandı** (`mut_acele.py`; sabit değişikliklerini yakalamak için sabit kilidi eklendi).
- `tests/usta_bot.gd` gün satırına `acele_var`, `acele_ok`, `acele_kacan`, `acele_kazanc`; `tools/ekran_senaryo.gd`: `acele`, `acele_gelis`, `gun_notu --acele_var N --acele_ok N`.
- Test altyapısı: `acele_system.zar_test` yalnız testlerde zarı sabitler (üretim akışı kendiliğinden acele yapmasın / yapsın).

**Bilerek yapılmayanlar:** acele repliği (yukarıdaki gerekçe); acele için ayrı ses (var olan `bell` yeterli, telefonda kısa titreşim de verir); iskenderli / tarifli sipariş acele edilmez (hazırlık süresi sabrı aşar).

## On altıncı tur (2026-12-02): daha çok özel müşteri, görünmeyen metinler, ölü kaydırıcı

Kullanıcı: "oyunu geliştirmeye devam et, başka neler ekleyebiliriz". Aday listesi ve gerekçe: [KARSILASTIRMA.md](KARSILASTIRMA.md) F5 / F6 / bölüm 6.

| Bulgu (nasıl bulundu) | Etki | Çözüm |
| --- | --- | --- |
| Özel karakterlerin (kuzeyli, kimyager, çırak, kraliçe, bilge) 6 dilde çevrili esprili repliklerini çizen kod yok: tek çizen yer kullanılmayan `legacy_order_draw` (kod okuma + ekran görüntüsünde satır görünmedi) | Yazılmış ve çevrilmiş mizah oyuncuya hiç ulaşmıyordu | `systems/customers/tanisma_system.gd`: özel karakter tezgâha ilk geldiğinde repliği bir kez gösterir; gizli başarım "Tanıdık Yüzler" (5 karakter) |
| **Ayarlardaki MÜZİK kaydırıcısı hiçbir şey yapmıyordu** (kod okuma: `native_platform.f_musSet` örnekli sokak sesi varken müzik modunu zorla kapatıyor; sokak / yağmur döngüleri SFX kanalındaydı) | Gerçek ses ayarı yanıltıcı; ortam sesi ayrı kısılamıyordu | Sokak / yağmur / cam yağmuru döngüleri "mus" kanalına alındı, etiket **MÜZİK VE ORTAM** (6 dil); kızartma / para / korna efekt kanalında; `tests/ses_kanallari.gd` iki kaydırıcının ayrı şeyleri kıstığını doğrular |
| Seri plakası ilk göründüğünde ne olduğunu açıklayan bir şey yok (oyuncu eleştirisi beklenen nokta) | Yeni oyuncu plakayı anlamayabilir | İlk kez zincir 2'ye ulaşınca (öğretici günü hariç) bir kez ipucu |
| İkinci özel müşteri tipi yok: acele yalnız hızı sınıyor | Tüm "özel" durumlar aynı beceriyi (hız) ister | **Eleştirmen müşteri**: sabır normal, hata kabul etmez (kusursuzluk); iyi yorum +%150 ödül + kalan gün bahşiş +%25, hata / kaçış = kötü yorum, bahşiş -%25; mor balon çerçevesi + yıldız rozeti, HUD'da YORUM plakası; başarım "Yıldızlı Yorum" (5 iyi yorum). Acele ile aynı anda olmaz |

**Yeni testler / araçlar**

- `tests/elestirmen.gd` (103 kontrol): sabit kilidi, ödül / bahşiş çarpanı (yuvarlama), tüm uygunluk koşulları, acele ile karşılıklı dışlama, kısaltma + sabır, aralık / zar / sıra / evsiz, gerçek üretim ve sıradan giriş, varış + ipucu bir kez, iyi / kötü yorum muhasebesi (kendi bahşişi yorumdan etkilenmez, sonraki müşteri +%25 / -%25), kaçış, gün sonunda sıfırlanma, balon / HUD çizimi, başarım, 6 dil. Bozma denemeleri: **34 / 34 yakalandı** (iki eşdeğer yedek kontrol çıkarıldı).
- `tests/tanisma.gd` (57 kontrol; bozma 6 / 6), `tests/seri.gd` ipucu kontrolleri (bozma 3 / 3), `tests/ses_kanallari.gd` (18).
- `tests/usta_bot.gd` gün satırına `elestirmen`, `yorum`; `tools/ekran_senaryo.gd`: `elestirmen`, `elestirmen_yorum`, `tanisma`.

**Doğrulama**

- Kaos botu (`--gec 1 --menu 1`, tohum 13 ve 41, 9000 kare, gerçek kabuk + HD): betik hatası 0, ihlal 0; usta bot erken / orta / geç oyun: betik hatası 0, ihlal 0; çeviri taraması 0 eksik; 6 dilde yazı taşması temiz (başarım paneli: "servis" grubu 11 rozet).

**Bilerek yapılmayanlar (karar / veri gerekir)**

- **Müzik motoru** (`native_platform.f_musTick`) hâlâ kapalı: kulakla karar gerektirir (bkz. KARSILASTIRMA.md bölüm 6).
- **Hızlı Oyun modu**, **dükkân itibarı**, **zor mod**: büyük, ekonomiyi / durum yapısını etkiler; onay bekliyor.
- Rekor paneline satır eklenmedi: panel zaten dolu; seri / acele / S günü bilgileri gün sonu kartında.

## On yedinci tur (2026-12-02): dükkân itibarı

Kullanıcı: "oyunu geliştirmeye devam et bırak çizim çizmeyi" (görsel çalışma kapalı; yalnız oynanış / kalite). 16. turdaki aday listesinden (KARSILASTIRMA.md bölüm 6) **dükkân itibarı** seçildi: **Hızlı Oyun modu** durum yalıtımı gerektirdiği için büyük, **müzik** kulakla karar gerektirdiği için bekliyor; itibar ise küçük, oyun akışına dört küçük kancayla (müşteri aralığı, bahşiş, gün sonu, giriş kartı) bağlı, ölçülebilir ve istenirse kolayca kapatılabilir (bkz. aşağıdaki "geri alma").

| Bulgu (nasıl bulundu) | Etki | Çözüm |
| --- | --- | --- |
| Gün notu (S/A/B/C) yalnız o günün damgası; yarına bir şey bırakmıyor (kod okuma: `seri_system.f_gunNotu` yalnız gün sonu kartında kullanılıyor) | "Dün kusursuz oynadım" bugüne yansımıyor; uzun oturumda ilerleme hissi yalnız para / yükseltmeden geliyor | **Dükkân itibarı** (`systems/itibar_system.gd`): 0-5 yıldız, her gün sonu notun hedefine doğru %20 yürür (S 5, A 3,5, B 2, C 0,5); yüksek itibar = müşteri gelme aralığı ×(1 - 0,03 × (itibar - 2,5)) ve bahşiş ×(1 + 0,05 × (itibar - 2,5)) (5 yıldızda +%8 müşteri, +%12,5 bahşiş; 0 yıldızda -%7 / -%12,5); gün ≥ 3'te gün giriş kartında yıldızlar + etki yüzdesi; gün sonunda "İTİBAR +0,5" / "-0,4" uçan yazısı; ilk ödemede tek seferlik ipucu; başarım **Beş Yıldız** (≥ 4,75; `ACH_ITIBAR_5`); 6 dil |
| İlk taslak (günlük ± puan toplama: S +0,30, A +0,12, B -0,05, C -0,30) usta bot ölçümünde becerili oyuncuyu ~3 haftada 5'e yapıştırıp orada sabit bırakıyordu (bot erken günlerde hep A alıyor ve +0,12 birikiyor) | Beceri ölçüsü değil ilerleme çubuğu; "Beş Yıldız" sıradan; kötü oynayan için sonsuz batış | **Üssel ortalamaya** çevrildi: itibar notun hedefine yürür; hep A = 3,5'e oturur, 5. yıldız ≥ 4,75 ister (11 ardışık S günü), tek kusurlu gün düşürür, kötü oynayan dibe gömülmez (hedef 0,5) ve toparlayınca çıkar. Yeniden ölçüm: usta bot erken 3,5-3,9, geç oyun 3,0 → 4,1; yavaş oyuncu 2,6-3,4 |
| Yıldızların ne olduğunu söyleyen bir şey yok (kartta yalnız "müşteri %+4 • bahşiş %+6") | Yeni oyuncu satırı anlamayabilir | İlk ödemede (gün ≥ 3, öğretici günleri hariç) bir kez ipucu: "İTİBAR: son günlerin notunu izler; yüksek itibar = daha çok müşteri ve bahşiş" (6 dil, toast ekrana sığıyor) |

**Yeni testler / araçlar**

- `tests/itibar.gd` (1188 kontrol, `tests/hepsi.sh`'te): tasarım sabitleri kilidi, saf çarpanlar ve bahşiş yuvarlama, yıldız eşikleri (0,74 → 0 ... 4,75 → 5), her not için gün sonu değişimi, **üssel ortalama özellikleri** (40 A günü 3,5'e yakınsar ve aşmaz, nötrden 5. yıldız **tam 11 S günü**, 5 yıldızda tek A / B / C günü düşürür, 100 B / C günü hedefte durur, **300 rastgele gün bağımsız referansla eşit** ve 0-5 içinde), gerçek `f_endDay` (uçan yazı metni / rengi / yeri, küçük kıpırtı yazılmaz), gerçek teslimde bahşiş çarpanı, gerçek döngüde müşteri sıklığı, kayıt gidiş-dönüş + yeni oyunda sıfırlanma, giriş kartı satırı ve **yerleşimi (6 dil × 4 itibar × 5 durum: yağmur / maç / şehir kuralı dâhil; kart ekran içinde, satır tam 12 px ekler, yan boşluk, yıldız-metin hizası, düğme kartın içinde)**, tek seferlik ipucu (6 dilde çeviri + toast sığar), başarım ilerlemesi ve açılması, çeviriler. `tests/seri.gd`: `fresh()` itibar ipucunu kapatır (seri ipucunu ölçtüğü için).
- Bozma denemesi: 57 bozma (her sabit, her kural ve yön / işaret çevirmesi, üç kancanın kaldırılması, ipucu, yıldız eşiği, satır genişliği ve hizası, başarım ölçüsü, çeviri sırası) → **57 / 57 yakalandı**, hiçbiri ayrıştırma / çökme ile değil gerçek kontrolle. Bu sırada **bozma düzeneğinin bir kusuru** bulundu: yalıtılmış kopyada `artifacts/` klasörü olmadığı için kayıt yazan test her bozmada sahte yere "yakalıyordu"; test artık klasörü kendisi açıyor (temiz klonda da çalışır). Kalan tek "kaçan" bozma, aynı değeri veren gereksiz bir bağımsız değişkendi: kod sadeleştirildi.
- `tests/usta_bot.gd`: gün satırına `itibar`; `--itibar X` itibarı her gün başında X'e sabitler (taban çizgisi 2,5 / uç değer 5 ekonomi ölçümü için). `tools/ekran_senaryo.gd`: `giris --itibar N`.

**Doğrulama**

- tam test seti **75 / 75** (kontrol + 55 test + 6 dilde yazı taşması + 13 görsel); çeviri taraması 0 eksik; kaos botu (`--gec 1 --menu 1`, 9000 kare, tohum 13 ve 41, gerçek kabuk + HD): betik hatası 0, ihlal 0; usta bot taze oyun (12 gün), tam yükseltme (gün 60-63) ve Demirkent (gün 60-63): betik hatası 0, ihlal 0 (ekonomi ölçümü için ayrıca 10-30 günlük 8 koşu da temiz); web: tek dosyalık HTML (19,4 MB) Chromium'da 3,3 sn'de açılıyor, konsolda gerçek hata yok; giriş kartı 6 dilde 0 / 5 yıldız ve en kalabalık kart (yağmur + maç + şehir kuralı) ekran görüntüsüyle gözle de kontrol edildi.

**Bilerek yapılmayanlar**

- **Gün sonu kartına itibar satırı yok:** kart zaten sıkışık; giriş kartı satırı + gün sonu uçan yazısı yeterli, kart yerleşimi değişmedi.
- **Oyun içi HUD'da kalıcı gösterge yok:** HUD zaten seri / yorum plakalarıyla dolu; itibar her sabah giriş kartında görülür.
- **Kepenk mührü itibarı düşürmüyor:** mühürlü günler oynanmadığı için gün notu yok; ayrı bir ceza eklemek "cezayı artırma" kararı gerektirir.
- **`tests/tempo.gd` itibar saymıyor:** model beceriden ve bahşişten bağımsız (temkinli); itibar etkisi ECONOMY.md "17. tur"da bot ölçümüyle ve formülle ayrıca verildi.
- **Şube / şehir başına ayrı itibar yok:** tek dükkân itibarı (tek sayı, tek satır).

**Geri alma:** itibar kapatılmak istenirse kanca satırları (`core/game_loop.gd`: `v_wm = (v_wm * game.itibar_system.f_aralik())`; `customer_system.f_payCustomer`: `f_bahsis` ve `f_ipucu`; `session_system.f_endDay`: `f_gunSonu`; `title_draw.f_drawIntro`: yıldız satırı) silinir; kayıtlardaki `itibar` alanı zararsız kalır.

## On sekizinci tur (2026-12-02): dolu tepsi, malzeme dokunuşu, dışarıda sıra yok, süre bitince gün biter

Kullanıcı: "döneri tam kestiğimizde yani tepsiyi doldurduğumuz 4-5 dürüm yapıcak kadar et olmalı tepside hatta 5-6 bile olabilir garnitürler daha erken bitebilir ayrıca turşuya basıyorum bazen doldurmuyor üstüne başka bir şey mi geliyor tıklama alanı mı düzgün değil bilmiyorum zorlanıyorum koyarken dışarda müşteri sıra bekleme olayını kaldır ayrıca zaman bitince son müşterinin zaman bittikten sonra bile kalmasını kaldır zaman bitti mi gün biter müşteri biter". Dört istek, dördü de yapıldı (görsel çalışma kapalı kaldı; yalnız oynanış).

| Bulgu (nasıl bulundu) | Etki | Çözüm |
| --- | --- | --- |
| Dolu tepsi 16 birim = 4 dürüm (`MEAT_NEED` 4; kod okuma + `tests/cutting.gd`) | İstenen 4-5 (hatta 5-6) dürümün altı; tepsi sık boşalıyor | `equipment_tuning.meat_cap` 16 → **24**: dolu tepsi **6 dürüm**, 8 kesiş, taban bıçakla ~3,6 sn (bıçak seviyeleri, kesiş başına 3 et ve kesme hızı aynı: bir dürümün etini kesme süresi değişmedi, tepsi daha uzun yetiyor). Garnitür stokları (turşu / yoğurt 24, patates sepeti 32) bilerek aynı bırakıldı: et artık garnitürden önce bitmiyor, garnitür tepsiyle aynı anda ya da önce biter. `ingredient_draw` yedek sabiti de 24 |
| "Turşuya basıyorum bazen doldurmuyor" (gerçek fare / dokunma / kumanda olaylarıyla rastgele oyun taraması + hedef çakışması ölçümü) | **Tıklama alanı sorunu yok:** turşu dikdörtgeni (152,153,44,32) başka hedefle kesişmiyor (müşteri hedefleri y ≤ 144'te biter, bozuk para tezgâh kenarına düşer, istasyonlar ayrık; `select_at` zaten en küçük alanlı hedefi seçer). **Asıl neden:** dokunmatik / kumanda / klavye yolunda elde ürün (hazır dürüm, içecek…) varken turşu / yoğurt / patates / lavaş istasyonuna dokunmak **sessizce hiçbir şey yapmıyordu**; fare yolu ise elindekini tezgâha geri bırakıp malzemeyi ekliyordu (aynı oyunda aygıta göre farklı davranış; telefonda "bazen") | `station_actions.geri_birak()`: üç aygıtta aynı davranış: elindeki önce tezgâha geri bırakılır, sonra malzeme eklenir / lavaş alınır; boş yer yoksa "Koyacak yer yok — tezgâhta yer aç" uyarısı + ret sesi, **hiçbir şey tüketilmez**; kumandada açık ürün istemeyen malzeme basışı da aynı yolu izler (`accept`) |
| Camın önünde / kapıda sıra bekleyen müşteri (9-11. tur kuralları: `SIRA_*`, sokak yayası, "kapıdan dönen" sayacı) | Kullanıcı istemiyor | Sıra kodu **tamamen silindi** (`sira_guncelle`, `kapidan_don / gir`, sokak yayası çizimi, acele / eleştirmen / lider içindeki sıra dalları, kayıt alanı `yerYok`, gün sonu satırı). Yer yoksa gelen müşteri **hiç gelmez** (sessizce, kaçan sayılmaz); atlanan gelişin yerine deneme **1 sn sonra** tekrarlanır (`customer_system.YER_BEKLE`): yer boşalınca yenisi hemen girer ama kimse dışarıda beklemez. Gün giriş kartındaki "Sıra:" etiketi "Yer:" oldu (6 dil) |
| Süre bitince son müşteri kalıyor (9. turdaki kapanış aşaması: kepenk iner, içerideki müşteriler servis edilene / sabrı bitene kadar en çok 45 sn gün sürer) | Kullanıcı: "zaman bitti mi gün biter, müşteri biter" | Süre 0'a inince gün **anında** biter (`game_loop.f_updatePlay`): içerideki servis edilmemişler gün ile gider, **kaçan sayılmaz**; kepenk / "SON MÜŞTERİLER" yazıları ve `kapanis` durumu silindi. Son 15 sn yeni müşteri gelmeme kuralı kaldı (gelen müşteri sürede yetişebilsin). Eski sürümden kalan gün içi kayıt: süresi 0 olan anlık görüntü artık geçersiz (yüklense gün hiç bitmezdi), kapıdaki sıra müşterileri yüklemede ayıklanır |

**Yeni testler / araçlar**

- `tests/elde_malzeme.gd` (38 kontrol, `tests/hepsi.sh`'te): fare / dokunma / kumanda üçünde, gerçek olaylarla: elde hazır dürüm + turşu dokunuşu (geri bırakır, turşu yine açık dürüme gider, stok 16 → 12), tek tahta boş / hiç boş yer yok (elindekini korur, "yer yok" uyarısı, stok harcanmaz; açık dürüm beklerken de malzeme eklenmez), lavaş, el boşken eski davranış. Eski kodda **başarısız** olduğu doğrulandı (dokunmatik / kumanda).
- `tests/sure_sonu.gd` (23 kontrol; `kapanis_sira.gd` yerine): son 15 sn'de müşteri gelmez, süre 0'da bekleyen müşteriyle gün **aynı karede** biter ve tam bir kez yazılır, öğretici günü saati tutar, kaçan sayılmaz, kapanış durumu yok; yer yokken sıra durumu oluşmaz ve hiçbir şey sayılmaz, sıra kodu sistemde yok, atlanan gelişten sonra sayaç `YER_BEKLE`'ye kurulur ve boşalan yere ~1 sn'de yenisi girer, çıkan (`leave`) müşteri yerini bırakır, gün sonu kartında "kapıdan dönen" yok, lider gelince içerideki müşteriler eskisi gibi gider.
- Güncellenen: `cutting` / `mouse_slicing` (24 birimlik tepsi), `acele` / `elestirmen` / `cila` / `yazi_tasma` / `seri` / `usta_bot` (sıra durumları kalktı, yer kuralı), `gun_ici_kayit` (süresi 0 olan ve kapıdaki sıra müşterili eski anlık görüntü). `tools/ekran_senaryo.gd`: kapanış / yer-yok senaryoları kalktı. `tests/module_snapshot.gd` referansı (`validation/module-snapshot-baseline.json`) **bilerek yenilendi**: durum görüntüleri aynı, yalnız tepsinin dolu hâli (24 birim) beş sahnede piksel değiştirdi (kaydırılarak elenerek doğrulandı: tek neden `meat_cap`).
- **Bozma denemesi:** 26 koşu (23 bozma; tepsi bozmaları iki teste uygulandı) → **25 yakalandı, 1 davranışça eşdeğer**. `sure_sonu` 11 / 11 (son 15 sn sabiti, süre sonunda gün bitirmenin kaldırılması, "içeride müşteri varken bekle" geri dönüşü, öğretici gününde saatin işlemesi, yer doluyken müşteri gelmesi, yer doluyken kaçan sayılması, `YER_BEKLE` uzatılması / kaldırılması, `yerYok` sayacının geri gelmesi, liderin müşteri göndermemesi, çıkan müşterinin yerini tutması), `elde_malzeme` 7 / 8, tepsi 24 → 16 ve 24 → 32 `cutting` ve `mouse_slicing` için 4 / 4, `gun_ici_kayit` (süre 0 kabulü, sıra ayıklamama, kapanış durumunu taşıma) 3 / 3. **Bulunan açık:** ilk turda `sure_sonu`'da çıkmakta olan müşterinin yerini bırakması (`bos_yerler`) kilitli değildi; kontrol eklendi (2d). **Eşdeğer bozma:** `if not geri_birak(): return` → `geri_birak()`: elde ürün varken malzeme eylemleri zaten kapalı (`free` koşulu), yani davranış aynı; yine de "yer yok + açık dürüm" durumu ayrıca kilitlendi (3b). **Bozma düzeneği kusuru:** yalıtılmış kopyada `artifacts/` yoktur; `gun_ici_kayit` baştan hata verip her bozmayı sahte "yakalanmış" gösteriyordu, test klasörü kendisi kuruyor.

**Doğrulama**

- tam test seti **76 / 76** (kontrol + 56 test + 6 dilde yazı taşması + 13 görsel; `module_snapshot` yenilenen referansla); çeviri taraması ve `dil_cift` temiz; kaos botu (`--gec 1 --menu 1`, 9000 kare, tohum 13 ve 41, gerçek kabuk + HD): betik hatası 0, ihlal 0; usta bot (eski ve yeni sürümle, aynı tohumlar): taze oyun gün 1-12 (3 tohum), yavaş bot 1,1 sn (3 tohum), tam yükseltme gün 60-63 (3 tohum), Demirkent gün 60-63 (3 tohum): hepsinde betik hatası 0, ihlal 0.
- Elle gözlem yerine durum ölçümü: eski kodda `elde_malzeme` dokunmatik / kumanda için **başarısız** (elde ürün + turşu dokunuşu hiçbir şey yapmıyor), yeni kodda geçiyor; `sure_sonu` süre 0 + bekleyen müşteri ile aynı karede `dayend`.
- web sürümü yeniden derlendi (`exports/babamin-donercisi.html`, 19,3 MB tek dosya; ZIP 14,4 MB): tarayıcıda 2,9 sn'de açıldı, ses çalışıyor, konsol hatası 0, ağ isteği yalnız dosyanın kendisi; 40 sn'lik oynanış turunda hata yok.

**Ekonomi etkisi (dürüst not, ayrıntı ECONOMY.md "18. tur")**

Usta botla (eski commit / yeni, aynı tohumlar, 3'er koşu): taze oyun gün 1-12 günlük kazanç 355 → 263 (**-%26**), yavaş bot 167 → 111 (**-%33**), geç oyun gün 60-63 4566 → 4532 (-%0,7), Demirkent 4442 → 4161 (-%6,3). Yani **erken oyun belirgin zorlaştı**, geç oyun aynı. Nedeni kullanıcının istediği iki kuralın doğal sonucu: gün sonu uzatması (erken günlerde ortalama +10 sn ≈ %14 çalışma süresi) ve sıranın yedeklediği müşteri kalktı. Gün süresi ya da ceza kuralları **ayarlanmadı**; kollar ECONOMY.md'de ve YAYIN.md bölüm 7'de.

**Bilerek yapılmayanlar**

- **Gün süresi uzatılmadı:** kaybı telafi etmek ya gün sonunda ölü süre (son 15 sn yeni müşteri yok) ya da eskisinden fazla müşteri demek; ceza kurallarını yumuşatmama ilkesi ve kullanıcının açık isteği (hemen bitsin) önde. Karar insan oyuncu ölçümüne bırakıldı.
- **Garnitür stokları aynı:** istek "garnitürler daha erken bitebilir" izniydi; et artık onlardan önce bitmiyor, yeterli.
- **Dokunma alanları büyütülmedi:** çakışma ve dar alan bulunamadı; asıl neden giderildi.
- **Son müşteri penceresi (15 sn) aynı:** 20 sn'ye çıkarmak gün sonu kesilen müşteriyi azaltır ama günde ~0,9 gelen müşteri götürür.

**Geri alma:** kapanış aşaması ve sıra kodu bu turdan önceki commit'te (`d673a63`, Tur 17) duruyor; kısmi geri alma için `core/game_loop.gd` (kapanış), `customer_system.gd` (sıra) dosyaları o commit'ten alınır; tepsi için tek satır `equipment_tuning.meat_cap`.

## On dokuzuncu tur (2026-12-03): açık depoda ölü bölge, dönerin tıklama alanı, sarımsaklı sos kilidi, kesme animasyonu, geliştirici konsolu

Kullanıcı (iki ekran görüntüsüyle: DEPO satırları "Turşu 0/40 · Yoğurt 0/40" ve dönerin sol yarısı daire içinde): "mesela böyle tıklayamıyorum olmuyor ayrıca dev konsulu açalım tekrardan test edelim her şeyi bütün dönerin kesme animasyonu daha iyi yap iyileştir yine mesela baba mesajı geldi acı sos açıldı sos standını aldım acı sos ve sarımsak sos geldi beraber sarımsak sos niye açık ? onu annenin tarfiyle açmıyor muyduk ?". Dört istek, dördü de yapıldı (görsel çalışma kapalı kaldı: yeni çizim dosyası yok, yalnız mevcut stilde kodla çizilen efektler).

| Bulgu (nasıl bulundu) | Etki | Çözüm |
| --- | --- | --- |
| **Açık DEPO panelinde ölü bölge** (gerçek fare olaylarıyla satır ızgarası taraması: her satırı 8 × 6 px aralıkla tıkla, stok artıyor mu?) | Turşu / yoğurt satırlarının ortasında ve solunda tıklama **yutuluyordu** (x ≈ 297-318: altta kalan kâğıt makinesi; tahtada açık dürüm varsa x ≈ 249-280). **18. turdaki "tıklama alanı sorunu yok" teşhisi yanlıştı:** istasyon hedef dikdörtgenleri gerçekten çakışmıyordu, ama oyun döngüsü her karede `drag_system.f_updateDrag`'i `f_handleInput`'tan ÖNCE çalıştırır ve bir sürükleme başlarsa tıklamayı hiç işlemez; sürükleme başlatıcıları (kâğıt makinesi, tahtadaki açık dürüm, kedi, patates kutusu) depo panelinin üstte çizildiğini bilmiyordu. Dokunmada yoktu (ayrı yol), yani "bazen" = fare | `systems/gameplay_input.f_panelUstunde` + `drag_system.f_updateDrag`: **panelin üstündeki basış sürüklemeye hiç başlamaz**. Ayrıca dokunma / kumanda yolunda elde ürünle depo hiç açılmıyor / dolmuyordu: üç aygıtta aynı kural (depoyu açmak / kapatmak elindekini tezgâha geri bırakır; açık depoyu doldurmak elindekine dokunmaz; yer yoksa uyarı, hiçbir şey tüketilmez), aynısı patates çuvalı, içecek, ızgara, doğrama, fritöz, kutu, tatlı, kâğıt için de |
| **Dönerin sol yarısına tıklayamıyorum** (hedef haritası: her istasyonun gerçek dikdörtgeni ekrana çizildi, `tools/ekran_senaryo.gd isabet`) | Dikdörtgenler görünen çizimle uyuşuyordu; **tam o ekran görüntüsündeki durumu yeniden üretemedim** (sol yarı ölü bölge bulunamadı). Bulunan gerçek nedenler: (1) fare ile **açık depo kesmeyi sessizce engelliyordu** (`can_manual_cut`): imleç bıçağa dönmüyor, kesmiyordu; (2) elde ürünle dönerde gezmek **hiçbir şey söylemeden** kesmiyordu; (3) tıklama alanı koniyi ve bıçağı kenardan kesiyordu (46-90, koni ~54-91 + sol kenar payı) | alan 44-96 (Baba'yla örtüşmez), fareyle açık depo kesmeyi engellemez (kumanda / dokunma / klavye kısayolunda engeli eskisi gibi), elde ürün varken dönerde gezmek **"Elin dolu — kesmek için önce bırak"** yazar (tekrarlamaz). Hâlâ sol yarıda bir ölü nokta görürseniz nereye bastığınızı söyleyin: hedef haritası aracı hazır |
| **Sarımsaklı sos Sos Standı ile birlikte açılıyordu** (kod okuma: `f_sauceOpen(1)` yalnız `sauceOn`'a bakıyordu; kullanıcı kuralı biliyor) | Annenin tarifi (8. gün sayfası) hiçbir şey açmıyordu; sarımsak başlangıçtan beri açıktı | Sarımsak = **Sos Standı + "Annenin Sarımsaklısı" sayfası** (`equipment_tuning.garlic_on`; `j_TUN.garlicOn`). Kilitliyken: siparişlerde **hiç sarımsaklı sos istenmez** (sos isteyenlerin hepsi acı; rastgele sayı tüketimi aynı), şişe tıklanınca / kumanda ile "Sarımsak sosu Annenin tarifiyle açılır — Baba'nın Defteri" yazar, eylem menüsünde kapalı, sarımsaklı tarifler "yapılabilir" sayılmaz, defter sayfası "Hazır · sarımsak sosu açıldı" der, mağaza kartı artık "Acı sos — dürüm daha pahalı" (6 dil). Orta şişe **sönük + asma kilit** çizilir |
| **Kilit çizimi ilk yazışta ekranda görünmüyordu** (hedef ekran görüntüsü: `tools/ekran_senaryo.gd sarimsak_kilit`) | Kilit `game.f_lockedStation`'dan çağrılıyordu; yeni tezgâh tasarımında bu işlev **boş** (`counter_design.f_lockedStation`). Birim testi yalnız çağrı sayacına baktığı için geçiyordu, ekranda hiçbir şey yoktu | Kilit doğrudan çiziliyor (sönük dikdörtgen + çerçeve + HD asma kilit ikonu, yedek: piksel kilit); `sarimsak_kilit` artık **gerçek pikseli** karşılaştırır (kilitli / açık kare: yalnız orta şişenin üçte birinde ≥ 200 piksel değişir, başka hiçbir yerde değişmez). Ders: çizimi sayaçla değil piksel farkıyla doğrula |
| **Dönerin kesme animasyonu** (önce / sonra kare serisi, `tools/ekran_senaryo.gd doner_kes`) | Bıçak havada yatay duruyordu, dilimler dönerin sol kenarından (bıçakla ilgisiz) uçuyordu, kesişte koni tepkisizdi | Salt görsel cila (kesme kuralı, hız, stok, **oyunun rastgele sayısı aynı**): bıçak **dikey hıza göre eğilir** (aşağı çekerken sap uçtan aşağıda; sınır ±0,24 rad ≈ 14°, 1,7°'nin altında piksel-net düz çizim), kesişte **döneri 0,16 sn iter** (≤ 2,5 px), hızlıyken **soluk hareket izi** (≤ 3 konum, yalnız HD, tek-bıçak kuralı bozulmaz), her kesişte bıçak ucundan **buhar + yağ kıvılcımı + kırıntı** (≤ 48 parçacık, kendi deterministik sayacı), **dilimler bıçağın ucundan** çıkar ve kesim izi uca bağlıdır, koni kesişten sonra ~0,2 sn **kısa titrer** (≤ 0,8 px). Dokunma / kumanda bıçağı (büyük, ölçekli) yalnız itmeyi alır |
| **Geliştirici konsolu** (T / DEV) yalnız debug derlemede vardı; oyuncunun HTML'inde yoktu | "Dev konsolunu açalım" yapılamıyordu | Yayın derlemesi dev paneli açamaz (bilerek). Test için üç yol: `exports/babamin-donercisi-dev.html` (aynı oyun, panel açık; `tools/web_derle.sh --tek --dev`; **yayına konmaz**), yayın HTML'ine `?dev=1` (`localStorage`'da kalır, `?dev=0` kapatır), masaüstünde `--dev`. Otomatik testlerde (`--test`) hiçbir zaman açılmaz. Panele **ikinci satır** eklendi: DEFTER+ (sıradaki sayfa), DEFTER HEPSİ, GÜN +10, İTİBAR (0 → 1,5 → 2,5 → 3,5 → 5), ELEŞTİRMEN, ACELE, MÜFETTİŞ |

**Yeni testler / araçlar**

- `tests/depo_tikla.gd` (34 kontrol): iki satırın her noktası (fare + dokunma, boş tezgâh ve tahtada açık durumla) doldurur; sürükleme / sarma başlamaz, depo kapanmaz; elde ürünle depo üç aygıtta (aç, doldur, yer yok); patates çuvalı. Eski kodda **14 başarısızlık**.
- `tests/doner_alan.gd` (14): dönerin alanı (44-96) her x'te keser, dışında kesmez, Baba'yla örtüşmez; açık depo fareyle kesmeyi engellemez, kumanda / dokunmada eskisi gibi; elde ürün ipucu (tekrarlamaz, boş elde yazmaz). Eski kodda **5 başarısızlık**.
- `tests/sarimsak_kilit.gd` (48): kilit kuralı (stand yok / stand var sayfa yok / ikisi), sipariş üretimi (400 dürümde kilitliyken 0 sarımsak), fare / dokunma / kumanda tıklaması, eylem menüsü (açık dürüm + geç sos), tarif yapılabilirliği, 8. gün sonunda açılma, **gerçek piksel** kilidi, kart metni 6 dilde.
- `tests/doner_kesme_fx.gd` (52): parçacıklar doğar / sınırlı / biter, oyunun rastgele sayısı **değişmez**, itme 0 → 2,5 → 0, eğim yönü + sınırı + durunca düzelme, iz yalnız hızlıyken, dilimler bıçak ucundan (kenar dahil), dolu tepside sahte etki yok, koni titremesi, parçacıklar çizimde görünür (deterministik piksel karşılaştırması).
- `tests/dev_konsol.gd` (370): `--test`'te kapalı, T ile açılır, yedi yeni düğme panelin içinde / birbirine ve eski satıra çakışmadan / kumanda hedefi olarak kayıtlı, her biri **gerçek fare tıklamasıyla** çalışır, hiçbiri oyunu bozmaz (150 kare).
- Güncellenen: `counter_input`, `order_flow` (sarımsaklı sipariş için Annenin tarifi), `mouse_slicing` (alan), `mouse_knife` ve `mouse_slicing_visual` (bıçak piksel karşılaştırması itme payını içerir), `module_snapshot` referansı **bilerek yenilendi** (yalnız `upgraded-shop` pikseli: kesişten hemen sonra çekilen kare artık parçacık / itme / uca bağlı iz içeriyor; durum ve kayıt aynı; farkın 296 piksel olduğu ve yalnız bıçak / dönerin yanında kaldığı kare farkıyla doğrulandı). `tools/ekran_senaryo.gd`: `isabet`, `doner_kes`, `sarimsak_kilit`, `dev_konsol`.
- **Bozma denemesi:** 57 bozma → **56 yakalandı, 1 davranışça eşdeğer.** `depo_tikla` 7 / 7 (sürükleme korumasının kalkması, panel alanının boş / dar olması, depoyu açarken elindekini bırakmama, doldururken bırakma, patates çuvalı listeden çıkarma, doldurmak için boş el isteme), `doner_alan` 6 / 6 (eski alan, Baba'yla örtüşen alan, açık depo engeli, ipucu yok / tekrarlı / boş elde), `sarimsak_kilit` 14 / 14, `doner_kesme_fx` 18 / 18, `dev_konsol` 11 / 12. **Bulunan test açıkları (ilk koşuda kaçanlar, testler güçlendirildi):** kumanda eylem menüsünde sarımsağın kilitliyken kapalı olması iki dalda (açık dürüm / geç sos) kilitli değildi → eylem listesi kontrolü; "kilitli sarımsaklı tarif yapılabilir sayılmaz" yalnız olumlu yönden sınanıyordu → olumsuz kontrol; "parçacıklar çizimde görünür" kontrolü eski çizimin **kareden kareye oynayan pikselleri** (doner parlaması oyunun rastgele sayısını tüketir) yüzünden her zaman geçiyordu → çizim her karede aynı rastgele tohumla yapılıyor. **Ekran görüntüsünün bulduğu gerçek hata:** asma kilit ilk yazışta hiç görünmüyordu (yukarıdaki dördüncü satır); bunu yakalayan üç bozma (kilit çizilmesin, sönük dikdörtgen kalksın, kilit ikonu kalksın) artık `sarimsak_kilit` tarafından yakalanıyor. **Eşdeğer bozma:** GÜN +10'da `f_startDay()`'den sonra `G.test = true` yazan satır kalksa konsol yine açık kalır (`f_startDay` bu alana dokunmaz), yani satır fazlalık; zararsız olduğu için bırakıldı.

**Doğrulama**

- tam test seti **81 sonuçtan 80'i geçti** (kontrol + 61 test + 6 dilde yazı taşması + 13 görsel; çeviri taraması ve `dil_cift` temiz); kalan `module_snapshot` yalnız asma kilit çizimi düzeltildikten sonra referans henüz yenilenmediği içindi: fark kare farkıyla doğrulandı (yeni kilitsiz kare → kilitli kare: yalnız orta şişenin 12 × 26 pikseli), referans yenilendi ve test tek başına geçti. İlk tam koşuda ayrıca `mouse_slicing_visual` düştü (bıçak piksel karşılaştırması itme payını bilmiyordu): test itmeyi hesaba katacak şekilde güncellendi, geçti.
- Usta bot (yeni kod, 10 koşu): taze oyun gün 1-12 (3 tohum), yavaş bot 1,1 sn (3 tohum), tam yükseltme gün 60-63 (2 tohum), Demirkent gün 60-63 (2 tohum): betik hatası 0, ihlal 0 ve **günlük kazanç 18. turla birebir aynı** (ör. taze tohum 1: 268,8; yavaş tohum 1: 110,8; tam yükseltme tohum 2: 4227,3): ekonomi değişmedi, animasyon oyunun rastgele sayısını tüketmiyor. Kaos botu (tohum 13 ve 41, 9000 kare, gerçek kabuk + HD): betik hatası 0, ihlal 0.
- **Gerçek tarayıcıda** (Chromium / SwiftShader; tek dosya HTML'ler, 19,4 MB, ZIP 14,4 MB): dev HTML'de T paneli açıyor (ekran parlaklığı 66 → 49), yeni satırdaki DEFTER HEPSİ / İTİBAR / GÜN +10 tıklamaları çalışıyor, T kapatıyor, konsol hatası 0; **yayın HTML'inde T hiçbir şey açmıyor** (66,1 → 66,1); yayın HTML'ine `?dev=1` eklenince açılıyor. Önce / sonra kare serileri (`doner_kes`), kilit (`sarimsak_kilit`) ve konsol (`dev_konsol`) ekran görüntüleri alındı.

**Ekonomi etkisi (ayrıntı ECONOMY.md "19. tur")**

Yok: sarımsak kilidi sosun fiyat payını (`sauceBonus` $5, acı = sarımsak) ve sipariş sayısını / rastgele sayı tüketimini değiştirmez; yalnız standın alındığı gün ile 8. gün sonu arasında sos isteyen siparişlerin tümü acı olur. Animasyon salt görsel (kural, hız, stok aynı; botlar aynı tohumla aynı sonucu verir).

**Bilerek yapılmayanlar**

- **Başka istasyonların tıklama alanı büyütülmedi:** hedef haritası çizilen alan = tıklanan alan olduğunu gösterdi; asıl neden (sürükleme başlatıcıları) giderildi.
- **Dönerin "sol yarı" ölü bölgesi bulunamadı:** nedenler (açık depo, elde ürün, dar alan) giderildi; yine de sürerse hedef haritasıyla nokta nokta bakılmalı. Bunu dürüstçe söylüyorum.
- **Dokunma / kumanda bıçağına eğim eklenmedi:** o bıçak ölçekli eski çizimle çiziliyor (HD sprite ölçekli bağlamda kapalı); yalnız itme eklendi.
- **Ses değiştirilmedi** (kesme sesi aynı); **yeni çizim dosyası yok.**
- `art/konsept_cizim` silinmedi (kullanıcı henüz yanıtlamadı).

**Geri alma:** tek tek: tıklama (`gameplay_input.f_panelUstunde` + `drag_system` satırı), sarımsak (`equipment_tuning.garlic_on` → `sauce_on`'a eşitle), animasyon (`platform_game.gd` `FX_*` / `bicak_*` blokları, `remake_gorsel.f_hdBicakEgik`), dev konsol (`debug_draw.f_testSatir2`, `web_ortam.dev_istek`).

## Yirminci tur (2026-12-03): dönerin kesme animasyonu baştan

Kullanıcı (ekran görüntüsüyle: dönerin sol yarısı yeşil çizgiyle çevrili; imleç ok, bıçak döner­e değmiyor, üstünde soluk diyagonal çizgi ve çubuk gibi parçalar): "olmamış kesme güzel değil bütün döneri kesme animasyonu kötü". Tek istek, tek iş: **dönerin tamamını kesme animasyonu**. Görsel çalışma kapalı kaldı (yeni çizim dosyası yok; mevcut stilde kodla çizilen efektler).

**Dürüst teşhis: 19. turdaki cila yanlış yere yapılmıştı.** O tur bıçağa eğim, itme, parçacık, hareket izi ekledim; kullanıcının işaretlediği şeyin asıl nedeni olan eski "bütün döneri kesme" yolunu ise silmedim, üstüne yenilerini ekledim. Ekranda aynı anda şunlar oynuyordu:

1. Her kesişten sonra ~0,2 sn boyunca bıçak koninin **yanından, hiçbir şeye değmeden** yukarıdan aşağı süzülüyordu (eski `spit.sliceT` yolu, beyaz kıvılcımlarla).
2. Koninin sol yüzü **bütün yükseklikte aynı anda** 0,2 sn kesiliyordu (eski `cutDepth`): bıçağın geçtiği yerle ilgisi yoktu.
3. Dilimler dönerin ortasından, bıçakla ilgisiz bir noktadan **ince çubuklar** gibi çıkıyordu.
4. 19. turda benim eklediklerim: bıçağın ucundan bağımsız **soluk diyagonal "kesim çizgisi"**, hareket izi hayaletleri (cam gibi açık bir dikdörtgen leke), bıçakla ilgisiz kıvılcımlar.

**Yeni animasyon tek bir hikâye anlatır:** bıçak dönerin **yüzeyine değerek** gezer; geçtiği satırda **taze kesim yüzü açılır** (içi az pişmiş, lifli; kenarda nemli parlak çizgi) ve zamanla kapanır; yüzeyden **kıvrık et şeritleri soyulur** ve tepsiye uçar.

| Parça | Nasıl çalışır |
| --- | --- |
| **Bıçağın ucu yüzeye oturur** (`bicak_durumu`, `bicak_ucu`, `koni_sol_x`) | Uç artık imleç / sabit nokta değil: koninin o satırdaki **gerçek sol silüetine** (profil + dönüşle oynayan yüzey yüksekliği; shader'la aynı formül) oturur, açılan oyuğun dibinde durur, imleç koninin içine girdikçe biraz bastırır, kesişte 2,5 px iter. Eğim (dikey hız) ve kırpma (aşağıda) korunur |
| **Taze kesim yüzü bıçağın geçtiği yerde açılır** (`kesim_baslat`, `kesim_derin`, `shaders/sis.gdshader` `bant_kes`) | Her kesim bir "bant" üretir (satır aralığı, süre, yön, derinlik 5 px, iyileşme 0,34 sn); en çok iki canlı bant. Bıçak gelmeden satır açılmaz, geçtikten sonra açılır, ortada derin / uçlarda ince, zamanla (uçlardan başlayarak) kapanır. Bant verilince eski "bütün yükseklik" kesimi kapatılır; bant yoksa (başlık ekranı vb.) eski davranış aynen |
| **Soyulan et şeritleri** (`kesim_seritleri`, `f_ucanEtHD`, `remake_gorsel._serit_uret`) | Üç şerit bıçağın **ucundan** art arda (0,05 sn arayla) soyulur, üst üste binmez; dönerek / ezilerek tepsiye uçar. İlk iki sürüm yetmedi (tepsinin eski "talaş" dokusunu döndürmek ince **tel halkalar**, eşit kalınlıkta düz bar **çubuk** gibi çıktı; ikisini de yakın kareyle görüp attım); son hâli **yaprak biçimli dilim**: ortada 5,5-6,5 mantık px kalın, iki ucu sivri, hafif S kıvrımlı, kenarı düzensiz, tepsideki gerçek dilimlerle aynı palet. Gecikme **yalnız görsel** (`baslat`: şerit uçuş çizelgesinin ilk kesrinde çizilmez, sonra kalan sürede uçar); oyunun uçuş çizelgesi (`t`, `sp`) ve **iniş anı aynen** kalır (aşağıda "ilk yazışta bot sonuçları ayrıldı"). Adet / hedef / stok oyunun kendisi (+3 et) |
| **Bıçak görünmeyen kesim: süpürme** (kısayol / otomatik kesici) | Eski hâlde bu kesimde bıçak hiç yoktu (yalnız eski yan süzülme). Şimdi bıçak **yüzeye değerek tüm boy** boyunca 0,3 sn'de süzülür, kıvılcım saçar, arkasında yüz açılır, şeritler yol boyunca soyulur, sonra solar |
| ~~**Baba'nın portresi** (`bicak_kirpma`)~~ **(21. tur: GERİ ALINDI — kullanıcı bıçağın portrenin ÜSTÜNDE olmasını istedi; kırpma silindi, bıçak her şeyin üstünde çizilir)** | Bıçak sol alta inince sapı Baba'nın yüzüne biniyordu: bıçak çerçevenin **arkasından** çıkar (fare, dokunma ve süpürme bıçağında; HD döndürülmüş / büyütülmüş sprite için `gpu_canvas.texture_hd_donuk` çokgen kırpma öğrendi) |
| **Temizlik** | Silindi: eski yan süzülen bıçak (`f_drawSpitCutKnife` → boş), soluk diyagonal çizgi, hareket izi hayaletleri (`bicak_gecmis`, `IZ_*`, `kesim_ucu_x`), tabanın dönerin ortasından attığı parçacıklar (`j_PS.resize`; rastgele sayı tüketimi **aynı kaldı**), eski beyaz kıvılcımlar (`has_method("bicak_durumu")` korumasıyla, tüketim aynı). Kalan: bıçak, yüz, şeritler, buhar / yağ kıvılcımı / kırıntı, "+N" rozeti (artık Baba'nın çerçevesine binmez) |

**Bu turda yakalanan gerçek hata: ilk yazışta bot sonuçları 19. turdan ayrıldı.** Animasyonu bitirip ustabotu 19. turun kayıtlarıyla karşılaştırınca 10 koşunun 10'unda gün kayıtları farklıydı (ör. taze tohum 1, gün 1: kazanç 144 → 143, gelme denemesi 19 → 17). Neden: şeritlere verdiğim gecikmeyi ve uçuş hızını oyunun kendi `t` / `sp` alanlarına yazmıştım; bu yüzden **tepsiye iniş anı** kaydı, iniş patlaması (`f_burst`) **oyunun rastgele sayısını tüketir**, yani sayı dizisi başka olaylara göre kaydı ve tohumlu oyun / botlar başka bir yöne gitti. Kural bozulmamıştı, oyun "başka bir zar" atıyordu; ama "salt görsel" iddiası yanlış olurdu. Düzeltme: gecikme artık yalnız görsel (`baslat` + `serit_ilerleme`: şerit uçuş çizelgesinin ilk kesrinde çizilmez, kalan sürede uçup **aynı anda** iner), `t` / `sp` dokunulmaz. **Yeni kilit:** `doner_kesme_fx` aynı betiği animasyonsuz taban (`order_flow`) ve animasyonlu `platform_game` ile 2 tohumda 700 kare koşturur (kesimler, iniş patlamaları, çizim dahil); rastgele sayı, stok, uçan dilim sayısı ve tepsi durumu birebir aynı gitmeli. Düzeltmeden sonra 10 koşunun 10'u 19. turla **birebir aynı** (gün kayıtlarının özeti aynı).

**Yeni testler / araçlar**

- `tests/doner_kesme_fx.gd` (**120** kontrol, eskiden 52): parçacıklar / rastgele sayı / itme / eğim (19. turdan) + **koni silüeti** (kütleyle daralır, alta doğru sivrilir, dönüşle oynar) + **ucun yüzeye oturması** (dört imleç konumu, oyuğun dibinde) + **bant zaman çizelgesi** (bıçak gelmeden kapalı, geçince açık, aşağı / yukarı çekiş, iyileşince kapalı, en çok 2 bant, kenarda geçerli aralık, yeni gün temiz) + **şeritler** (uçtan, ayrık, gecikmeli = yalnız görsel, oyunun `t` / `sp`'si dokunulmaz; süpürmede yol boyunca) + **süpürme** (yüzeye değer, iner, kıvılcım, solar) + **temizlik** (eski bıçak çizilmez, yalnız "+N" rozeti, eski parçacık yok, portre kırpması) + dolu tepside hiçbir şey doğmaz + çizim (parçacık / henüz soyulmamış şerit) + **saflık** (animasyonsuz taban ile animasyonlu oyun 2 tohumda 700 karede rastgele sayı / stok / uçan dilim / tepsi durumu birebir aynı).
- `tests/doner_kesme_visual.gd` (**33**, yeni, GPU): gerçek HD pikselleri: taze yüz bıçağın geçtiği yerde açılır, kenarda üst / altı etkilenmez, iyileşince kare kesimsiz kareyle **birebir**, süpürmede yüz bıçağın üstünde açık altında kapalı, bıçağın ucu yüzeye değer ve çizilen uç oyunun hesapladığı yerle aynı (düz, iki eğik ve basılı tutma bıçağı), bıçak (fare + basılı tutma) Baba'nın portresini **değiştirmez** *(21. tur: tersine çevrildi — bıçak portrenin ÜSTÜNDE çizilir, test buna göre)*, şeritler çizilir / henüz soyulmamış olanlar çizilmez, eski yan bıçak yok, eski beyaz kıvılcım yok. Ölçüm pencereleri `TIME` ile oynayan alanlardan (yağ ışıltısı, ısıtıcı) bilerek uzak tutuldu.
- Güncellenen: `mouse_knife`, `mouse_slicing_visual` (bıçak konumu artık `bicak_ucu()`; *21. tur: kırpma kalktı, bütün pikseller denetlenir*), `module_snapshot` referansı (bilerek: yalnız `upgraded-shop` pikseli: kesişten hemen sonra çekilen eski piksel karede artık bıçak yüzeye oturuyor, soluk diyagonal çizgi yok, parçacıklar bıçağın ucundan; durum ve kayıt aynı; fark kare farkıyla 517 piksel ve yalnız bıçak / "+N" rozeti / parçacık / tepsiye uçan dilim bölgesinde doğrulandı), `tools/ekran_senaryo.gd` (`doner_supurme`, `doner_kes --dokunma 1 --y N`, `--kapat fx,serit,ps,bant,bicak` hata ayıklama), `tests/hepsi.sh` (yeni GPU testi).
- **Bozma denemesi:** 51 bozma (34 CPU + 17 GPU) → **51 yakalandı.** Bozmalar test açıklarını da gösterdi, hepsi kapatıldı: (1) "uç oyuğun dibinde durur" kontrolü yoktu, imleç bastırması farkı gizliyordu → imleç koninin sol kenarındayken sınanır; (2) bir bozma **ölü kod** buldu: `kesim_baslat`'taki "kenarda yüzü 28 px'e uzat" dalı hiçbir durumda bir şey değiştirmiyordu → silindi (kısa kalan yüz bilerek bırakıldı: bıçağın önünde yüz açılmaz); (3) "henüz soyulmamış şerit çizilmez" kontrolü, yanlışlıkla çizilen şeridi **kare dışına** düşürdüğü için hiçbir şeyi yakalamıyordu → şeridin kısa yolu kare içinde kalacak şekilde düzeltildi; (4) bıçak ucu denetimi geniş aralıkla yapılıyordu (büyütülmüş dokunma bıçağının 9 px kaymasını kaçırıyordu) → ucun çizilen yeri ile oyunun hesapladığı yer arasındaki fark ≤ 1,5 mantık px; (5) basılı tutma bıçağının portre kırpmasını denetlerken **"+N" rozetinin Baba'nın çerçevesine bindiği** görüldü (alttaki kesimlerde) → rozet çerçevenin üstünde kalır; (6) saflık testi bozmayla doğrulandı: şeride `t` / `sp` yazan ya da `fx_rnd`'yi oyunun rastgele sayısına bağlayan bozmalar yakalanır.

**Doğrulama**

- tam test seti **80 sonuçtan 80'i geçti** (kontrol + 59 mantık / ayar testi + 6 dilde yazı taşması + 14 görsel; çeviri taraması ve `dil_cift` temiz). İlk tam koşuda yalnız `module_snapshot` düştü (yukarıda: bilerek yenilenen referans); referans iki kez yenilendi çünkü şerit gecikmesi düzeltmesi (görsel `baslat`) o kareyi de değiştirdi, iki seferde de fark kare farkıyla doğrulandı (516-517 piksel, yalnız bıçak / rozet / parçacık / uçan dilim).
- Usta bot (yeni kod, 10 koşu: taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 19. turla (dolayısıyla 18. turla) birebir aynı** (10 / 10). İlk yazışta 0 / 10 idi (yukarıdaki hata).
- Kaos botu (tohum 13, 41, 7; 9000 kare, gerçek kabuk + HD): betik hatası 0, ihlal 0.
- **Gerçek tarayıcıda** (Chromium / SwiftShader; tek dosya HTML'ler 19,4 MB, ZIP 14,4 MB): dükkân açılıp fareyle dönerin üstünde yukarı-aşağı fırçalama (8 ekran görüntüsü): bıçak yüzeyde, taze yüz açılıyor, dilimler tepsiye uçuyor, konsol hatası 0; dev HTML'de T paneli açıyor (ekran parlaklığı 66,2 → 48,8), yayın HTML'inde açmıyor (66,1 → 66,0).
- Önce / sonra kare serileri (`tools/ekran_senaryo.gd doner_kes`, 19. tur kodu ile 20. tur kodu aynı senaryoda), süpürme (`doner_supurme`) ve dokunma (`doner_kes --dokunma 1`) kareleri bakılarak onaylandı; 3-5× büyütmede şeritlerin iki ilk biçimi (tel halka, çubuk) elendi.

**Ekonomi etkisi:** yok (salt görsel: kesme kuralı, hız, stok, rastgele sayı tüketimi aynı; botlar aynı tohumla aynı sonucu verir; ayrıntı ECONOMY.md "20. tur").

**Bilerek yapılmayanlar**

- **Dönerin tıklama alanı değişmedi (44-96):** işaretlenen şey animasyondu; 19. turda alan zaten görünen döner + payla eşitlendi. Sol kenara 6-8 px "mıknatıs payı" (imleç koniye değmeden bıçağa dönüşsün) isterseniz ayrı bir iş olarak yapılır; Baba'nın çerçevesiyle (x 2-44, y ≥ 128) örtüşmemesi için yalnız üst yarıda olabilir.
- **Dokunma / kumanda bıçağına eğim eklenmedi** (hep yatay): 1,35× büyük bıçak artık **HD sprite'ın kendisi** (`f_hdBicakEgik(..., olcek)`; eskiden ölçekli piksel bağlamında HD kapalı kalıp kaba bir çubuk çiziyordu), ucu yüzeye oturur, *portre kırpması vardı (21. tur: kaldırıldı)*.
- **Ses değiştirilmedi** (kesme sesi aynı); **yeni çizim dosyası yok.**
- `art/konsept_cizim` silinmedi (kullanıcı henüz yanıtlamadı).

**Geri alma:** animasyon tamamen `platform_game.gd` (`KESIM_*`, `bicak_durumu`, `kesim_*`, `f_doSlice`) + `shaders/sis.gdshader` (`bant_kes`) + `remake_gorsel.f_sisHD` bant aktarımı + `game_draw.f_drawFlyMeat` kancası + `gpu_canvas.texture_hd_donuk` *(çokgen kırpma 21. turda silindi)*; hepsi salt görsel, tek tek geri alınabilir (bant verilmezse shader eski kesimle aynı çalışır).

## Yirmi birinci tur (2026-12-03 → 12-04): bıçak katmanı, bağımsız kalite kontrol, paketleme hazırlığı

Kullanıcı: "bu kısımda bıçak arkada kalıyor bıçak layer olarak yukarda olması lazım biraz daha animasyonları düzelt hazırla; oyun iyiyse yavaş yavaş paketlemek için hazırla pc ve mobil için ama ondan önce **bağımsız olarak bir kalite kontrol kur**, oyunun baştan aşağıya kalite kontrol yapsın, bağımsız şekilde seni denetlesin; eksik yetersiz bir yer varsa düzelt." Üç iş: (1) bıçak en üstte, (2) bağımsız kalite kontrol + bulunanları düzeltme, (3) paketleme **hazırlığı** (yayınlamak, imzalamak, mağazaya yüklemek yok).

**1. Bıçak her şeyin üstünde.** 20. turda eklediğim "bıçak Baba'nın portre çerçevesinin arkasından çıkar" kırpması kaldırıldı: bıçak (fare, eğik, basılı tutma, süpürme) `f_drawPlay`'in **en sonunda**, portre dahil her şeyin üstünde çizilir (`bicak_kirpma`, `ciz_bicak` / `f_hdBicakEgik` kırpma parametreleri ve `gpu_canvas.texture_hd_donuk` çokgen kırpması silindi). Testler tersine çevrildi (`doner_kesme_visual`: portrenin üstünde ≥ 40 yeni çelik piksel; `doner_kesme_fx`, `mouse_slicing_visual`); 3 bozma yakalandı. Animasyon cilası görsel denetçiden geldi (aşağıda): süpürmede "+N" rozeti bıçağın yüksekliğinde (B-12).

**2. Bağımsız kalite kontrol sistemi (`qa/`, [qa/README.md](qa/README.md)).** "Testlerim geçiyor" cümlesine güvenmeden, oyunu oyuncunun gördüğü gibi denetler:

| Parça | Ne yapar |
| --- | --- |
| `qa/web/kara_kutu.js` | Yayın HTML'ini gerçek Chromium'da açar; oyunun iç API'lerine dokunmadan fare / dokunma / klavye gönderir; açılış, konsol, ağ (WebSocket dahil), ölçekleme (çoklu çözünürlük), dil, dokunma, duraklatma, bellek eğimi (sızıntı), **bozuk kayıtla açılış** (gerçek varyantlar + sağlam kayıtla kontrol koşusu) |
| `qa/statik/denetle.py` | Kaynak ağacını dışarıdan tarar: `res://` yolları (büyük-küçük harf, eksik, paketten dışlanan klasör), ön ayarlar, ağ / gizlilik, gizli anahtar, çeviri eşitliği, lisans, yapay zekâ izi, platform ayarları |
| `qa/paket/pck_denetle.py` | Üretilen paketin içine bakar (Godot'tan bağımsız PCK ayrıştırıcı; ayrı / gömülü PCK, zip, APK / AAB): yasak dosya + **içerikte sızan sır / yerel yol / e-posta** |
| `qa/kalite_kapisi.sh`, `qa/ozet_yaz.py` | Hepsini koşturur, `OZET.md` yazar; kapı kuralları tek yerde ([qa/OLCUTLER.md](qa/OLCUTLER.md)); kabul kaydı gerekçe ister, ENGEL kabul edilemez, test sonucu commit + SHA-256 ile doğrulanır |
| `*/oz_denetim.py` | **Denetimin denetimi:** her araç bilerek bozulmuş örneklerde sınanır (statik 30/30, paket 30/30, kapı 16/16, kara kutu 10 bozuk HTML); "bulgu yok" cümlesinin boş olmadığının kanıtı |
| `qa/DENETCI_GOREVLERI.md` | Taze bağlamlı denetçilere verilen görev tanımı (oynanış / görsel / kod-platform) |

Bağımsızlık: denetçiler **kaynak dosyayı değiştirmez**, geliştirici belgelerindeki "çalışıyor" cümlelerini kanıt saymaz, geliştirici bulguyu **düzeltir ama silemez**.

**Üç bağımsız denetçi** (taze bağlamlı üç alt ajan — bu turun tek ajan kullanımı, kullanıcının "bağımsız şekilde seni denetlesin" isteği üzerine): **44 bulgu** (oynanış 11, görsel 13, kod / platform + araçlar 20). Her biri [qa/raporlar/DUZELTME-KAYDI.md](qa/raporlar/DUZELTME-KAYDI.md) içinde kanıtla işaretli: 27 tamamen + 3 kısmen düzeltildi, 8 gerekçeli bilinen, 6 senin kararını bekliyor (B-01 telefon dokunma hedefleri **YÜKSEK ve açık**: gerçek cihaz gerekir).

Öne çıkan düzeltmeler: Android geri tuşu oyunu kapatıyordu (`quit_on_go_back=false` + geri_istegi); kayıt yükleyici alan türünü doğrulamıyordu (tür bozuk kayıt HUD'u bozuyordu: eski derlemede üst çubuk %43 farklı, yenide birebir); eksik malzemeli dürüm yazıları üst üste biniyor ve yanıltıyordu (**para kuralları aynen**); YENİ OYUN onaysız kaydı siliyordu (VAZGEÇ / SİL); gün giriş kartı yazıları 1,26:1 kontrastlıydı (≥ 4,86:1); DEPO başlığı 4 dilde "dükkân" diye çevrilmişti; başarım bildirimi mola karartmasının üstünde duruyordu; yüzer yazılar üst üste biniyordu; denetim araçlarının kendi açıkları (tek boşluklu kabul kaydı bütün YÜKSEK'leri susturuyordu, kara kutunun kayıt sınaması boşa geçiyordu, PCK denetimi yalnız adlara bakıyordu).

**Bu turun gerçek hataları (kendi düzeltmelerimin):** itibar yazısını tabelanın altına indirmek gün sonu kart başlığına bindi (`yazi_tasma` 6 dilde yakaladı → sağ üst köşe); kayıt doğrulayıcı `best:0` değerini 1'e çekti (`module_snapshot` yakaladı); kara kutunun kayıt sınaması IndexedDB eşzamanlamasının enjekte dosyayı silmesi yüzünden boşa geçiyordu (ekran görüntüsünde fark ettim); `tests/itibar.gd` kapı listesinde yoktu; en sonda tam kapı koşusu kara kutunun `bos` (0 bayt) kayıt varyantında yanlış alarm (ORTA) verdiğini gösterdi (boş dosya "kayboldu" sayılıyordu) → düzeltildi, gerçek Chromium'da 9 varyantın 9'u temiz. Hepsi kaydedildi ve kapatıldı.

**Yeni testler:** `geri_tusu` (24), `ceza_yazisi` (10), `kayit_tur` (25), `kayit_tasi` (6), `yuzer_yazi` (7), `denetim_duzeltme` (33), `gercek_kare` (13; motorun gerçek `_process` + gerçek girdi hattı), `bildirim_kart` (15, güncellendi). **Hepsi bozma denemesinden geçti (kaçan 0).** `tests/hepsi.sh`: eksik testler eklendi, her test için bir satır, koşuya özel kayıt klasörü, "çıktı yok = geçmedi", `validation/` taban dosyasını silmez.

**3. Paketleme hazırlığı ([PAKETLEME.md](PAKETLEME.md), `tools/paketle.sh`).** Aşama aşama: web → Linux / Windows / macOS → Android (APK + AAB) → iOS → Steam. `paketle.sh` **kalite kapısından geçmeden paket üretmez**, her pakette `pck_denetle.py` koşar, lisans bildirimlerini (Godot MIT + üçüncü taraf) paketin içine koyar, SHA-256 + `PAKET-RAPORU.md` (kapı özeti, ağaç durumu, paket denetimi) yazar. Bu ortamda **web, Linux, Windows, macOS paketleri üretildi ve kapıdan geçirildi** (içerik temiz, gömülü PCK de gerçek Godot çıktısında doğrulandı); **Android ve iOS derlenemedi** (Android SDK / Xcode yok): ön ayarlar (APK + AAB, hedef API, sürüm kodu) statik olarak denetlendi, gerçek derleme ve cihaz testi sende. Windows exe'ye ürün adı / dosya açıklaması / sürüm yazıldı (rcedit gerekmez; Linux'ta doğrulandı); şirket adı / telif bilerek boş.

**Önemli bulgu (senin kararın):** `assets/audio/asset_02.mp3` dosyasının üst verisinde **Suno şarkı adresi ve C2PA "yapay zekâ ile üretildi" etiketi** var (bağımsız PCK taramasında çıktı; diğer iki mp3'te yok). Suno plan / ticari hak kanıtı, Steam'in yapay zekâ içerik beyanı ve `assets/audio/KAYNAK.txt` senin işin; üst veriyi silme (gizleme sayılır). Ayrıca oyun Steam'e başarım **göndermiyor** (GodotSteam yok; YAYIN.md düzeltildi).

**Doğrulama**

- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `1d6a845`):** statik denetim ENGEL 0 / YÜKSEK 0; gerçek Chromium'da kara kutu 14 kontrolün 14'ü geçti (ENGEL 0, YÜKSEK 0; tek ORTA yukarıdaki `bos` yanlış alarmıydı, sonra düzeltildi); `tests/hepsi.sh` sırayla **93 / 93, HEPSI GECTI**; karar: **iç deneme paketi GEÇTİ, yayın adayı eşiği GEÇTİ** (kullanıcı işleri kapıyı kapatmaz, listede). Aynı koşuda 4 paket (web, Linux, Windows, macOS) üretildi, her birinin PCK içeriği "TEMİZ", SHA-256 doğrulandı (`exports/paketler/1.0.0/`; sürümlenmez, yeniden üretilir).
- **Tam test seti: 93 sonuçtan 93'ü geçti** (betik ayrıştırma 262 betik + 70 mantık / ayar testi + 6 dilde yazı taşması + gerçek kare döngüsü + 15 görsel GPU testi; çeviri taraması ve `dil_cift` temiz). Bu koşu paralel koşucuyla yapıldı; kalite kapısı aynı listeyi `tests/hepsi.sh` ile sırayla yeniden koşar (yayın adayı kanıtı commit + log SHA-256 ile yazılır).
- **Gerilemeleri tam test yakaladı** (yukarıda): `yazi_tasma` ×6 (itibar yazısı), `module_snapshot` (`best:0`), `itibar` (kapı listesinde yoktu); üçü de düzeltildi ve yeniden koşuldu.
- **Usta bot, 10 koşu** (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 20. turla 10 / 10 birebir aynı** (ekonomi etkisi yok).
- **Gerçek tarayıcıda kara kutu (Chromium / SwiftShader):** kayıt sınaması **eski derlemede 3 YÜKSEK buldu** (yarım kayıtta ve ana + yedek bozukta konsola `Parse JSON failed`, tür bozuk kayıtta devam edince üst çubuk sağlam kayıttan %43 farklı = HUD yazıları karışıyor, konsola hiçbir şey yazılmadan), **yeni derlemede 0 bulgu** (üst çubuk farkı 0). Ekran görüntüleri: `qa/raporlar/ekranlar-duzeltme/C05-*`. WebSocket mutantı (M10) izleme açıkken YAKALANDI, kapalıyken KAÇIRDI (denetim gerçekten ayırt ediyor).
- **Denetimin denetimi:** statik 30 / 30, paket içeriği 30 / 30 (7 bozma denemesi 7 / 7 yakalandı), kapı kararı 16 / 16, kara kutu bozuk HTML'ler (M1–M10; yeni M10 sınandı).
- **Statik denetim, gerçek depoda:** ENGEL 0, YÜKSEK 0, DÜŞÜK 2 (bilinçli tanı `print()` satırları), kullanıcı işi 12 (hesap, imza, ses kaynağı …).
- **Paket içeriği (gerçek çıktılarda):** Linux `.pck`, **gömülü PCK'li exe (gerçek Godot çıktısı)**, macOS zip'i, web zip'i: 559 dosya taranan, yasak içerik / sızan sır yok; içinde geçen harici adresler yalnız sertifika / üst veri adresleri (ve ses dosyasındaki Suno adresi: yukarıdaki karar notu).
- Önce / sonra görüntüler (`qa/raporlar/ekranlar-duzeltme/`): öğretici DEPO adımında şerit üstte (A-07), gün sonu itibar yazısı sağ üstte (B-02, tr + fr), tür bozuk kayıt eski / yeni (C-05).

**Ekonomi etkisi:** yok. Para, sabır, stok kuralları ve rastgele sayı tüketimi aynı (yalnız yazılar, yerleşim, doğrulama ve araçlar); usta bot 10 koşuda 20. turla **birebir aynı gün kayıtları** verdi (ayrıntı ECONOMY.md "21. tur").

**Bilerek yapılmayanlar:** B-01 / B-11 (telefon dokunma hedefi ve yazı boyu: gerçek cihaz olmadan oyun sahnesi girdisine dokunmadım), B-09 (şerit sınırı rastgele sayı çekimini değiştirir), A-01 ceza oranları ve C-03 yayında geliştirici paneli (sana soruldu), yeni çizim dosyası yok, `art/konsept_cizim` silinmedi (hâlâ yanıt bekliyor).

**Geri alma:** oyun değişiklikleri küçük commit'ler (`b9dab10`, `8bff2f8`, `4bdfa1e`, `ce2f227`, `bee9246` …); `qa/` ve `tools/paketle.sh` oyuna dokunmaz, tek başına silinebilir.

## Yirmi ikinci tur (2026-12-04): et / patates görünümü, sokak katmanı, şemsiye, döner standı, slash, serbest mod, geliştirici paketleri

Kullanıcı (6 ekran görüntüsüyle): "uçan et parçaları hiç ete benzemiyor, cip gibiler; ayrıca dev konsolu nerde, T basınca açıyorduk önceden ama şimdi olmuyor; arkaplandaki insanlar eşyaların üstünden yürüyormuş gibi görünüyor; şemsiye halen olmamış; patates görüntüsü hiç patates gibi değil, uçları çok sivri; kestiğimiz bıçak güzel değil, açısı da iyi değil, bıçağa bile gerek yok basılı tutup kesebiliriz; patates havaya biraz daha kalksın; patates keserken güzel slash kesme efektleri olsun; bir de hiç icra vs olmadan direkt oynayabildiğimiz bir mod olsun: icra yok, sadece müşteriler, upgradeler vs; döner standa iyi oturmuyor." Sekiz iş; **hepsi salt görsel / araç işi ya da ayrı bir EK mod**: ana oyunun kuralları, ekonomisi ve rastgele sayı akışı değişmedi (usta bot 10 / 10 birebir aynı).

**1. Uçan et parçaları ete benziyor** (`remake_gorsel.gd`: `SERIT_*`, `_serit_h`, `_serit_uret`). Eski şerit düzgün, simetrik, açık sarı-altın bir yapraktı (kızarmış patates çubuğu gibi okunuyordu: ortalama parlaklık 0,57, parlak piksel %37). Yeni şerit döner eti: koyu kızıl-kahve (parlaklık 0,34), kavrulmuş koyu kabuk kenarı (%29 koyu piksel), gövdede lif çizgileri, üstte yer yer yağ parlaması, yırtık / oynak kenar, ara sıra kavrulmuş nokta. Sabit tohumlu sin-hash: oyunun rastgele sayısına dokunmaz.

**2. Geliştirici konsolu / T tuşu.** Kök neden: panel yalnız geliştirme derlemesinde açıktır (`__DEV_BUILD = (debug derleme ya da WebOrtam.dev_istek()) ve --test değil`); 21. turda ürettiğim web / Windows / Linux / macOS **yayın** paketlerinde bilerek kapalıdır (kapalı olması doğru davranış; T'nin eskiden açıldığı sürüm büyük olasılıkla editör / debug ya da `-dev.html` derlemesiydi). Çözüm: `tools/paketle.sh` artık her masaüstü arşivinin yanına **`-DEV` kopyası** (aynı arşiv + `dev.txt`) ve `…-web-DEV.html` üretir; masaüstünde panel, çalıştırılabilir dosyanın yanında `dev.txt` bulununca açılır (`WebOrtam.dev_isaret_var`, macOS'ta `.app`'in yanında; komut satırı gerekmez). Yayın paketlerinde `dev.txt` YOK; `-DEV` dosyaları yalnız test içindir (PAKETLEME.md, YAYIN.md, `PAKET-RAPORU.md` bunu yazar). `tests/dev_konsol.gd`: marker 5 senaryoda (yok / var / başka klasör / macOS `.app` / silinince) sınanır.

**3. Yayalar sokak eşyalarının arkasından yürür** (`rendering/street_draw.gd`). Kök neden: yayalar kaldırımın kenarında (`walkY` 89) yürür, sokak eşyaları (lamba direği, posta kutusu, ağaç gövdesi, trafik ışığı) bir piksel önde (taban 90) durur; ama yayalar eşyalardan SONRA çizildiği için eşyaların üzerinden geçiyordu. Yaya döngüsü `f_drawStreetProps`'tan önceye alındı. Test (`sokak_doner_visual`): esyalı kare (B) ile esyasız kare (C) farkı "eşya maskesi"dir (yalnız iç pikseller; kenar yumuşatması sayılmaz); yayalı kare (A) ile B maskede AYNI olmalı. Eski sırada 4 eşya × 2 yönde 10-151 maske pikseli ezilirdi, yenide 0.

**4. Şemsiye.** Eski Blender sapı kafanın ortasından geçiyor (kişiye saplanmış gibi), 0,6 px koyu çizgi 1× ölçekte kayboluyor, kubbe havada asılı duruyordu. Şimdi kişi şemsiyeyi **önünde** tutar: kubbe yöne 2,5 px kayar, sap açık tahta tonlu (1 mantık px, ışık + gölge çizgisi, dikey 9,5 px), eli kavrar, altında J tutamak (`_semsiye_sap`). Test: iki yönde sap ≥ 2 HD px kalınlıkta / ≥ 16 HD px boyunda ve kişinin ortasından ≥ 4 HD px uzakta; şemsiyesiz yayada aynı ölçüm boş (ayırt edici).

**5. Patates patatese benziyor** (`tools/patates_yenile.py`, atlas `tezgah` `patates_2..11`, `tezgah2` `patates_butun`). Eski Blender patatesi iki ucu sivri limon / rugby topuydu (uçtan %8 içeride kalınlık %28-42). Yeni sprite'lar AYNI dikdörtgenlerde ve AYNI sabit noktalarla (`atlas.json` değişmez) yeniden çizildi: yumurta (hafif böbrek) gövde, kahverengi-altın kabuk, gözler, parlak noktalar, koyu kontur; kesilen parçalarda kesik yüz krem renkli, kabuk halkalı elips (uçtan %8 içeride kalınlık %52-82). Üretici tekrarlanabilir (sabit tohum), `--onizleme KLASÖR` atlasa dokunmadan önizleme sayfası verir. Test: `tests/et_patates_doku.gd`.

**6. Bıçak kalktı, basılı tutarak kesme + slash + daha yüksek patates.** Kesme zaten basılı tutarak çalışıyordu (`chopT`, tahtada basılı tut); tahtadaki gri satır resmi (açısı da kötüydü) artık çizilmez (yalnız `kesme_efekt` kancası kapalıysa eski hâl). Yerine her vuruşta: yarım ay "slash" parıltısı (üç kat: geniş yumuşak, altın orta, beyaz çekirdek; baş hızla ilerler, kuyruk geriden gelir), vuruş noktasında dört kollu yıldız, 5 kıvılcım (`f_kesimKivilcim`; yalnız gerçek vuruş yolunda), yön her vuruşta değişir. Patates daha yükseğe uçar: `KD_KALDIR` 96 → 134, `KD_TAVAN` 14 → 20 (havada asılı kaldığı yükseklik ~6-9 px → ~11-16 px). Dokunma alanı / ilerleme / süre aynı. Testler: `kesme_efekt` (slash durumu 7 kontrol + yeni tavan bandı), `kesme_efekt_visual` (slash izleri, satır çizilmez, kanca kapalıyken eski hâl).

**7. Döner standa oturuyor** (`rendering/food/spit_draw.gd`). Mil üstteki büyük plakadan başlıyor ama etin üstündeki 8 px havada duran küçük plaka koniye değmiyor, koninin alt ucu da tepsinin üstünde asılı duruyordu. Şimdi **baskı plakası** etin kırmızı kapağının üstüne oturur (boyun halkası + plaka, ışık üstte / gölge altta) ve et azaldıkça onunla iner; **alt tutucu kup** koninin sivrilen alt ucunu tutar (kup koniyi izler, altında mil tepsiye iner). Test: 3 kütlede (tam / yarım / az kalmış) palet pikselleri; eski küçük plaka yeri boş.

**8. SERBEST MOD** (başlıkta NORMAL | SERBEST; kullanıcı: "icra yok, sadece müşteriler, upgradeler vs"). Ana oyun AYNEN kalır (kullanıcının "rahat değil, süreye karşı yarış" yönü korunur); serbest mod EK modtur: borç 0, icra / ihtar / kepenk mühürü yok, borç hikâyeleri ve 3 borç başarımı yok, prolog yok (ilk gün kartı "SERBEST MOD"), hijyen cezası kasadan, HUD'da yeşil SERBEST etiketi, **AYRI kayıt yuvası** (ana kayda dokunulmaz). Müşteriler, tarifler, yükseltmeler, şubeler, rakip, hava, hırsız, müfettiş, itibar, seri aynı. Ayrıntılı tablo ve verilen kararlar: [ECONOMY.md](ECONOMY.md) "22. tur". Başlıkta ana düğmeler 16 mantık px aşağı kaydı (seçici için yer); seçici ana düğmelerden SONRA çizilir (kumandada ilk hedef BAŞLA / DEVAM ET kalır); kayıt varken (düğmeler çok) açıklama satırı çıkmaz (alt şeride binmesin: 4 dilde / 3 en-boy oranında ekran görüntüsüyle bakıldı).

**Doğrulama**

- **Usta bot, normal mod, 10 koşu** (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 21. turla 10 / 10 birebir aynı** (MD5). Görsel işlerin hiçbiri oyun mantığına / rastgele sayıya dokunmadı. **Son commit (`61471db`, kapıdan geçen paketlerin kodu) üzerinde yeniden koşuldu: aynı sonuç, 10 / 10.**
- **Usta bot, serbest mod (`--serbest`), 4 koşu:** taze 20 gün × 2 tohum, 11. günden 12 gün (icra günleri 13. / 20. dahil), tam yükseltme gün 60-63: betik hatası 0, ihlal 0; hiçbir gün kaydında `icra` yok, birikim 0, borç 0 (bot her karede "borç / icra oluşmadı" denetler). Son commit üzerinde yeniden koşuldu (taze 20 gün, 11. günden 12 gün): betik hatası 0, ihlal 0, `icra` yok, birikim 0.
- **Yeni testler:** `serbest_mod` (48 kontrol), `et_patates_doku` (63), `sokak_doner_visual` (GPU, 65). **Güncellenen:** `kesme_efekt` (slash durumu 7 + yeni tavan bandı 11-17 px), `kesme_efekt_visual` (slash izi, satır çizilmez, kanca kapalıyken eski hâl, 55 kontrol), `dev_konsol` (marker, 377), `regression` / `platform_visual` (BAŞLA artık sabit koordinat değil hedef listesinden bulunur: başlıkta seçici var), `usta_bot` (`--serbest` + serbest değişmezleri).
- **Bozma denemeleri (kaçan 0):** serbest mod 15 / 15 (icra koruması, ceza borca, borç başarımı, kayıt yuvası, kayda alan yazılmaması, mantık alanı doğrulaması, yüklemede borç sıfırlama, düğme, açılışta mod, BAŞLA taze oyun, ceza kasadan, mod geçişinde bellek sızıntısı, geçişte gün içi anlık görüntü silinmesi, gün kartı yazısı), slash / yükseklik 5 / 5 (slash doğmaz, eski yükseklik, slash silinmez, slash çizilmez, satır geri gelir), geliştirici paketi 2 / 2 (isaret bulunmaz, `dev_istek` isareti dinlemez); `sokak_doner_visual` eski sokak sırası + eski şemsiye + eski döner standıyla **37 hata** verir (8 katman + 2 şemsiye + 27 döner); `et_patates_doku` eski et şeridi + eski atlaslarla **17 hata** verir. İlk turda 5 bozma "kaçtı" göründü: 4'ü betik hatasıyla düşen test (çıkış kodu 0 sayılmıştı; `hepsi.sh` bunu HATA sayar, bozma aracı da düzeltildi), biri eşdeğer bozma (yalnız `KD_KALDIR`, tavan yükseldiği için birikimli vuruşlar yine > 11 px) — ikisi birlikte eski değerlere çekilince yakalandı.
- **Tam test seti (paralel koşucu, 96 sonuç):** ilk koşuda 90 geçti, 6 sorunlu: `module_snapshot` (beklenen: başlık seçicisi + döner standı + sokak sırası piksel hash'leri ve `save` satırı; **5 sahnenin oyun durumu rastgele sayı dahil aynı**; eleme deneyi: döner / sokak / başlık / kayıt değişiklikleri geri alınınca 6 / 6 birebir → referans bilerek yenilendi, 12 satır), `platform_input` + `regression` + `platform_visual` (başlıkta ilk kumanda hedefi artık seçici değil BAŞLA / DEVAM ET; sabit koordinat yerine hedef listesi), `sprite_equivalence` + `web_ortam` (yalnız anlık kopyada eksik `artifacts/` alt klasörleri / `exports/.gdignore`; ana ağaçta geçti). Hepsi düzeltildi / yeniden koşuldu.
- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `61471db`):** statik denetim ENGEL 0 / YÜKSEK 0 / ORTA 0 / DÜŞÜK 2 (bilinçli tanı `print()` satırları); gerçek Chromium'da kara kutu 14 kontrol: ENGEL 0, YÜKSEK 0, ORTA 0, DÜŞÜK 0 (855 sn); `tests/hepsi.sh` sırayla **96 / 96, HEPSI GECTI**; karar: **iç deneme paketi GEÇTİ, yayın adayı eşiği GEÇTİ** (kullanıcı işleri kapıyı kapatmaz). Aynı koşuda 4 paket (web, Linux, Windows, macOS) ve her biri için `-DEV` kopyası üretildi, 4 paketin PCK içeriği "TEMİZ", SHA-256 yazıldı (`exports/paketler/1.0.0/`; sürümlenmez). Ağaç temiz. (Kapının ilk iki koşusu bilerek durduruldu: kara kutunun BAŞLA tıklaması ve mod geçişi sızıntısı, yukarıdaki iki hata.)
- **Gerçek tarayıcıda (Chromium / SwiftShader, üretilen paketlerle):** `…-web-DEV.html`'de **T tuşu TEST PANELİ'ni açar** (tüm düğmeler, sağ üstte DEV düğmesi); yayın `…-web.html`'inde T hiçbir şey açmaz ve DEV düğmesi yoktur (kontrol); iki dosya yalnız `window.DONER_DEV = true` satırıyla ayrılır (44 bayt). **Serbest mod akışı** yayın HTML'inde: SERBEST seç → BAŞLA → oyunda borç kutusu yerine yeşil SERBEST etiketi; sayfa yenilenince seçili mod hatırlanır. Paketlenmiş Linux ikilisi (yayın ve DEV arşivi) sanal ekranda açıldı, oyun günü çizildi (`--olcum 300`: ≈ 8,0 ms / kare, çıkış 0); Windows ve macOS PCK'leri Linux motorunda 120 kare hatasız yüklendi. `dev.txt` yürütülebilir dosyanın yanında olarak 3 `-DEV` arşivinde (Windows, Linux, macOS `.app`'in yanında) doğrulandı, yayın arşivlerinde yok. **Denenmemiş:** yerel Windows / Linux / macOS ikilisinde T tuşunun kendisi (bu ortamda tuş gönderecek araç yok; marker mantığı `dev_konsol` testinde 7 senaryoda, tarayıcı karşılığı gerçek tarayıcıda sınandı).
- **Ekran görüntüleriyle:** başlık 4 dilde (tr, de, fr, pt) ve 3 en-boy oranında (16:9, 20:9, 4:3), kayıtlı / kayıtsız, serbest / normal; sokak (güneş + yağmur), döner standı 3 kütlede, patates sprite'ları, uçan et, slash kare serileri (`$SP/galeri`; `tools/ekran_senaryo.gd` yeni senaryolar: `baslik`, `serbest_giris`, `sokak`).

- **Kalite kapısının ilk koşusu ve kendi gözden geçirmem iki gerçek hata buldu (ikisi de düzeltildi, testli):** (1) kara kutunun sabit BAŞLA tıklaması `(480, 297)` başlıktaki mod seçici yüzünden düğmenin 1,5 px üstüne düşüyordu → oyun başlamıyor, sonraki "ATLA" tıklaması TAM EKRAN düğmesine denk gelip tarayıcıyı tam ekran yapıyor ve `K-COZUNURLUK` ENGEL veriyordu; tıklama `(480, 314)` oldu (kayıtsız BAŞLA ve kayıtlı DEVAM ET'e aynı anda denk gelir), `K-AKIS` / `K-KAYIT` / `K-DOKUNMA` temiz. (2) **Mod geçişinde bellek sızıntısı:** serbest oyundan ana menüye çıkıp NORMAL'e geçince (ana yuvada kayıt yokken) BAŞLA'ya basmak, borçsuz ve serbest oyunun gününü / yükseltmelerini taşıyan bir "ana oyun" başlatırdı (bellekteki ilerleme olduğu gibi kalıyordu; DEVAM ET'te de kayda girmeyen alanlar sızardı). Artık mod değişince bellek taze kurulur (`session_system.f_ilerlemeSifirla`; kayıtlara ve gün içi anlık görüntülere dokunmaz, ikisi de testlidir). Ayrıca serbest modun gün giriş kartı (gün ≥ 2) "Borç bitti — dükkân tamamen senin!" diyordu; artık "borçsuz • icrasız" der (ana oyunda borç gerçekten bittiyse eski yazı aynen durur).

**Ekonomi etkisi:** normal modda yok (yukarıdaki 10 / 10 birebir). Serbest mod ayrı bir mod: [ECONOMY.md](ECONOMY.md) "22. tur".

**Senin kararın / not (benim varsayımlarım):** (1) Serbest modda hijyen cezası kasadan düşer (borç yok), kasa eksiye inmez; (2) 3 borç başarımı serbestte açılmaz; (3) serbest mod ayrı kayıt yuvası kullanır; (4) başlıktaki ana düğmeler 16 mantık px aşağı kaydı (seçici için yer; BAŞLA'nın sabit koordinatını varsayan testler hedef listesine geçirildi); (5) "bıçak" derken tahtadaki gri satırı anladım ve kaldırdım; **dönerin bıçağı** (kesme animasyonu, 20.-21. tur) aynen duruyor — onu da mı kaldıralım istersen söyle; (6) şemsiye / döner plakası / slash kodla üretildi (yeni çizim dosyası yok; patates atlasları `tools/patates_yenile.py` ile yeniden üretildi, `art/konsept_cizim` silinmedi, hâlâ yanıt bekliyor).

**Bilerek yapılmayanlar / dürüst sınırlar:** serbest modda BAŞARIM ekranında "BORÇ" grubundaki 5 rozet (İlk Taksit, Faiz Eriyor, Yarı Yolda, Babanın Borcu, Erken Kapanış) kilitli görünmeye devam eder ve açılamaz (grubu gizlemek ekranın satır düzenini her modda değiştirirdi; istersen gizleriz); gerçek telefonda / Steam Deck'te denenmedi (dokunma hedefi B-01 açık); Android / iOS paketleri bu ortamda üretilemez; `-DEV` paketleri yalnız test; fritöz sepeti sıralaması (B-06) hâlâ bilinen madde; şemsiyenin kubbesi hâlâ Blender parçası (yalnız sap + konum kodla), istersen kubbe de kodla çizilir.

**Geri alma:** her iş ayrı commit; serbest mod `git revert` ile tek commit'te kalkar (kayıt yuvaları ayrı olduğu için ana kayıt etkilenmez); `-DEV` yalnız `paketle.sh` + `web_ortam.gd` küçük dalıdır; patates atlasları eski halleriyle geri alınabilir (`git checkout <önceki> -- assets/remake/tezgah*/atlas.png`).

## Yirmi üçüncü tur (2026-12-04): serbest mod KİLİTLİ başlar, hikâye (borç) bitince açılır

Kullanıcı: "serbest mod direkt açık olmasın, hikâye modunu yani normal modu bitince açılsın, şimdilik kilitli kalsın." Tek iş; ana oyunun hiçbir kuralı değişmedi.

**1. Kilit** (`systems/session_system.gd`, `core/game_state.gd`, `systems/save_system.gd`). Serbest mod artık **kilitli başlar**. Açılma koşulu: **ana oyunda borç tamamen ödenmiş (`debt = 0`, serbest oyun değil)** — oyunun kendi bitiş koşulu (kutlama + kapanış hikâyesi). Koşulu "kapanış hikâyesi görüldü" yapmadım çünkü hikâye atlanabilir (ATLA) / yarıda bırakılabilir; borç 0 her yoldan geçer. Tek kapı `save_system.f_saveAll`: gün sonu son taksit, elle son ödeme (BORÇ ÖDE) ve geliştirici "SIFIR" aynı yerden geçtiği için üç yolu tek satır kapsar. **Kalıcı:** ayrı anahtar `doner_serbest_acik`; YENİ OYUN / kayıt silme kilidi geri kapatmaz. Açılışta eski sürümde hikâyeyi bitirmiş ana kayıt (borç 0, serbest işaretsiz) da kilidi açar (duyurusuz). Kilitliyken `f_modSec(true)` reddedilir (`false` döner, mod / kayıt yuvası / `doner_mod` değişmez) ve açılışta hatırlanan `doner_mod = serbest` yok sayılır (kayıtlara dokunulmaz; kilit açılınca seçim geri gelir). Ana yuvada duran "serbest" işaretli kayıt, serbest yuvanın borç 0'ı, bozuk / metin borç değeri kilidi **açmaz**.

**2. Arayüz.** Başlıkta SERBEST düğmesi **yerinde** (yerleşim aynı: kara kutunun BAŞLA / DEVAM ET tıklaması etkilenmez, açık / kilitli dikdörtgenler testle eşit) ama soluk + asma kilit; etiket (dilden dile uzar: "FREE PLAY") kilitle birlikte ortalanır. Dokununca "bad" sesi: kayıt yokken altındaki kalıcı ipucu satırı ("Serbest mod: hikâyeyi bitirince açılır") vurgulanır, kayıt varken (yer yok) 2 sn'lik baloncuk çıkar. Kumanda hedefi aynı etiketle ("SERBEST") kayıtlı kalır. **Borç bitti kartı** (kutlama, DEVAM ET'ten önce, atlanamaz) kilit YENİ açıldıysa "SERBEST MOD AÇILDI / Başlık ekranından seçebilirsin." yazar (koyu zeminli; ikinci kez bitirenlere ya da eski kayıt taramasına tekrar yazılmaz). 3 yeni dize × 5 dil (en, de, fr, es, pt).

**3. Yolda bulunan, önceden var olan hata (düzeltildi).** Borç bitti kartında Baba portresi iki metin satırının yanındaydı; EN / DE / FR / ES / PT'de ilk satır (215-261 px) portrenin altına giriyordu ("You paid off…" → "u paid off…", fr satırı portre boşluğuna sığmıyordu). Portre satırların **altına** (y+62, DEVAM ET'in soluna) indi; 6 dilde ekran görüntüsüyle kontrol edildi.

**4. Geliştirici.** Konsolda borç satırına "SERBEST: KİLİTLİ / AÇIK" düğmesi (hikâyeyi oynamadan denemek ya da kilitli görünümü yeniden görmek için; serbest oyun sürerken kilitlemeyi reddeder). "SIFIR" (borç) ana oyunda hikâyeyi bitirir, kilit de açılır. `tests/usta_bot.gd --serbest` ve `tools/ekran_senaryo.gd --serbest 1` önce kilidi açar; yeni ekran senaryoları: `baslik --acik 1 --ipucu 1`, `borc_bitti`.

**Doğrulama**

- **Yeni / güncellenen testler:** `serbest_mod` 48 → **98 kontrol** (varsayılan kilitli; başlık ekranı kayıtlı / kayıtsız: dikdörtgenler açık ve kilitli durumda **aynı**, ipucu, dokunuş modu değiştirmez; açılma koşulları: gün sonu son taksit, elle son ödeme, 1 $ kalınca açılmaz, bozuk borç türleri, serbest oyun / serbest yuva / bozuk JSON / ana yuvada serbest işaretli kayıt açmaz; kalıcılık: YENİ OYUN kapatmaz, yeni oturum açık gelir; borç bitti kartı duyurusu ve DEVAM ET); `dev_konsol` 377 → **462** (kilit düğmesi aç / kapat, serbest oyun sürerken reddeder, panelin içinde ve diğer düğmelerle çakışmaz, SIFIR kilidi açar). `module_snapshot` referansında **yalnız `title` piksel özeti** değişti (kilitli düğme); **eleme kanıtı:** kilit açıkken 6 / 6 vaka eski referansla birebir aynı, yani başlıktaki tek fark kilitli çizim.
- **Bozma denemeleri (kaçan 0 / 25):** kilit koruması (`f_modSec`, `f_modYukle`), kalıcı yazım, kayıt kapısı, serbest oyunda borç 0, eşik (1 $), açılış taraması (serbest işaretli kayıt / tarama kapalı), başlıkta kilitli dalın olmaması, ipucunun açılmaması / hiç kaybolmaması, duyurunun olmaması / DEVAM ET'le kapanmaması, `serbest_yeni` işareti, eski kayıt taramasının duyuru üretmesi, kilitli düğmenin kayması / kumanda hedefi olmaması / modu değiştirmesi, kalıcı ipucu satırının olmaması, sıfırlamanın kilidi silmesi, geliştirici düğmesi (aç / kapat / SIFIR). (hepsi `tests/serbest_mod` / `tests/dev_konsol` ile yakalandı.)
- **Usta bot, normal mod, 10 koşu** (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 22. turla 10 / 10 birebir aynı** (MD5). **Serbest mod (`--serbest`, önce kilit açılır), 3 koşu** (taze 20 gün, 11. günden 12 gün, tam yükseltme gün 60-63): betik hatası 0, ihlal 0, hiçbir gün kaydında `icra` yok, birikim 0.
- **Tam test seti (paralel koşucu, 96 sonuç):** ilk koşuda 92 geçti, 4 sorunlu: `module_snapshot` (beklenen, yukarıdaki), **`smoke` (gerçek hata, düzeltildi)**, `web_ortam` ve `sprite_equivalence` (anlık kopyada `exports/.gdignore` ve `artifacts/sprite-migration` olmadığı için; ana ağaçta geçti). GPU görsel testleri (16) ve 6 dilde yazı taşması ilk koşuda geçti.
- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `13c953c`):** statik denetim ENGEL 0 / YÜKSEK 0 / ORTA 0 / DÜŞÜK 2 (bilinçli tanı `print()` satırları); gerçek Chromium'da kara kutu 14 kontrol: ENGEL 0, YÜKSEK 0, ORTA 0, DÜŞÜK 0 (850 sn); `tests/hepsi.sh` **HEPSİ GEÇTİ** (düzeltmeden sonra tam set yeniden koşuldu); iç deneme paketi ve yayın adayı eşiği **GEÇTİ**; 4 paket + `-DEV` kopyaları üretildi, PCK içerik denetimi 4 / 4 TEMİZ, SHA-256 listesi tamam.
- **Gerçek tarayıcıda (Chromium / SwiftShader, üretilen paketlerle):** `…-web-DEV.html`'de başlıkta SERBEST kilitli, dokunmak modu değiştirmez; oyuna girip T → borç satırındaki "SERBEST: KİLİTLİ" düğmesine tıklayınca "SERBEST: AÇIK" olur; sayfa **yeniden yüklenince kilit açık kalır** (başlıkta SERBEST seçilir, "borçsuz • icrasız"). Yayın `…-web.html`'inde SERBEST kilitli, dokunuş etkisiz, geliştirici konsolu yok. Linux paketi çıkarılıp sanal ekranda 300 kare çalıştırıldı: çıkış 0, betik hatası 0 (kare süresi bu turda ölçülmedi; 22. turda ≈ 8,0 ms / kare). Windows ve macOS paketleri bu turda çalıştırılmadı (PCK içerik denetimi TEMİZ; 22. turda PCK'ler Linux motorunda 120 kare temiz yüklenmişti).
- **Kendi gözden geçirmemin / ilk koşunun bulduğu hatalar (hepsi düzeltildi):** (1) kilit simgesi ilk çizimde "SERBEST" yazısının ilk harfinin üstüne biniyordu (EN "FREE PLAY" daha da dar) → yüz etiketsiz çizilir, kilit + etiket **grup olarak** ortalanır; (2) `smoke` testi: başlık `game.controls`'a doğrudan erişiyordu, taban oyunda (`game_sprites`) bu alan yok → `game.get("controls")`; (3) kayıt yokken ipucu satırı ile baloncuk aynı yazıyı iki kez gösteriyordu → kayıt yokken yalnız satırın rengi vurgulanır, baloncuk kayıt varken çıkar; (4) borç bitti kartında portre / metin çakışması (yukarıda, önceden vardı).
- **Ekran görüntüleriyle** (kapı çıktısı dışında, oturum klasöründe): başlık kilitli / açık, kayıtlı / kayıtsız, ipucu, 6 dilden tr / en / de / fr, 16:9 / 4:3 / 20:9; borç bitti kartı 6 dilde (portre / metin çakışması önce-sonra, duyuru).

**Ekonomi etkisi:** yok (normal mod 10 / 10 birebir). Bkz. [ECONOMY.md](ECONOMY.md) "23. tur".

**Senin kararın / not (benim varsayımlarım):** (1) Açılma koşulu "borç tamamen ödendi"; kapanış hikâyesini izlemek şart değil. (2) Kilit kalıcı (YENİ OYUN geri kapatmaz). (3) Kilitli düğme gizlenmedi, görünür: oyuncuya hedef verir. (4) Kapanış hikâyesinin son düğmesi "SERBEST OYUN" (aynı kayıtta borçsuz devam) ile yeni "SERBEST MOD" (taze, ayrı kayıt yuvası) benzer adlar; istersen birini yeniden adlandırırım. (5) Geliştirici düğmesi yalnız DEV paketlerinde vardır.

**Bilerek yapılmayanlar / dürüst sınırlar:** gerçek 5.000.000 $ borcu oynayarak bitirmedim (bot 4-60 gün oynar); akış testlerde borç 50 $'a indirilip gerçek `f_endDay` son taksidi ve gerçek `branch_draw.f_payDebt` ile sınandı. Kapanış hikâyesi sahnelerinin kendisi (5-6 panel) değişmedi. Gerçek cihazda dokunmatik denenmedi; başlıkta kilitli düğmenin kumandayla odak / onay yolu kumanda hedefinin aynı etiketle kayıtlı olduğu testle doğrulandı ama gerçek kumanda denenmedi. BAŞARIM ekranındaki 5 borç rozeti (serbest modda) önceki turdaki gibi kalır.

**Geri alma:** iki commit (`b7f5697` kod, `429d285` test / araç / referans) `git revert` ile kalkar; kayıtlara dokunulmadığı için veri kaybı olmaz (açılmış kilit anahtarı `doner_serbest_acik` zararsız kalır).

## Yirmi dördüncü tur (2026-12-09): gün ortası kayıt KALKTI, Dayı'nın omuz / kol / el görünümü, GitHub araştırması değerlendirmesi

**Kullanıcı isteği (özet):** (1) "Devam et dediğimizde müşterilerin kaldığı yerden devam ediyor. Oyundan çıktığımızda o gün sayılmasın; oyunu tamamen kapatıyorsak gün bittikten sonra save alınsın, o save'den devam edelim; gün bitmeden kapatırsak kaldığı yerden değil günü baştan başlatalım." (2) "Dayanan omuz, kol ve el kötü": mesaj sesle yazılmış gibi; **Dayı'nın** (soldaki fesli usta) omuz / kol / el görünümü diye okudum, revize et. (3) GitHub'dan araştırma serbest (JoltPhysics, Effekseer, Forma…).

**1. Gün ortası kayıt YOK (11. turdaki "mobilde gün içi kayıt" kararının TERSİ).** Kural: gün sürerken (oyun / mola sahnesi) hiçbir ilerleme yazılmaz; uygulama sistemce kapatılsa, pencere / sekme kapansa ya da Mola > ANA MENÜ'ye çıkılsa o gün sayılmaz, **Devam Et günün BAŞINDAKİ giriş kartından başlar** (müşteri, kazanç, istatistik, şans günün başındaki haline döner). Kayıt noktaları: prolog sonu, gün sonu (`f_endDay`), dükkân eylemleri (geliştirme, ayarlar…), yeni gün (`f_gunBaslat`).

- `save_system.gd`: gün içi anlık görüntü (`gunici_kaydet / yukle`, 12 sn'lik zamanlayıcı, `GUNICI_ARALIK`) silindi; `f_saveAll()` oyun / mola sahnesinde (`session_system.f_gunIcinde`) hiçbir şey yazmaz (23. turdaki serbest mod kilidi açma kancası bu korumadan ÖNCE çalışır: gün ortasında borç 0 olursa kilit yine açılır, kayıt dosyası değişmez). `f_loadAndGo()` belleği soğuk açılış gibi kayıttan kurar (`f_bellegiKayittanKur`: aynı oturumda yarım kalan günün şans / motor / istatistik kalıntısı sızmaz), sonra giriş kartına gider. Eski sürümün yazdığı `…_gunici` anahtarı artık okunmaz, ilk Devam Et / Yeni Oyun / sıfırlamada silinir.
- **Ek düzeltme (ilk uygulamamın bulduğu gerçek hata):** yalnız "gün ortasında yazma" kuralıyla, gün sonu / dükkândayken çıkıp Devam Et yapan oyuncu **bitmiş günü baştan oynardı** (kazanç iki kez sayılırdı). Kayda `gunBitti` bayrağı eklendi: `f_endDay` açar, `f_gunBaslat` / `f_startDay` / sıfırlama kapatır, dükkân kayıtları da taşır; Devam Et `gunBitti` ise **dükkândan** (`f_dukkaninaDon`) sürer. Eski kayıtta alan yok → giriş kartı (kayıt gün başı sayılır). `KAYIT_MANTIK`'ta olduğu için bozuk tür atılır.
- `platform_game.gd`: `f_appPause()` yalnız dükkân / gün sonu / gece sahnesinde kaydeder (arka plana almak günü bellekte duraklatır, geri gelince sürer; yalnız uygulama sistemce öldürülürse gün kaybolur). Mola > **ANA MENÜ artık onay ister**: "DİKKAT! Çıkarsan bu gün sayılmaz; devam edince gün baştan başlar." — VAZGEÇ (molaya döner) / ÇIK (`f_gunuAt`: bellek kayıttan kurulur, müşteriler gider, ana menü). 6 dilde 5 yeni metin.
- Yeni oyunun ilk günü: prolog bitince bir kayıt yazılır (`f_proFinish`); 1. günü yarım bırakan oyuncu Devam Et ile 1. günü giriş kartından yeniden başlatır (prolog tekrarlanmaz).

**2. Dayı'nın omuz / kol / el görünümü yeniden yapıldı** (yeni çizim dosyası ya da dış varlık yok: kodla üretilen Blender hattı, `blender/models/dayi_hd.py`). Eski atlasta üç sorun vardı: (a) kol topu yeleğin omuz eğiminin DIŞINDA kalıp **basamak** yapıyordu; (b) kollar dümdüz boruydu (dirsek yok) ve **sol kesim kolu omzu 3 px aşağıdan** başlıyordu (kesim animasyonunda omuz sıçrıyordu); (c) eller dört ince boru + ayrı parmaktı (**tarak** gibi). Şimdi: omuz eklemi yeleğin omuz eğimine **teğet** oturur ve tüm kol pozları aynı omuz noktasını kullanır; dirsek yana kırılır, yen omuzda dolgun bilekte dar, iki yumuşak kıvrım, manşet korundu; el = avuç + bitişik hafif kıvrık farklı boylarda dört parmak + ayrı duran kalın başparmak, el yönü dirsekten bileğe. 40 kol katmanı iki ölçekte (1.0 ve servis bölmesindeki 0.82) yeniden üretildi; **kol dışındaki 23 parça mevcut atlastan bire bir korundu** (`atlas_karsilastir`: 23 / 23 aynı, yalnız 40 kol parçası değişti; yeni renderdaki 1-12 pikselli yazılım gürültüsü atlası oynatmasın diye). Render byte byte tekrarlanabilir. Önce / sonra oyun içi kareleriyle ve Dayı'nın bekleme animasyonu (çay yudumu, fes / bıyık hareketi) 24 karelik şeridiyle bakıldı.
- `tests/dayi_kol.gd` (206 kontrol, `hepsi.sh`'ta): atlasın yapısını kilitler (40 kol parçası, her iki ölçekte omuz hizası pozdan pozlara aynı, boşta kol yelekten taşmaz, sol / sağ ayna, ardışık kareler örtüşür). Eski atlasla koşunca yakalar (sol kesim omzu 57,0; dış kenar 49,5).

**3. GitHub araştırması: dürüst değerlendirme (hiçbir dış kod / varlık eklenmedi, `THIRD_PARTY_NOTICES` değişmedi).**

| Depo | Ne | Bu oyuna uygun mu? |
|---|---|---|
| JoltPhysics | 3B fizik motoru (C++) | Hayır: oyun 2B ve **deterministik** (bot günlükleri bayt bayt karşılaştırılıyor; uçan et / patates yayları elle belirlenmiş); Godot 4.4+ zaten Jolt'u 3B fizik seçeneği olarak yerleşik taşıyor, ayrıca depo çekmeye gerek yok. |
| Effekseer (+ EffekseerForGodot) | Parçacık / VFX aracı + Godot eklentisi (GDExtension) | Hayır: GDExtension web dışa aktarımında kırılgan (Godot belgeleri "extension support" / dlink şablonu ister; eklentinin belgelerinde web hedefi listelenmiyor) ve web tek dosyalı HTML paketimizin ana hedefi; üstelik yumuşak 3B / 2B parçacık stili 480×270 piksel sanat diliyle uyuşmaz. Mevcut efektler kodla, aynı görsel dilde (`kesme_efekt`, `ret_fx`, `modal_fx`). |
| Forma (wrong-nebula/forma) | Yapay zekâ ajanları için saf Rust, başsız (headless) çokyüzlü modelleme motoru + CLI + MCP sunucusu | Hayır, şimdilik: çok yeni (üçüncü taraf listelemelerine göre birkaç commit / yıldız), lisans kaynaklara göre MIT / GPL-3.0 diye çelişiyor (depoyu kendim açmadım), amacı başsız Blender'ın mesh / boolean / önizleme işini değiştirmek. Bizde zaten **Blender'ı Python modülü (`bpy`) olarak** koşan, hücre gölgeli + palet denetimli + kontur çizen çalışan bir piksel sanat hattı var (`blender/`); Forma bu son adımları (cel shading, palet, kontur, atlas) vermiyor, yani yerine geçmez. |

Faydalı çıkan şey yeni bir depo değil, mevcut hattın bu ortamda çalıştırılabilmesi: `bpy` (Blender Python modülü) kurulup `blender/models/dayi_hd.py` başsız koşturuldu; bu turda Dayı kolları bununla yapıldı. Kaynaklar: Forma özeti (<https://osrepos.com/repo/wrong-nebula-forma>, <https://github.com/wrong-nebula/forma>), Godot web dışa aktarma belgeleri (<https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html>), EffekseerForGodot belgeleri (<https://effekseer.github.io/Help_Godot/v4/en/introduction.html>).

**Kullanıcının sonradan gönderdiği listeler (Godot MCP sunucuları, Claude skill paketleri, piksel sanat araçları, "pixelfx") için ek değerlendirme:**

| Liste | Ne | Karar |
|---|---|---|
| Godot MCP sunucuları (`hi-godot/godot-ai`, `Coding-Solo/godot-mcp`, `IvanMurzak/Godot-MCP`) | Claude'u canlı Godot editörüne bağlar (sahne kurma, sinyal, çalıştırma); `godot-ai` MIT, yerel 8000 / 9500 portlu sunucu + editör eklentisi | Gereksiz: oyun kod ağırlıklı (sahne sayısı çok az), bu ortamda canlı editör yok; testler, ekran görüntüleri, içe aktarma ve paketleme zaten başsız komut satırıyla koşuyor. Projeye üçüncü taraf eklenti ve yerel sunucu portu eklemek yalnız saldırı yüzeyi getirirdi. |
| Godot skill paketleri (`alexmeckes/godot-claude-skills`, `Randroids-Dojo/Godot-Claude-Skills`) | GDScript / sahne bilgisi, GdUnit4, web dışa aktarma | Gereksiz: kendi 97 sonuçluk test setimiz ve paketleme / kalite kapımız var; üçüncü taraf istem içeriği güvenilmeyen veri sayılır, kurulmadı. |
| Piksel sanat araçları (`pixel-art-mcp`, `codixel`, `2D-Pixel-Skill`, `pixel-plugin`, `aseprite-mcp`, `pixel-mcp`, `pixel-art-studio`, SpriteCook) | Kodla / Aseprite ile piksel çizim; SpriteCook barındırılan, hesap + kredi isteyen bir servis | Hayır: karakterler zaten Blender → hücre gölgeli → palet denetimli → kontur hattıyla üretiliyor ve elle çizim varlık eklenmiyor (stil birliği); Aseprite kurulu değil (ücretli), SpriteCook proje içeriğini dış servise gönderir (izinsiz yapılmaz). `davidkim9/pixel-art-mcp` deposunu aramayla doğrulayamadım (benzer adlı başka projeler var). |
| "pixelfx" / hazır piksel efekt paketleri | Kare dizisi efekt paketleri (Pixel FX Designer paketleri CC0 / CC-BY karışık listeleniyor; Godot varlık kütüphanesinde "SpriteVFX Pixel Effects Demo" MIT; tek bir resmi "PixelFX" deposu bulunamadı) | Şimdilik eklenmedi: mevcut efektler kodla ve oyunun paletiyle üretiliyor (belirlenimli, testli); dışarıdan hazır kare dizisi farklı palet / stil getirir, lisans bildirimi gerektirir. Hangi efektin zayıf göründüğü söylenirse (buhar, kıvılcım, konfeti…) aynı dilde kodla eklenir. |

Kaynaklar: [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai), [Godot varlık kütüphanesi: Godot AI](https://godotengine.org/asset-library/asset/5050), [codixel (dizin kaydı)](https://skillsllm.com/skill/codixel), [SpriteCook for Claude](https://www.spritecook.ai/claude), [SpriteVFX Pixel Effects Demo](https://godotengine.org/asset-library/asset/5581), [Pixel FX Pack (OpenGameArt)](https://opengameart.org/content/pixel-fx-pack), [Godot Pixel Renderer (3B → piksel araç seti)](https://80.lv/articles/free-open-source-3d-to-pixel-art-toolkit-for-godot).

**Doğrulama**

- **Yeni / güncellenen testler:** `gun_ortasi_cikis` **40 kontrol** (gün ortasında yazmama, kapat / aç → giriş kartı, ANA MENÜ onayı VAZGEÇ / ÇIK, gün sonu → dükkân, yeni gün, eski kayıt, serbest yuva, DEVAM ET'in belleği kayıttan kurması, `f_startDay` bayrağı); `dayi_kol` **206 kontrol**; `platform_input` 85 (arka plana alma: gün ortasında yazmaz, dükkânda yazar); uyarlanan testler: `fritoze_koy`, `ucan_patates`, `tarif`, `bahis_hedef`, `hikaye`, `icra`, `itibar`, `soak`, `module_services`, `module_snapshot`. `module_snapshot` referansı **bilinçli yenilendi**: 5 piksel / durum karesi bire bir aynı, save JSON'unda yalnız yeni `gunBitti: false` anahtarı (eleme kanıtı).
- **Bozma denemeleri (20 deneme):** **19 yakalandı, 1 eşdeğer** (`f_appPause` kapısı + `f_saveAll` kapısı çift koruma; ikisi birlikte kaldırılınca yakalanır). İlk koşuda iki yaşayan mutant çıktı (Devam Et belleği kayıttan kurmaz; `f_startDay` `gunBitti`'yi kaldırmaz): ikisi için kontrol eklendi, yeniden koşunca yakalandı.
- **Usta bot, normal mod 10 koşu** (taze 12 gün × 3 tohum, yavaş × 3, tam yükseltme gün 60-63 × 2, Demirkent × 2): betik hatası 0, ihlal 0, gün kayıtları **23. turla 10 / 10 birebir aynı** (MD5). **Serbest mod 3 koşu:** hata 0, ihlal 0, `icra` yok, günlükler 23. turla aynı. Ekonomi etkisi yok.
- **Tam test seti (paralel koşucu, 96 sonuç):** ilk koşuda 94 geçti, 2 sorunlu ve ikisi de düzeltildi: `module_snapshot` (beklenen, yukarıdaki) ve `platform_input` (arka plana almak gün ortasında yazmıyor; test yeni kurala uyarlandı).
- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `9c466b4`, temiz ağaç):** statik denetim ENGEL 0 / YÜKSEK 0 / ORTA 0 / DÜŞÜK 2 (bilinçli tanı `print()` satırları); gerçek Chromium'da kara kutu: ENGEL 0, YÜKSEK 0, ORTA 0, DÜŞÜK 0 (851 sn); `tests/hepsi.sh` **HEPSİ GEÇTİ**; iç deneme paketi ve yayın adayı eşiği **GEÇTİ**; 4 paket + `-DEV` kopyaları, PCK içerik denetimi 4 / 4 TEMİZ. (Kapı koşusu bir konteyner yeniden başlatmasıyla yarıda kesildi, baştan koşuldu.)
- **Gerçek tarayıcıda (Chromium / SwiftShader, üretilen `…-web-DEV.html`):** prolog sonunda, gün ortasında (10 sn oyun) ve sayfa yeniden yüklenip DEVAM ET'e basıldıktan sonra `records.json` **SHA-256 aynı** (kayıt gün ortasında değişmedi); DEVAM ET günün giriş kartına ("DÜKKÂNI AÇ") döndü, oyun / mola sahnesine değil. 25. gün / tam yükseltmeli kayıtla DEVAM ET → giriş → oyun açıldı (konsol hatası 0) ve Dayı yeni kollarıyla (fes / bıyık hareketi dahil) göründü.
- **Ekran görüntüleriyle** (oturum klasöründe): ANA MENÜ onay paneli tr / de, Dayı önce / sonra (oyun içi, 4×), Dayı bekleme animasyonu 24 kare, mola paneli.

**Ekonomi etkisi:** yok (normal mod 10 / 10 birebir). Bkz. [ECONOMY.md](ECONOMY.md).

**Senin kararın / not (benim varsayımlarım):** (1) "Oyundan çıkmak" = uygulamayı / sekmeyi kapatmak, ANA MENÜ'ye çıkmak, uygulamanın sistemce öldürülmesi; **arka plana almak** (telefonda ana ekrana gitmek, sekme değiştirmek) çıkış sayılmadı, geri gelince gün sürer. Telefon araması / bildirim yüzünden gün kaybı sinir bozucu olur diye böyle yaptım; istersen arka plana almayı da "gün gitti" yaparım. (2) Yeni oyunun ilk gününü yarım bırakan oyuncu 1. günü giriş kartından yeniden başlatır (prolog tekrarlanmaz). (3) Gün sonu ekranında kapatıp açınca dükkândan devam edilir (gün sonu özeti tekrar gösterilmez; TAMAM'a basılmamış hikâye kartı bir sonraki gün sonunda gösterilir, kaybolmaz). (4) "Dayanan omuz" = Dayı'nın omuzu diye okundu; müşteri / Baba görselleri değişmedi. (5) 23. turdan kalan sorular hâlâ açık: serbest mod kilidi "borç bitti" mi "kapanış hikâyesi izlendi" mi; "SERBEST OYUN" (hikâye sonu düğmesi) ile "SERBEST MOD" adları; döner bıçağını kaldırma; serbest modda 5 BORÇ rozeti ve cezaların kasadan kesilmesi; `art/konsept_cizim` silme önerisi.

**Bilerek yapılmayanlar / dürüst sınırlar:** gün sonu → kapat → DEVAM ET → dükkân akışı gerçek tarayıcıda uçtan uca beklenerek denenmedi (tam gün yazılım GL'de dakikalar sürer); mantık testi ve soğuk açılıştan dükkân çizim probu (300 kare, hata 0) ile doğrulandı. Gerçek telefonda "uygulamayı öldür" denenmedi (işletim sistemi davranışı). Dayı'nın kolları ekran görüntüleriyle ve atlas yapı testiyle doğrulandı; "daha güzel" olması zevk meselesi, beğenmezsen tek tek ayarlanabilir (omuz noktası, dirsek kırılması, el biçimi `blender/models/dayi_hd.py` başında sabitler).

**Geri alma:** üç kod commit'i (`17a5af9` gün ortası kayıt, `414ef32` Dayı kolları, `9c466b4` belgeler / test) `git revert` ile kalkar. Gün ortası kayıt geri alınırsa eski `gunici` anahtarı yazılmaz hale geldiği için veri kaybı olmaz; yeni `gunBitti` alanı eski sürümde yok sayılır.

## Yirmi beşinci tur (2026-12-09): pixelfx ödül efektleri

**Kullanıcı isteği (özet):** "pixelfx var ayrıca" + bağlantı <https://github.com/patch-gg/pixelfx>. 24. turda bu adla tek bir resmi depo bulamamıştım (hazır efekt paketleri çıkmıştı); bağlantı geldi, depo okundu ve kullanıldı.

**pixelfx nedir:** [Patch](https://patch.gg)'in MIT lisanslı (Patch + Hugo Duprez) kütüphanesi: **244 kodla üretilen piksel sanat efekti** (ateş, patlama, büyü, hava, arayüz, toplanabilirler…), her biri küçük bir JavaScript dosyası; tohumlu (kare 40 her zaman aynı), palet verilebilir (koyudan açığa renk dizisi), sprite sheet dışa aktarımı var. Depo kodu çalıştırılmadan önce tarandı: ağ / `eval` / ortam değişkeni yok; yalnız mp4 için `ffmpeg` ve yerel galeri sunucusu (ikisi de kullanılmadı).

**Nasıl bağlandı (yeni çizim dosyası yok, Node oyunda ÇALIŞMAZ):** efektler oyunun sıcak paletiyle **önceden pişirilmiş kare dizisi** olarak `assets/remake/pixelfx/atlas.{png,json}`'dadır (136 parça, 2048×1232, 477 KB; `tools/pixelfx_pisir.py` pişirir, iki pişirme aynı bayt; pixelfx commit `5294518`). Oyun yalnız atlası okur: web + mobil derlemeyi etkilemez. `rendering/ui/pixelfx_hd.gd` (ret_fx şablonu) efektleri **oyun karesiyle** ilerletir, **yalnız HD (GPU) tuvalinde** çizer; oyun durumu (`G`), rastgele sayı akışı, girdi, ses ve kayıt değişmez; CPU tuvali (testler, botlar) hiç etkilenmez; en çok 6 efekt, tekrar sınırı, sahne değişince atılır; `HD_KAPALI=pixelfx` kapatır.

**Üç ödül anı (az ve özel; sık olaylara bilerek konmadı, görsel gürültü olmasın):**

| An | Efekt (pixelfx kimliği) | Nerede |
|---|---|---|
| Yükseltme alındı | altın toplama patlaması (`pickups/collect-burst`, altın palet) | rozetin üstünde; eski yıldız parçacıkları ve yüzen yazı yerinde kaldı, üstüne halka + kıvılcım eklendi |
| Başarım bildirimi yerine oturdu | aynı patlama, yarım boy | madalyanın üstünde, bildirim başına **bir kez** |
| "BORÇ BİTTİ" kartı yerine oturdu | konfeti (`ui/confetti`, iki patlak, 15 fps) | kartın alt kenarında, tek sefer; kartın mevcut düşen kâğıt yağmuru, flaş ve sarsıntı korundu |

**Lisans:** `tools/lisans_yaz.gd` pixelfx MIT bildirimini (Patch, Hugo Duprez; pixelfx'in uyarladığı Sprite Fusion MIT efektleri) kısa (`THIRD_PARTY_NOTICES.txt`) ve tam (paketlerle gelen `LICENSES-FULL.txt`) çıktılara ekler; `assets/remake/pixelfx/NOTICE.md` kaynak ve yeniden pişirme adımlarını tutar.

**Bilerek yapılmayanlar (dürüst sınırlar):** (1) 244 efektin çoğu RPG içindir (kılıç, büyü, canavar); döner dükkânına uyanlar çok az, hepsini eklemek görsel gürültü olurdu. (2) Para toplama (müşteri her ödediğinde) efekti konmadı: her birkaç saniyede tekrar eden olay; istersen `coin-collect`'ten küçük bir kıvılcım eklenir. (3) Geçiş efektleri (`iris`, `blinds`…), hava (`rain`, `god-rays`), fritöz kabarcığı (`water/bubbles`), izgara alevi eklenmedi: mevcut sahnelerle çakışma / okunurluk riski, ayrı karar. (4) pixelfx'in kendi Claude skill'i (yeni efekt üretme) kullanılmadı. (5) Efektler İngilizce yazı içermeyenler seçildi (`ui/combo-counter` gibi yazılı olanlar Türkçe yazıya uymaz).

**Doğrulama**

- **Yeni testler:** `pixelfx_hd` **32 kontrol** (atlas sözleşmesi: efekt tablosu + her karenin parçası; yaşam döngüsü ve kare numarası; tekrar / üst sınır; sahne değişince temizlik; saflık: rastgele sayı + `G` aynı, yepyeni oyunla; **gerçek akışlar**: arayüzden gerçek fare tıklamasıyla yükseltme alımı → altın patlama + ilk yatırım başarımı → madalya kıvılcımı, ikisi de tek sefer; borç bitti kartı → konfeti tek sefer, konum (240, 170); CPU tuvalinde efektli kare efektsizle birebir aynı), `pixelfx_hd_visual` **25 kontrol** (GPU: efekt piksel olarak çizilir ve fark yalnız efekt penceresinde, kareler arası animasyon, `kapali_zorla` / `HD_KAPALI=pixelfx` / eski çizimde görünmez, ömür sonunda iz kalmaz, konfeti çok renkli, aynı yaş aynı görüntü). `hepsi.sh`'a eklendi.
- **Bozma denemeleri (20 deneme):** **20 / 20 yakalandı** (üst sınır, tekrar sınırı, sahne temizliği, bitmeyen efekt, sınırsız kare numarası, yanlış fps, alım / bildirim / konfeti kancalarının yokluğu ve her karede çalışması, yanlış konum, kart oturmadan başlama, rastgele sayı çekme, `G` kirletme, atlasın tablo vermemesi, yaşlandırma / çizim çağrısının yokluğu, `kapali_zorla` / HD kontrolünün yokluğu). İlk koşuda bir yaşayan mutant çıktı: saflık kontrolü önceki bölümlerin `G`'de bıraktığı izle kör kalmıştı; yepyeni oyunla yeniden yazıldı, mutant yakalandı.
- **Usta bot (25. tur kodu):** normal mod 10 koşu betik hatası 0, ihlal 0, günlükler **24. turla 10 / 10 birebir aynı** (MD5); serbest mod 3 koşu hata 0, ihlal 0, günlükler 24. turla aynı. Ekonomi etkisi yok.
- **Ekran görüntüleri (gerçek oyun, GPU):** yükseltme alımı (`yukseltme_alimi` senaryosu: kart açılır, gerçek tıklama, 8 / 20 / 34. karelerde patlama + bildirimde madalya kıvılcımı) ve "BORÇ BİTTİ" kartında konfeti (24 / 48 / 78. kareler).
- **Tam test seti (paralel, anlık kopya, 99 dosya):** **99 / 99 temiz**, `pixelfx_hd` ve `pixelfx_hd_visual` dahil.
- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `0e5fea5`, temiz ağaç):** statik denetim ENGEL 0 / YÜKSEK 0 / ORTA 0 / DÜŞÜK 2 (24. turdakiyle aynı iki bilinçli tanı `print()` satırı); gerçek Chromium'da kara kutu: ENGEL 0, YÜKSEK 0, ORTA 0, DÜŞÜK 0 (840 sn); `tests/hepsi.sh` **HEPSİ GEÇTİ**; yayın adayı eşiği **GEÇTİ**; web / linux / windows / macos paketlerinin içerik denetimi (`pck_denetle.py`) dördü de **TEMİZ**, 0 uyarı (efekt atlası dört pakete de girdi). Bu belge commit'i kapıdan sonra yalnız bu maddeler için eklendi, kod değişmedi.
- **Gerçek tarayıcıda (Chromium / SwiftShader, üretilen `…-web-DEV.html`):** 18. gün sonunda tam yükseltmeli kayıtla dükkân; fritöz kartı açılıp GELİŞTİR'e gerçek fare tıklaması: para 900.000 → 898.100, fritöz 3. seviye, **altın patlama göründü** (tıklamadan hemen sonraki karede noktalı altın yaylar + kıvılcımlar + "Fritöz 3" yazısı; sonraki karelerde sönüyor; ~5 sn sonra iz yok), konsolda **hata 0** (10 satır günlük). **Tarayıcıda denenmeyenler:** başarım bildirimindeki kıvılcım ve konfeti (ikisi de aynı atlas ve aynı modülden çalışır; uygulama içi GPU testleri ve ekran görüntüleriyle doğrulandı).

**Senin kararın / not:** (1) Bu üç an yeter mi, yoksa para toplama, geçiş, hava gibi başka yerlere de eklensin mi? (2) Konfeti "BORÇ BİTTİ" kartında kısa süre yazının üstünden geçer (~2 sn, tek sefer); rahatsız ederse patlakları kartın dışına (alt kenarın biraz altına) indiririm. (3) Efektleri tamamen kapatmak istersen tek satır: `HD_KAPALI=pixelfx` (oyuncu ayarına bağlamadım; istenirse Ekran ayarlarına "EFEKTLER" düğmesi eklenir).

**Geri alma:** iki kod commit'i (`2131155` pişirme aracı + atlas + lisans, `0f0472f` modül + kancalar + testler) `git revert` ile kalkar; kayıtlara dokunulmadığı için veri kaybı olmaz.

## Yirmi altıncı tur (2026-12-09): kademeli doldurma, Yardımcı El, müşteri geliş ritmi

**Kullanıcı isteği (özet):** (1) "Eski sisteme dönelim: malzemeye 3-4 kez tıklıyorduk, ekmeğin içi kademe kademe doluyordu; maşa gibi yükseltmeyle tek tıka insin; şimdilik tek tıkla bütün malzemeyi koyma kalksın." (2) "Yardımcı el diye yeni bir yükseltme: malzemeler bitince çekmeceyi (depo) açtığımızda hiçbir şeye tıklamadan eksik malzemeler teker teker dolsun." (3) "Müşteriler arasına ara: önce biri, 3-4 sn sonra bir tanesi, bazen iki birden, rastgele ama başta kalabalık olmasın; amaç yine ne kadar çok müşteri o kadar iyi." (4) "Shawarma Legend'a ve yemek oyunlarına bak, sistemlerinden öğren." (5) "Turşu istemeyen müşteriye, turşuya basmasak bile başka malzemeye basınca turşu da ekleniyor: hata."

**Hatanın kök nedeni (5):** 8. turdaki "tek tık tam porsiyon" değişikliği Servis Maşası'nın son seviyesine "3 yan malzeme tek tık" seti koymuştu: turşu / yoğurt / patates tıklaması **üçünü birden** koyuyordu (`assembly_system.masa_yay` / `sessiz_ekle`). Siparişin `yok` listesi yalnız dürüm bir siparişe **bağlıysa** korurdu; bağsız dürümde (hazırlık, sipariş yokken ya da bağ düşünce) patates tıklamak turşuyu da koyuyordu. Başka otomatik ekleme yolu yok (`f_checkAuto` yalnız iskender tabağını ve sarılmış dürümün kâğıt / ızgarasını yürütür). Set ve ürünlere yayma kodu **tamamen kaldırıldı**.

| Parça | Önce | Şimdi |
| --- | --- | --- |
| Doldurma | tek tık = tam porsiyon (4) | **tık başına 1 / 2 / 3 / 4 birim** (Servis Maşası seviye 0..3): temelde 4 tık, son seviyede 1; bir tık YALNIZ tıklanan malzemeyi, YALNIZ seçili ürüne koyar |
| Servis Maşası | 2-3 ürüne birden + 3 yan malzeme seti, Geniş Tezgâh gerekli | tık başına birim; **başka yükseltme istemez**; fiyat 110 / 690 / 1900; kart "ADET 1 > 2", "Tek tıkta daha çok malzeme" |
| Öğretici | "tek tık bir porsiyon", "Turşuya tıkla" | "4 porsiyon gerek", "Turşu koy — 4 porsiyon" (6 dil, eski çeviriler geri yüklendi) |
| **Yardımcı El** (yeni, Depo'da 3. rozet) | yoktu | depo açılınca 0,30 sn bekler, eksik malzemeleri **sırayla** (turşu, yoğurt, ayran, tatlı, domates, biber) her adımda bir tık miktarı (`refillPer`) **0,30 sn** arayla doldurur; seviye 2: **0,14 sn**; para harcamaz; elle tık da çalışır; hepsi dolunca (el çalıştıysa) depo kendiliğinden kapanır; eksik yoksa açık kalır. Fiyat **450 / 1500** |
| Müşteri geliş ritmi | her aralık U(0,75 r, 1,2 r) | gün açılışı betikli (ilk 4-6 sn, +3-4,5 sn, +3,5-5,5 sn), sonra normal / nefes / **ikili** (%16: iki müşteri neredeyse birlikte, sonrası nefes), ikili dışı en az 2 sn, gün başı 30 sn seyreltme; ortalama hız erken / orta günlerde aynı |

**Çizim (kodla, mevcut tarzda):** dolan depo satırı altın çerçeveyle yanar, çubuğun ucunda beyaz onluklu küçük bir el gider (stok yazısını örtmez), alt ipucu "yardımcı el çalışıyor"; Depo rozet grubu 12 px sağa kaydırıldı (açık yükseltme kartı üçüncü rozeti örtmesin). Kademeli doldurmada ilerleme noktaları (4'lü) her tıkta bir yanar (zaten vardı; ekran görüntüsüyle doğrulandı: et 2/4, turşu 3/4, yoğurt 1/4).

**Ekonomi etkisi (ayrıntı `ECONOMY.md` "26. tur"):** erken günlerde müşteri sayısı aynı, ama bir dürüm ~2 kat uzun sürdüğü için kazanç düşer: usta bot 12 günde taze oyuncu **-%22** ($3.200 → $2.500), yavaş oyuncu **-%41** ($1.330 → $790); maşa ilk alım olursa yavaş oyuncu +%38 toparlar. Yer yokken müşteri gelmediği için kaçan müşteri yok (ceza yok, yalnız daha az kazanç). **Telafi uygulanmadı** (aşağıda karar).

**Shawarma Legend / yemek oyunları araştırması:** `KARSILASTIRMA.md` 7. bölüm. Dürüst not: mağaza / rehber sayfaları bu oturumun ağ izninde yok (okuma ajanı alan adı çözümleme hatası aldı); yalnız **arama özetleri** kullanıldı. Bulgular: hayran rehberi "otomatikleşme gelmeden bazı yükseltmeler tık sayısını artırır" diyor (bizim "önce emek, sonra yükseltmeyle rahatlama"mızla uyumlu); PlateUp müşterileri 1-2 kişilik gruplar ve yoğunluk dalgaları halinde getiriyor (bizim ikili + nefes); genel tasarım yazıları yavaş ve sınırlı bir zorluk eğrisi öneriyor (gün başı seyreltme). Hiçbir kaynakta "şu kadar saniyede bir müşteri" sayısı yok: ritim sabitleri **bizim tasarımımız**.

**Bilerek yapılmayanlar (dürüst sınırlar):**

- **Çırak (helper) yükseltmesi değişmedi:** seviye 2 "stok doldurur" zaten depoyu %60'ın altına düşünce kendiliğinden yavaşça doldurur (depo açılmadan); Yardımcı El ise açılan depoyu hemen ve sırayla doldurur. İkisi birlikte çalışabilir; ayrı kademe.
- **Yardımcı El'in fiyatı / hızı benim tahminim** (kulakla / elle deneyemedim); `data/upg.gd` (450 / 1500), `equipment_tuning.hand_step` (0,30 / 0,14), `stock_system.EL_BEKLE` / `EL_KAPAT`.
- **En yoğun günlerde (r ≤ 1,9) ortalama varış %14-26 azaldı** (`ARA_MIN` = 2 sn): "Tabela & Reklam" yükseltmesinin etkisi bu günlerde kısmen sınırlanır.
- **Erken ekonomi yavaşladı ve telafi edilmedi** (maşa fiyatı, ilk günlerin süresi): kararı sana bıraktım.
- Kayıtlar etkilenmedi (`up` sözlüğü yeni `hand` anahtarını taşır; eski kayıtlar 0 sayar). `module_snapshot` referansı **bilinçli yenilendi**: başlık / giriş ekranları ve tahtadaki dürüm içeriği AYNI; fark yalnız müşteri görünümü + rastgele sayı durumu (gün açılışı bir sayı çeker) ve yeni `hand` anahtarı.

**Doğrulama**

- **Yeni testler (3 dosya, 189 kontrol):** `kademe_doldurma` **84 kontrol** (tık başına 1 / 2 / 3 / 4 birim; tam porsiyon için 4 / 2 / 2 / 1 tık, iskender eti 5 / 3 / 2 / 2; **değişmez kural: bir tık YALNIZ tıklanan malzemeyi, YALNIZ tek bir ürüne koyar** — rastgele 600 oyun, her maşa seviyesi, 1-3 tahta, siparişli / siparişsiz, tohum 26026; turşusuz siparişte et / yoğurt / patates tıklamak turşu koymaz, gerçek fare olaylarıyla da; eski set ve yayma kodunun kalktığı), `yardimci_el` **80 kontrol** (yükseltme yokken kendiliğinden dolmaz; 0,30 sn bekleyip eksikleri sırayla, adım başına `refillPer`, 0,30 sn arayla doldurur; sınır aşılmaz; hepsi dolunca depo kapanır; para harcanmaz; seviye 2 hızı; yarıda kapatma / yeniden açma; elle tık çakışması; duraklatınca durur; gerçek fare; fiyat / önizleme / kayıt / 6 dil; altın çerçeve piksel sayımı), `gelis_ritmi` **25 kontrol** (gerçek kare döngüsünde 3 tohum: ilk müşteri 4-6 sn, ikinci +3-4,5, üçüncü +3,5-5,5; ikili dışı en az 2 sn; ikili sonrası nefes; erken / orta günlerde ortalama varış eski modelle ±%8, yoğun günlerde %7-20 az; 5 sn'de üç müşteri yığılması eski modelin çok altında; yer yokken sessiz erteleme, kapıda sıra yok; gün 1 öğretici kendi yolunda; yağmur ×1,75).
- **Bozma denemeleri (34 deneme): 34 / 34 yakalandı.** Kademeli doldurma 10 (tek tıkta tam porsiyon, son seviye 3 birim, patates tıklaması turşu da koyar = eski set, et tıklaması başka tahtaya da koyar = yayma, `masa_yay` geri eklendi, alan ihtiyacı aşılır, depo düşmez, yan malzeme turşu deposundan da düşer, maşa Geniş Tezgâh ister, önizleme başka ölçü), Yardımcı El 14 (bekleme yok, yükseltme yokken çalışır, hepsini tek adımda doldurur, tavan aşılır, depo kapalıyken doldurur, seviye 2 hızlanmaz, dolunca kapanmaz, hiçbir şey doldurmadıysa da kapanır, para harcar, sıra ters, vurgu yok, yalnız iki kalem, adım miktarı `refillPer` değil, seviye 1 fiyatı 400), geliş ritmi 10 (açılış betiği yok, en kısa aralık yok, ikili yok, ikiliden sonra nefes yok, gün başı seyreltme yok, ölçek 1,0, döngü eski formülü kullanır, yer yokken de ritim ilerler, hava çarpanı yok, açılış sabit 10 sn).
- **Usta bot (26. tur kodu):** normal mod 12 gün × 6 koşu, tam yükseltmeli × 2, Demirkent × 2, serbest mod × 3: **betik hatası 0, ihlal 0**. Ekonomi sonucu yukarıdaki "Ekonomi etkisi" ve `ECONOMY.md` "26. tur" tablosunda.
- **Tam test seti (paralel, anlık kopya, 101 dosya):** **101 / 101 temiz** (`module_snapshot` referansı bilinçli yenilendikten sonra); kapıdaki sıralı `tests/hepsi.sh` de iki kez **HEPSİ GEÇTİ** (`06aee17` ve `58f59dd`).
- **Tam kalite kapısı (`tools/paketle.sh --kapi tam`, commit `58f59dd`, temiz ağaç):** statik denetim ENGEL 0 / YÜKSEK 0 / ORTA 0 / DÜŞÜK 2 (önceki turlardaki iki bilinçli `print()` tanısı; yeni betiklerin eksik `.uid` bulgusu S015 giderildi); gerçek Chromium'da kara kutu ENGEL 0 / YÜKSEK 0 / **ORTA 1** / DÜŞÜK 0 (856 sn; ORTA = K001 bellek eğilimi, aşağıda); `tests/hepsi.sh` **HEPSİ GEÇTİ**; yayın adayı eşiği **GEÇTİ**; web / linux / windows / macos paketlerinin içerik denetimi (PCK) dördü de **TEMİZ**. **İlk deneme (`06aee17`)** testler ve kara kutu temiz olduğu hâlde yayın adayını "ağaç temiz değil" diye kaldırmıştı: Godot testler sırasında dört yeni betik için (`gelis_system.gd` ve üç test) `.uid` dosyası üretmişti; dosyalar `58f59dd`'de commit edildi, kapı baştan ve temiz ağaçta koşuldu (oyun koduna dokunulmadı). Kara kutuda denenen derleme ile paketlenen `…-web.html` bayt bayt aynı.
- **K001 (ORTA) bellek eğilimi: gürültü, sızıntı değil.** Kara kutunun 150 sn'lik soak'ında tarayıcı süreci belleği testere dişi gibi dalgalandı (1089 ↔ 1156 MB) ve eğim +21,9 MB/dk göründü (ORTA eşiği: > 15 MB/dk **ve** > 30 MB fark); **oyunun kendi yığını (WebAssembly) 199 MB'ta hiç kıpırdamadı** (eğim 0). Aynı oyun koduyla (`06aee17`) ilk kapı denemesinde aynı kontrol 0 bulgu vermişti. Daha uzun denemeyle doğrulandı (paketlenen `…-web.html`, aynı ölçüm yöntemi ve rastgele oynama, **480 sn**, iki koşu): (1) açılıştan rastgele oynama: süreç belleği eğimi +9,3 MB/dk (775 → 861 MB; ikinci yarıda +4,2 MB/dk); (2) 12. gün kaydıyla (Yardımcı El 2, Depo 3, Geniş Tezgâh 3, Maşa 2: bu turun yeni kod yolları açık): **−1,7 MB/dk** (875 → 848 MB). İkisinde de **WebAssembly yığını 199 MB'ta sabit**, sayfa hatası 0. Yani eşiğin altında; eşiği geçen tek ölçüm kısa pencerenin gürültüsüydü. (Dürüst not: ilk koşuda süreç belleği 8 dakikada yine de ~+86 MB yükseldi; oyun yığını sabit olduğundan bunu tarayıcı / yazılım GL önbelleği sayıyorum. Gerçek telefonda uzun oturum ölçümü yapılmadı.)
- **Gerçek tarayıcıda (Chromium / SwiftShader, tek dosyalık web derlemesi; kapının ilk koşusundaki `babamin-donercisi.html` ve paketlenen son `…-web.html`, ikisinde de aynı akış, 960×540):** 12. gün kaydı (para 5.000, Yardımcı El 1, Depo 1) ile dükkân açılır; **müşteriler aralıklı gelir** (açılıştan ~2 sn sonra pencere boş, ~7 sn'de bir müşteri, ~12 sn'de ikinci; ~17 sn'de hâlâ iki müşteri: bu kayıtta müşteri penceresi 2 olduğundan üçüncünün gelişi ertelenir, kapıda sıra oluşmaz); **Depo'ya dokunulunca Yardımcı El** (kaplar her gün boş başladığı için) turşu → yoğurt sırasıyla, altın çerçeve + uçan parçalar + "yardımcı el çalışıyor" ipucuyla doldurur, hepsi dolunca **depo kendiliğinden kapanır**; sonra lavaş + turşuya art arda dokunuş: **1 → 2 → 4 ilerleme noktası** ve dürümde 2 → 3 → 5 turşu dilimi, **et / yoğurt / patates noktaları sönük kaldı** (istenmeyen malzeme eklenmedi). **Konsol hatası 0** (iki koşuda da). Görüntüler: geliş sırası, doldurma yakın çekim, depo.
- **Belgeler:** yeni yükseltmeyle sayılar **25 hat / 72 kademe** oldu (önceden 24 / 70): `YAYIN.md` mağaza metni (TR + EN), `REHBER.md`, `KARSILASTIRMA.md` düzeltildi.

**Senin kararın / not:** (1) **Erken ekonomi yavaşlaması kabul mü?** Telafi seçenekleri: Servis Maşası 1. seviye $110 → ~$70, ya da ilk 5 gün süre +10 sn. (2) Yardımcı El depoyu dolunca **kendiliğinden kapatıyor**; rahatsız ederse kaldırırım (tek satır). (3) Ritimde **ikili** oranı (%16) ve **en kısa aralık** (2 sn) senin hissine uyuyor mu? (4) Yardımcı El 450 / 1500 doğru fiyat mı?

**Geri alma:** kademeli doldurma `1d1a957`, Yardımcı El + ritim `3377bfd`; `git revert` ile kalkar (kayıt veri kaybı olmaz). Eski tek tık davranışı için yalnız `equipment_tuning.meat_per_click`'i `99.0` döndürmek yetmez (öğretici / çeviri / testler de değişti): tam geri alma için commit'leri geri al.

## Yirmi yedinci tur (2026-12-09): yükseltme kartı rozetin YANINDA, turşu + DEPO simgeleri, depo raporunun kanıtlı incelemesi, ses perde çeşitlemesi, öğretici karartması + ilk oyun taraması

**Kullanıcı isteği (özet):** (1) "Upgradelerde hepsi altta aynı yerde çıkıyor, böyle olmasın. Hangi upgrade'e tıkladıysak o upgrade'in artısının yanında pencere açılsın, açıklama olsun… alttaki deponun artısına basamıyorum… diğer artıları kapatmayacak şekilde yap." (2) "Şu görsel hiç turşuya benzemiyor, storagedaki şeylerde daha düzgün görseller kullan." (3) "Sana repo araştır, işine yarayacak ne varsa kullan demiştim ama her boku red ettin, kendinden düzgün araştırma yapmadın; bunları da analiz et" (+ başka bir yapay zekânın yazdığı uzun bir depo raporu).

**Kök neden (1):** yükseltme kartı `f_drawShop` içinde hep **alt ortada** (240×54) çiziliyordu; 25 rozetin bir kısmı (Depo, Yardımcı El, Fritöz…) o bölgeye düştüğü için kart onları örtüyor, tıklanamıyordu. Kartın yerini değiştirmek yetmezdi: kalabalık tezgâh bölgesinde rozetler 12 px'e kadar yan yana olduğundan her rozetin yanında kart sığacak boş yer **yoktu** → rozet düzeni de yeniden çözüldü.

| Parça | Önce | Şimdi |
| --- | --- | --- |
| Kart yeri | hep alt ortada | tıklanan **ya da üzerine gelinen** rozetin yanında (sağ / sol / alt / üst; rozet merkezinden 10-15 px); başka hiçbir rozetin görünen kutusunu **+ 3 px payı** örtmez; ekran + üst / alt şerit içinde kalır; yer bulunamazsa (olağandışı ekran) en az rozet örten aday seçilir ve örtülen rozetler kartın **üstünde yeniden çizilir** (hiçbir rozet gizlenmez) |
| Rozet düzeni | istasyon başına serbest | 25 rozetin konumu `j_ROZET_YER` verisinde (`core/game_setup.gd`): her biri kendi istasyonunun yakınında (≤ 24 px), merkezler ≥ 12 px ayrık, **her birinin yanında 240×56'lık temiz yer var** (benzetilmiş tavlama çözücüsüyle bulundu; çözücü betiği repoya girmedi, çıktı veri olarak durur) |
| Kart içeriği | sabit 240 px | içeriğe göre **150-240 px** (6 dilde en uzun metin 207 px); yükseklik 54 → 56; satırlar yeniden dizildi: ad + kademe noktaları / önizleme / seviye adı / fiyat + SATIN AL (düğme hiçbir yazıya binmez) |
| Bağ | yok | karttan rozete küçük **işaret üçgeni** (konuşma balonu kuyruğu) + kartın ait olduğu cihazın etrafında yumuşak **altın çerçeve** (duvar yükseltmelerinde cihaz yok → çerçeve yok) |
| Fare | tıklayınca açılırdı | rozetin üstüne gelmek kartı açar (seçmeden); rozetten karta boşluktan geçerken kart **kapanmaz** (0,25 sn bekleme + kartın içindeyken yapışkan); seçili kart varken başka rozetin üstüne gelince O rozetin kartı, ayrılınca seçilinin kartı geri gelir; SATIN AL hover kartından da çalışır |
| Dokunmatik | kart içine dokunuş yakın rozete yapışabilirdi | kart bir **dokunma engeli** (`device_input.add_blocker`): kartın içine dokunuş komşu rozete yapışmaz; SATIN AL alımdan sonra seçimi korur (sonraki kademe için tekrar seçmek gerekmez) |
| Bildirim | altta | açık yükseltme kartının altına binecekse üst ortada |

**Turşu + DEPO simgeleri (2):** eski turşu simgesi **taze salatalıktı** (parlak yeşil, pürüzsüz, koca dilim). Yenisi **kornişon**: koyu zeytin yeşili, tümsekli kabuk (açık nokta + gölge noktası), yuvarlak uçlar, yanında kesik dilim (çekirdek halkalı). `tools/ikon_tursu.py` ikon atlasındaki **5 parçayı** (`ikon_mal_pickle`, `ikon_cip_pickle`, `ikon_cip_pickle_yok`, `ikon_yok_pickle`, `ikon_pickle`) **aynı dikdörtgenlerde ve aynı çapalarla** (`atlas.json` DEĞİŞMEDİ) yeniden çizer; Blender gerekmez; çerçeveler komşu yoğurt parçalarından alınır; "istemiyorum" çipinin kırmızı çizgisi simgenin **üstünde ve kesintisiz** (komşu çipte çizgi simgenin altında kopuyordu → ölçülen bant çözümsel yazıldı); iki kez çalıştırınca aynı bayt, hedef dışında **0 piksel** değişti. Görsel referans: PixelFood (CC0) "Pickle"; piksel kopyalanmadı. DEPO satırları: elle çizilmiş oval lekeler yerine hazırlama şeridindeki **aynı atlas sprite'ı** (`remake_gorsel.f_hdDepoIkon`, 20×20 hücrede ortalı; ayran / tatlı için liste boyu `lst_`); HD kapalıyken eski çizim (`preparation_draw.f_depoIkonEski`).

**Depo raporu (3):** `KARSILASTIRMA.md` 8. bölüm. Bu sefer rapordaki her depo için **dosyalardan** (LICENSE, README, proje dosyası) lisans / motor / son commit okundu: 30 depo okundu, **4'ü hiç bulunamadı**, 2'si Codeberg'de ve ağ izninde yok. Raporun **yanlış çıkan** iddiaları: StackQueue "MIT" (LICENSE yok; ders ödevi), Drag and Drop "CC0" (depoda lisans yok), Juicee "94 efekt" (117), Polygon2D Fracture "çok yüksek öncelik" (2,5 yıldır bakımsız, düğüm tabanlı). **Doğru çıkanlar:** GodotSteam Codeberg'e taşındı, GDQuest shader'ları Godot 4'e taşınıyor, Sprite Slicing Godot 3, Pizza Rush lisanssız, Hurry Curry AGPL, BitKiln PNG'ye pişirir. **Gerçekten kullanılanlar:** PixelFood (turşu referansı) ve **Game Feel Lab → tekrar eden seslere perde çeşitlemesi** (aşağıda). Geri kalan her eleme (düğme tabanlı efektler, durum makinesi / davranış ağacı, envanter, diyalog, kayıt, kamera, test çerçevesi) bizdeki karşılığı **dosya adıyla** gösterilerek yapıldı. **FPS iddiası ölçüldü:** etiket "FPS + 0,5 sn'deki EN YÜKSEK betik süresi" gösterir; "21 FPS · 21,9 ms" = ~47 ms'lik kare periyodunda betik süresi tepe 21,9 ms → kalan ~25 ms bizim kodumuz dışında (GPU / sunum / yazılımsal GL). Bu oturumda tam yükseltmeli oyun **8,9 ms** (tepe 14), dükkân **10,4 ms**, başlık **6,5 ms**; senin makinende önceki ölçüm 13,1 ms. **Hiçbir ortamda 47 ms'lik kare çıkmıyor**; ekran görüntüsünün kaynağı bilinmiyor (en olası: yazılımsal çizim). **Gerçek telefonda ölçüm hâlâ yok.**

**Tekrar eden seslere perde çeşitlemesi (Game Feel Lab, MIT):** bizim sesler tamamen **sabit perdeliydi**. `core/audio_cues.gd` `SES_CESIT`: pop, pick, drop, chop, slice, knife, scoop, tick, ui, uiBack, potato, sack, basket, crinkle, squirt, wrap, roll, drawer, plate, footstep her çalışta **1 ± %4-10** perde çarpanıyla çalar (`native_platform.sfx_perde_uygula`, yalnız "sfx" kategorisi). **Müzikal / uyarı sesleri hiç değişmez** (para, zil, fanfar, uyarı, telefon, korna…). Ayrı rastgele üreteç: oyunun rastgelesine (müşteri gelişi, sipariş) dokunmaz.

**Öğretici karartması + "her detayına kadar kendin bak" taraması (4):** kullanıcı: *"nerdeyse oyunu geliştirmeye başladığımız ilk günden beri bu böyle: öğretici için ekranı karattığında üst taraf açık kalıyor… bunları benim mi söylemem lazım, her detayına kadar test edip bakacaksın."* **Haklıydı; aynı kareyi önceki turda ben de görüp atlamıştım** (hedef bölgeye bakıp çerçevenin kendisini taramamıştım).

- **Kök neden:** `rendering/ui/tutorial_draw.gd` `f_drawTut` karartmayı 4 dikdörtgenle (spot ışığı) çizer ve **üstteki 24 px'i (`HUDH`) hiç karartmazdı**. Kodun ilk sürümünde HUD tek parça koyu bir çubuktu; HD çizimde HUD yüzen parçalardır ve arkasında duvar / tavan görünür → ekranın üstünde sert, parlak bir şerit (ilk günden beri). **Düzeltme:** `HUDH = 0`, karartma ekranın tamamını kaplar (HUD da kararır).
- **Kalıcı koruma:** `tests/ogretici_karartma_visual.gd` (GPU, 152 kontrol): 14 adım × fare / dokunmatik + açık depo; karartmalı kare ile karartmasız (`G.tut = 99`) kare **piksel piksel** karşılaştırılır: üst şerit (HUD dahil), alt, sol / sağ şeritler karartılmış, parlak bant yok, spot içi aydınlık. Eski `HUDH = 24` ile kırmızı.
- **Tarama:** 29 karartma / pencere / rapor ekranı + öğreticinin 15 karesi + dükkân dersinin 3 karesi **tam çözünürlükte tek tek** (küçük önizleme değil) incelendi; ardından ilk oyunun tüm akışı (başlık → prolog 5 sahne → gün girişi → 1. gün sonu → dükkân + ders). Başka açık üst şerit çıkmadı, ama **dört gerçek ilk-oyun kusuru** çıktı (hepsi düzeltildi, testli):

| Ekran | Kusur | Düzeltme / koruma |
| --- | --- | --- |
| Dükkân dersi (ilk dükkân ziyareti, 3 adım) | panel sabit 200 px'ti; Almanca / Fransızca / İspanyolca satırlar (203-225 px) panelden taşıyor, Türkçede en uzun satır (197 px) kenara değiyordu. **Hiçbir test dersi çizmiyordu** (`kur()` dersi "görülmüş" sayar) | panel dile göre genişler (`shop_draw.f_dersPanelGenisligi`: en uzun satır + 24 px, 200-464 px; adım değişince sıçramaz). **Aynı panelde ikinci kusur:** DEVAM / AL düğmesi panelin alt kenarına 2 px kala bitiyordu → panel 58 → 66 px (alt boşluk 6 px; yeni K6 kontrolü 3 düğmeyi yakaladı). `tests/yazi_tasma.gd` dersi 6 dilde ölçer (paneli de kaydeder); sabit 200 px'e dönünce Fransızcada 3 taşma yakalar |
| Öğreticinin son adımı ("Paraları topla") | "İlk Dürüm" başarım bildirimi üst ortada duruyor ve şeridi **tamamen örtüyordu** (ilk dürüm tam o adımda satılır) | bildirim öğretici (oyun) ve dükkân dersi açıkken bekler, kuyrukta kalır, süresi akmaz (`achievement_draw.f_drawBasarimToast`). `tests/bildirim_kart.gd` +2 kontrol; bekleme kalkınca ikisi de kırmızı |
| Prolog 4. sahne (icra kâğıdı) | etiket (7 px) + büyük tutar (14 px) kutunun 18 px'lik içine sığmıyor, rakamların altı kutu kenarını kesiyordu; kurum adı (TR "İCRA VE İFLAS MÜDÜRLÜĞÜ") ortalanıp sol üstteki mühür karesinin üstüne biniyordu; kutunun altında imza karalaması ve kalın "konu" çubuğu yazıya giriyordu; tutarın yanında düz pembe bir kare (mürekkep lekesi) duruyordu | atlas parçası `p4_kagit` yamalandı (`tools/prolog_kagit_yama.py`; Blender yok → doğrudan, `atlas.json` değişmedi): kutu iç 18 → 24 px, karalama + çubuk silindi. Kurum adı mührün **sağında** (sığarsa tek, sığmazsa en dengeli iki satır; 6 dilde ölçülür), leke kaldırıldı. `blender/models/prolog_hd.py` aynı geometriyle güncellendi. `tests/prolog_kagit.gd` (50 kontrol; eski atlasla 6 kırmızı) |
| Gün girişi kartı (1. gün, "Baban vefat etti…") | DÜKKÂNI AÇ düğmesi kartın alt kenarına 2 px kala bitiyor, çerçeveyle birleşiyordu | kart 122 → 130 px, düğme 104 → 106 (alt boşluk 8 px); serbest mod ilk gün kartı 122 → 114, düğme 104 → 88. `tests/yazi_tasma.gd` K6: düğme penceresinin alt kenarına ≥ 3 px kala biter; ilk gün kartı 6 dilde ölçülür |

**Referans güncellemesi:** 1. gün kartının yerleşimi bilinçli değiştiği için `validation/module-snapshot-baseline.json` içinde **yalnız `new-game-intro` piksel özeti** yenilendi (durum ve kayıt referansı AYNI; `tools/snapshot_tabanini_guncelle.py --yaz`).

**Senin kararın (28. turda soruya cevap):** HUD öğretici sırasında **karartılıyor** (sayaç / borç / para da soluk) — *"karartma daha iyi, sadece ilgili bölümü aydınlat"*. Davranış aynen kalır; `tutorial_draw.gd` `v_HUDH = 0` bilinçli karardır (HUD'u parlak bırakmak istenirse tek satır, ama karar karartmadır).

**Doğrulama (27. tur, tamamı):**

- **Tam test seti 107 / 107** (kapının sıralı koşusu `HEPSI GECTI`; paralel koşuda `module_snapshot` yeni referansla yeniden koşuldu, geçti). Yeni / büyüyen testler: `yukseltme_karti_yeri` 35, `depo_ikon` 11, `depo_ikon_visual` 13, `ses_cesit` 14, `ogretici_karartma_visual` 152, `prolog_kagit` 50, `bildirim_kart` 20; `yazi_tasma` 6 dilde temiz (K6 + dükkân dersi + ilk gün kartı dahil).
- **Bozma denemeleri:** kart / rozet 32 / 32 yakalandı; ayrıca öğreticide `HUDH = 24` → `ogretici_karartma_visual` kırmızı; ders paneli sabit 200 px → `yazi_tasma(fr)` 3 taşma; eski prolog atlası → `prolog_kagit` 6 kırmızı; bildirim beklemesi kaldırılınca `bildirim_kart` 2 kırmızı.
- **Botlar:** ilk dokuz koşu (normal 12 gün × 4, tam yükseltmeli × 2, Demirkent × 2, serbest × 1) 9 / 9 temiz; son değişikliklerden sonra 12 gün taze + 4 gün tam yükseltmeli yeniden koşuldu: 0 ihlal, 0 betik hatası.
- **Kalite kapısı (`tools/paketle.sh --kapi tam`, commit `d82bdb1`, temiz ağaç):** iç deneme paketi **GEÇTİ**, yayın adayı **GEÇTİ** (ENGEL 0, YÜKSEK 0). Açık: K001 (ORTA) bellek eğilimi +21 MB/dk — Tur 26'daki **aynı** bulgu (yazılımsal GL, 150 sn'lik kısa pencere, testere dişi; sızıntı değil, bu turda belleğe dokunan kod yok); S011 / S012 (DÜŞÜK) bilinçli `print()` tanıları. Kara kutu 14 / 14 kontrol geçti (845 sn).
- **Gerçek tarayıcı (Chromium / SwiftShader, tek dosyalık `web-DEV`):** öğretici 1. adımda üst şerit parlaklığı **48,5** (TR) / **47,6** (DE) — eski davranışta ~115; prolog 4. sahnede tutar kutunun içinde, kurum adı iki satır; dükkân dersi 3 adım Türkçe ve Almanca: panel dile göre genişliyor, düğmeler panelin içinde ve tıklanınca ilerliyor; Almanca ilk gün kartı sığıyor; konsolda hata yok. Betik: `tools/web_ilk_oyun_dogrula.js URL ONEK [dil]` (yazılımsal GL yavaş olduğu için DEVAM'a iki kez basarak ilerler; `NODE_PATH=$(npm root -g)` gerekir).

**Bilerek yapılmayanlar (dürüst sınırlar):**

- **Öğretici 8. adımında ok fritözün sıcaklık ekranının üstüne biniyor** (hedef tahtanın hemen altında): küçük, bilerek bırakıldı.
- **Mühür yazısı halkadan geniş** (ÖDENMEDİ / UNBEZAHLT): damga üstü yazı gibi duruyor, bırakıldı.
- **Gün sonunda "İTİBAR +x" yüzen yazısı** 2,2 sn yaşar; çok hızlı geçişte ders panelinin üstünde kısa süre parlak görünebilir.
- **Gerçek telefon, kumanda ve kulakla deneme yok** (yalnız ekran görüntüsü, piksel testleri ve gerçek tarayıcı).
- **Rozet düzeni elle çözüldü:** 26. bir yükseltme eklenirse `j_ROZET_YER`'e satır eklenmeli ve `tests/yukseltme_karti_yeri.gd` (şimdi 25 sabit) güncellenmeli. Yer bulunamazsa kart yine açılır ama bir rozeti örter (üstte yeniden çizilir).
- **Kart açılış animasyonu yok:** HD parçalar ölçekli / saydam bağlamda güvenle çizilemediği için kart anında belirir (yalnız yer değiştirdi).
- **Kumandayla elle denenmedi** (gerçek kumanda yok); SATIN AL kart içinde gezinme hedefi olarak testli.
- **Turşu tepsisi ve dürüm üstündeki turşu dilimleri hâlâ açık yeşil** (kullanıcı şikâyeti simge ve depoyla ilgiliydi); tutarlılık için ileride zeytin tonuna çekilebilir.
- **Perde çeşitlemesini kulakla deneyemedim** (yalnız aralık / izolasyon testli); beğenmezsen `SES_CESIT` sayılarını düşür ya da listeyi boşalt.
- **BitKiln / diğer depolar kullanılmadı** (gerekçeler `KARSILASTIRMA.md` 8. bölüm); BitKiln "yedek üretim aracı" olarak not edildi.

## Yirmi sekizinci tur (2026-12-10): turşu KAVANOZU, kaçak müşteri + duvardaki sopa

Kullanıcı (dikte): *"bu pickle iconu olmamış yine hiç pickle gibi değil; bir de bir mekanik daha ekleyelim: arada müşteriler para vermeden kaçmaya çalışsın, duvarda bir sopa olsun, onu alıp müşteriye vurduğumuzda paralar düşsün, tezgâhta toplayalım; daha kaos, daha hızlı, daha farklı olmalı."* Ayrıca iki soruya cevap: öğreticide HUD **karartılsın** (karartma daha iyi); oyunun geliştirilmesi **Godot projesinde** sürer, HTML yalnız test çıktısıdır.

**Turşu kavanozu (1):** 27. turdaki koyu zeytin kornişon 13×10 mantıksal piksele sığınca **koyu bir leke** gibi okunuyordu (tepsideki yığın da aynı koyu tonda olduğundan sorun renk uyumsuzluğu değildi; **şekildi**). Küçük boyutta en tanınır turşu simgesi **kavanoz**: altın kapak, açık camsı gövde, soluk salamura, içinde **üç dikey tümsekli yeşil turşu**, sol yanda cam parlaması. Aynı çizim DEPO satırında, hazırlama şeridinde, sipariş balonunun çipinde (ve kırmızı çizgili "turşusuz" halinde), `ikon_yok_*` halkasında ve 25×12'lik mini simgede kullanılır; parçalar **aynı dikdörtgenler ve çapalarla** (`atlas.json` DEĞİŞMEDİ) `tools/ikon_tursu.py` ile yeniden çizildi. Hepsi gerçek boyutta oyunda görüldü (DEPO "Turşu 100/100" satırı, sipariş balonu). Testler: `depo_ikon` 12, `depo_ikon_visual` 13 kontrol (eski koyu zeytin paleti artık yok kontrolü dahil). `module_snapshot` referansı DEĞİŞMEDİ (turşu pikselleri o sahnelerde görünmüyor).

**Açılış + ana menü taslağı (2) — YALNIZ görsel, oyuna bağlanmadı:** *"başlangıç ara sahne / main menu daha etkileyici ve animasyonlu olsun, dükkânın sokaktan görünüşü, başlangıçta AION GAME STUDIO güzel yazılsın, piksel sanat olsun; sadece görsel ver, onaylarsam devam ederiz."* `art/acilis_taslak/` (Godot görmez, `README.md` içinde yeniden üretme): 18 sn'lik animasyon + durağan kareler + BAŞLA geçişi (2,8 sn) + prolog ara sahne örneği. Akış: **AION GAME STUDIO** (altın halka + saat işaretleri + A, harfler sırayla yükselir, parıltı süpürmesi, "GAME STUDIO", "SUNAR") → kamera yıldızlı gökten sokağa iner → ip ışıklar, pencereler, tente ampulleri, neon "AÇIK" yanar; müşteriler gelir → **oyunun logosu çatıdaki tabela olarak düşer ve sekmeler** (dönen döner + ısıtıcı oyundaki aynı parçalar) → ahşap **menü tahtası** iner, düğmeler sırayla gelir (BAŞLA, NORMAL / SERBEST, ses / rekor / başarım simgeleri, 6 bayrak). BAŞLA'ya basınca kamera dükkâna dalar, sıcak ışıkla oyuna geçer. Uygulanırsa: katmanlar atlas olarak dışa aktarılır, hareket / ışık GDScript'e taşınır, atla / dokun ile kısa kesilir, ses (jingle) eklenir, testler (mobil / kumanda / 6 dil taşma) yazılır.

**Kaçak müşteri + duvardaki sopa (3) — yeni mekanik:** *"arada müşteriler para vermeden kaçmaya çalışsın, duvarda bir sopa olsun, onu alıp müşteriye vurduğumuzda paralar düşsün, tezgâhta toplayalım; daha kaos, daha hızlı, daha farklı."* Kural (`systems/customers/firari_system.gd`, sabitler dosyanın başında): **gün ≥ 3**'ten itibaren bazen (uygun müşteri için %9, gün başında ilk iki müşteri hariç, iki kaçak arası ≥ 3 müşteri, günde ≤ 3, aynı anda tek özel müşteri) gelen bir müşteri **kaçaktır**: siparişi ve sabrı normaldir; **teslim alınca ÖDEMEZ**, kapıdan en uzak kenara **128 px/sn** koşar (normal çıkış 100; oyuncunun gördüğü **ilk** kaçak x0,75 yavaş koşar: sopayı öğrenme fırsatı) — "KAÇIYOR!" yazısı, alarm sesi, kırmızı "!" rozeti, hız çizgileri, toz; yemeğin ambalajı çöpe karışır. Beklerken **ter damlası** ince ipucu verir. **Duvardaki sopa** (sağ üst, iki kancada; kaçak varken altın nabız + zıplayan ok): tıkla → elinde (elde ürün varsa önce yerine konur, yer yoksa uyarı), koşana tıkla → vuruş. Vurulan kaçak **yere düşer** (dönen yıldızlar, "BONK!", ekran sarsıntısı, flaş) ve **satış değerinin aynısı bozuk para olarak** (bonus yok: kullanıcı kararı *"satış değerinin aynısı düşecek"*; 3-8 adet, toplamları = fiş) tezgâh kenarına saçılır; paralar normal paralar gibi tıklanıp toplanır (10 sn sonra kendiliğinden). **Kaçırırsan** para gider, **seri kopar**, "KAÇTI! -$X" yazısı. **Masum müşteriye vurmak cezalı:** müşteri kızıp gider (kaçan sayılır), seri kopar, "OLMADI!" + kırmızı X; boş vuruş da sopayı duvara döndürür (vuruş tek atımlık: tutar ya uçar). Sopa her vuruştan sonra kendiliğinden duvara döner; geri tuşu / kancaya tıklama da asar. **Girdi:** fare `gameplay_input` içinden; dokunmatik / kumanda `station_actions.gd` (duvar düzeneği "Sopa", sopa elde iken kaçaklar "Kaçak" hedefi, eylemler Sopayı al / Vur! / Sopayı as) + `device_input.gd`; dokunmatikte vuruş kutusu +12 px geniş. Ayrı rastgele üreteç (gün numarasıyla tohumlanır): oyunun rastgelesine dokunmaz; **`--test` altında üretim KAPALI başlar** (`zar_test = 1.0`), böylece eski tohumlu testler / referanslar kaymaz; kaçağı deneyen testler ve usta bot `zar_test = -1.0` ile açar (`--firarisiz` ile bot kapatılır). Öğreticide ve ilk iki günde sopa görünmez, çıkmaz (öğretici dokunulmadı). 6 dilde çeviri. Çizim: `rendering/ui/firari_draw.gd` (yeni atlas parçası YOK; dönen sopa poligon dolgusuyla, HD'de de aynı piksellerle). **Testler:** `tests/firari.gd` (121 kontrol: uygunluk / aralık / üst sınır, ödeme kesme, kaçış hesabı, ilk kaçak yavaş, sopa durumları, yakalama + bozuk para toplamı = fiş, masum vuruş, boş vuruş, vuruş kutusu, fare yolu, gün sıfırlama, 6 dil), `tests/firari_giris.gd` (25: dokunmatik / kumanda / odak hedefleri), `tests/firari_visual.gd` (GPU, HD + LD: sopa yalnız istasyon dikdörtgeninde, 2. günde yok, nabız, eldeki sopa, çarpma yıldızı, "!" rozeti, yıldızlar, belirlilik). Usta bot sopayı kapıp vurur (kaçak varken sopayı alır, yoksa asar); gün raporuna `firari` alanı + değişmez denetimleri (sopa durumu geçerli, ürün ve sopa aynı anda elde değil). **Geliştirici konsolunda yeni KAÇAK düğmesi** (3. satır; kullanıcı HTML'i test için kullandığından, kaçak ~%9 ihtimalle ve gün ≥ 3'ten sonra geldiği için denemek kolay olsun): tezgâhta bekleyen düz bir müşteriyi — yoksa yeni geleni — kaçak yapar (öğretici sürerken, zaten bir kaçak varken ya da uygun müşteri yokken `bad` sesi + uyarı yazısıyla reddeder, konsol açık kalır); `tests/dev_konsol.gd` 524 → 527 kontrol (yerleşim, tezgâh dolu iken dönüştürme, ikinci düğme reddi, uygun müşteri yok, öğretici).

**Kaçak müşteri + sopa (4) — doğrulama:** (a) **Bozma denemeleri:** 76 bozma (yalıtılmış proje kopyalarında tek tek; sabitler, uygunluk kuralları, ödeme kesme, kaçış hesabı, vuruş kutusu, bozuk para dağılımı, seri bağlantıları, tüm kanca noktaları, çeviri, çizim). İlk koşuda **15 bozma testlerden kaçtı** (ilk kaçağın yavaşlığı ve vuruş kutusu sabitlerinin sabitlenmemesi, ikinci ödeme denemesi, dolu tahtada sopa alma, sopa elde değilken vuruş, sersemlemiş kaçağa ikinci vuruş, yakalamanın seriyi artırması, küçük satışta bozuk para dağılımı, masum vuruşta kırmızı X, sahne değişince sopanın duvara dönmesi, kaçak zarının oyunun rastgelesine dokunmaması, `f_spawnCustomer` → `f_dene` üretim yolu, istasyon etiketlerinin çevirisi, sopa başı rengi); testler sıkılaştırıldı (`firari.gd` 121 → **163 kontrol**, `firari_visual.gd` 29 → **31**) ve **hepsi yakalandı**. Tek istisna **denk bozma**: `f_uygun` içindeki öğretici kapısı (`f_tutBusy` yalnız 1. günde doğru, gün ≥ 3 kuralı zaten kapatıyor: savunma amaçlı fazlalık, davranış değiştirmez). (b) **Botlar (9 koşu, kaçak AÇIK):** normal 12 gün x 2 tohum + yavaş + tam yükseltme x 2 + Demirkent x 2 + serbest 20 gün: **0 ihlal, 0 betik hatası**; kaçaksız (`--firarisiz`) bot ve Demirkent koşuları 27. tur ile **günlük rapor alanlarının hepsinde birebir aynı** (kaçak yokken başka hiçbir şey kaymadı); açıkken taze oyunda ~0,5 kaçak / gün (6 / 12 gün, 6'sı da yakalandı), tam yükseltmede ~1,8 / gün, serbest modda 8 / 20 gün; ekonomi etkisi [ECONOMY.md](ECONOMY.md) "28. tur". **Dürüst sınırlar:** bot kaçağı hiç kaçırmaz (kaçış yolu yalnız mantık testlerinde ölçüldü); gerçek telefonda / kumandada / kulakla (ses, titreşim) denenmedi; kaçağın zorluğu (128 px/sn, vuruş kutusu, %9 sıklık) insan oyuncuyla ölçülmedi: ilk kaçak yavaş koşar, ayar kolları `firari_system.gd` başında. Kaçak, `--test` altında varsayılan KAPALI olduğundan eski tohumlu testler / referanslar etkilenmedi.
