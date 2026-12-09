# Godot kod rehberi — 0.7.0

Oyunu `scenes/main.tscn` üzerinden çalıştır. Bütün davranış dosyaları doğrudan düzenlenebilir GDScript'tir; değişiklikten sonra kod üretimi veya HTML dönüştürme işlemi gerekmez. Godot'ta Dosya Sistemi panelinden aşağıdaki klasörleri açabilirsin.

## Oyun kuralları

Aşağıdaki yollar `scripts/` klasörüne göredir.

| Düzenlemek istediğin bölüm | Dosya ve başlangıç noktası |
| --- | --- |
| Müşterinin gelişi, beklemesi, ayrılması ve ödeme | `systems/customer_system.gd`: `f_spawnCustomer`, `f_updateCustomers`, `f_deliver`, `f_payCustomer`; `bos_yerler` (yer yoksa gelen müşteri **hiç gelmez**: camın önünde / kapıda sıra yok, 18. tur); süre 0'a inince gün **anında** biter (`core/game_loop.gd`: yalnız `SON_MUSTERI`, son 15 sn yeni müşteri gelmez) |
| Telefon siparişi ve kurye | `systems/customers/phone_system.gd`: `f_updatePhone`, `f_phoneClick`, `f_giveToCourier` |
| Dayı ve motor yardımı | `systems/customers/helper_system.gd` |
| Müşterinin rastgele yüz/kıyafet seçimi | `systems/customers/appearance_system.gd` |
| Tarif miktarları, temel fiyatlar ve kalite | `systems/recipe_system.gd`: baştaki sabitler; `f_makeOrder`, `f_wrapQuality`, `f_plateQuality` |
| Turşusuz/sossuz sipariş eşleşmesi | `systems/order_system.gd`: `order_matches`, `order_problem`, `order_bind` |
| Lavaş açma, tahta seçimi ve sarma | `systems/orders/wrap_system.gd`: `f_newWrap`, `f_activeWrap`, `f_finishRoll`, `f_applyPaper` |
| Et/malzeme ekleme, pide ve sos (26. tur: KADEMELİ doldurma: tık başına 1 / 2 / 3 / 4 birim = Servis Maşası seviyesi; bir tık YALNIZ tıklanan malzemeyi koyar) | `systems/orders/assembly_system.gd`: `f_addMeat`, `f_addIng`, `f_sauceClick`; birim `systems/equipment_tuning.gd` `meat_per_click`; değişmez kural `tests/kademe_doldurma.gd` |
| Sarımsaklı sosun kilidi (Sos Standı yalnız ACI sosu verir; sarımsak = stand + Baba'nın Defteri'ndeki "Annenin Sarımsaklısı" sayfası) | kural `systems/equipment_tuning.gd` (`garlic_on`; `core/game_setup.gd` `j_TUN.garlicOn`), sayfa `events/tarif_system.gd` (`SARIMSAK_SAYFA`; kilitliyken tarif yapılamaz), tıklama `orders/assembly_system.gd` (`f_sauceOpen`, `f_sauceClick`), sipariş `recipe_system.gd` (`f_orderWrap`: kilitliyken yalnız acı), kumanda / dokunma `station_actions.gd` (`tun("garlicOn")`, `action_feedback`), çizim `rendering/preparation_draw.gd` (`f_kilitliSarimsak`: orta şişede kilit) |
| Sürükleme ve eldeki ürünü geri bırakma | `systems/orders/drag_system.gd` |
| Döner kesme ve tepsiye et düşmesi | `systems/equipment/cutting_system.gd`: `MEAT_PER_CUT`, `f_updateShave`, `f_doSlice` |
| Döner kesme animasyonu (bıçak dikey hıza göre eğilir, kesişte döneri iter; **bıçağın ucu dönerin yüzeyine oturur**, **taze kesim yüzü bıçağın geçtiği satırda açılıp kapanır** (kon shader'ında "kesim bandı"), yüzeyden **kıvrık et şeritleri soyulur**; bıçak görünmeyen kesimde (kısayol / otomatik kesici) yüzeye değerek tüm boyunca süzülür; buhar / yağ kıvılcımı / kırıntı; koni kısa titrer; salt görsel, 19.-20. tur) | `platform_game.gd`: sabitler `FX_TAVAN`, `ITME_*`, `EGIM_*`, `KESIM_*`, `SERIT_ARALIK`; geometri `koni_geo`, `koni_sol_x` (silüet: shader'la aynı formül), `yuk_ornek`; bant `kesimler` / `kesim_bantlari` (`kesim_baslat`, `kesim_derin`, `kesim_derin_y`, `kesim_guncelle`, `kesim_supurme_y`); bıçak `bicak_durumu` (`fare` / `tut` / `supurme`), `bicak_ucu`, `bicak_y`, `bicak_itme`, `bicak_guncelle`, `egim_hedefi`, `ciz_bicak` (21. tur: portre kırpması KALDIRILDI; bıçak `f_drawPlay`'in en sonunda, Baba'nın portresi dahil her şeyin üstünde çizilir), `draw_cut_blade`; `f_doSlice` (taban kesim + bant + `kesim_seritleri` + `fx_kes`), `serit_ilerleme`, `fx_rnd` / `fx_aralik` (kendi sayacı: oyunun rastgele sayısına **dokunmaz**), `fx_guncelle`, `draw_cut_fx`, `draw_cut_feedback` (yalnız +N rozeti), `f_ucanEtHD`; çizim `rendering/game_draw.f_drawFlyMeat` (kanca; `serit_ilerleme < 0` olan, henüz soyulmamış şerit atlanır; gecikme `flyMeat[].baslat`, oyunun `t` / `sp`'si dokunulmaz), `remake_gorsel.gd` (`f_sisHD` bantları shader'a verir, `f_hdBicakEgik`, `f_hdEtDilimiDonuk`, `_serit_uret`, `uc_etrafinda`), `gpu_canvas.texture_hd_donuk` (çokgen kırpma 21. turda silindi), `shaders/sis.gdshader` (`bant_kes`, `kb0a..kb1b`); eski süzülen bıçak ve beyaz kıvılcımlar `game_sprites` + `rendering/food/spit_draw` içinde devre dışı (rastgele sayı tüketimi aynı); testler `tests/doner_kesme_fx.gd`, `tests/doner_kesme_visual.gd` |
| Döner standının oturması (22. tur, "döner standa iyi oturmuyor": mil artık büyük plakadan başlar; **baskı plakası** etin kırmızı kapağının üstüne oturur ve et azaldıkça onunla iner; **alt tutucu kup** koninin alt ucunu tutar; eski havada duran küçük plaka kalktı; salt görsel) | `rendering/food/spit_draw.gd` `f_drawSpit` (`coneTop` / `coneH` önce hesaplanır; plaka `coneTop-8..-4`, kup `coneTop+coneH-6`, 6 satır), geometri `platform_game.koni_geo`; test `tests/sokak_doner_visual.gd` (3 kütlede palet pikselleri) |
| Dönerin tıklama alanı (fare ile kesme) ve elde ürün ipucu | alan `counter_design.gd` (`positions.spit`: 44-96, Baba'yla örtüşmez); `platform_game.gd`: `mouse_cut_rect`, `can_manual_cut` (fare ile açık depo engellemez), `el_dolu_ipucu` |
| Patates doğrama ve kızartma | `systems/equipment/potato_system.gd`: `f_updateCut`, `f_updateFryer` |
| Patates kesme efekti (havada asılı doğranan bütün patates, zıplayan / havaya fırlayan dilimler, vuruş ezilmesi, sayaç sayımı; **22. tur: bıçak (satır) resmi kalktı, her vuruş yarım ay "slash" parıltısı + yıldız + kıvılcım bırakır, patates daha yükseğe uçar**; kesme zaten basılı tutarak çalışır (`chopT`); salt görsel) | durum ve olaylar `systems/equipment/potato_system.gd` (`kd_*`, `f_kesimVurus`, `f_kesimTamam`, `f_kesimEfektGuncelle`, `f_dilimKonum`, `f_sayacPorsiyon`, 22. tur: `kd_slash`, `KD_SLASH_OMUR`, `KD_KALDIR` 134, `KD_TAVAN` 20, `f_kesimKivilcim` (yalnız `f_slashAt` çağırır)), kancalar `f_slashAt` / `f_updateCut` / `core/game_loop.gd` / `systems/session_system.gd` (yeni gün temizliği); çizim `counter_design_hd.gd` (`f_drawCutBoard`, `_kesme_ucanlar`, `_patates_ezik`, `_kesme_slash`; satır resmi yalnız `kesme_efekt` kancası kapalıyken), yedek `counter_design.gd`; kanca adı `kesme_efekt`; testler `tests/kesme_efekt.gd`, `tests/kesme_efekt_visual.gd` |
| Patates sprite'ları (22. tur, "patates hiç patates gibi değil, uçları sivri": yumurta gövde, gözlü kabuk, kesik yüz krem; eski limon biçimi kalktı) | atlas parçaları `assets/remake/tezgah/atlas.png` (`patates_2..11`), `tezgah2/atlas.png` (`patates_butun`); üretici `tools/patates_yenile.py` (AYNI dikdörtgenler, `atlas.json` değişmez; `--onizleme KLASÖR` atlasa dokunmadan önizleme sayfası); test `tests/et_patates_doku.gd` |
| Uçan et şeridi dokusu (22. tur, "cips gibiler": koyu kızıl-kahve, kavrulmuş koyu kenar, lif / yağ parlaması, yırtık kenar; salt görsel, sabit tohumlu sin-hash, rastgele sayı tüketmez) | `remake_gorsel.gd` (`SERIT_*` renk sabitleri, `_serit_h`, `_serit_uret`, `f_hdEtDilimiDonuk`); test `tests/et_patates_doku.gd` |
| Panel / mola geçişleri (karartma yumuşak açılıp kapanır, panel süzülüp belirir; salt görsel) | `rendering/ui/modal_fx.gd` (`f_tick`, `f_dim`, `f_basla` / `f_bitir`, `f_son`); karartma + gövde çağrıları `platform_game.f_drawPause` (gerçek mola menüsü), `interface_draw.f_drawPause` (taban), `title_draw.f_drawTitle` (başlık tabanı), panel işlevleri `settings_draw` (ses, kişiselleştirme), `branch_draw` (şubeler, borç), `achievement_draw` (rekor, başarım), `tarif_draw` (defter); toplu opaklık `gpu_canvas.gd` (`grup_basla` / `grup_bitir`); kare başı / sonu `core/game_loop.f_frame`; kanca adı `panel_gecis`; testler `tests/modal_fx.gd`, `tests/modal_fx_visual.gd` |
| Reddedilen işlem geri bildirimi (✕ işareti + uyarı yazısı sallanması; salt görsel) | `rendering/ui/ret_fx.gd` (`bagla`, `f_bad`, `f_soz`, `f_ret`, `f_ciz`, `f_toastDx`); kancalar `core/game_setup.gd` (SFX `bad` sarmalayıcısı), `systems/session_system.f_say`, `rendering/game_draw.f_drawPlay` (en üste çizim), `rendering/ui/tutorial_draw.f_drawHoverHint` (toast kayması); yazısız reddeden altı satırda `f_ret()` (`assembly_system` ×3, `drink_system`, `paper_system`, `stock_system`); kanca adı `ret_fx`; testler `tests/ret_fx.gd`, `tests/ret_fx_visual.gd` |
| Ödül efektleri (pixelfx, 25. tur; yükseltme alımında altın patlama, başarım bildiriminde madalya kıvılcımı, "BORÇ BİTTİ" kartında konfeti; salt görsel, yalnız HD) | `rendering/ui/pixelfx_hd.gd` (`f_oyna`, `f_tick`, `f_ciz`, `f_kare`, `f_bilgi`; en çok 6 efekt, tekrar sınırı, sahne değişince atılır); kare dizileri `assets/remake/pixelfx/atlas.{png,json}` (`tools/pixelfx_pisir.py` pişirir; `remake_gorsel.atlas()` `efekt` tablosunu taşır); kancalar `rendering/shop_draw.gd` (alım), `rendering/ui/achievement_draw.f_drawBasarimToast` (bildirim yerine oturunca, tek sefer), `rendering/ui/title_draw.f_drawDebtFree` (kart yerine oturunca, tek sefer), `core/game_loop.gd` (kare başı + çizim); kanca adı `pixelfx`; testler `tests/pixelfx_hd.gd`, `tests/pixelfx_hd_visual.gd`; lisans `tools/lisans_yaz.gd` → `THIRD_PARTY_NOTICES.txt` |
| Patates tahtasının yeri, boyu ve içi (sos / kâğıt / kutuyla çakışmama) | alanlar `counter_design.gd` (`positions`: `cut`, `sauce`, `paper`); HD çizim `counter_design_hd.gd` (`f_drawCutBoard`, `_kesme_tahtasi`); tahtanın içindeki sabit noktalar `systems/equipment/potato_system.gd` (`KESME_*`, `f_kapNoktasi`, `f_inisNoktasi`, `f_kesikX`); kilitleyen testler `tests/tezgah_yerlesim.gd`, `tests/patates_tahtasi_visual.gd` |
| Izgara | `systems/equipment/grill_system.gd` |
| İçecek doldurma | `systems/equipment/drink_system.gd` |
| Kağıtla paketleme | `systems/equipment/paper_system.gd` |
| Patates kutusu doldurma | `systems/equipment/fries_box_system.gd` |
| Depo, kasa ve malzeme ikmali | `systems/equipment/stock_system.gd` |
| Yardımcı El (26. tur; depo açılınca eksik malzemeyi sırayla kendisi doldurur, 0,30 / 0,14 sn, para harcamaz, bitince depo kapanır; dolan satır altın çerçeveli + küçük el) | `systems/equipment/stock_system.gd` (`f_elDoldur`, `f_elCalisiyor`, `EL_BEKLE`, `EL_KAPAT`), ayar `systems/equipment_tuning.gd` (`hand_on`, `hand_step`), veri `data/upg.gd` (`hand`), çizim `rendering/preparation_draw.gd` (`f_yardimciEl`); test `tests/yardimci_el.gd`, ekran senaryosu `depo_el` |
| Müşteri geliş ritmi (26. tur; gün açılışı betikli 4-6 sn / +3-4,5 / +3,5-5,5, sonra normal / nefes / ikili, gün başı seyreltme, yer yoksa ritim ilerlemez) | `systems/customers/gelis_system.gd` (`f_gunBasla`, `f_aralik`, `f_isinma`; sabitler başta), çağrı `core/game_loop.gd` (spawn bloku) + `systems/session_system.gd` (`f_startDay`); test `tests/gelis_ritmi.gd` |
| Açık DEPO paneli tıklaması (altındaki kâğıt makinesi / tahtadaki açık dürüm sürükleme başlatıp tıklamayı yutmasın) ve elde ürünle depo | `systems/gameplay_input.gd` (`f_panelUstunde`), `systems/orders/drag_system.gd` (`f_updateDrag`: panel üstündeki basış sürüklemeye başlamaz); kumanda / dokunma: `station_actions.gd` (`el_geri_birakmali`, `GERI_BIRAKAN_EYLEM`, `geri_birak`) |
| Makine otomasyonu sırası | `systems/equipment_system.gd`: `f_checkAuto` |
| Ekipman seviyeleri, süreler ve kapasiteler | `systems/equipment_tuning.gd`: `shave_cd`, `meat_cap`, `fry_time`, `paper_time` |
| Satın alma doğrulaması ve sonraki seviye önizlemesi | `systems/upgrade_system.gd`; fiyat dengesi: proje kökündeki `ECONOMY.md` |
| Geliştirmelerin isimleri ve fiyatları | `data/upg.gd` (proje kökünde) |
| Kayıt içeriği, yükleme ve devam etme | `systems/save_system.gd`; diske atomik yazma + son sağlam yedek (`records.json.bak`, bozuk ana kayıtta yedekten dönüş): `save_store.gd` (`kurtarildi`, `disk_saglam`) |
| Serbest mod (22. tur, "icrasız oynanabilen mod": borç 0, icra / ihtar / mühür yok, borç hikâyeleri ve 3 borç başarımı yok, prolog yok, hijyen cezası kasadan; AYRI kayıt yuvası; ana oyun AYNEN). **23. tur: KİLİTLİ başlar, hikâye (ana oyunda borç 0) bitince KALICI açılır** | `systems/session_system.gd` (`KAYIT_NORMAL` / `KAYIT_SERBEST` / `MOD_ANAHTAR`, **kilit: `SERBEST_ANAHTAR` (`doner_serbest_acik`), `f_serbestAcik`, `f_serbestAc` (kalıcı açar, `serbest_yeni` işaretler), `f_serbestKilitle` (yalnız geliştirici / test; serbest oyun OYNANIRKEN reddeder), `f_hikayeBittiMi` (ana oyun + borç 0), `_anaKayitBitmis` (açılışta eski ana kayıtta borç 0 taraması)**, `f_serbest`, `f_modYukle` (açılışta `core/game_setup.gd`; kilitliyken hatırlanan `serbest` yok sayılır), `f_modSec` (kilitliyken `false` döner, hiçbir şey değişmez; mod değişince bellek `f_ilerlemeSifirla` ile taze kurulur; kayıtlara / gün içi görüntüye dokunmaz), `f_modBaslat`, `f_resetProgress` = `gunici_sil` + `f_ilerlemeSifirla`), `core/game_state.gd` (`mod_serbest`: başlıkta seçili mod; aktif oyunda `G.serbest`; `serbest_acik`: kilit; `serbest_yeni`: bu oturumda yeni açıldı, kaydedilmez), `systems/save_system.gd` (`serbest` alanı, `KAYIT_MANTIK`, `gunici_anahtar` moda göre; **`f_saveAll` sonunda `f_hikayeBittiMi()` ise kilit açılır: borç ödemesi / gün sonu son taksit / geliştirici SIFIR hep bu kapıdan geçer**), `systems/events/icra_system.gd` (`f_aktif`), `systems/event_system.gd` (müfettiş cezası kasadan), `systems/achievement_conditions.gd` (`_closure_196..198`), `systems/events/hikaye_system.gd` (borç koşulları `debt > 0` ister, kendiliğinden kapalı); arayüz `rendering/ui/title_draw.gd` (seçici + ilk gün kartı; seçici ana düğmelerden SONRA çizilir: kumanda "ilk hedef" = BAŞLA / DEVAM ET; **kilitliyken SERBEST düğmesi yerinde kalır (yerleşim aynı), etiketsiz çizilir + `f_kilitCiz` soluklaştırır, asma kilit + etiketi birlikte ortalar; kayıt yokken kalıcı ipucu satırı, kayıt varken dokununca `f_kilitIpucu` baloncuğu (`kilit_ipucu`, 2 sn); borç bitti kartı (`f_drawDebtFree`) kilit yeni açıldıysa "SERBEST MOD AÇILDI" duyurur**), `rendering/ui/debug_draw.gd` (geliştirici konsolu borç satırında "SERBEST: KİLİTLİ / AÇIK" düğmesi), `hud_draw.gd` (SERBEST etiketi), `achievement_draw.gd` (rekor paneli); test `tests/serbest_mod.gd` (+ `tests/dev_konsol.gd` kilit düğmesi), bot `tests/usta_bot.gd --serbest` (önce kilidi açar), ekran aracı `tools/ekran_senaryo.gd` (`baslik --acik 1 --ipucu 1`, `borc_bitti`) |
| Dokunmatik parmak hatası payı (arayüz düğmelerine yapıştırma) ve yükseltme rozetlerinin gezinme hedefi olması | `device_input.gd` (`TOUCH_SNAP`, `snap_touch`, `route_pointer`); rozet hedefleri `rendering/shop_draw.gd` (sonda `add_target(..., "upgrade")`) |
| İlk açılış dili (yerel derlemede aygıt dili) | `core/localization.gd` (`f_sistemDili`, `sistem_dili_deneme`, `f_loadLang`) |
| Başarım bildiriminin yükseltme kartını örtmemesi | `rendering/ui/achievement_draw.gd` (`f_drawBasarimToast`: kart açıkken üst ortada); bayrak `j_SHOP.kartAcik` / `kartKutu` (`shop_draw.gd`) |
| Gün ortası çıkış (24. tur; eski 11. tur gün içi anlık görüntüsü KALDIRILDI) | `systems/save_system.gd`: `f_saveAll` (oyun / mola sahnesinde yazmaz), `f_loadAndGo` (bellek kayıttan kurulur → gün girişi ya da `gunBitti` ise dükkân), `gunici_sil` (eski anahtarı temizler); `systems/session_system.gd`: `f_gunIcinde`, `f_gunuAt`, `f_dukkaninaDon`, `f_bellegiKayittanKur`, `G.gunBitti` (`f_endDay` açar, `f_gunBaslat` / `f_startDay` kapatır); `platform_game.gd`: `f_appPause` (yalnız dükkân / gün sonu / gece kaydeder), mola ANA MENÜ onayı (`ana_menu_onay`) |
| Gün başlangıcı/sonu ve sıfırlama | `systems/session_system.gd` |
| Gün zorluğu, şube ve ekonomi ayarları | `systems/progression_system.gd` |
| Para toplama ve para animasyonunun güncellemesi | `systems/payment_system.gd` |
| Hava, rakip, aile giderleri, lider ve denetim | `systems/events/`: `weather_system`, `rival_system`, `household_system`, `leader_system`, `regulation_system` |
| Rakip bahislerinin hedefi (son 3 gün ortalaması) | `systems/events/rival_system.gd`: `BAHIS_KAT`, `f_bahisHedefi`, `f_bahisGunuKaydet`, `f_bahisTuruSec`; gün sonu çağrısı `session_system.f_endDay` |
| İcra: taksit birikir, haftada bir sabah memur tahsil eder, ihtar / kepenk mühürü | `systems/events/icra_system.gd` (durum `G.icra`: `birikim`, `sonraki`, `ihtar`, `muhur`, `atla`, `ziyaret`; API `f_gunSonu`, `f_sabahZiyareti`, `f_ziyaret`, `f_odendi`, `f_taksitiOde`, `f_gunAtla`, `f_yukle`); ekran `rendering/ui/icra_draw.gd`; kayıt `save_system.f_saveAll` / `f_loadAndGo` |
| Şehir kuralları + ziyaret primi | veri `data/sehir_kural.gd` (`game.j_SEHIR_KURAL`); `systems/city_rules.gd` (`f_kural`, `f_carpan`, `f_yer`, `f_teslimCarpani`, `f_ziyaretTaban`); ekran: şube paneli rozetleri (`branch_draw`), gün giriş kartı (`title_draw.f_drawIntro`), gün sonu yıldızı (`day_end_draw`) |
| Seri: ardışık kusursuz servis zinciri (gösterge, prim, kilometre taşları, bozulma) + gün notu (S/A/B/C) | `systems/seri_system.gd` (`ESIK`, `ADIM`, `TAVAN`, `ASAMA`; durum `G.stat.seri`, `seriEn`, `seriPrim`, `musteri`; API `f_teslimSonu`, `f_boz`, `f_prim`, `f_oran`, `f_gunNotu`; teslimden `customer_system.f_payCustomer`, kopmadan `f_updateCustomers`); ekran: `rendering/ui/seri_draw.gd` (`f_ciz`: HUD plakası `hud_draw` içinden; `f_gunNotu`: damga, `day_end_draw` içinden); test `tests/seri.gd` |
| Acele müşteri (sabrı kısa, ödülü yüksek özel müşteri: üretim koşulları, sabır x0,55, ≤ 2 ürün, hızlı +%100 / geç +%50 ödül, kaçırınca mevcut kural) | `systems/customers/acele_system.gd` (`ILK_GUN`, `ORAN`, `ARA`, `GUN_MAX`, `SON_SN`, `SABIR`, `URUN_MAX`, `HIZLI_ESIK`, `ODUL`, `ODUL_HIZLI`; müşteri alanı `c.acele`; durum `G.stat.aceleVar` / `aceleOk` / `aceleKacan` / `aceleKazanc` / `aceleBekle`, kalıcı `G.stats.acele`; API `f_dene`, `f_yap`, `f_uygun`, `f_odul`; kancalar `customer_system.f_spawnCustomer` + `kapidan_gir` (üretim), `f_updateCustomers` (varış / kaçış), `f_payCustomer` (ödül)); ekran: `rendering/ui/acele_draw.gd` (balon çerçevesi + rozet + yarım işareti `order_draw` içinden, gün sonu etiketi `day_end_draw` içinden); başarımlar `acele_5`, `acele_30`; test `tests/acele.gd` |
| Eleştirmen müşteri (kusursuzluk sınavı: iyi yorum = +%150 ödül + kalan gün bahşiş +%25; hata / kaçış = kötü yorum, bahşiş -%25) | `systems/customers/elestirmen_system.gd` (`ILK_GUN`, `ORAN`, `ARA`, `ILK_BEKLE`, `GUN_MAX`, `SON_SN`, `URUN_MAX`, `ODUL`, `YORUM`; müşteri alanı `c.elestirmen`; durum `G.stat.elestirmenVar` / `elestirmenBekle` / `yorum`, kalıcı `G.stats.elestirmenIyi` / `elestirmenKotu`; API `f_dene`, `f_yap`, `f_uygun`, `f_odul`, `f_bahsis`, `f_yorumVer`; kancalar acele ile aynı yerlerde + `f_payCustomer`); ekran: `rendering/ui/elestirmen_draw.gd` (mor balon çerçevesi + yıldız rozeti `order_draw` içinden, HUD yorum plakası `hud_draw` içinden); başarım `elestirmen_5`; test `tests/elestirmen.gd` |
| Dükkân itibarı (0-5 yıldız; gün notu S/A/B/C itibarı bir hedefe doğru yürütür = üssel ortalama, 5. yıldız sürekli S günü ister; yüksek itibar = ±%7,5 müşteri sıklığı ve ±%12,5 bahşiş; gün giriş kartında yıldız satırı + tek seferlik ipucu) + 1 başarım | `systems/itibar_system.gd` (`BASLA`, `NOTR`, `TAVAN`, `MUSTERI`, `BAHSIS`, `HEDEF`, `ADIM`, `FARK_GOSTER`, `YILDIZ_PAY`, `GOSTER_GUN`; kalıcı `G.stats.itibar` / `itibarEn` / `itibarGordu`, günlük `G.stat.itibarFark`; API `f_deger`, `f_aralik`, `f_bahsisCarpan`, `f_bahsis`, `f_hedef`, `f_degisim`, `f_gunSonu`, `f_yildizSayi`, `f_yildizCiz`, `f_etkiMetni`, `f_ipucu`); kancalar: `core/game_loop.gd` (müşteri gelme aralığı × `f_aralik`), `customer_system.f_payCustomer` (`f_bahsis`, `f_ipucu`), `session_system.f_endDay` (`f_gunSonu`), `rendering/ui/title_draw.f_drawIntro` (yıldız satırı); test `tests/itibar.gd`; ekran görüntüsü `tools/ekran_senaryo.gd --senaryo giris --itibar 3.8` |
| Özel karakter tanışması (5 özel müşterinin ilk gelişinde repliği bir kez gösterilir; gizli başarım `ozel_5`) | `systems/customers/tanisma_system.gd` (`f_geldi`, `f_sayi`; kalıcı `G.stats.tanisilan`); veri `game.j_KALIP_REPLIK`; test `tests/tanisma.gd` |
| Hikâye kartları + kapanışın Demirkent sahnesi | veri `data/hikaye.gd` (`game.j_HIKAYE`, `game.j_EPI_DEMIRKENT`); `systems/events/hikaye_system.gd` (`G.hikaye = {gorulen, sira}`; `f_kosul`, `f_tara`, `f_kart`, `f_kartKapat`, `f_yukle`, `f_epiDemirkent`); ekran `rendering/ui/hikaye_draw.gd`; kapanış `story_draw.f_epiStart` (temel liste `j_EPI_TEMEL`, aktif `j_EPI_SCENES`) |
| Baba'nın Defteri (kayıp tarifler) | veri `data/tarif.gd`; `systems/events/tarif_system.gd` (`f_sayfaBul`, `f_siparisKarisitir`, `f_odul`, `f_menuBonusu`, `f_yukle`); ekran `rendering/ui/tarif_draw.gd` (`f_drawDefter`, `f_drawYeniSayfa`, `f_dugme`, `f_yildiz`); durum `G.tarif`, panel `j_TARIFP` |
| Uçan patates ve "fritöze koy" animasyonu | çizim `remake_gorsel.gd` (`f_hdUcanPatates`, `f_hdUcanCubuk`, `f_hdFritoz`, `ucan_aci`, `ucan_olcek`), yedek `rendering/game_draw.gd`, `gpu_canvas.gd` (`texture_hd_donuk`); mantık `systems/equipment/potato_system.gd` (`f_inisNoktasi`, `FRITOZ_UCUS`, `f_cubukBaslangic`, `f_sepetNoktasi`, `f_fritozInis`), `core/game_loop.gd` (`flyP`, `flyF`, `cut.land`, `fryer.gir`) |
| Web (tarayıcı) sürümü | `web/kabuk.html` (özel HTML kabuğu: yükleme ekranı, 6 dil, hata), `web/tek_dosya_yukleyici.js` + `tools/web_tek_dosya.py` (motor + veri tek HTML'e gömülür: `fetch` / `AudioWorklet` yönlendirmesi), `scripts/web_ortam.gd` (`web`, `dokunmatik`, `dil`), kullanım: `platform_shell.gd` (`mobile`), `device_input.gd` (ilk kip), `core/localization.gd` (`f_loadLang`); profil `export_presets.cfg` (`Web`); araçlar `tools/web_derle.sh`, `web_sablon_indir.py`, `web_sunucu.py`, `web_dene.js` |
| Haptik geri bildirim (telefon / kol titreşimi) | `core/haptics.gd` (`DESEN`, `bagla`, `darbe`, `tick`, `sustur`, `acik`); bağlantı `core/game_setup.gd` (`haptics.bagla(j_SFX)`), `platform_game.gd` (`advance`, `f_appPause`); ayar `platform_shell.gd` (`show_settings`, `controls/haptics`); Android izni `export_presets.cfg` (`permissions/vibrate`) |
| Çöp, kedi, elektrik kesintisi ve gece olayı | `systems/event_system.gd` |
| Çöp kutusu davranışı (boşalt / ürünü at) | `systems/event_system.gd`: `cop_eylemi`, `f_trashClick`, `f_dropOnTrash`, `f_discardBoard`; sürükleme: `orders/drag_system.gd`, `device_input.gd`; kumanda: `station_actions.gd` |
| Başarım açma ve koşulları | `systems/achievement_system.gd`, `achievement_conditions.gd` |
| Geliştirici konsolu (T / sağ üstteki DEV; yalnız geliştirme derlemesi) | açma kuralı `core/game_setup.gd` (`__DEV_BUILD`), `web_ortam.gd` (`dev_istek`: masaüstü `--dev` **ya da çalıştırılabilir dosyanın yanındaki `dev.txt`** (`dev_isaret_var`; macOS'ta `.app`'in yanında), web `?dev=1` / `window.DONER_DEV`); panel `rendering/ui/debug_draw.gd` (`f_testSatir2`: DEFTER+ / DEFTER HEPSİ / GÜN +10 / İTİBAR / ELEŞTİRMEN / ACELE / MÜFETTİŞ); tek dosya üretimi `tools/web_tek_dosya.py --dev`, `tools/web_derle.sh --tek --dev`; **test paketleri `-DEV` (22. tur):** `tools/paketle.sh` her masaüstü arşivinin yanına `dev.txt`'li `-DEV` kopyası ve `web-DEV.html` üretir (`dev_arsivi`); yayın paketlerinde `dev.txt` YOKTUR; test `tests/dev_konsol.gd` |
| Dile göre sayı/para/yüzde biçimi | `core/math_utils.gd`: `f_fmtMoney`, `f_fmtShort`, `f_fmtOndalik`, `f_yuzde`, `binlik_ayraci` |
| Girdi aygıtına göre söz ("tıkla" / "dokun") | `core/localization.gd`: `GIRDI_SOZ`, `girdi` |
| Şehir renkleri ve sokak trafiği | `systems/city_system.gd`, `traffic_system.gd` |
| Android geri tuşu (açık pencere / panel → önce kapanır; oyunda geri = mola, molada geri = devam; yalnız başlıkta çıkış) | `project.godot` `application/config/quit_on_go_back=false`; `platform_shell.gd` (`_notification` WM_GO_BACK_REQUEST, `geri_istegi`), `device_input.gd` (`back`, `pause`); test `tests/geri_tusu.gd` |
| Kayıt doğrulama (alan türü / aralığı; bozuk alan atılır, aralık dışı sınırlanır; eski kayıt taşıma Linux'ta da çalışır) | `systems/save_system.gd` (`f_loadGame` → `kayit_temizle`, `KAYIT_SAYI` / `KAYIT_TAMSAYI` / `KAYIT_MANTIK` / `KAYIT_SOZLUK`, `kayit_onarilan`); `save_store.gd` (`_oku` sessiz JSON, `eski_kaydi_tasi`, `tasi_klasorden`); testler `tests/kayit_tur.gd`, `tests/kayit_tasi.gd`, `tests/kayit_yedek.gd` |
| Teslim ceza yazıları (eksik malzeme: tek yazı toplam kaybı söyler; "istediği gibi değil" yalnız istenmeyen malzeme varsa; yazılar 12 px kaydırılır; para kuralı AYNI) | `systems/customer_system.gd` (deliver: `v_taban`, `v_yazi_sira`, `v_istenmeyen`); test `tests/ceza_yazisi.gd` |
| Yüzer yazı çakışma kaçınması | `core/effects.gd` `f_ftext` (taze yazının üstüne kayar, en çok 3 basamak); `systems/itibar_system.f_gunSonu` (gün sonu itibar yazısı sağ üstte); test `tests/yuzer_yazi.gd`, `tests/itibar.gd` |
| YENİ OYUN onayı ("İLERLEME SİLİNECEK!" + VAZGEÇ / SİL) | `rendering/ui/title_draw.gd` (`yeni_onay`) |
| Gerçek kare döngüsü + gerçek girdi hattı sınaması | `tests/gercek_kare.gd` (`--fixed-fps 60`; kabuk `_process` + `Input.parse_input_event`, pencere pikseli = `root.get_final_transform() * mantık`) |
| Bağımsız kalite kontrol (statik + kara kutu + paket içeriği + kapı; kendi kendini sınar) | `qa/` ([qa/README.md](qa/README.md), `qa/OLCUTLER.md`, `qa/DENETCI_GOREVLERI.md`); paketleme `tools/paketle.sh` ([PAKETLEME.md](PAKETLEME.md)); düzeltme kaydı `qa/raporlar/DUZELTME-KAYDI.md` |

## Görseller

| Bölüm | `scripts/` altındaki dosya/klasör |
| --- | --- |
| Onaylanan tezgâhın güncel ölçüleri ve ekipman yerleşimi | `counter_design.gd` |
| Sipariş balonu, malzeme simgeleri, paket fişi | `rendering/order_draw.gd` |
| Döner ve kesim bıçağının temel çizimi | `rendering/food/spit_draw.gd` |
| Et/turşu/patates piksel parçaları ve tepsi altyapısı | `rendering/food/ingredient_pixels.gd`, `tray_draw.gd` |
| Tepsilerin içindeki malzemelerin yerleşimi | `rendering/ingredient_draw.gd` |
| Açık/sarılı dürüm ve tabak | `rendering/food/wrap_draw.gd`, `plate_draw.gd` |
| İçecek/patates bardağı, tatlı ve eldeki ürün | `rendering/food_draw.gd` |
| Fritöz, içecek, paketleme, sos, garnitür ve doğrama | `rendering/stations/` |
| Dayı, müşteri, kıyafet ve portre çizimi | `rendering/characters/`: `chef_draw`, `customer_draw`, `costume_draw`, `portrait_draw` |
| Yüzün ortak piksel yardımcıları | `rendering/character_draw.gd` |
| Sokak/bina, araç, yaya, pencere ve özel binekler | `rendering/street/` |
| Sokağın katmanlarını birleştirme | `rendering/street_draw.gd`; sıralanan nesne callback'leri: `street/street_actors.gd` |
| Sokak katman sırası ve şemsiye (22. tur, "yayalar eşyaların üstünden yürüyor", "şemsiye olmamış"): yayalar sokak eşyalarından (lamba direği, posta kutusu, ağaç gövdesi, trafik ışığı) ÖNCE çizilir, eşyalar onları örter; yağmurda şemsiye kişinin ÖNÜNDE tutulur (kubbe yöne 2,5 px kayar, sap açık tahta tonlu 1 mantık px, eldeki tutamak), kafayı delmez | `rendering/street_draw.gd` `f_drawStreet` (yaya döngüsü `f_drawStreetProps`'tan önce); şemsiye `remake_gorsel.gd` (`f_hdYaya`, `_semsiye_sap`); test `tests/sokak_doner_visual.gd` (esyalı / esyasız kare farkıyla "iç piksel" maskesi) |
| Dükkân arka planı ve temel tezgâh | `rendering/shop_background.gd`, `counter_draw.gd` |
| Oynanış sahnesini birleştirme | `rendering/game_draw.gd` |
| Hazırlama tahtası, bıçak ipucu ve depo paneli | `rendering/preparation_draw.gd` |
| Telefon/kurye, duvar süsü ve imza | `rendering/phone_draw.gd`, `decor_draw.gd`, `signature_draw.gd` |
| Hava, denetim ve dükkân olaylarının çizimi | `rendering/events/` |
| HUD, başlık, dil seçimi, ayarlar, gazete, başarımlar | `rendering/ui/` — dosya adları ilgili ekranı belirtir |
| Ortak panel/düğme ve mola çizimi | `rendering/interface_draw.gd` |
| Geliştirme mağazası ve gün sonu | `rendering/shop_draw.gd`, `day_end_draw.gd` |
| Hikâyenin her sahnesi | `rendering/story/`; sahne geçişleri: `rendering/story_draw.gd` |
| Logo ve piksel yazı (uzun metni sığdırma: `{"maxw": N}`, `kisalt`; test izleme kancası `izle`) | `rendering/logo_draw.gd`, `text_draw.gd` |
| Son 10 sn saat halkası | `rendering/ui/hud_draw.gd`: `son_saniye_halkasi` |
| Telefon fişi başlığı | `rendering/order_draw.gd`: `fis_basligi`, `FIS_BASLIK_W` |
| Başarım rozet sütunu, rekor satırları | `rendering/ui/achievement_draw.gd`: `rozet_sutunu`, `gunluk_kacan`, `REKOR_HUCRE_W` |
| PNG atlasları, pozlar ve önbellekler | `game_sprites.gd`, `sprite_library.gd`, `rendering/sprite_draw.gd` |

`rendering/ui/legacy_order_draw.gd` özgün sipariş balonunun temel çizimidir. Güncel oyunda `order_flow.gd` üzerinden `rendering/order_draw.gd` kullanılır. Benzer şekilde `rendering/stations/` temel çizimleri, `counter_design.gd` yeni tezgâh yerleşimindeki özelleştirmeleri içerir. Bir nesne için çalışan sürümün özelleştirmesini kontrol et.

## Ortak altyapı

- `game.gd` **311 satırdır**: modülleri oluşturur ve özelleştirilen çağrıları bağlar. Önceki 527 yönlendirme kaldırıldı. En uzun uygulama dosyası `rendering/characters/customer_draw.gd`, **509 satırdır**. Dosyalar fonksiyon ortasından veya sabit satır sayısıyla bölünmedi.
- `core/game_state.gd` **284 satırdır**: aynı oyun örneğinin ortak verileri. `game.j_G.meat` bütün modüllerde aynı tepsiyi gösterir. Modüller `core/game_module.gd` ile sahibine bağlanır; küresel singleton veya ayrı oyun kopyası oluşturulmaz.
- `core/game_setup.gd` başlangıç verilerini, `core/game_loop.gd` güncelleme/çizim sırasını, `core/math_utils.gd` matematik yardımcılarını tutar. Dil, ses ve efektler de `core/` altındadır.
- `systems/gameplay_input.gd` oyun alanındaki işlemleri; `device_input.gd` cihaz girdilerini; `station_actions.gd` bağlamsal istasyon eylemlerini yönetir. `platform_shell.gd` ekran ölçeği ve yerel arayüzdür.

Normal çağrılar doğrudan sorumlu sisteme gider:

```gdscript
# Oyun nesnesine erişen bir modül veya test içinden:
game.assembly_system.f_addMeat()
game.phone_system.f_updatePhone(delta)
game.save_system.f_saveAll()
```

**Özelleştirilen girişler korunur.** Örneğin `game.f_doSlice()` kesme stok işleminin yanında platform katmanındaki bıçak/`+3` geri bildirimini çalıştırır; `game.f_newWrap()` özel sipariş bağlar. Bunları doğrudan temel modüle çağrıya çevirmek özelleştirmeyi atlar. `game.gd` içinde kalan 65 giriş; bu özelleştirmeler, başlangıç ve görsel üretim araçlarının ihtiyaç duyduğu callback'lerdir.

`order_system.gd` içindeki `game.wrap_system.f_newWrap(...)` gibi bazı çağrılar özellikle temel işlemi çağırır. Bu çağrıları `game.f_newWrap(...)` yapmak aynı sipariş işlemine tekrar girer.

```mermaid
flowchart TD
    Scene[main.tscn / platform_shell] --> Platform[platform_game / cihaz ve yaşam döngüsü]
    Platform --> API[game.gd / modül kurulumu ve özelleştirmeler]
    API --> Rules[systems / bağımsız sorumluluklar]
    API --> Draw[rendering / nesne ve ekranlar]
    Rules --> State[core/game_state / ortak oyun verisi]
    Draw --> State
    Draw --> Canvas[GPUCanvas / PNG atlasları]
```

`f_` ve `j_` adları kaynak eşleştirmesi için korunmuştur. Eski `game.js:...` yorumları yalnızca referanstır; çalışan kod GDScript'tir. Eski özel scriptlerinde `game.f_addMeat()` gibi kaldırılan normal yönlendirmeler varsa yukarıdaki doğrudan modül yolunu kullan. Projedeki testler ve görsel üretim araçları yeni yollara uyarlandı.

## Sık yapılan değişiklikler

- **Bir kesişte verilen et:** `systems/equipment/cutting_system.gd` başındaki `MEAT_PER_CUT`. Şu anda 3; tepsi kapasitesi (`equipment_tuning.meat_cap`, şu anda 24 = 6 dürüm) uygulanır. `game.gd` aynı sabiti dışarıya sunar.
- **Bıçağın temposu:** `systems/equipment_tuning.gd` içindeki `shave_cd`. `shave_dist` gereken hareket mesafesidir; `meat_per_click` dürüme eklenen maşa miktarıdır.
- **Tarif miktarı/fiyatı:** `systems/recipe_system.gd` başındaki sabitler. Porsiyon değiştirirken `order_system.gd` özel sipariş kontrolünü ve `order_draw.gd` göstergelerini de kontrol et; mevcut tarif dört birimliktir.
- **Müşteri yoğunluğu ve sabrı:** `progression_system.gd` içindeki `f_dayCfg`, `equipment_tuning.gd` içindeki `patience` ve `slots`; hareketler `customer_system.gd` içindedir.
- **Yeni kayıt alanı:** `save_system.gd` içindeki `f_saveAll` listesi, `f_loadAndGo` eski kayıt varsayılanı ve `core/game_setup.gd` / `session_system.gd` başlangıç değeri.
- **Pixelorama:** `art/pixelorama/` kaynakları ve `assets/sprites/` atlasları proje kökündedir; bu sürüm görselleri yeniden üretmez.

## Doğrulama

Yeni başlayanlar için kısa yol haritası: [REHBER.md](REHBER.md). Godot'ta eski oturumu **F8** ile kapatıp **F5** ile başlat. Kayıt yolu ve şeması korunur.

```sh
godot --headless --path . --script tests/order_flow.gd --quit-after 600 -- --test
godot --headless --path . --script tests/cutting.gd --quit-after 600 -- --test
godot --headless --path . --script tests/module_services.gd --quit-after 600 -- --test
godot --headless --path . --script tests/module_snapshot.gd --quit-after 1200 -- --test
godot --path . --script tests/order_flow_visual.gd --quit-after 800 -- --test --gpu-test
```

`module_services.gd` bağımsız oyun örnekleri ve disk kaydını; `module_snapshot.gd` beş sahnenin pikselleri/oyun durumu ile kayıt içeriğini kontrol eder. 0.5.4'ten alınan referans görüntüler ve rastgele sayı durumu karşılaştırılır. Bilinçli görsel/kural değişikliklerinde referanslar ayrıca gözden geçirilmelidir. Güncel kapsam ve sonuçlar `VALIDATION.md` içindedir.
