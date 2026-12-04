# Düzeltme kaydı — 21. tur bağımsız denetim

Üç ayrı, **geliştirici oturumunun bağlamını bilmeyen** denetçi (taze bağlamlı, yalnız okuyan) oyunu baştan aşağıya denetledi; raporları bu klasörde:
[DENETIM-oynanis.md](DENETIM-oynanis.md) (A-01…A-11), [DENETIM-gorsel.md](DENETIM-gorsel.md) (B-01…B-13), [DENETIM-kod.md](DENETIM-kod.md) (C-01…C-20; C-11…C-20 denetim
araçlarının kendi zayıflıkları). Toplam **44 bulgu**. Kural (qa/README): geliştirici bulguyu **düzeltir ya da gerekçeli "bilinen sorun" yapar; silemez.**

Durum etiketleri: **DÜZELTİLDİ** (kanıt: test adı / önce-sonra görüntü / ölçüm) · **BİLİNEN** (düzeltilmedi, gerekçesi yazılı) · **KULLANICI** (hesap, hukuki ya da tasarım kararı; senin cevabın gerek).

## Özet

| | Sayı |
| --- | --- |
| DÜZELTİLDİ (tamamen) | 27 (A-02, A-03, A-04, A-05, A-06, A-08, A-09, B-02, B-03, B-07, B-08, B-12, C-01, C-02, C-05, C-06, C-09, C-11 … C-20) |
| DÜZELTİLDİ + bir kısmı BİLİNEN / KULLANICI | 3 (A-01, A-07, C-10) |
| BİLİNEN (gerekçeli, düzeltilmedi) | 8 (A-10, A-11, B-04, B-06, B-09, B-10, B-13, C-08) |
| KULLANICI kararı / AÇIK (gerçek cihaz, tasarım, hesap) | 6 (B-01, B-11, B-05, C-03, C-04, C-07) |
| **Toplam** | **44** |

**Dürüst not:** B-01 (telefonda dokunma hedefleri 44 css px altında) bir **YÜKSEK** bulgudur ve bu turda **kapatılmadı**: düzeltme oyun sahnesinde dokunma davranışını
değiştirir (en yakın hedefe yapışma / hedef büyütme), gerçek telefonda denenmeden yapılması riskli ve "çizilen alan = tıklanan alan" testlerini etkiler. Bu yüzden **mobil
yayın adayı** demek için ya düzeltilmeli ya da gerçek cihazda "yeterli" bulunmalı (aşağıda önerim var). Masaüstü / web için engel değil.

## Oynanış denetimi (A)

| Kimlik | Düzey | Ne | Durum | Kanıt / not |
| --- | --- | --- | --- | --- |
| A-01 | YÜKSEK | Eksik malzemeli dürümde "İSTEDİĞİ GİBİ DEĞİL" yanıltıcı; ceza oranları tutarsız | **DÜZELTİLDİ (yazılar)** · oranlar **KULLANICI** | Yazılar: eksiklikte tek yazı toplam kaybı söyler (`EKSİK! -%N`, N = gerçek toplam), "istediği gibi değil" yalnız istenmeyen malzeme varsa. **Para ve sabır kuralları DEĞİŞTİRİLMEDİ** ("acımasız kural gevşetilmez"). Oran farkı (et yarım −%20, yoğurt yarım −%45) tasarım kararı olarak bırakıldı: dengelemek ister misin? `tests/ceza_yazisi.gd` (10 kontrol) |
| A-02 | YÜKSEK | Aynı anda doğan ceza yazıları aynı noktaya biniyor | DÜZELTİLDİ | Ceza yazıları sıra başına 12 px kaydırılır; genel çakışma kaçınması `effects.f_ftext` (yeni yazı taze yazının üstüne kayar, en çok 3 basamak). `tests/ceza_yazisi.gd`, `tests/yuzer_yazi.gd` (7) |
| A-03 | YÜKSEK | YENİ OYUN onaysız kaydı siliyor, DEVAM ET'in 4 px altında | DÜZELTİLDİ | "İLERLEME SİLİNECEK!" + VAZGEÇ / SİL; kayıt yalnız SİL ile silinir. `tests/denetim_duzeltme.gd` (3 bozma yakalandı) |
| A-04 | YÜKSEK | Gün giriş kartında günün kuralı krem zeminde okunmuyor (1,26–3,08:1) | DÜZELTİLDİ | Koyu tonlar: YAĞMURLU GÜN 2,63→5,86:1, KARLI GÜN 3,08→6,20, SICAK DALGASI 1,39→5,45, MAÇ GÜNÜ / %50 artar 1,57→4,86, ŞEHİR KURALI 1,26→6,46 (WCAG AA 4,5:1; hesap: krem zemin #fdf3dd). Şubeler paneli #c8a44a (2,15) → #8a5d00 (5,22) |
| A-05 | YÜKSEK | "DEPO" de/fr/es/pt'de "dükkân" diye çevrilmiş | DÜZELTİLDİ | LAGER / RÉSERVE / ALMACÉN / ESTOQUE (en: STORAGE). `tests/denetim_duzeltme.gd` (2 bozma yakalandı) |
| A-06 | ORTA | Öğretici ilk müşteride ceza yedirecek az stokla bitiyor | DÜZELTİLDİ | 4. adım turşu **ve** yoğurt ≥ 2 × ihtiyaç ister (iki kutu tıklaması). `denetim_duzeltme` (2 bozma yakalandı) |
| A-07 | ORTA | Öğretici şeridi DEPO panelinin Yoğurt satırını örtüyor; aynı nesneye üç ad | **DÜZELTİLDİ (örtüşme)** · üç ad **BİLİNEN** | Şerit DEPO adımında üstte. `ekranlar-duzeltme/A07-ogretici-depo-sonra.png` (`tools/ekran_senaryo.gd --senaryo ogretici_depo`). "Kutu / DEPO / çekmece" kozmetik, ayrı çeviri işi |
| A-08 | ORTA | Türkçede "upgrade" | DÜZELTİLDİ | "Geliştirme aldıkça…", "Dayı için geliştirme al!" (+ 5 dilde çeviri). `denetim_duzeltme` (1 bozma yakalandı). "DÜKKÂNI AÇ" kodda tek yazımla duruyor |
| A-09 | ORTA | Şubeler alt satırı hep "önce dükkânı geliştir" | DÜZELTİLDİ | `branch_draw._alt_ipucu`: yalnız gerçek seviye engelinde; yoksa "Şubeler sırayla açılır…"; hepsi açıksa boş. `denetim_duzeltme` (1 bozma yakalandı) |
| A-10 | DÜŞÜK | Gün notu hatalı teslimleri saymıyor | BİLİNEN | Bilinçli tasarım olabilir (`seri_system.f_gunNotu` kaçan müşteri + ceza sayar). Karta "hatalı teslim" satırı eklemek istersen söyle |
| A-11 | DÜŞÜK | Gün içi kayıt birkaç sn geri sarıyor | BİLİNEN | Doğru davranış (12 sn aralık), bilgi amaçlı |

## Görsel / animasyon / katman denetimi (B)

| Kimlik | Düzey | Ne | Durum | Kanıt / not |
| --- | --- | --- | --- | --- |
| B-01 | YÜKSEK | Telefonda dokunma hedefleri 44 css px altında (35 hedefin 22'si) | **AÇIK (gerçek cihaz kararı)** | Düzeltme oyun sahnesinde en yakın hedefe yapışma / büyütme ister. Arayüz sahnelerinde 7 px yakalama zaten var (`dokunma_yakala`). **Önerim:** gerçek telefonda denedikten sonra yalnız dokunma kipinde ≤ 6 mantıksal px yapışma (+ duraklat düğmesi payı), mevcut isabet testleriyle birlikte. Yanlış tıklama riski sos şişeleri (13×27) ve musluklar için en yüksek |
| B-02 | YÜKSEK | Gün sonu "İTİBAR ±x" yazısı tabela yazısının üstüne biniyor | DÜZELTİLDİ | Sağ üst köşede (tabela x 230–320 ve kart başlığı dışında; gün notu damgasının yanında). İlk deneme (tabelanın altı) kart başlığına bindi: **tam test koşusu yakaladı** (`yazi_tasma`, 3 dil), düzeltildi. `ekranlar-duzeltme/B02-gunsonu-itibar-sag-ust-{tr,fr}.png`, `tests/itibar.gd` |
| B-03 | YÜKSEK | Başarım bildirimi yanlış katmanda (mola karartması / pencerelerin üstünde) | DÜZELTİLDİ | Mola / gün sonu / açık panel varken bekler; oyunda üstte durur. `tests/bildirim_kart.gd` (15) |
| B-04 | ORTA | Eski çizimde (HD kapalı) patates satırı patatese değmiyor | BİLİNEN | Yalnız HD dokuları yüklenemezse devreye giren yedek çizim; normal oyunda HD |
| B-05 | ORTA (kuşku) | Patates satırı ters tutuluyor (sap patatese vuruyor) | **KULLANICI** | Dikey ayna ile çözülür (yeni çizim gerekmez) ama bilinçli "asılı satır" anlatımı olabilir; bakıp karar ver |
| B-06 | ORTA | Fritöz: sepet çubuklar inmeden yağa iniyor (~0,3 sn) | BİLİNEN | Salt görsel sıralama; sayaç / kural doğru. Sepeti iniş sonrasına ertelemek `potato_system` zamanlamasına dokunur |
| B-07 | ORTA | Yüzer yazılar üst üste biniyor ve balonları örtüyor | DÜZELTİLDİ | `effects.f_ftext` çakışma kaçınması. `tests/yuzer_yazi.gd` |
| B-08 | ORTA | Giriş kartı özel gün başlıkları okunmuyor | DÜZELTİLDİ | A-04 ile aynı düzeltme |
| B-09 | ORTA | Hızlı kesimde şerit yığını; 15 sınırından sonra şerit çıkmıyor | BİLİNEN | Sınırı (`cutting_system.gd:98`) kaldırmak oyunun **rastgele sayı çekimlerini** değiştirir (bot / kayıt tekrarı bozulur). Ayrı, bilinçli bir iş (determinizm bedeli) |
| B-10 | ORTA | En küçük pencerede (480×270) oyun 0,97× ve bulanık | BİLİNEN | 960×540 ve üstünde tam keskin; en küçük pencere nadir |
| B-11 | ORTA | Telefonda en sık okunan yazılar çok küçük (ipucu satırı ≈ 7 css px) | **AÇIK (tasarım)** | Yazı boyunu büyütmek HUD yerleşimini değiştirir; B-01 ile birlikte gerçek cihazda değerlendirilmeli |
| B-12 | DÜŞÜK | Süpürmede "+N" rozeti imleç yüksekliğinde | DÜZELTİLDİ | `platform_game` rozet y = bıçağın yüksekliği (görünmeyen kesimde) |
| B-13 | DÜŞÜK | Süpürme bıçağı "DAYI xN" etiketini örtüyor | BİLİNEN | Kullanıcının istediği "bıçak her şeyin üstünde" kuralının doğal sonucu (etiket 0,3 sn gizlenir) |

## Kod / platform denetimi (C) ve denetim araçlarının kendi zayıflıkları

| Kimlik | Düzey | Ne | Durum | Kanıt / not |
| --- | --- | --- | --- | --- |
| C-01 | YÜKSEK | Android geri tuşu oyunu kapatıyor | DÜZELTİLDİ | `quit_on_go_back=false`; geri: panel → mola → yalnız başlıkta çıkış. `tests/geri_tusu.gd` (24). **Gerçek telefonda denenmedi** (kullanıcı testi, YAYIN.md bölüm 2) |
| C-02 | ORTA | 1.0.0 paketleri kapı atlanarak üretildi, PCK içerik denetimi yoktu | DÜZELTİLDİ | `tools/paketle.sh` kapıdan geçmeden paket üretmez, her pakette `pck_denetle.py`; paketler kapıdan geçirilerek yeniden üretildi |
| C-03 | ORTA | Geliştirici (hile) paneli yayın derlemesinde `?dev=1` / `--dev` ile açılabiliyor | **KULLANICI** | Tek oyunculu, çevrimdışı; ekonomi sızıntısı yok. **Önerim:** yayın derlemesinde kapat (panel yalnız `-dev.html` / debug). Senin test akışını etkilediği için sormadan değiştirmedim |
| C-04 | ORTA | Steam / Game Center başarım entegrasyonu yok | **BELGELENDİ** · uygulama **KULLANICI** | YAYIN.md: oyun şu an Steam'e başarım **göndermiyor**; GodotSteam ayrı iş. Steam'e çıkacaksan karar ver |
| C-05 | ORTA | Kayıt yükleyici tür doğrulamıyor (tür bozuk kayıt HUD'u bozuyor) | DÜZELTİLDİ | `save_system.kayit_temizle` (bozuk alan atılır, aralık dışı sınırlanır). `tests/kayit_tur.gd` (25). **Gerçek tarayıcıda kanıt:** `ekranlar-duzeltme/C05-*.png`: eski derlemede üst çubuk %43 bozuk, yenide sağlam kayıtla birebir (fark 0) |
| C-06 | ORTA | Eski kayıt taşıma Linux'ta çalışmıyor (`Godot` / `godot`) | DÜZELTİLDİ | `save_store.eski_klasor_adaylari`. `tests/kayit_tasi.gd` (6) |
| C-07 | ORTA | Android / iOS ön ayarlarında hedef API, simge, ekran görüntüsü alanları | **KULLANICI** (statik denetim artık listeler) | Hedef API ≥ 35 denetlenir; boşlar "yayından önce senin yapacakların" listesinde (keystore, Apple takım kimliği, simge alanları) |
| C-08 | DÜŞÜK | Çıkışta "2 ObjectDB instances leaked" (sokak ses döngüsü) | BİLİNEN | `_exit_tree` oynatıcıları zaten durdurup boşaltıyor; mesaj motorun çıkış gürültüsü, oturum içinde birikme yok (soak) |
| C-09 | DÜŞÜK | Belgelerde eski / yanlış cümleler | DÜZELTİLDİ | YAYIN.md (Windows simge / rcedit, Steam, soak), PLATFORMLAR.md, README.md, GIZLILIK.md (yazılan tüm dosyalar, web depolama anahtarları) |
| C-10 | DÜŞÜK | Paketleme ayrıntıları (macOS iç içe zip, web zip'inde bildirim yok, şablon indirme doğrulaması) | **DÜZELTİLDİ** (zip'ler) · şablon doğrulaması **BİLİNEN** | macOS tek zip + bildirimler aynı zip'te; web zip'inde bildirimler + PCK denetimi. Şablon indirme HTTPS + zip CRC (Godot'un SHA512 dosyasıyla doğrulanmıyor: bütün tpz indirmeyi gerektirir). `web_sunucu.py` yerel deneme yardımcısı olarak bilerek zip'te |
| C-11 | YÜKSEK (araç) | Tek boşluklu "kabul" kaydı bütün YÜKSEK'leri susturuyor | DÜZELTİLDİ | `qa/ozet_yaz.py`: tam başlık / ≥ 12 karakter, gerekçe ≥ 25, kayıt başına bir bulgu, ENGEL kabul edilemez, test sonucu commit + log SHA-256 ile doğrulanır. `qa/oz_denetim_kapi.py` **16/16** |
| C-12 | ORTA (araç) | İç deneme eşiği gerekçesiz YÜKSEK'i geçiriyor | DÜZELTİLDİ | Eşik: açık YÜKSEK = 0; gerekçeli kabul ≤ 3. Kapı öz-denetimi 16/16 |
| C-13 | ORTA (araç) | Statik denetim yanlış negatifler (8 tür) | DÜZELTİLDİ | Tek tırnak / dinamik yollar, OS.execute / WebRTC / web kabuğu ağı, JSON sırları, hedef API, sürüm kodları, thread_support, quit_on_go_back… `qa/statik/oz_denetim.py` **30/30** |
| C-14 | ORTA (araç) | Kara kutu boşlukları (K-KAYIT etkisiz varyant, tek yol, WebSocket) | DÜZELTİLDİ | Gerçek varyantlar (iç içe JSON türü bozuk, ana + yedek bozuk, yarım dosya…), IDBFS enjeksiyon tuzağı çözüldü (oyuna önce kayıt yazdırılır, enjeksiyonun sürdüğü doğrulanır), sağlam kayıtla kontrol koşusu + üst çubuk farkı, WebSocket (M10: izleme kapatılınca KAÇIRDI, açıkken YAKALADI). **Eski derlemede 3 YÜKSEK yakaladı, yenide 0** |
| C-15 | ORTA (araç) | PCK denetimi yalnız ad kara listesi; APK / AAB ve gömülü PCK desteksiz | DÜZELTİLDİ | İçerik taraması (özel anahtar, bulut belirteci, imza şifresi alanı; yerel yol / e-posta uyarı), gömülü PCK (gerçek Godot çıktısında doğrulandı), zip içi PCK, APK / AAB ağacı (**gerçek Android derlemesiyle doğrulanamadı**, söyler). `qa/paket/oz_denetim.py` **30/30**, 7 bozma 7/7 |
| C-16 | ORTA (araç) | Test seti gerçek kare döngüsünü sınamıyor; 17 test listede yok; `validation/` geri alma; ortak log | DÜZELTİLDİ | `tests/gercek_kare.gd` (motorun gerçek `_process` + gerçek girdi hattı; 3 bozma yakalandı), `tests/hepsi.sh`: eksik testler eklendi, her test için bir satır, koşuya özel kayıt klasörü, "çıktı yok = geçmedi", taban dosyasını silmeyen geri alma. (Bot / ölçüm araçları — `usta_bot`, `kaos`, `tempo`, `hd_*`, `profile` — kapıda değil, elle koşulur) |
| C-17 | ORTA (araç) | Statik denetim yalnız ENGEL'de başarısız; kara kutu çıkış kodu yok sayılıyor | DÜZELTİLDİ | Statik: ENGEL 1, YÜKSEK 2, temiz 0; kapı kara kutu çıkış kodunu `kara_kutu_cikis.txt` yazar, çökmeyi nedeniyle gösterir |
| C-18 | DÜŞÜK (araç) | `paketle.sh`: Android SDK yalnız ortam değişkeninden, commit alanı | DÜZELTİLDİ | SDK Godot editör ayarından da algılanır; rapora çalışma ağacı + kapı özeti + paket denetimi sonuçları yazılır |
| C-19 | DÜŞÜK (araç) | Pakete giren test betiği yalnız print sayacı | DÜZELTİLDİ | `scripts/` altındaki `extends SceneTree` betiği YÜKSEK |
| C-20 | DÜŞÜK (araç) | OLCUTLER "yakalar" iddiaları abartılı | DÜZELTİLDİ | `qa/OLCUTLER.md` "dürüst sınırlar" bölümü + yakalamaz sütunu |

## Denetim sırasında yakalanan gerilemeler (kendi düzeltmelerimin hataları)

1. **İtibar yazısı kart başlığına biniyordu:** B-02 için ilk çözüm (tabelanın altı, y 42) gün sonu kartının başlık sekmesiyle çakıştı; `yazi_tasma` testi 6 dilden 6'sında yakaladı → sağ üst köşeye alındı.
2. **`best:0` kayıt doğrulayıcıda 1'e çekiliyordu:** yeni oyunun meşru değeri 0; `module_snapshot` "save" farkını yakaladı → alt sınır 0, `kayit_tur` testine eklendi (bozma denemesi yakalıyor).
3. **Kara kutunun kayıt sınaması boşa geçiyordu:** Emscripten IDBFS, bellekte olmayan dosyayı IndexedDB'den siler; ilk sürüm enjekte ettiği bozuk dosyanın silindiğini fark etmiyor, "temiz" diyordu. Ekran görüntüsünde (BAŞLA görünüyor) fark edildi → oyuna önce kayıt yazdırılır, enjeksiyonun sürdüğü doğrulanır.
4. **Bozuk kayıtta motor konsola hata yazıyordu (`Parse JSON failed`):** `JSON.parse_string` → `JSON.new().parse`; yeni sınama bunu eski derlemede YÜKSEK buldu.
5. **`tests/itibar.gd` kapı listesinde yoktu:** ayrıca koşuldu (yazı konumu / renk beklentisi güncellendi); `hepsi.sh` artık hepsini koşar.
6. **Kara kutu `bos` kayıt varyantında yanlış alarm veriyordu:** boş (0 bayt) kayıt dosyası enjekte edilince "dosya kayboldu" denip ORTA bulgu çıkıyordu (`!!kalan && kalan.length > 0`: boş dosya da bir dosyadır). Tam kapı koşusu bunu gösterdi → varlık `kalan !== null` ile denetlenir. Düzeltme yalnız denetim aracında; oyun ve paketler etkilenmez. Doğrulama: gerçek Chromium'da `--sadece K-AKIS,K-KAYIT` tam koşusu (453 sn): 9 varyantın 9'unda enjeksiyon sürdü ve oyun açıldı, `bos` dahil; ENGEL / YÜKSEK / ORTA / DÜŞÜK 0.

## Bu turda eklenen testler ve araçlar

Testler: `geri_tusu` 24 · `ceza_yazisi` 10 · `kayit_tur` 25 · `kayit_tasi` 6 · `yuzer_yazi` 7 · `denetim_duzeltme` 33 · `gercek_kare` 13 · `bildirim_kart` 15 (güncellendi) · `itibar` (güncellendi).
Her yeni test bozma denemesinden geçti (kaçan 0).
Araçlar: `qa/` (statik, kara kutu, paket, kapı; hepsi kendi bozuk örnekleriyle sınanır), `tools/paketle.sh`, `qa/DENETCI_GOREVLERI.md`.

## Hâlâ senin yapacakların / kararların

1. **Ses kaynağı + yapay zekâ beyanı:** `assets/audio/asset_02.mp3` içinde Suno şarkı adresi + C2PA "yapay zekâ ile üretildi" etiketi var (bağımsız PCK taramasında çıktı). Suno plan / ticari hak kanıtı, Steam yapay zekâ içerik beyanı, `assets/audio/KAYNAK.txt`. Üst veriyi **silme** (gizleme sayılır).
2. B-01 / B-11 (telefon dokunma hedefi ve yazı boyu): gerçek telefonda dene, sonra yapışma / büyütme kararı.
3. C-03 (yayında geliştirici paneli), C-04 (Steam başarımı için GodotSteam), A-01 (ceza oranlarını dengele?), B-05 (satır ters mi?), A-10 (gün notu).
4. Hesap / imza / paket kimliği (`com.myfathersdoner.game` örnek), keystore, Apple takım kimliği, noter onayı, gizlilik adresi, yaş derecelendirme, mağaza görselleri, Windows şirket adı / telif alanı (bilerek boş).
5. Gerçek cihaz testi (özellikle Android geri tuşu, dokunma, ses, 20 dk serbest oyun) ve gerçek Android / iOS derlemesi: **bu ortamda yapılamadı.**
