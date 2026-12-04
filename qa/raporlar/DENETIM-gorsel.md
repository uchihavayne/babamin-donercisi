# Bağımsız görsel denetim (Rol B: animasyon, katman, görsel tutarlılık)

- Denetlenen kod: dal `claude/magical-gauss-iklw5k`, oyun kodu 22e4f57 (sonraki 4e2caf9 yalnız belge ekledi). Yayın derlemesi: `exports/babamin-donercisi.html` (3 Ara 22:02).
- Araçlar: Godot 4.7.2 + `tools/ekran_senaryo.gd` (kare dizileri, 960x540, `--eski 1` ile HD kapalı), aracın denetçi kopyası
  (scratchpad `denetci_b/senaryo_b.gd`: iki ek senaryo `b_seri`, `b_fis`; depodaki araç değiştirilmedi), Playwright + Chromium
  (gerçek derleme, 8 boyut), PIL (kontak tabloları, kontrast ölçümü: WCAG göreli parlaklık formülü).
- Görseller: `qa/raporlar/ekranlar-gorsel/` (B-xx = bulgu kanıtı, K-xx = temiz çıkan kontrollerin kanıtı).
- Kaynak dosyası değiştirilmedi; `git status` yalnız `qa/raporlar/` altını gösteriyor.

Yeniden üretim için ortak önek (depo kökünde):

```
GODOT=<godot yolu>; xvfb-run -a -s "-screen 0 1280x720x24" $GODOT --rendering-driver opengl3 --path . --resolution 960x540 \
  --script tools/ekran_senaryo.gd -- --test --gpu-test --senaryo <ad> --cikti <klasör> [seçenekler]
```

## Özet

| Ciddiyet | Sayı |
| --- | --- |
| ENGEL | 0 |
| YÜKSEK | 3 |
| ORTA | 8 |
| DÜŞÜK | 2 |

Ana istek olan "döner kesilirken bıçak her şeyin üstünde" **doğrulandı** (Baba'nın portresi, telefon, PAKET fişi, "+N" rozeti, HUD, öğretici karartması dahil; bkz. katman tablosu). Bıçağın üstüne çıkan tek katman başarım bildirimi ve kamera flaşıdır; ikisi bıçağın gezdiği şeritle (y 68–158 mantıksal) kesişmiyor.

## Katman (z-sırası) tablosu

Çizim sırası kaynaktan çıkarıldı (`scripts/core/game_loop.gd:200-256`, `scripts/rendering/game_draw.gd:73-400`, `scripts/platform_game.gd:213-259`) ve ekran görüntüsüyle doğrulandı. "Ön" = sonra çizilen.

| Olay / istasyon | Olması gereken | Gerçekte | Sonuç | Kanıt |
| --- | --- | --- | --- | --- |
| Döner kesimi: bıçak ↔ Baba portresi | bıçak önde | bıçak önde (`draw_cut_blade`, f_drawPlay'in sonu, `platform_game.gd:217`) | DOĞRU | `K-doner-kes-HD-kareler.png` kare 10–14, `B12-...png` kare 6–7 |
| bıçak ↔ telefon / PAKET fişi | bıçak önde | bıçak önde | DOĞRU | `B09-serit-yigini-ve-bicak-fis-ustunde.png` kare 0–4 |
| bıçak ↔ et tepsisi / tepsi kasası / "+N" rozeti / "DAYI xN" etiketi | bıçak önde | bıçak önde (etiketi tamamen örtebiliyor, B-13) | DOĞRU | `B13-...png` |
| bıçak ↔ HUD, öğretici karartması, hover ipucu | bıçak önde | bıçak önde (HUD super.f_drawPlay içinde, bıçaktan önce) | DOĞRU | kod sırası; HUD ile geometrik kesişme yok |
| bıçak ↔ başarım bildirimi / kamera flaşı | (bildirim üstte olabilir) | bildirim ve flaş bıçağın üstünde; konumca kesişmiyor | KABUL | `game_loop.gd:231-241` |
| bıçak ↔ mola karartması | karartma önde | MOLA'da bıçak hiç çizilmiyor (`bicak_durumu` scene=="play" ister) | DOĞRU | `B03-toast-mola-karartmasi-ustunde.png` |
| dokunmatik bıçak (1,35x) ↔ ekran kenarı | kırpılmamalı | sap ekranın sol kenarına ~1 px kalıyor, kırpılmıyor | DOĞRU | `K-doner-kes-dokunma-kareler.png` |
| uçan et şeritleri ↔ döner / tepsi | şerit dönerin önünde, tepsiye iner | önde, tepsiye iniyor | DOĞRU (yığılma B-09) | `B09-...png`, `K-doner-kes-HD-kareler.png` |
| patates satırı ↔ havadaki patates | satır önde | satır önde (HD) | DOĞRU (yön B-05) | `B05-HD-patates-dograma-kareleri.png` |
| uçan patates (çuval→tahta) ↔ tezgâh / çöp | patates önde | önde, gölge tahtada | DOĞRU | `K-patates-ucus-kareler.png` |
| fritöze uçan çubuklar ↔ fritöz paneli / sepet | çubuk önde | önde | DOĞRU (zamanlama B-06) | `B06-...png` |
| müşteri ↔ tezgâh | müşteri arkada | arkada (müşteriler sahnenin başında çizilir) | DOĞRU | `K-acele-musteri-gelis.png` |
| sipariş balonu ↔ müşteri / sokak | balon önde | önde | DOĞRU | `kalabalik` görüntüleri |
| yüzer yazılar (PİDE HAZIR, ISINIYOR!, İTİBAR ±) ↔ balon / tabela | okunur yerde, çakışmasız | çakışıyor | HATA (B-02, B-07) | `B02-...`, `B07-...` |
| başarım bildirimi ↔ oyun alanı | alanı örtmemeli ya da karartmalı panellerin altında kalmalı | MOLA karartmasının ve modal kartların üstünde parlak; DEPO panelini, DOĞRA etiketini, tezgâhı örtüyor | HATA (B-03) | `B03-...` (4 görüntü) |
| paneller + karartma ↔ oyun | panel önde, oyun karartılır | doğru (ipucu satırı da karartılıyor: parlaklık 239→98) | DOĞRU | `B03-toast-mola-karartmasi-ustunde.png` |
| hikâye kartı ↔ gün sonu kartı | hikâye önde, gün sonu karartılır | doğru | DOĞRU | `qa/raporlar/ekranlar-gorsel/` dışında: senaryo `gunsonu` (_b) |
| imleç / elde taşınan öğe | en üstte | imleç tüm sahnenin ve bildirimin üstünde (`game_loop.gd:250`); döner üstünde imleç yerine bıçak | DOĞRU | kod + `pg` kareleri |
| dokunmatik el görseli | — | oyunda parmak / el görseli yok; dokunmada elde tutulan öğe parmağın 20 px üstünde, bıçaktan sonra çizilir | (çizim yok, bulgu değil) | `platform_game.gd:218-220` |

## Bulgular (önem sırasıyla)

### B-01 — YÜKSEK — C3/C11 — Telefonda dokunma hedeflerinin çoğu 44 css px altında (sos şişeleri 17 px, duraklat 24×21 px)

- **Ne görüldü:** İstasyonların gerçek tıklama dikdörtgenleri (`isabet` senaryosu, `stations.targets`) mantıksal 480×270 ölçeğinde. Web kabuğu oyunu 8 px pay bırakıp sığdırıyor (`platform_shell.gd:186-189`); 667×375 telefonda 1 mantıksal px = 1,33 css px, 844×390'da 1,39. Bu ölçekle:

  | Hedef | mantıksal | 667×375'te css | 844×390'da css |
  | --- | --- | --- | --- |
  | sos şişeleri (hot / garlic / butter) | 13×27 | 17×36 | 18×37 |
  | içecek muslukları (ayran / cola / fanta) | 19×58 | 25×77 | 26×80 |
  | duraklat düğmesi (`gameplay_input.gd:42`: 18×16) | 18×16 | 24×21 | 25×22 |
  | domates / biber | 22×27 | 29×36 | 31×37 |
  | kâğıt | 24×27 | 32×36 | 33×37 |
  | telefon | 26×28 | 35×37 | 36×39 |
  | pide yığını | 48×16 | 64×21 | 67×22 |
  | kedi | 24×20 | 32×27 | 33×28 |

  Toplam 35 hedeften 22'si en az bir boyutta 44 css px altında. Dokunmada isabet toleransı yok: `station_actions.gd:126-138` `select_at` yalnız `rect.has_point` (en küçük alan kazanır); üç sos şişesi bitişik ve her biri 17 css px genişlikte.
- **Yeniden üretim:** `--senaryo isabet` (stdout `ISABET kimlik x y w h`); ölçek: (375−16)/270.
- **Beklenen:** ≥ 44 css px (OLCUTLER C3) ya da dokunma kipinde hedef büyütme / en yakın hedefe yapışma.
- **Kanıt:** `ekranlar-gorsel/B01-isabet-haritasi.png` (renkli çerçeveler = gerçek tıklama alanları), `B11-telefon-844x390-oyun.png` (gerçek derlemede 844×390 görünüm).

### B-02 — YÜKSEK — C4/C6 — Gün sonu "İTİBAR ±x" yüzer yazısı dükkân tabelasının yazısının üstüne biniyor (kırmızı üstüne kırmızı), tüm dillerde

- **Ne görüldü:** Gün bitince itibar değişimi `effects.f_ftext(..., W/2, 22, "#e2483a", sc 1.5)` ile tam tabelanın ortasına yazılıyor (`scripts/systems/itibar_system.gd:83-84`). Tabela metni ("USTA DÖNER / EFSANE LEZZET", "DÖNERMEISTER / LEGENDÄRER GESCHMACK", "MAÎTRE DU DONER …") ile üst üste biniyor; iki yazı birbirini okunmaz yapıyor. Kırmızı yazı (226,72,58) / tabela zemini (102,35,27) kontrastı **2,87:1** (koyu dış çizgiye göre 3,99:1); WCAG AA 4,5:1 altında. Artı değişim altın renginde, yine aynı yerde. Uzun dillerde (fr "RÉPUTATION -0,4") yazı tabelanın sol kenarından da taşıyor.
- **Yeniden üretim:** `--senaryo gunsonu --dil tr|de|fr` → `gunsonu_a.png` (ofset 60 kare).
- **Beklenen:** Yazı tabelanın dışında (ör. gün sonu kartının içinde ya da tabelanın altında), okunur kontrastta.
- **Kanıt:** `B02-itibar-yazisi-tabela-tr-de-fr.png` (üç dil, 2x), `B02-gunsonu-tr-tam.png`.

### B-03 — YÜKSEK — C6 — Başarım bildirimi yanlış katmanda: MOLA karartmasının ve modal kartların üstünde parlak duruyor; oyun içinde DEPO panelini, "DOĞRA" etiketini ve hazırlık tezgâhını 3,4 sn örtüyor

- **Ne görüldü:**
  1. `game_loop.gd:231-232` bildirimi sahneden ve `modal_fx`'ten SONRA çiziyor. `achievement_draw.gd:283-289` yalnız ses / rekor / başarım / şube / borç / kişisel / ev / tarif panelleri açıkken bekliyor; **MOLA** ve gün sonu / hikâye kartları listede yok. MOLA'da karartılmış ekranın üstünde parlak kalıyor (ölçüm: bildirim kutusu en parlak 239, aynı karedeki karartılmış ipucu satırı 98) ve süresi mola sırasında da işliyor (oyuncu molada açılan başarımı kaçırabilir).
  2. Oyun sırasında (y ≈ 216–245 mantıksal) hazırlık tezgâhının alt şeridini, pide tahtasının "DOĞRA" etiketini (de: "SCHNE…" yarıda kalıyor) ve **açık DEPO panelinin** alt satırlarını (Domates, son satır sayacı) örtüyor.
  3. Giriş / çıkış kaymasında (0,28 / 0,30 sn) alttaki ipucu satırının ("Önce lavaş ya da pide al!") üstünden geçiyor; iki yazı üst üste.
- **Yeniden üretim:** `--senaryo panel_gecis --say 14` (kare 13); `--senaryo telefon` (_b); `--senaryo isabet --depo 1`; `--senaryo ret --say 20` (kare 03 ile 15'i karşılaştır).
- **Beklenen:** Mola / modal kart açıkken bildirim beklemeli ya da karartmanın altında kalmalı; oyun sırasında etkileşimli panelleri / etiketleri örtmemeli.
- **Kanıt:** `B03-toast-mola-karartmasi-ustunde.png`, `B03-toast-depo-panelini-ortuyor.png`, `B03-toast-dogra-etiketini-ortuyor.png`, `B03-toast-ipucu-satirina-biniyor.png`.

### B-04 — ORTA — C6 — Eski çizimde (HD kapalı) patates doğrama: satır tahtanın sağ kenarında yerinde titriyor, patatese hiç değmiyor

- **Ne görüldü:** `counter_design.gd:279-281` satırı her zaman `x+w-12`'de çiziyor; kesimde yalnız `sin(t*25)*3` ile titriyor. Patates tahtanın ortasında; dilimler ve kıvılcımlar patatesin üstünden çıkarken satır 25–30 px sağda. Patates küçülmüyor (HD'de kesildikçe kısalıyor). HD ile yedek çizim arasındaki en belirgin animasyon farkı.
- **Yeniden üretim:** `--senaryo kesme_efekt --eski 1 --say 8 --adim 4`.
- **Beklenen:** Satır patatesin kesik yüzüne inip kalkmalı (HD'deki gibi).
- **Kanıt:** `B04-eski-cizim-satir-patatese-degmiyor.png` (karşılaştırma: `B05-HD-patates-dograma-kareleri.png`).

### B-05 — ORTA (kuşku) — C6 — Patates satırı ters tutuluyor: ağız yukarıda, sap aşağıda; patatese sapla vuruyor

- **Ne görüldü:** `assets/remake/tezgah2/atlas.json` "satir" parçası (200,639,16×43): beyaz ağız ve perçin deliği üstte, kahverengi sap altta. `counter_design_hd.gd:278` parçayı aynasız çiziyor; kesim karelerinde patatesin kesik yüzüne inen uç SAP. Eski çizim de aynı yönde (ağız üstte, sap altta), yani tutarlı ama iki çizimde de satır ters görünüyor.
- **Kuşku nedeni:** bilinçli bir "sap aşağı asılı satır" anlatımı olabilir; ancak kesim hareketinde sapın patatese değmesi okunuşu bozuyor. Yeni çizim gerekmez: dikey ayna ile çözülür.
- **Yeniden üretim:** `--senaryo kesme_efekt --say 30 --adim 2`.
- **Kanıt:** `B05-satir-sprite-8x.png`, `B05-HD-patates-dograma-kareleri.png`.

### B-06 — ORTA — C6 — Fritöz: çubuklar daha kaptayken sepet yağa inmiş, kabarcıklar ve geri sayım (9) başlamış

- **Ne görüldü:** `potato_system.gd:393-401` tıklamada `state = "fry"` ve `dur` ayarlanıyor, ardından `flyF` uçuşu başlıyor. Kare 00'da sepet yağın içinde, kabarcıklar var, sayaç "9"; ham çubuklar hâlâ tahtadaki çelik kapta. Çubuklar ~0,3 sn sonra boş ve kızarmakta olan sepete iniyor. Durum ile görsel uyuşmuyor (boş sepet kızarıyor).
- **Yeniden üretim:** `--senaryo fritoze_koy --say 12 --adim 2`.
- **Beklenen:** Sepet çubuklar indikten sonra yağa insin / sayaç inişte başlasın (ya da sepet uçuş sırasında yukarıda kalsın).
- **Kanıt:** `B06-fritoz-sepet-erken-iniyor.png`.

### B-07 — ORTA — C6/C4 — Yüzer yazılar üst üste biniyor ve sipariş balonlarını örtüyor

- **Ne görüldü:** (a) Birden çok pide aynı anda hazır olunca "PİDE HAZIR" yazıları aynı yerde üst üste doğuyor (kalabalık: üç yazı, ikisi okunmaz şekilde çakışık, turşu kabının üstünde). (b) Seri kilometre taşında "ISINIYOR!" büyük yazısı yandaki müşterinin sipariş balonunun sol kenarının üstüne biniyor (sipariş okunurluğu kısa süre bozuluyor).
- **Yeniden üretim:** `--senaryo kalabalik`; `--senaryo seri_kutla --say 10 --adim 6`.
- **Beklenen:** Aynı tür yazılar birleşmeli ya da dikey kaydırılmalı; kutlama yazısı balonların üstüne binmemeli.
- **Kanıt:** `B07-pide-hazir-ust-uste.png`, `B07-isiniyor-balon-ustune.png`.

### B-08 — ORTA — C4 — Gün giriş kartında özel gün / şehir kuralı başlıkları krem zeminde okunmuyor (1,26–3,08:1)

- **Ne görüldü:** `scripts/rendering/ui/title_draw.gd:245-273` başlık renkleri krem kart zemininde (253,243,221): "ŞEHİR KURALI" `#ffd75e` **1,26:1**, "SICAK DALGASI" `#ffc86a` **1,39:1**, "MAÇ GÜNÜ" ve "bu şubede … %50 artar" `#8ad86a` **1,57:1** (ekrandan ölçüldü: 1,57), "YAĞMURLU GÜN" `#6b9ad8` 2,63:1, "KARLI GÜN" `#5f8fc0` 3,08:1. Hepsi AA (4,5:1; büyük yazı 3:1) altında; günün kuralını anlatan satırlar bunlar.
- **Yeniden üretim:** `--senaryo sehir_giris --sehir 2`; `--senaryo giris --dil fr`.
- **Kanıt:** `B08-giris-karti-kontrast.png`, `B08-giris-karti-fr.png`.

### B-09 — ORTA — C6 — Hızlı kesimde et şeritleri dönerin önünde yığın oluyor; 15 sınırından sonra et artıyor ama şerit çıkmıyor

- **Ne görüldü:** Tam yükseltmeyle fareyle sürekli kesimde (denetçi senaryosu `b_fis`) havada aynı anda 15 şerit oluyor ve dönerin sağ yarısının önünde 0,6 sn boyunca bir öbek olarak duruyor. `cutting_system.gd:98` 15'ten sonra yeni şerit üretmiyor: stdout'ta kare 9–13'te et 15→24'e çıkıyor, uçan şerit sayısı 15'te sabit. Yani bu kesimlerin görsel karşılığı yok (durum ↔ görsel uyuşmazlığı), öncekiler ise üst üste binmiş durumda.
- **Yeniden üretim:** denetçi kopyası `senaryo_b.gd --senaryo b_fis --say 40` (scratchpad `denetci_b`); stdout `KARE i ucan_serit= et=`.
- **Kanıt:** `B09-serit-yigini-ve-bicak-fis-ustunde.png` (kare 7–11).

### B-10 — ORTA — C6/C11 — En küçük pencerede (480×270) oyun 1x'in altına küçülüyor, pikseller bulanık

- **Ne görüldü:** 480×270 pencerede kabuk 8 px pay bırakınca oyun alanı ≈ 464×261'e (0,97x) düşüyor ve yumuşatılarak küçültülüyor; "BORÇ $5,00M", "GÜN" yazıları ve tuğlalar bulanık (gerçek derleme, Chromium).
- **Yeniden üretim:** scratchpad `denetci_b/web/boyut.js` (Playwright, `en-kucuk-480x270`).
- **Beklenen:** En küçük pencerede 1x tam sayı ölçek (pay 0 ya da en küçük boyut 496×286).
- **Kanıt:** `B10-480x270-bulanik.png` (4x en yakın komşu büyütme).

### B-11 — ORTA — C4 — Telefonda en sık kullanılan yazılar çok küçük

- **Ne görüldü:** İpucu satırı ve öğretici yazılarının büyük harf yüksekliği 960 tabanında 11 px (ölçüm: `ret_15`, satır 499–511), yani 667×375'te ≈ 7 css px, x-yüksekliği ≈ 6 css px; sipariş balonu simgeleri ≈ 13 css px. Süre baskısı altında okunması zor.
- **Yeniden üretim:** `boyut.js` → `telefon-667x375-3-oyun.png`, `telefon-844x390-3-oyun.png`.
- **Kanıt:** `B11-telefon-844x390-oyun.png`, `K-21x9-ve-667x375.png` (alt yarı).

### B-12 — DÜŞÜK — C6 — Görünmeyen kesimde (süpürme) "+N" rozeti bıçağın değil imlecin yüksekliğinde

- **Ne görüldü:** `platform_game.gd:531-532` rozet yüksekliğini `j_IN.y`'den alıyor; süpürme kesiminde bıçak dönerin tepesindeyken rozet altta (Baba'nın çerçevesinin hemen üstünde) beliriyor.
- **Yeniden üretim:** `--senaryo doner_supurme --say 16 --adim 2` (kare 0–2).
- **Kanıt:** `B12-supurme-rozet-imlec-y.png`.

### B-13 — DÜŞÜK — C6 — Otomatik / süpürme bıçağı "DAYI xN" etiketini tamamen örtüyor

- **Ne görüldü:** Etiket (`game_draw.gd:7-13`, Baba çerçevesinin 13 px üstü) bıçağın süpürme şeridinde; bıçak "her şeyin üstünde" kuralı gereği geçerken etiket okunmuyor. Kural doğru uygulanmış; çakışan yer etiketin konumu.
- **Yeniden üretim:** `--senaryo son_saniye` (_a ile _b).
- **Kanıt:** `B13-bicak-dayi-etiketini-ortuyor.png`.

### Temiz çıkan kontroller (bulgu değil, kanıtlı)

- Döner kesimi (fare, HD): bıçak ucu her karede dönerin sol yüzüne ya da taze kesim yüzüne değiyor; taze kesim bandı bıçağın arkasında açılıyor; şeritler uçtan soyulup tepsiye iniyor; boş fare hareketinde kesim yok. `K-doner-kes-HD-kareler.png`.
- Döner kesimi eski çizim: düz bıçak, uç yüzeye değiyor (1 px'lik boşluk bir karede, kuşku düzeyinde değil). `K-doner-kes-eski-kareler.png`.
- Dokunmatik basılı tutma: 1,35x bıçak, ±18 px salınım, uç yüzeyde. `K-doner-kes-dokunma-kareler.png`.
- Patatesin çuvaldan tahtaya uçuşu: dönerek uçuyor, gölge ile iniş tutarlı. `K-patates-ucus-kareler.png`.
- Acele müşteri gelişi: yürüyüş ve duruş akıcı, balon gelişte açılıyor. `K-acele-musteri-gelis.png`.
- MOLA paneli açılış geçişi: karartma ve panel 14 karede yumuşak açılıyor (bildirim hariç, B-03).
- Boyut matrisi (gerçek derleme): 667×375, 844×390, 915×412, 1024×768 (4:3), 1280×800, 1280×720, 1680×720 (21:9): düzen kırılmıyor, HUD köşeleri içeride, çentik bölgesine (≈ 47 px) yanlardaki boşluk (≥ 89 css px) yetiyor; 21:9'da yan boşluklar geniş ama doğru. `K-tablet-4x3.png`, `K-21x9-ve-667x375.png`.
- de / fr / pt: MOLA paneli, gün giriş kartı, icra kartı, gün sonu kartı, hikâye kartı, "Knoblauchsoße – gesperrt" ipucu: taşma yok (kart genişliği uzun metne göre büyüyor). Taşma yalnız B-02 (fr) ve B-03 ("SCHNE…" bildirim altında kalıyor).

## Öneriler (bulgu değil)

1. İtibar yazısını (B-02) gün sonu kartının "VERDİ / KAZANÇ" bölümüne taşımak ya da tabelanın altına (y ≈ 40) indirmek, yeşil / altın dış çizgiyle.
2. Başarım bildirimi oyun sırasında ekranın üst ortasına (HUD bandının altı) alınabilir; dükkânda kart açıkken zaten böyle yapılıyor (`achievement_draw.gd:302-305`).
3. Dokunma kipinde küçük hedeflerin tıklama dikdörtgeni görselden bağımsız 33 mantıksal px'e büyütülebilir (çizime dokunmadan).
4. Satırın (B-05) `hd_ciz` çağrısına dikey ayna parametresi eklemek yeni çizim gerektirmez.

## Neye baktım / neye bakmadım

**Baktım:**
- Katman sırası: kaynakta tüm çizim zinciri + görüntüyle doğrulama (döner kesimi fare / dokunma / süpürme, HD ve eski; PAKET fişi açıkken; depo açıkken; MOLA; gün sonu + hikâye kartı).
- Kare dizileri (kontak tablolarıyla, 2x büyütmeyle): `doner_kes` (HD, eski, dokunma), `doner_supurme` (HD, eski), `kesme_efekt` (HD, eski), `fritoze_koy`, `patates_ucus`, `panel_gecis` (mola), `ret`, `acele_gelis`, `seri_kutla`, denetçi senaryoları `b_seri` (tam yükseltme, kendiliğinden kesim) ve `b_fis`.
- Tekil görüntüler: `kalabalik` (HD, eski), `telefon`, `yeni_alim`, `son_saniye`, `gunsonu`, `hikaye`, `isabet` (+depo), `sehir_giris`, `giris` (sıcak), ve de / fr / pt için 13 senaryo.
- Gerçek derleme (Chromium, Playwright): 8 boyut, menü → prolog atla → dükkânı aç → 5 sn oyun; dokunmalı bağlamlar telefon / tablet için.
- Kontrast ölçümü (PIL, WCAG formülü): itibar yazısı, giriş kartı başlıkları, son saniye sayacı (5,68:1, geçer), ceza yazısı (4,14:1 dış çizgiye karşı).

**Bakmadım / sınırlı baktım (neden):**
- Müşterinin gidiş animasyonu, ret X işaretinin sallanma eğrisi ve para uçuşunun HUD'a varışı yalnız birkaç karede görüldü, ayrıntılı kare analizi yapılmadı (süre).
- Gün başı kartının açılış animasyonu, gece / prolog / epilog sahneleri, dükkân (yükseltme) ekranının geçişleri incelenmedi.
- Ses–görüntü eşzamanlılığı denetlenmedi (ekransız ortamda ses sürücüsü yok).
- Gerçek telefon / çentikli cihaz yok; güvenli alan yalnız Chromium emülasyonunda ve `platform_shell.gd` kodundan değerlendirildi (yerel mobil derlemede `get_display_safe_area` yolu denenmedi).
- es dili ve 1920×1080 / 4K yüksek DPI incelenmedi; tr / de / fr / pt'ye odaklanıldı.
- Geliştiricinin `tests/*_visual.gd` testleri çalıştırılmadı (kendi gözümle doğruladım; tam test seti talimat gereği koşulmadı).
