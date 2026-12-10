# Rehber — kaybolmadan çalışma kılavuzu

Bu belge "bu projede ne nerede, bir şeyi değiştirince neye dikkat etmeliyim, hata nasıl yakalanır" sorularının kısa cevabıdır. Ayrıntı için: [CODE_MAP.md](CODE_MAP.md) (hangi kod nerede), [BIRLESIK.md](BIRLESIK.md) (tur tur neler yapıldı), [ECONOMY.md](ECONOMY.md) (fiyat/tempo), [PLATFORMLAR.md](PLATFORMLAR.md) (mobil, Steam, dışa aktarma).

## 1. Oyun ve hedef

Babanın döner dükkânını ve **5.000.000 $ borcu** devralırsın: döner kes, dürüm sar, müşteriyi doyur, dükkânı büyüt, borcu kapat. **Süreye karşı yarış** oyunudur: her gün kısadır, "bir dürüm daha yetişir mi?" gerilimi oyunun kalbidir. Rahat/sakin (cozy) bir oyun değil; baskı, olaylar ve ceza kuralları **kasıtlıdır** — yumuşatma, danışmadan değiştirme.

Hedef: önce mobil, sonra Steam. Kalite çıtası "gold+" — her sistem sorunsuz, her dil ve ekran boyu temiz.

## 2. Klasör haritası (5 dakikada)

| Yer | İçinde ne var |
| --- | --- |
| `scenes/main.tscn` | Tek sahne; `scripts/platform_shell.gd` ekrana yerleşir, yardım/ayar pencerelerini çizer |
| `scripts/platform_game.gd` | Cihaz girdisi (fare/dokunma/kol), mola, uygulama yaşam döngüsü |
| `scripts/systems/` | **Oyun kuralları** (müşteri, sipariş, ekipman, ekonomi, olaylar, kayıt) |
| `scripts/rendering/` | **Çizim** (ekranlar, pencereler, karakterler, sokak, HUD) |
| `scripts/core/` | Ortak durum (`game_state.gd`), oyun döngüsü (`game_loop.gd`), dil (`localization.gd`), matematik/biçim (`math_utils.gd`) |
| `data/` | Veri: `upg.gd` (25 geliştirme), `sehir.gd` (9 şube), `en.gd` + `dictionary_de/fr/es/pt.gd` (çeviriler) |
| `assets/` | Görseller/sesler (HD atlaslar `assets/remake/`) |
| `tests/` | Testler ve botlar (aşağıda) |
| `tools/` | Yardımcı araçlar: ekran görüntüsü (`ekran_senaryo.gd`), taban güncelleme (`snapshot_tabanini_guncelle.py`) |
| `validation/` | Test referansları ve sonuç dosyaları |
| `artifacts/` | Testlerin yazdığı geçici dosyalar (git'e girmez) |

Oyun nesnesine her yerden `game.<modül>.<fonksiyon>` ile erişilir (örn. `game.customer_system.f_spawnCustomer()`). Oyun verisi `game.j_G` içindedir. `f_…` / `j_…` adları eski JavaScript kaynağıyla eşleşmek için korunur; **yeni kodu düz GDScript ile yazabilirsin** (`J.getv/J.add` zorunlu değil).

## 3. "Şunu değiştirmek istiyorum" — hızlı tablo

| İstek | Nereye bak |
| --- | --- |
| Müşteri gelişi, sabrı, yer yoksa gelmeme | `systems/customer_system.gd` (`bos_yerler`, `f_spawnCustomer`), `progression_system.gd` (`f_dayCfg`) |
| Gün süresi / yoğunluk | `progression_system.gd` → `f_dayCfg` |
| Olaylar (müfettiş, hırsız, kesinti…) | `systems/event_system.gd`, `systems/events/`; eşikler `core/game_setup.gd` (`j_*_DAY`, `j_*_SANS`) |
| Fiyatlar ve geliştirmeler | `data/upg.gd`, `systems/upgrade_system.gd`, [ECONOMY.md](ECONOMY.md) |
| Bir ekranın görünümü | `rendering/ui/<ekran>_draw.gd` (dosya adı ekranı söyler) |
| Yeni görünür yazı | Kodda Türkçe yaz + **5 sözlüğe ekle** (bölüm 7) |
| Kayıt alanı eklemek | `systems/save_system.gd` (`f_saveAll`, `f_loadAndGo`) + `session_system.f_resetProgress` |
| Gün ortası çıkış / Devam Et (24. tur: gün ortasında kayıt YOK, çıkılan gün sayılmaz) | `systems/save_system.gd` (`f_saveAll` gün ortası koruması, `f_loadAndGo`, `KAYIT_MANTIK` `gunBitti`), `systems/session_system.gd` (`f_gunIcinde`, `f_gunuAt`, `f_dukkaninaDon`, `f_bellegiKayittanKur`), `platform_game.gd` (mola menüsü ANA MENÜ onayı, `f_appPause`) |
| Baba'nın Defteri (kayıp tarifler: sayfa bulma, sipariş, prim, usta) | veri: `data/tarif.gd`; mantık: `systems/events/tarif_system.gd`; ekran: `rendering/ui/tarif_draw.gd`; kancalar: `recipe_system.f_makeOrder`, `customer_system.f_deliver` / `f_payCustomer`, `session_system.f_endDay`, `shop_draw`, `day_end_draw`, `order_draw` |
| Patates kesme efekti (havada asılı patates, dilim zıplaması / uçuşu, ezilme, sayaç) | durum: `potato_system.gd` (`kd_*`; **`G`'ye ve rastgele sayıya dokunma**: salt görsel, kayda girmez); çizim: `counter_design_hd.gd` (`f_drawCutBoard`); sabitler `KD_*`; kanca `kesme_efekt` (`HD_KAPALI` ile kapanır); ekran görüntüsü `tools/ekran_senaryo.gd --senaryo kesme_efekt` |
| Panel / mola geçişi (karartma + panel girişi) | `rendering/ui/modal_fx.gd`: **yeni bir panel eklerken** karartmayı `game.modal_fx.f_dim(alfa, renk)` ile çiz (elle `f_fr(0, 0, W, H)` yazma: panel arası geçişte parlak kare çıkar), ardından gövdeyi `f_basla("kimlik")` ... `f_bitir()` ile sar; **`G`'ye ve rastgele sayıya dokunma** (salt görsel). Kanca `panel_gecis` (`HD_KAPALI` ile eski sert kesme) |
| Reddedilen işlem geri bildirimi (✕ + toast sallanması) | `rendering/ui/ret_fx.gd`: oyun bir işlemi reddederken `bad` sesi + `f_say(...)` çağır, ✕ kendiliğinden çıkar (iki sırayla da). Yazı göstermeyen ret için `game.ret_fx.f_ret()` ekle; **olay cezasında (ferman, kedi, lider) çağırma**. Kanca `ret_fx` |
| Ödül efektleri (pixelfx; altın patlama / madalya kıvılcımı / konfeti) | `rendering/ui/pixelfx_hd.gd`: yeni bir ödül anına efekt eklemek için `game.pixelfx.f_oyna("altin", x, y)` çağır (mantıksal koordinat; efektin çapası: altın = patlamanın merkezi, konfeti = iki patlağın ortası, zeminde). **Sık olaylara koyma** (görsel gürültü); bir bildirim / kart karesinde çağırıyorsan kendi "bir kez" bayrağını tut (`it["fx"]`). Yeni efekt eklemek: `tools/pixelfx_pisir.py` içindeki `EFEKTLER` listesine satır ekle, `--pixelfx <depo>` ile yeniden pişir (kaynak: github.com/patch-gg/pixelfx, MIT; lisans bildirimi `tools/lisans_yaz.gd`'de). Yalnız HD (GPU) tuvalinde çizilir; kanca `pixelfx` |
| Kademeli doldurma / Servis Maşası (26. tur) | tık başına birim `equipment_tuning.meat_per_click` (maşa seviyesi 0..3 → 1 / 2 / 3 / 4); tam porsiyon 4 birim. Yeni bir malzeme eklerken `assembly_system.f_addIng` içinde YALNIZ tıklananı ekle (başka malzeme / başka tahta ekleme: `tests/kademe_doldurma.gd` rastgele 600 oyunda bunu denetler) |
| Yardımcı El yükseltmesi (26. tur) | depo açılınca eksikleri sırayla doldurur: `stock_system.f_elDoldur`; yeni depo kalemi eklersen yalnız `f_crateItems` / `f_crateMax`'a ekle (el kendiliğinden doldurur); hız `equipment_tuning.hand_step` |
| Müşteri geliş ritmi (26. tur) | sabitler `systems/customers/gelis_system.gd` başında (ILK / IKINCI / UCUNCU, P_IKILI, P_NEFES, ARA_MIN, OLCEK, ISINMA); ortalama hız `cfg.rate` hâlâ `progression_system.f_dayCfg`'ten gelir; kalibrasyon için Monte Carlo + `tests/gelis_ritmi.gd` |
| Patates tahtasının yeri / boyu / içi | alanlar: `counter_design.gd` (`cut`, `sauce`, `paper`); çizim: `counter_design_hd.gd` (`f_drawCutBoard`); iç noktalar: `potato_system.gd` (`KESME_*`). **Sağ-alt şerit doludur** (sos + kâğıt + tahta + kutu aralarında 2 px): birini büyütürsen önce `tests/tezgah_yerlesim.gd` ve `tests/patates_tahtasi_visual.gd`'yi çalıştır, çakışmayı onlar yakalar |
| Uçan patates / "fritöze koy" animasyonu | çizim: `remake_gorsel.gd` (`f_hdUcanPatates`, `f_hdUcanCubuk`); mantık: `systems/equipment/potato_system.gd` (`FRITOZ_UCUS`, `f_fritozInis`, `f_inisNoktasi`), `core/game_loop.gd`; kanca adı `ucan_patates` (`HD_KAPALI` ile kapanır) |
| Web (HTML5) sürümü | `web/kabuk.html` (özel HTML kabuğu), `web/embed-ornek.html`, `web/tek_dosya_yukleyici.js` (tek dosyalık sürüm), `scripts/web_ortam.gd` (tarayıcı: dokunmatik / dil), `export_presets.cfg` (`Web` profili), araçlar: `tools/web_derle.sh [--tek] [--zip]`, `web_tek_dosya.py`, `web_sablon_indir.py`, `web_sunucu.py`, `web_dene.js` |
| Haptik (titreşim) | `core/haptics.gd` (`DESEN` tablosu: ses adı → titreşim deseni); ayar: `platform_shell.gd`; Android izni: `export_presets.cfg` |
| Rakip bahisleri (hedef, ödül, süzgeç) | `systems/events/rival_system.gd` (`BAHIS_KAT`, `f_bahisHedefi`, `f_bahisGunuKaydet`), ödül: `progression_system.f_bahisPara` |
| İcra (taksit birikimi, haftalık memur, ihtar, kepenk mühürü) | `systems/events/icra_system.gd` (`ILK_GUN`, `HAFTA`, `GECIKME`, `TOLERANS`, `MUHUR_GUN`); ekran: `rendering/ui/icra_draw.gd` (memur kartı, dükkân / oyun içi uyarı); kancalar: `session_system.f_endDay` → `f_gunSonu`, `shop_draw` gün düğmesi → `f_sabahZiyareti` / `f_gunBaslat`, `branch_draw.f_payDebt` → `f_odendi`; test: `tests/icra.gd` |
| Serbest mod (borç 0, icra / ihtar / mühür yok, ayrı kayıt yuvası; başlıkta NORMAL \| SERBEST) | `systems/session_system.gd` (`f_modSec`, `f_modBaslat`, `KAYIT_*`), `events/icra_system.f_aktif`, `rendering/ui/title_draw.gd`; ayrıntı [CODE_MAP.md](CODE_MAP.md) ve [ECONOMY.md](ECONOMY.md) "22. tur" |
| Şehir kuralları (müşteri akışı, gün süresi, bahis, ceza, Tokyo teslim primi…) + ziyaret primi | veri: `data/sehir_kural.gd` (dizin = şube dizini; Demirkent `null`); mantık: `systems/city_rules.gd` (`ZIYARET_PRIM`, `f_kural`, `f_carpan`, `f_ziyaretTaban`); kancalar: `equipment_tuning` (`custMul`, `patience`, `slots`, `priceMul`, `havaBahsis`), `progression_system` (`f_dayCfg` süre, `f_bahisPara`), `event_system` (denetim cezası), `customer_system.f_deliver` (Tokyo), `session_system.f_endDay` (prim); test: `tests/sehir_kural.gd` |
| Seri (üst üste kusursuz servis: HUD plakası, %1 / basamak prim tavan %10, 5 / 10 / 20 / 35 kilometre taşları, bozulma) + gün notu S/A/B/C | `systems/seri_system.gd` (sabitler dosyanın başında); ekran: `rendering/ui/seri_draw.gd`; test `tests/seri.gd`; ekran görüntüsü senaryoları `seri`, `seri_kirik`, `seri_kutla`, `gun_notu`; rakip karşılaştırması ve gerekçe: [KARSILASTIRMA.md](KARSILASTIRMA.md) |
| Acele müşteri (bazen gelen, sabrı normalin %55'i, ≤ 2 ürün; sipariş balonunda turuncu çerçeve + "!" rozeti + yarım işareti; sabrın yarısı dolmadan servis = +%100, geç = +%50; kaçırınca ek ceza yok) + 2 başarım | `systems/customers/acele_system.gd` (sabitler dosyanın başında; testlerde `zar_test` zarı sabitler); ekran: `rendering/ui/acele_draw.gd`; test `tests/acele.gd`; ekran görüntüsü senaryoları `acele`, `acele_gelis`, `gun_notu --acele_var N --acele_ok N`; gerekçe: [KARSILASTIRMA.md](KARSILASTIRMA.md) F4 |
| Eleştirmen müşteri (bazen gelen, kusursuzluk sınavı: kusursuz servis = iyi yorum, çift+ ödeme, kalan gün bahşiş +%25; hata ya da kaçış = kötü yorum, bahşiş -%25; HUD'da YORUM plakası) + 1 başarım | `systems/customers/elestirmen_system.gd` (sabitler dosyanın başında; testlerde `zar_test`); ekran: `rendering/ui/elestirmen_draw.gd`; test `tests/elestirmen.gd`; senaryolar `elestirmen`, `elestirmen_yorum` |
| Firari müşteri + duvardaki sopa (gün ≥ 3: bazen gelen müşteri teslimden sonra ödemeden kapıdan kaçar; duvardaki sopayı kapıp koşana vurursan satış değerinin aynısı bozuk paralar olarak tezgâha düşer (bonus yok), toplarsın; kaçırırsan para gider ve seri kopar; masum müşteriye vurmak müşteriyi kaçırır; öğreticide ve ilk günlerde yok) | `systems/customers/firari_system.gd` (sabitler dosyanın başında; testlerde `zar_test`, `--test` altında üretim kapalı başlar); ekran: `rendering/ui/firari_draw.gd`; girdi: fare `gameplay_input`, dokunmatik / kumanda `station_actions.gd` + `device_input.gd`; test `tests/firari.gd`, `tests/firari_giris.gd`, `tests/firari_visual.gd`; senaryo `firari`; bot `--firarisiz` |
| Dükkân itibarı (0-5 yıldız: gün notu S/A/B/C itibarı bir hedefe doğru yürütür; yüksek itibar = biraz daha çok müşteri ve bahşiş, düşük = az; 5 yıldız sürekli S günü ister; gün giriş kartında yıldızlar + etki yüzdesi, gün ≥ 3) + 1 başarım | `systems/itibar_system.gd` (sabitler dosyanın başında); kancalar `game_loop` (müşteri gelme aralığı), `customer_system.f_payCustomer` (bahşiş), `session_system.f_endDay`, `title_draw.f_drawIntro`; test `tests/itibar.gd`; senaryo `giris --itibar 3.8`; ayar notu [ECONOMY.md](ECONOMY.md) "17. tur" |
| Özel karakter tanışması (kuzeyli, kimyager, çırak, kraliçe, bilge ilk geldiğinde repliği bir kez gösterilir) + gizli başarım "Tanıdık Yüzler" | `systems/customers/tanisma_system.gd`; test `tests/tanisma.gd`; senaryo `tanisma` |
| Hikâye kartları (icra zarfı, rakip, Baba, Hamdi Bey, Demirkent mektubu…) + Demirkent'e bağlı kapanış sahnesi | veri: `data/hikaye.gd` (`VALUE` kartlar, `EPI_DEMIRKENT` kapanış satırları); mantık: `systems/events/hikaye_system.gd` (koşullar `f_kosul`, sıra `f_tara`, `f_epiDemirkent`); ekran: `rendering/ui/hikaye_draw.gd`, kapanış sahnesi `story_draw.f_epiStart` / `_epi_demirkent`; kancalar: `session_system.f_endDay` → `f_tara`, `day_end_draw` (kart + "DÜKKÂNA GİT" engeli); test: `tests/hikaye.gd` |
| Çöp kutusu / ürün atma | `systems/event_system.gd` (`cop_eylemi`, `f_trashClick`, `f_dropOnTrash`), kumanda: `station_actions.gd` ("discard") |
| Telefon / pencere / dokunma | `platform_shell.gd`, `device_input.gd`, `station_actions.gd` |
| Açılış (AION GAME STUDIO) + resimli ana menü (kara → logo + parıltı + jingle → sahne → düğmeler sağdan kayar; her dokunuş / tuş atlatır; uygulama başına BİR kez; HD + GPU tuvalinde, HD olmayan çizimde eski başlık ekranı) | `rendering/ui/acilis_draw.gd` (zaman çizelgesi `S_*`, kolon `KOL_*`, canlı efektler `f_canli`, düğme kaplaması `f_dilim` / `f_dugme`), `rendering/ui/title_draw.gd` (`f_drawTitleMenuYeni`: yerleşim), görseller `assets/remake/acilis/` (`python3 art/acilis_taslak/sahne_ciz.py` KODLA sıfırdan çizip üretir; sonra `godot --headless --path . --import`; [README](art/acilis_taslak/README.md)); **kapatmak:** tarayıcıda `?acilis=0`, masaüstünde `--acilissiz` ya da `ACILIS=0` (`--test` altında zaten oynamaz); ekran görüntüsü `tools/ekran_senaryo.gd --senaryo acilis --ani 0.8,1.8,2.6,...` / `--senaryo baslik` |

## 4. Kural cetveli (kodla doğrulanmış)

- **Gün süresi:** `min(210, 60 + 2·gün + 2·toplam_geliştirme_seviyesi)` saniye. **Son 15 sn** yeni müşteri gelmez; süre 0'a inince gün **anında** biter (içerideki müşteriler gün ile birlikte biter, kaçan sayılmaz).
- **Müşteri aralığı:** `max(2; min(6.8 − 0.22·gün; 4.6 − 0.08·gün)) / yoğunluk çarpanı` sn (bu değerin 0.75–1.2 katı rastgele).
- **Yer yoksa:** gelen müşteri **hiç gelmez** (sessizce, kaçan da sayılmaz); camın önünde / kapıda sıra bekleyen yoktur. Atlanan gelişin yerine deneme **1 sn sonra** tekrarlanır (`customer_system.YER_BEKLE`): yer boşalınca yeni müşteri hemen girer, kimse dışarıda beklemez.
- **Borç:** 5.000.000 $; **6. günden** her günün kazancının %18'i otomatik ödenir (Demirkent hariç).
- **Olay eşikleri (gün):** müfettiş 4 (%28), kedi 4 (%30), lider 4, evsiz 5 (%30), kesinti 8 (%16, 34 sn), motor arızası 8, rakip/bahis 10, hırsız 12.
- **Çöp:** müfettiş kontrol ettiği anda çöp %55'in üstündeyse ceza yazar (150–400 $, **borca eklenir**); temizse ceza yok. Kutuya dokunmak **hep çöpü boşaltır**; ürünü atmak için tutup kutuya sürüklenir (kumanda/klavyede "al" basılı).
- **Rakip bahsi (10. günden):** hedef oyuncunun **son 3 gündeki ortalamasının %110'u** (dürüm / kasaya giren para / bahşiş), kazanç ve ceza `200 + 34·gün`. Geçmiş yoksa eski gün formülleri. Reddetmek serbest; "müşteri kaçırırsın" yalnız son günlerde müşteri kaçmışsa çıkar.

## 5. Testler

```sh
GODOT=/godot/yolu sh tests/hepsi.sh      # hepsi (her test için bir satır, kayıtlar geçici klasörde); sonda "HEPSI GECTI" ya da kalanlar
sh tests/kontrol.sh                       # yalnız betik ayrıştırma (hızlı)
godot --headless --path . --script tests/cila.gd --quit-after 3000 -- --test   # tek test
```

Kural: **bir hata bulursan önce onu yakalayan bir test (ya da mevcut teste kontrol) ekle, sonra düzelt.** Test geçmeden commit yok.

**Bağımsız kalite kontrol (21. tur):** testler geliştiricinin kendi gözüdür; yayın öncesi `qa/` (statik + gerçek tarayıcıda kara kutu + paket içeriği + kapı) ayrıca koşar ve `qa/DENETCI_GOREVLERI.md` ile taze bağlamlı denetçiler oyunu baştan aşağıya gözden geçirir. Kullanım: [qa/README.md](qa/README.md); paketleme: [PAKETLEME.md](PAKETLEME.md).

| Test | Neyi korur |
| --- | --- |
| `order_flow`, `eksik_teslim`, `toplu_siparis` | Sipariş akışı, eksik teslim, toplu sipariş |
| `cutting`, `mouse_slicing`, `mouse_knife` | Döner kesme (fare/dokunma/kol) |
| `stations`, `counter_input`, `ingredient_input`, `bread_preparation`, `akilli_hedef`, `tek_tik`, `fare_akisi` | Tezgâhta nesne seçimi, malzeme ekleme, öğretici yolu |
| `economy`, `tempo` | Fiyat ve ilerleme dengesi |
| `kapanis` | Oyun sonu (borç bitince) hikâyesi |
| `sure_sonu` | Süre 0'a inince gün anında biter (kepenk / "son müşteriler" aşaması yok), son 15 sn yeni müşteri gelmez, yer yoksa müşteri gelmez (dışarıda sıra yok), gün sonu kartında "kapıdan dönen" yok |
| `elde_malzeme` | Elde ürün varken malzeme / lavaş istasyonuna dokunmak (fare, dokunma, kumanda): elindeki geri bırakılır, sonra eylem yapılır; yer yoksa uyarı |
| `depo_tikla` | Açık DEPO paneli: iki satırın (turşu, yoğurt) her noktası doldurur (fare + dokunma, boş tezgâh ve tahtada açık durumla); sürükleme / sarma başlamaz, depo kapanmaz; elde ürünle depoyu açmak / doldurmak / patates çuvalı: üç aygıtta aynı kural, yer yoksa uyarı |
| `doner_alan` | Dönerin tıklama alanı (44-96, Baba'yla örtüşmez): alan içinde her x'te fırçalamak keser; açık depo fareyle kesmeyi engellemez; elde ürün varken dönerde gezmek nedenini yazar (tekrarlamaz) |
| `sarimsak_kilit` | Sarımsaklı sos = Sos Standı + "Annenin Sarımsaklısı" sayfası: kilit kuralı, sipariş üretimi (kilitliyken hiç sarımsaklı sos istenmez), fare / dokunma / kumanda tıklaması, 8. gün sonunda açılma, kilitli şişede asma kilit çizimi, 6 dilde kart metni |
| `doner_kesme_fx`, `doner_kesme_visual` | Kesme animasyonu: buhar / kıvılcım / kırıntı doğar-sınırlı-biter, oyunun rastgele sayısına **dokunmaz**, bıçak itmesi, dikey hıza bağlı eğim ve kesim yönü; **koni silüeti** (kütleyle / dönüşle oynar) ve **bıçağın ucunun yüzeye oturması**; **kesim bandı** (bıçak gelmeden açılmaz, iyileşince kapanır, en çok 2 canlı, kenarda geçerli aralık, shader'a gider); soyulan şeritler (uçtan, üst üste binmeden, gecikmeli = yalnız görsel; oyunun `t` / `sp`'si ve tepsiye iniş anı dokunulmaz; süzülmede yol boyunca); **saflık**: animasyonsuz taban oyunla aynı betik 2 tohumda 700 karede rastgele sayı / stok / tepsi durumu birebir aynı; süzülen bıçak yüzeye değer; eski süzülen bıçak / diyagonal çizgi / beyaz kıvılcım yok; dolu tepside hiçbir şey doğmaz; GPU pikselleri: taze yüz bıçağın geçtiği yerde açılır ve kapanır, bıçak ucu yüzeye değer (düz + eğik), bıçak Baba'nın portresinin arkasından çıkar, henüz soyulmamış şerit çizilmez |
| `dev_konsol` | Geliştirici konsolu: `--test`'te kapalı, T ile açılır; ikinci satırdaki yedi düğme + **28. tur: üçüncü satırdaki KAÇAK** gerçek fare tıklamasıyla çalışır (DEFTER+ / HEPSİ, GÜN +10, İTİBAR döngüsü, ELEŞTİRMEN, ACELE, MÜFETTİŞ, KAÇAK: bekleyen düz müşteriyi ya da yeni geleni kaçak yapar; öğretici sürerken / zaten kaçak varken / uygun müşteri yokken reddeder), panelin içinde kalır, hiçbiri oyunu bozmaz; **23. tur:** borç satırındaki "SERBEST: KİLİTLİ / AÇIK" düğmesi serbest mod kilidini açıp kapatır (serbest oyun sürerken kapatmayı reddeder), "SIFIR" (borç) ana oyunda hikâyeyi bitirir ve kilidi de açar |
| `serbest_mod` | **Serbest mod** (22. tur): mod seçimi + kayıt yuvaları (ana oyun / serbest birbirine karışmaz), serbest oyunda borç 0 ve **60 gün boyunca icra / taksit / memur hiç oluşmaz**, borç hikâyeleri ve 3 borç başarımı kapalı (aynı durum ana oyunda açık = koruma gerçek), hijyen cezası serbestte kasadan / ana oyunda borca, başlıkta gerçek tıkla NORMAL / SERBEST / BAŞLA / DEVAM ET (36 kontrol); **23. tur — KİLİT:** varsayılan kilitli (mod seçilemez / açılışta hatırlanan `serbest` yok sayılır), başlıkta kilitli düğme + ipucu (kayıt yokken kalıcı satır, kayıt varken dokununca baloncuk, 2 sn), açık / kilitli yerleşim AYNI dikdörtgenler (kara kutu BAŞLA tıklaması), ana oyunda borç 0 (gün sonu son taksit, elle son ödeme, kayıt noktası) kilidi KALICI açar (YENİ OYUN kapatmaz), kısmi ödeme / serbest oyun / serbest yuva / bozuk kayıt açmaz, açılışta eski kayıt taraması, borç bitti kartı "SERBEST MOD AÇILDI" duyurur (98 kontrol) |
| `et_patates_doku` | Uçan et şeridi dokusu koyu kızıl-kahve / kavrulmuş kenarlı (eski açık sarı-altın "cips" değil) ve rastgele sayı tüketmez; patates sprite'larının iki ucu sivri değil yuvarlak (eski limon biçimi değil), atlas dikdörtgenleri değişmemiş (63 kontrol) |
| `acilis` | **29. tur** AION açılışı + resimli başlık, mantık: varlık uyumu (png boyutları, düğme dilimleri, canlı efekt konumları arka plandaki parlak noktalara oturuyor), kapı (HD / GPU yoksa eski başlık), açılış istenir mi (`bitti` > `zorla` > test kipi > `ACILIS=0` / `--acilissiz`), durum makinesi, düğme giriş eğrisi, 6 dilde satırlama, zaman çizelgesi (en çok 6 sn) |
| `sokak_doner_visual` | GPU pikselleri: yayalar sokak eşyalarının (direk, posta kutusu, ağaç gövdesi, trafik ışığı) ARKASINDAN geçer (eşyalı / eşyasız kare farkıyla "iç piksel" maskesi), yağmurda şemsiye sapı görünür ve kafayı delmez (iki yönde), döner standında baskı plakası kapağın üstünde + alt tutucu kup koninin ucunda (tam / yarım / az kütle) (65 kontrol) |
| `tarif` | Baba'nın Defteri: sayfa bulma, ekipman, sipariş dağılımı, fiyat / usta / menü bonusu, kayıt, düğme-panel-kart akışı |
| `bahis_input`, `bahis_hedef`, `dev_panel` | Bahis paneli girdisi, bahis hedefleri (son 3 gün ortalaması), geliştirici paneli |
| `cop_kutusu` | Çöp kutusu: dokunmak boşaltır, sürükleyip bırakmak / basılı tutmak ürünü atar (fare, dokunma, kumanda) |
| `ucan_patates`, `fritoze_koy` (+ `_visual`) | Uçan patates ve "fritöze koy" geçişi: mantık değişmez (süre, stok, kayıt), uçuş / iniş / belirginleşme pikselleri |
| `kesme_efekt`, `kesme_efekt_visual` | Kesme efekti: saflık (efektli / efektsiz oturumda `G` ve rastgele sayı aynı), havada asılı patates, zıplama / uçuş / sayaç sayımı kuralları; GPU pikselleri: havadaki dilim çizilir, iner inmez kare dinlenme karesine birebir döner, kanca kapatır |
| `modal_fx`, `modal_fx_visual` | Panel / mola geçişleri: saflık (`G` ve rastgele sayı aynı), karartma monoton yumuşak artar / azalır ve **tam hedefe varır**, paneller arası geçişte karartma asla düşmez, başlık tabanı, sahne değişimi, panel girişi (-14 px, tam sayı adım, asma, `save` / `restore` dengeli), girdi dikdörtgenleri aynı, kanca; GPU: **dinlenme karesi kanca kapalıyla birebir** (9 panel), belirme, kayma, grup opaklığı sızmaz |
| `ret_fx`, `ret_fx_visual` | Reddedilen işlem: `bad` + `f_say` (iki sırayla) tetikler, olay cezası tetiklemez, gerçek akışlar, tekrar sınırı, saflık (`G`, rastgele sayı, ses çağrıları), kanca; GPU: ✕ imlecin üstünde ve kırmızı, sallanır, omrü bitince iz yok, toast tam 2 × dx piksel kayar |
| `pixelfx_hd`, `pixelfx_hd_visual` | Ödül efektleri: atlas sözleşmesi (efekt tablosu + her kare), yaşam döngüsü / kare numarası, tekrar sınırı ve üst sınır, sahne değişince temizlik, saflık (`G`, rastgele sayı), GERÇEK akışlar (arayüzden yükseltme alımı + ilk yatırım başarımı + borç bitti kartı; her biri tek sefer), CPU tuvalinde birebir aynı kare; GPU: piksel var / yok, kapali_zorla, `HD_KAPALI=pixelfx`, eski çizim, ömür sonu, çok renkli konfeti |
| `kademe_doldurma` | 26. tur: kademeli doldurma (4 tık, masa 1 / 2 / 3 / 4 birim), rastgele 600 oyunda "bir tık yalnız tıklananı koyar" değişmez kuralı, turşusuz sipariş (masa 3 + tam yükseltme dahil, gerçek fare olaylarıyla), eski masa seti / yayma kodunun yokluğu |
| `yardimci_el` | 26. tur: Yardımcı El: yükseltme yokken dolmaz, seviye 1 / 2 sıra ve aralık (0,30 / 0,14 sn), tavan, yarıda kapatma, altı kalem, elle tık + el, duraklatma, gerçek fare, fiyat / önizleme / kayıt / 6 dil, altın çerçeve (piksel sayımı) |
| `gelis_ritmi` | 26. tur: gün açılışı betiği (gerçek oyun döngüsü), aralık kuralları (ARA_MIN, ikili sonrası nefes), eski modelle kalibrasyon (varış sayısı, 5 sn'de 3 müşteri yığılması), yer yokken ritim ilerlemez, hava çarpanı, tohum |
| `tezgah_yerlesim`, `patates_tahtasi_visual` | Tezgâh yerleşimi: hiçbir iki istasyonun alanı üst üste binmez, patates tahtası geniştir ve sos / kâğıt / kutudan en az 2 px uzaktadır, tüm geliştirmeler açıkken de aynı yerde durur; GPU pikselleriyle hiçbir geliştirme tahtanın kutusuna piksel koymaz, tahta kutusunun dışına taşmaz |
| `web_ortam` | Web sürümünün yapılandırması: tek iş parçacıklı Web profili, GL Compatibility, kabuk yer tutucuları ve 6 dil, gömme örneği, tek dosyalık sürümün yükleyicisi ve üreticisinin kendi kendine sınaması (Python varsa); tarayıcı yardımcıları masaüstünde etkisiz |
| `haptik` | Titreşim: aygıt yokken sessiz, desen zamanlaması, hız sınırı, ayar kapalı, Android izni |
| `fritoz_katman` | Eski (HD kapalı) fritöz çiziminde patates çubukları yağ penceresinin dışına taşmaz; F2 yalnız debug'da; HD durum etiketi |
| `gun_ortasi_cikis` | Gün ortasında hiçbir şey yazılmaz; çıkış / çökme sonrası Devam Et günün BAŞINDAN başlar; gün sonu / dükkân kaydı dükkândan devam eder; ANA MENÜ onayı (38 kontrol) |
| `dayi_kol` | Dayı omuz / kol / el atlası: 40 kol parçası, omuz pozdan pozlara aynı hizada, bosta kol yelekten taşmaz, sol / sağ ayna, ardışık kareler örtüşür (206 kontrol) |
| `platform_input`, `runtime_state`, `module_services`, `regression` | Cihaz girdisi, durum/kayıt, modüller |
| `module_snapshot` | 5 sahnenin **piksel + durum + kayıt** referansı (bölüm 7) |
| `dil_cift`, `ceviri_tarama` | Çeviri kapsamı: koddaki her (tr, en) çifti ve oyun verisi 5 sözlükte var mı |
| `yazi_tasma` | 6 dilde ~7.400 yazı: ekrandan/pencereden/düğmeden taşma, üst üste binme, çevrilmemiş (Türkçe harfli) yazı. 27. tur: **dükkân dersi (3 adım) ve ilk gün kartı** da ölçülür (eskiden `kur()` dersi "görülmüş" sayıp hiç çizmiyordu); K6: düğme penceresinin alt kenarına ≥ 3 px kala biter |
| `cila` | Yayın öncesi taramada bulunan kusurların geri gelmemesi (fiş başlığı, rozet sütunu, sayı biçimi, aygıt sözü, sürüm eşitliği…) |
| `dokunma_yakala` | Dokunmatik parmak hatası payı: arayüz sahnelerinde düğmenin / yükseltme rozetinin 7 px dışındaki dokunuş en yakın hedefe yapışır; fare, oyun sahnesi, prolog, giriş kartı, yazı girişi değişmez; rozetler gezinme hedefi |
| `ilk_dil`, `kayit_yedek` | İlk açılışta aygıt dili (kayıtlı seçim önceliklidir, desteklenmeyen dil İngilizce); kayıt dosyasının son sağlam yedeği (bozuk ana kayıt yedekten döner, silinmiş ana kayıt canlanmaz) |
| `bildirim_kart` | Dükkânda yükseltme kartı açıkken başarım bildirimi kartı örtmez (üst ortada), kartsız ve diğer sahnelerde altta. 27. tur: **öğretici (oyun) ve dükkân dersi açıkken bildirim BEKLER** ("İlk Dürüm" öğreticinin son adımında şeridi örtüyordu) |
| `yukseltme_karti_yeri` | 27. tur: 25 yükseltme × 6 dil × ilk / son seviye için kart rozetin yanında, hiçbir başka rozeti (+3 px) örtmüyor, ekran / şerit içinde (şerit konumu f_alan'dan BAĞIMSIZ sabit sayılarla), yazılar kartın içinde ve SATIN AL düğmesine binmiyor; fare (rozetten karta geçiş + ölü bölge bekleme payı, seçili kart + başka rozet üzerine gelme, bitişik rozetlere tıklama, gerçek fare ile SATIN AL), dokunmatik (kart içine dokunmak komşu rozete yapışmaz, SATIN AL seçimi korur), bildirim kartı, şerit altta |
| `depo_ikon`, `depo_ikon_visual` | 27. tur: DEPO'daki her kalem (6 malzeme) için atlas sprite'ı var ve 20×20 hücrede ortalı; turşu parçalarının boyut / çapası aynı, tümsekli doku var (düz salatalık değil), "istemiyor" çipinde kırmızı çizgi simgenin ÜSTÜNDE ve kesintisiz; GPU: HD kancası açık / kapalı iki kare yalnız simge hücrelerinde farklı, turşu satırında atlas tümsek pikselleri |
| `ses_cesit` | 27. tur: tekrar eden kısa seslerde perde çeşitlemesi (40 çağrıda ≥ 10 farklı değer, 1 ± yayılım), müzikal / uyarı sesleri hep 1,0, çağrı sonunda çarpan 1,0, iç içe çağrıda dış çarpan korunur, iki kez sarılınca katmanlanmaz, **oyunun rastgele durumu / aynı tohumlu sayılar değişmez**, yalnız "sfx" oynatıcısı perde alır |
| `ogretici_karartma_visual` | 27. tur (GPU, 152 kontrol): öğreticinin 14 adımı × fare / dokunmatik + açık depo; karartmalı kare ile karartmasız (`G.tut = 99`) kare piksel piksel karşılaştırılır: **üst şerit (HUD dahil)**, alt, sol / sağ şeritler karartılmış (oran ≤ 0,60), ≤ 5 parlak bant, spot içi aydınlık (≥ 0,85). Eski `HUDH = 24` davranışıyla kırmızı |
| `prolog_kagit` | 27. tur: prolog 4. sahne icra kâğıdı: atlas parçası yamalı (kutu iç 24 px, imza karalaması + kalın konu çubuğu yok, mühür karesi yerinde, `atlas.json` boyutu aynı) ve 6 dilde kurum adı satırları mührün sağındaki 109 px'e, kutu etiketi / büyük tutar kutuya sığar (50 kontrol; eski atlasla kırmızı) |
| `geri_tusu` | Android geri tuşu: açık pencere / panel önce kapanır, oyunda geri = mola, molada geri = devam, yalnız başlıkta çıkış; `_notification` gerçekten `geri_istegi`'ne bağlı (24 kontrol) |
| `kayit_tur`, `kayit_tasi` | Kayıt doğrulama (bozuk alan türü atılır, aralık dışı sınırlanır, `best:0` korunur) ve eski kayıt taşıma (Godot / godot klasör yazımı) |
| `ceza_yazisi`, `yuzer_yazi` | Teslim ceza yazıları (tek yazı, doğru metin, para kuralı AYNI) ve yüzer yazıların üst üste binmemesi |
| `denetim_duzeltme` | Bağımsız denetim düzeltmeleri: YENİ OYUN onayı (VAZGEÇ / SİL), DEPO başlığı 5 dilde, öğretici stoku tam doldurtur, Türkçede "upgrade" yok, şubeler alt satırı (33 kontrol) |
| `itibar` | Dükkân itibarı: kural sabitleri, gün notu → hedef, gün sonu yazısı sağ üstte (tabela ve kart başlığına binmez) |
| `gercek_kare` | Motorun GERÇEK `_process` + gerçek girdi hattı: BASLA tıklaması, ~15 sn rastgele girdi, Esc, pencere boyutu (`--fixed-fps 60`; ~30 sn) |
| `soak` | Uzun oyun: 6 kişilik × 250 gün (gerçek gün sonu, alım, şube, şehir, icra, hikâye, kayıt gidiş-dönüş), her gün değişmezlik + bellek denetimi (~30 sn) |
| `acilis_gorsel` | **29. tur** GPU pikselleri: açılış zaman çizelgesi (kara → logo ortada → solma → sahne → menü; jingle TAM bir kez), atlama (ilk 0,3 sn atlatmaz; atlatan basış BAŞLA'ya basmış sayılmaz; tuş), 6 dil x 6 durum yerleşim (kayıtsız kilitli / açık / serbest, kayıtlı, silme onayı, kilit ipucu: her yazı ekranda ve kendi düğmesinde, düğmeler binmez, Türkçe harf sızmaz), gerçek dokunuşla BASLA / DEVAM ET / YENİ OYUN > VAZGEÇ / SİL / mod seçici / kilitli SERBEST / paneller, canlı sahne (aynı t aynı görüntü, farklı t oynar), fare üstü parlama, eski çizim |
| `*_visual` | Gerçek GPU penceresiyle ekran kontrolleri (`--gpu-test`). Piksel karşılaştırırken oyunu dondur (`set_process(false)`, `advance(0.0)`), girdiyi kapat ve **döner ile sokak sahnesini pencerenin dışında bırak**: `shaders/sis.gdshader` motorun `TIME`'ını kullanır, sokak sahnesi de durmuşken değişir; ikisi aynı durumdaki iki karede bile farklı piksel verir |

**Botlar:** `tests/usta_bot.gd` oyunu insan hızında baştan oynar (kural/çökme avı; `--tam`, `--sehir N`, `--tohum`; `--serbest`: serbest mod, her karede "borç / icra oluşmadı" denetler); `tests/kaos.gd` rastgele eylemlerle kırmaya çalışır (`--gec 1`: gün 2-130, şube, şehir, borç / icra / hikâye durumları; `--menu 1`: başlık, giriş, dükkân, gün sonu, kartlar ve panellerde rastgele fare / **dokunma** / tuş + takılma ve değişmezlik denetimi; GPU gerekir: `xvfb-run … --rendering-driver opengl3 … --script tests/kaos.gd -- --test --gpu-test --kare 9000 --tohum 7 --gec 1 --menu 1`).

**Geliştirici konsolu (test paneli).** Oyun içinde **T** tuşu ya da sağ alttaki **DEV** düğmesi açar: yükseltmeler (HEPSİ MAX / SIFIRLA / tek tek ±), para, stok, gün atlama, olay düğmeleri (kedi, elektrik, rakip, maç, hava, seçim+müşteri, bahis) ve ikinci satırda **DEFTER+** (sıradaki defter sayfası), **DEFTER HEPSİ**, **GÜN +10**, **İTİBAR** (0 → 1,5 → 2,5 → 3,5 → 5 döngüsü), **ELEŞTİRMEN** / **ACELE** (sipariş veren özel müşteri), **MÜFETTİŞ**, üçüncü satırda **KAÇAK** (28. tur: tezgâhta bekleyen düz bir müşteriyi — yoksa yeni geleni — kaçak yapar: teslimden sonra ödemeden koşar, duvardaki sopayı kapıp vurursun; öğretici sürerken, zaten bir kaçak varken ya da uygun müşteri yokken reddeder); borç satırında **SERBEST: KİLİTLİ / AÇIK** (serbest mod kilidini açıp kapatır: oyuncu için kilit hikâye bitince açılır, bu düğme hikâyeyi oynamadan denemek içindir) ve **SIFIR** (borcu bitirir, kilidi de açar). Konsol yalnız geliştirme derlemelerinde vardır; yayın HTML'inde kapalıdır. Açmak için: masaüstünde `godot --path . -- --dev` (debug derlemede zaten açık); tarayıcıda yayın HTML'ine `?dev=1` ekle (seçim `localStorage`'da kalır, `?dev=0` kapatır) ya da hazır `exports/babamin-donercisi-dev.html` dosyasını aç (`sh tools/web_derle.sh --tek --dev` üretir; **yayın için kullanma**); paketlenmiş masaüstü sürümünde çalıştırılabilir dosyanın yanına bir `dev.txt` koy (`tools/paketle.sh` bunu hazır `-DEV` arşivlerinde yapar; macOS'ta `.app`'in yanına). Otomatik testlerde (`--test`) hiçbir zaman açılmaz.

## 6. Bir ekranı gözle görmek

```sh
godot --path . --resolution 960x540 --script tools/ekran_senaryo.gd -- --test --gpu-test --senaryo rekor --dil de --cikti artifacts/galeri
```

`--senaryo` listesi ve `--boyut 1200x540 --touch-preview` (telefon gibi) seçenekleri dosyanın başındadır. Başlık ekranı: `--senaryo baslik [--kayit 1] [--onay 1] [--acik 1]`; AION açılışı kare serisi: `--senaryo acilis --ani 0.8,1.8,2.6,3.4,4.2,5.4,6.4`. Çıktı PNG'ler `artifacts/galeri/` altına yazılır. "Bu pencere Almancada/telefonda nasıl görünüyor?" sorusunun en hızlı cevabıdır.

## 7. Yeni bir şey eklerken

**Yeni görünür yazı.** Kodda Türkçe yaz (`f_txt("MERHABA", …)`, ya da çift yazım `text("Merhaba","Hello")`). Sonra `data/en.gd` ve `data/dictionary_de|fr|es|pt.gd` dosyalarının **sonuna** aynı Türkçe anahtarla çeviri ekle (anahtar = Türkçe metnin kendisi; Türkçe metni değiştirirsen 5 dosyada anahtarı da değiştir). `ceviri_tarama` eksiği, `yazi_tasma` taşmayı yakalar. Uzun metne `{"maxw": N}` ver (sığmazsa "…" ile kısalır).

**Sayı/para yazarken** `game.math_utils.f_fmtMoney` (binlik ayracı dile göre), `f_fmtShort`, `f_fmtOndalik`, `f_yuzde` kullan: elle `"$" + str(n)` yazma.

**Fare "tıkla" sözü.** Telefonda "dokun", kolda yalın söz çıksın diye girdiye göre değişen metinler `core/localization.gd` içindeki `GIRDI_SOZ` tablosundadır.

**Çizim değişirse** `module_snapshot` piksel farkı verebilir. Fark yalnız piksel ise ve bilinçli bir görsel değişiklikse: `python3 tools/snapshot_tabanini_guncelle.py` (neyin değiştiğini söyler), onaylarsan `--yaz`. Oyun durumu farkı varsa araç durur: bu bir hatadır, tabanı değiştirme. Kayıt (`save`) farkı da durdurur; ama **yeni bir ilerleme kaydı alanı eklediysen** o fark bilinçlidir: araç hangi alanların eklendiğini yazar, doğruysa `python3 tools/snapshot_tabanini_guncelle.py --kayit --yaz`.

## 8. Başa dert açmış tuzaklar

- Test sonuç dosyaları (`validation/*-results.json`) test çalışınca değişir; commit'e **sokma** (`hepsi.sh` bunları geri alır). Yalnız bilinçle güncellenen `module-snapshot-baseline.json` girer.
- Oyunun rastgelesi kendi sayacıdır (`game.random_state`); `--test` kipinde sabittir. Testte "rastgele" davranış görmek için tohumu değiştir.
- Bir sahne `scene` alanıyla yönetilir (`title`, `intro`, `play`, `pause`, `dayend`, `shop`, `night`); yeni pencere ekliyorsan `platform_game.gd` içindeki pencere listelerine (`j_CUSTOM, j_PAYP, …`) ve `device_input.gd` hedef bağlamına eklemeyi unutma.
- Piksel yazı genişliği dile göre çok değişir (Almanca ~%30 uzun). Etiketle değer yan yanaysa `maxw` ver.
- Yeni bir **oyun durumu alanı** (`G.alan`) eklersen: ilerleme kaydı için `f_saveAll` + `f_loadAndGo` + `f_resetProgress` üçünü de güncelle. (24. turdan beri gün ortası anlık görüntü yok: gün yarım kalırsa Devam Et günün başındaki kayıttan kurar, bu yüzden günlük durum alanlarını `f_startDay` bastan kurmalı; yalnız kayda yazılan alanlar günler arası taşınır.) Kayıt noktası = dükkân / gün sonu / gece / prolog sonu; oyun ve mola sahnesinde `f_saveAll` hiçbir şey yazmaz.
- **İki çizim kipi var:** HD (varsayılan; Blender atlasları + shader) ve "eski çizim" (piksel). Eski çizim yalnız karşılaştırma içindir; **F2 yalnız debug derlemesinde** çalışır. Oyun eski çizimde kalmışsa debug derlemesinde ekranın üst ortasında kırmızı etiket ("ESKİ ÇİZİM · F2", "HD KAPALI: proje içe aktarılmamış", "dokular yüklenemedi") görünür. "Oyun kötü görünüyor / HD kapalı" şikâyetinde önce bunu kontrol et: **en sık neden projenin Godot'ta hiç içe aktarılmamış olmasıdır** (taze ZIP + `godot --path .`); çözüm `Oyna.cmd` (önce `--headless --path . --import` çalıştırır) ya da projeyi editörde bir kez açmak. `hd_acik` artık "istek VE dokular yüklü"dür; dokular yoksa F2 işe yaramaz.
- Godot 4.7; `.godot/` klasörü git'e girmez. İlk açılışta içe aktarma ~30 sn sürer.

## 9. Yayın kontrol listesi (mobil → Steam)

**Ayrıntılı liste, mağaza metni taslağı ve gizlilik taslağı: [YAYIN.md](YAYIN.md), [GIZLILIK.md](GIZLILIK.md).** Aşağıdaki kısa liste teknik hatırlatmadır.

1. **Sürüm:** `project.godot` içindeki `config/version` ile `export_presets.cfg` (Windows/Android/iOS) aynı olmalı; Android sürüm kodu = `ana·10000 + ara·100 + yama` (1.0.0 → 10000). `cila` testi bunu kilitler.
2. **Paket kimliği:** `com.myfathersdoner.game` örnektir; mağazaya çıkmadan kendi benzersiz kimliğinle değiştir.
3. **Android:** dışa aktarma şablonları + SDK + kendi imza anahtarın; Play Store için Gradle/AAB. Gerçek telefonda: kare süresi (Ayarlar → "Kare süresini göster"), pil, çentik, geri tuşu.
4. **Steam:** Windows/Linux/macOS profilleri hazır. Steamworks (GodotSteam) bu pakette **yok**; başarım (64 adet) ve bulut kaydı sonradan bağlanır. Kol desteği ve 16:9 sığdırma hazır.
5. **Gün ortası çıkış (24. tur, kullanıcı kararı):** gün bitmeden uygulama kapanır / sekme kapanır / ANA MENÜ'ye çıkılırsa o gün SAYILMAZ; Devam Et günün başındaki giriş kartından başlar (müşteriler, para, istatistik, şans günün başındaki haline döner). Gün bitince alınan kayıt (gün sonu / dükkân) gerçek devam noktasıdır ve dükkândan devam eder. Arka plana almak ise günü bellekte duraklatır (geri gelince sürer); yalnız uygulama sistemce öldürülürse gün kaybolur. Gerçek telefonda dene: oyunun ortasında uygulamayı kapat, yeniden aç, Devam Et → gün girişi.
6. **Web:** `python tools/web_sablon_indir.py` + `GODOT=… sh tools/web_derle.sh --tek --zip` → `exports/babamin-donercisi.html` (tek dosya) ve `exports/babamin-donercisi-web.zip`; yayından önce `node tools/web_dene.js` ve `node tools/web_dene.js exports/babamin-donercisi.html` (gerçek tarayıcı denemesi). Ayrıntı: PLATFORMLAR.md → Web.
7. **Mağaza görselleri:** `tools/ekran_senaryo.gd` ile her dilde ekran görüntüsü al.
