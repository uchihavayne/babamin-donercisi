# Denetim — Rol A: oynanış, arayüz, metin, ekonomi

- Denetçi: A (bağımsız; geliştirme oturumunun geçmişini bilmiyor)
- Sürüm: oyun kodu 22e4f57 (HEAD sonradan 4e2caf9'a ilerledi, yalnız belgeler)
- Ortam: Godot 4.7.2 (ekransız + xvfb), yayın HTML'i (`exports/babamin-donercisi.html`) Chromium içinde (Playwright, swiftshader) gerçek fare / dokunma ile oynandı.
- Ekran görüntüleri: `qa/raporlar/ekranlar-oynanis/`
- Kendi betiklerim (depo dışında): `scratchpad/denetci_a/` (`surucu.js` etkileşimli tarayıcı sürücüsü, `gd/probe2.gd` teslim cezası ölçümü, `gd/cek.gd` 4 dilde ekran yakalama). Depoda hiçbir kaynak dosya değiştirilmedi; `git status` yalnız `qa/raporlar/` gösteriyor.

## Özet

| Ciddiyet | Sayı |
| --- | --- |
| ENGEL | 0 |
| YÜKSEK | 5 |
| ORTA | 4 |
| DÜŞÜK | 2 |

## Bulgular (önem sırasıyla)

### A-01 · YÜKSEK · C10/C2 — Eksik malzemeli dürüm, sipariş özel bir şey istemese de "İSTEDİĞİ GİBİ DEĞİL" cezası alıyor; ceza oranları tutarsız
**Ne görüldü:** 1. günde (Malzeme Seçimi yükseltmesi yok, balonda düz dürüm) yoğurdu eksik dürümü teslim edince "İSTEDİĞİ GİBİ DEĞİL!" çıktı, kazanç yarıya indi. Teslim kodunda `f_secimUyuyor` (`scripts/systems/order_system.gd:72-79`) **her** dürüm için çağrılıyor: `yok` listesi olmayan siparişte de her yan malzeme `< 4` ise "seçim uyumsuz" sayılıyor ve ×0,6 fiyat + -0,18 sabır cezası (`customer_system.gd:269-279`), zaten uygulanan kalite cezasının (`EKSİK! -%N`, customer_system.gd:258-267) **üstüne** biniyor.

Ölçüm (`gd/probe2.gd`, gün 1, standart sipariş, tam fiyat $20, bahşiş hariç):

| Teslim edilen dürüm | Kazanç | Görünen yazılar |
| --- | --- | --- |
| tam | $20 | +$24 |
| yoğurt 2/4 | $11 (-%45) | EKSİK! -%8 + İSTEDİĞİ GİBİ DEĞİL! |
| yoğurt yok | $10 (-%50) | EKSİK! -%16 + İSTEDİĞİ GİBİ DEĞİL! |
| patates yok | $8 (-%60) | EKSİK! -%28 + İSTEDİĞİ GİBİ DEĞİL! |
| et 2/4 (ana malzeme yarım) | $16 (-%20) | yalnız EKSİK! -%20 |

Ana malzemesi (et) yarım olan dürüm, 2 birim yoğurdu eksik dürümden pahalı satılıyor; `order_system.gd`'deki kural yorumu ("ücret tamamlık oranıyla çarpılır: et %40, patates %28, turşu %16, yoğurt %16") ile davranış çelişiyor. "İstediği gibi değil" sözü oyuncuyu yanıltıyor (müşteri bir tercih belirtmemişti) — haksız ve okunaksız ceza.
**Yeniden üretim:** Yeni oyun → öğreticide kutudan turşu / yoğurdu birer kez doldur → öğreticiyi bitir → ilk müşteriye bütün tepsilere tıklayarak dürüm yap (yoğurt tepsisi yalnız 2 verir) → teslim et. Mantık: `godot --headless --path . --script <scratchpad>/denetci_a/gd/probe2.gd -- --test`.
**Beklenen:** `yok` listesi olmayan siparişte yalnız kalite cezası; "İSTEDİĞİ GİBİ DEĞİL" yalnız müşterinin tercihine aykırı teslimde.
**Kanıt:** `ekranlar-oynanis/A02_eksik_teslim_ust_uste_yazi.png` (tarayıcıda gün 1, +$11 ve kırmızı yazı), kod satırları yukarıda.

### A-02 · YÜKSEK · C4 — Aynı anda doğan iki ceza yazısı birebir aynı noktaya çiziliyor, okunmuyor
**Ne görüldü:** A-01 durumunda "EKSİK! -%8" ve "İSTEDİĞİ GİBİ DEĞİL!" aynı (müşteri x, y-60) noktasında, aynı renk ve ömürde doğuyor (probe: ikisi de `x=142, y=92`). Ekranda harfler üst üste biniyor, boşluklar koyu dış çizgiyle doluyor; "İSTEDİĞİGİBİDEĞİL" ya da araya iki nokta girmiş gibi okunuyor. Oyuncu neden para kaybettiğini öğrenemiyor (süre baskısında 1,3 sn). "SOS YANLIŞ!" (customer_system.gd ~290) da aynı y-60'a yazılıyor; üç ceza birlikte gelebilir.
**Yeniden üretim:** A-01 ile aynı.
**Beklenen:** Ardışık yazılar dikey kaydırılmalı ya da tek, nedeni söyleyen ileti olmalı ("Yoğurt eksik -%8"; `order_problem()` bu metni zaten üretebiliyor).
**Kanıt:** `ekranlar-oynanis/A02_yazi_yakin.png` (3× büyütme), `A02_eksik_teslim_ust_uste_yazi.png`.

### A-03 · YÜKSEK · C9/C3 — "YENİ OYUN" onaysız, geri alınamaz şekilde kaydı siliyor; "DEVAM ET"in 4 px altında
**Ne görüldü:** Kayıt varken başlıktaki YENİ OYUN tek tıkla `f_clearSave()` + `f_resetProgress()` çağırıyor (`scripts/rendering/ui/title_draw.gd:114-118`), onay yok. Tarayıcıda 3. güne kadar oynayıp tıkladım: doğrudan "Baban vefat etti… DÜKKÂNI AÇ" kartı geldi, ilerleme silindi. Düğme DEVAM ET'e 4 px uzaklıkta; dokunmatikte düğme dışına düşen dokunuşu en yakın düğmeye yapıştıran parmak payı (tests/dokunma_yakala: 7 px) yanlış dokunma riskini artırıyor. `kayit_yedek` testine göre silinen ana kayıt yedekten de dönmüyor.
**Yeniden üretim:** Bir gün oyna → MOLA → ANA MENÜ → YENİ OYUN.
**Beklenen:** "İlerlemen silinecek, emin misin?" onayı (ya da basılı tutma).
**Kanıt:** `ekranlar-oynanis/A03_yeni_oyun_onaysiz.png` (sol: menü, sağ: tek tık sonrası).
Not: OLCUTLER "kayıt kaybı" için ENGEL der; kullanıcı eylemiyle tetiklendiğinden YÜKSEK yazdım, kapı kararını koordinatör versin.

### A-04 · YÜKSEK · C4 — Gün giriş kartındaki günün kuralı (şehir kuralı, hava, maç günü) krem zeminde neredeyse görünmez
**Ne görüldü:** Günün oynanışını değiştiren başlıklar açık renklerle krem panele (#fdf3dd) yazılıyor (`scripts/rendering/ui/title_draw.gd` ~245-275). WCAG kontrastı (eşik 4,5:1): "ŞEHİR KURALI: …" #ffd75e **1,26:1**; "SICAK DALGASI" #ffc86a **1,39:1**; "MAÇ GÜNÜ" ve "bu şubede çalışırsan geliri %50 artar" #8ad86a **1,57:1**; "☂ YAĞMURLU GÜN" #6b9ad8 2,63:1; "KARLI GÜN" #5f8fc0 3,08:1. Ölçüm ekran pikselinden (MAÇ GÜNÜ: metin (138,216,106) / zemin (253,243,221) = 1,57). 6 dilde aynı. Şubeler panelindeki "Günlük brüt gelir" ve "%50 artar" satırı (#c8a44a) da düşük kontrastlı.
**Yeniden üretim:** `tools/ekran_senaryo.gd --senaryo giris` ve `--senaryo sehir_giris --sehir 4 --gun 40`.
**Kanıt:** `ekranlar-oynanis/A04_giris_mac_gunu_kontrast.png`, `A04_sehir_kurali_kontrast_de.png` ("STADTREGEL" satırı).

### A-05 · YÜKSEK · C5 — "DEPO" de/fr/es/pt'de "dükkân" diye çevrilmiş; malzeme kutusu ile dükkân ekranı aynı adı taşıyor
**Ne görüldü:** Büyük harf "DEPO" anahtarı (kutu paneli başlığı) `dictionary_de.gd:406` "LADEN", fr "BOUTIQUE", es "TIENDA", pt "LOJA", en "STORE" olarak çevrilmiş; bunlar "dükkân" demek. Aynı dillerde dükkân ekranı da bu sözcükle anılıyor: "ZUM LADEN / À LA BOUTIQUE / IR PARA A LOJA" (DÜKKÂNA GİT), "LADEN ÖFFNEN", "VATERS LADEN", "Baue den Laden aus". Küçük harfli "Depo" (yükseltme adı) ise doğru: Lager / Réserve / Almacén / Estoque. Öğreticinin 4. adımında Almanca oyuncu "Öffne die Kiste…" der, panel başlığı "LADEN" der, alt yazı "Schublade" der: aynı nesneye üç farklı ad, biri yanlış.
**Yeniden üretim:** Dili de/fr/pt yap → öğretici 4. adım ya da oyunda kutuyu aç.
**Beklenen:** "DEPO" → LAGER / RÉSERVE / ALMACÉN / ESTOQUE (en: STORAGE).
**Kanıt:** `ekranlar-oynanis/A05_depo_ceviri_LADEN_BOUTIQUE_LOJA.png` (tr/de/fr/pt), `A05_gunsonu_dukkana_git_4dil.png`, `grep -n '"DEPO"' data/*.gd`.

### A-06 · ORTA · C2 — Öğretici, ilk müşteride ceza yedirecek kadar az stokla bitiyor
**Ne görüldü:** 4. adım ("Kutuyu aç, turşu ve yoğurt doldur") turşu ve yoğurt **≥ 4** olunca geçiyor (`session_system.gd:296-297`); bir tık +6 verir. Öğretici dürümü 4'er harcıyor → oyuncu 2 turşu / 2 yoğurtla gerçek güne giriyor; öğretici kutunun tekrar doldurulacağını söylemiyor. İlk oynayışımda gerçek günün iki dürümü de eksik çıktı ve A-01 cezasını yedi (gün 1: 3 dürüm, $45).
**Beklenen:** Adım tepsiler belli bir düzeye gelene kadar beklesin ya da öğretici sonunda "Stok bitince kutudan doldur" desin.
**Kanıt:** `ekranlar-oynanis/A07_ogretici_sonrasi_yogurt_bos.png` (öğretici bitti, yoğurt tepsisi boş).

### A-07 · ORTA · C4/C2 — Öğretici ipucu şeridi, işaret ettiği DEPO panelinin "Yoğurt" satırını örtüyor; aynı nesneye üç ad
**Ne görüldü:** 4. adımda ipucu şeridi (y≈445-475, 960×540 alanında) açılan panelin ikinci satırının (Yoğurt, sayaç) üstüne biniyor; satır etiketi okunmuyor (tıklama şeritten geçiyor, tıkanma yok). Türkçede aynı nesne: "Kutu" (ipucu), "DEPO" (panel), "çekmece" (panel alt yazısı "çekmece: kapat"). 4 dilde aynı örtüşme.
**Kanıt:** `ekranlar-oynanis/A01_depo_ipucu_ortusme.png` (tarayıcı), `A05_depo_ceviri_LADEN_BOUTIQUE_LOJA.png`.

### A-08 · ORTA · C5 — Türkçe arayüzde İngilizce "upgrade"; terim / imla tutarsızlığı
"Upgrade aldıkça işler otomatikleşir." (başlık ekranı ipucu; ilk açılışta görünür, `title_draw`/ipucu listesi) ve "Dayı için upgrade al!" (`helper_system.gd:69`). Oyunun geri kalanı "geliştirme" der. Prolog son düğmesi "DÜKKANI AÇ" (şapkasız), hemen ardından gelen kart "DÜKKÂNI AÇ".
**Kanıt:** `ekranlar-oynanis/A07_menu_upgrade_sozcugu.png`; `grep -rn "Upgrade aldıkça\|upgrade al" scripts`.

### A-09 · ORTA · C2 — Şubeler panelinin alt bilgisi, dükkân azami seviyedeyken de "önce dükkânı geliştir" diyor
Dükkân seviyesi 70/70 iken Paris "KİLİTLİ" (sebep: şubeler sıralı, önce Manila açılmalı) ama alt satır sabit: "Yeni şube açmak için önce dükkânı geliştir." (`branch_draw.gd:319`, koşulsuz). Oyuncu yapamayacağı bir şeyi yapmaya yönlendiriliyor; 6 dilde aynı.
**Kanıt:** `ekranlar-oynanis/A08_subeler_altbilgi.png`, `A08_subeler_altbilgi_de_fr_pt.png` (`ekran_senaryo --senaryo subeler`).

### A-10 · DÜŞÜK · C2 — Gün notu yanlış / eksik teslimleri saymıyor
Gün 1'de 3 dürümün 2'si cezalı teslim edildiği halde not **A** (`seri_system.gd:129-140` yalnız kaçan müşteri ve cezaya bakar). Kartta yalnız harf görünen oyuncu kusursuz gün sandı. Bilinçli olabilir; kartta bir "hatalı teslim" satırı yeterli.

### A-11 · DÜŞÜK · C9 — Gün içi kayıt çalışıyor, birkaç saniye geri sarıyor
Tarayıcıda gün ortasında sayfayı yeniledim: başlıkta DEVAM ET → aynı gün, MOLA açık, tahtadaki lavaş yerinde; saat 1:02 → 1:04 (kayıt aralığı kadar geri). Doğru davranış; bilgi amaçlı.
**Kanıt:** `ekranlar-oynanis/A_kayit_gunici_yeniden_yukleme.png`.

### Kuşku (kanıtı yetersiz, bulgu sayılmadı)
- Yardım metni dokunmatik için "Dürümü basılı tutarak sar" der; dokunmatik öğreticinin sarma adımı (`GIRDI_SOZ`'de dokunma karşılığı yok) "YUKARI sürükleyerek sar" diyor olabilir. Dokunmatik sürükleme / basılı tutmayı tarayıcıda deneyemedim (Playwright yalnız kısa dokunma).
- Eski sürüm kaydı 13. günden sonra yüklenirse icra zarfı kartı "İlk ziyaret 13. gün sabahı" der ama `f_yukle` ziyareti `gün+7`'ye koyar; denemedim.

## Doğruladığım ve tutarlı bulduğum hesaplar
- Gün süresi `60 + 2·gün + 2·seviye`: gün 1 = 1:02, gün 2 (1 seviye) = 1:06, gün 3 = 1:08 — kartlar doğru.
- Gün sonu: kazanç $45 = öğretici $24 + $11 + $10 (bahşiş $4 dahil) — kart doğru.
- Taksit birikimi gün 8, kazanç $420 → +$76 (%18), "icra 5 gün sonra" (13. gün) — 4 dilde kart doğru.
- İcra memuru kartı: istenen 1850, alınan 120, eksik 1730, gecikme +865 (%50), kalan 4.999.880 — doğru.
- Renk körlüğü (deuteranopi benzetimi): acı / sarımsaklı sos ve "istenmeyen" rozetleri şekille de ayrılıyor; sorun görmedim (`A_renkkorlugu_siparis_balonlari.png`).

## Ekonomi (bot sonuçları)
- `tests/usta_bot.gd --gun 15 --tohum 3`: ihlal yok; her gün not A, kaçan 0; günlük kazanç $119 → ~$400-600. 12. günde bot parayı yükseltmelere harcadığı için icra "ihtar" (istenen 417, ödenen 38) — kural böyle, uyarı dükkân çubuğunda var (`icra_uyari` ekranı).
- `tests/tempo.gd --gun 300`: borç 65-113. günde biter; "en ucuz yükseltmeyi al" stratejisi 5-7 ihtar, 2-3 mühür (5-9 kayıp gün) getiriyor, "şubeye biriktir" stratejisi 0-1 ihtar. Sonsuz para döngüsü görmedim. Kalan borç gün 45'e kadar 4,99M'de duruyor (HUD "$5,00M" ~45 gün kıpırdamıyor) — bkz. öneriler.

## Öneriler (bulgu değil)
- Standart sipariş balonu yalnız dürüm simgesi gösteriyor; ilk günlerde "tam dürüm = et + turşu + yoğurt + patates" bir kez söylenebilir.
- HUD borcu iki ondalıklı milyonla gösteriyor; ilk 40+ gün hiç değişmiyor. Biriken taksit / ödenen tutar yanında gösterilirse ilerleme hissedilir.
- Telefon boyunda (844×390) öğretici şeridi ve ipucu yazıları ~10 css px; Rol B'nin ölçümüne bırakıyorum.
- Gün sonu kartında ve oyunda ceza nedenini (`order_problem()`) tek satırla göstermek A-01/A-02'yi birlikte çözer.

## Neye baktım / neye bakmadım
**Baktım:**
- Yayın HTML'inde gerçek fareyle: menü → prolog (ATLA ve DEVAM) → 14 adımlı öğretici → gün 1-3, gün sonu kartı, dükkân öğreticisi (3 kart), hediye yükseltme, yükseltme kartı, mola menüsü, sayfa yenileyip devam, ana menü → yeni oyun. Telefon boyu (844×390) dokunmatik + Almanca: başlık, prolog atlama, öğretici 1-2. adım (dokunarak kesme çalıştı), mola.
- Teslim / ceza mantığı (kendi betiğimle ölçüm), öğretici adım koşulları, icra / taksit hesapları, gün süresi formülü, şube kilidi mantığı.
- Botlar: `usta_bot` (15 gün), `tempo` (300 gün); `ceviri_tarama` (geçti: 79 çift, 609 veri metni, eksik 0). Ek olarak kendi taramam: kodda `f_say/f_ftext/f_T/f_txt`'ye düz verilen Türkçe metinlerin 5 sözlükte varlığı — yalnız geliştirici panelinde 1 eksik ("Defterde yeni sayfa: dükkâna git", debug_draw.gd:300), oyuncu görmez.
- Ekran senaryoları TR: giris, gunsonu, icra_uyari/ihtar/muhur/gunsonu, hesap, dukkan, subeler, telefon, yardim, ayarlar, son_saniye, borc, kisisel; de/fr/pt: ogretici, giris, sehir_giris, gunsonu, subeler, icra_ihtar, yardim, dukkan; kendi yakalamam (tr/de/fr/pt): öğretici 4. adım, gün 8 sonu, sipariş balonları.
- Kontrast ölçümü (giriş kartı renkleri), deuteranopi benzetimi.

**Bakmadım / eksik kaldı (neden):**
- `tests/yazi_tasma.gd`: 900 sn zaman aşımıyla kesildi (sonuç yok); taşmayı yalnız ekran görüntüleriyle denetledim — de/fr/pt'de incelediğim ekranlarda taşma görmedim. **es ve en ekranlarına bakmadım.**
- Kumanda ve klavye kısayolları (yalnız yardım metnini okudum), dokunmatikte sürükle-bırak / basılı tutma (Playwright sınırı), çöp kutusu, ızgara, içecek, iskender, telefon siparişi, Dayı, çırak — bu istasyonları elle çalıştırmadım (kullanım sınırı kesintisi ve süre).
- Bozuk / eksik kayıt dosyası ve ayarların (dil, ses, titreşim) kalıcılığı: kendim denemedim; kara kutu K-KAYIT / K-DIL sonuçlarına (son koşu: geçti) güvenmedim ama yeniden de koşturmadım.
- Hikâye kartlarının tümü, Demirkent / ferman ekonomisi, rakip bahsi, eleştirmen / acele müşteri, 9 şehrin kuralları tek tek, oyun sonu (kapanış) — incelenmedi.
- Ses kapalıyken kaçan bilgi: incelenmedi.
