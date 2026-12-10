# Kazanç ve geliştirme dengesi — 0.7.0

Amaç: ilk gün anlamlı bir iyileştirme alabilmek, birkaç gün içinde yeni ürün açmak, sonraki seviyelerde hız/kapasite kazanmak. Başlangıç araçları kullanılabilir kalır; otomatik kesici ve diğer tam otomasyonlar son seviyelerdedir.

## Satış fiyatları

| Ürün | Önce | Şimdi |
| --- | ---: | ---: |
| Sade dürüm | 15 | 20 |
| İçecek | 10 | 13 |
| Patates porsiyon | 12 | 15 |
| Ayran | 9 | 12 |
| Tatlı | 14 | 18 |
| İskender (ekler hariç) | 29 | 37 |

Izgara farkı 7→8, sos 4→5, domates 5→6, biber 6→8. Ana ürünlerin satış fiyatı yaklaşık %25–33 arttı. Hızlı servis bahşişi aynı formülü kullanır; %18 borç kesintisi, şehir/şube gelirleri ve 1,9 telefon siparişi çarpanı korunur.

Para parçalarına bölünürken her parçanın ayrı yuvarlanması bazen kasa ile satış raporunu farklı yapıyordu. Artık kalan birimler parçalar arasında dağıtılır: örneğin 23 birimlik ödeme 12+11 gelir. Gösterilen gelir, toplanan para ve borç hesabı aynı tutarı kullanır.

## Ekipman fiyatları

Her tutar **o seviyeye geçişte ödenen ek fiyat**tır; birikimli toplam değildir. Seviye sayıları ve mevcut kayıtların ekipman kimlikleri aynı kalır. Daha önce alınan seviyeler korunur; geriye dönük para iadesi yapılmaz.

| Ekipman | Önceki seviye fiyatları | Yeni seviye fiyatları |
| --- | --- | --- |
| Bıçak | 250 / 700 / 1800 / 4200 | 100 / 360 / 1100 / 3600 |
| Servis Maşası | 300 / 900 / 2200 | 110 / 480 / 1600 |
| Patates Bıçağı | 260 / 750 / 1900 / 4400 | 100 / 380 / 1200 / 3800 |
| Fritöz | 320 / 950 / 2300 / 5200 | 150 / 520 / 1500 / 4400 |
| Kağıt Makinesi | 450 / 1900 | 180 / 1400 |
| Izgara | 700 / 1700 / 3800 / 8000 | 260 / 1000 / 2700 / 6500 |
| İçecek Standı | 600 / 1500 / 3400 / 7000 | 220 / 850 / 2400 / 5800 |
| Patates Porsiyon | 550 / 1800 | 180 / 1250 |
| Ayran Kazanı | 800 / 2200 | 260 / 1550 |
| Tatlı Tepsisi | 1100 / 2900 | 360 / 2100 |
| Domates & Biber | 1500 / 3800 | 500 / 2800 |
| Sos Standı | 900 / 3200 | 300 / 2300 |
| İskender Tabağı | 2200 / 5000 / 11000 | 800 / 3200 / 8500 |
| Geniş Tezgâh | 700 / 2400 | 280 / 1600 |
| Çırak | 900 / 2800 / 6500 | 380 / 1800 / 5000 |
| Telefon & Motor | 1300 / 3400 / 7500 | 550 / 2300 / 5800 |
| Dayı | 550 / 1600 / 3800 | 240 / 1050 / 2800 |
| Depo | 240 / 700 / 1700 | 100 / 400 / 1200 |
| Güvenlik | 700 / 2000 / 4800 / 9500 | 300 / 1300 / 3500 / 7500 |
| Tabela & Reklam | 480 / 1400 / 3200 | 220 / 850 / 2300 |
| Dükkânı Büyüt | 1100 / 3000 / 6800 | 480 / 1950 / 5000 |
| Malzeme Seçimi | 2600 / 6400 | 450 / 2600 |
| Jeneratör | 1400 / 3800 / 8600 | 650 / 2600 / 6800 |
| Boya & Dekor | 200 / 550 / 1200 | 90 / 330 / 900 |

## Hız ve kapasite

Mevcut seviye etkileri korunur. Mağaza kartı artık gerçekten kullanılan ayarlardan **önce → sonra** değerini okur. İlk alımda “SATIN AL”, sonraki seviyelerde “GELİŞTİR” görünür. Açılmamış bir makinede yanıltıcı “0 saniye” yerine alınacak makinenin değeri gösterilir. Bu bilgiler yalnızca mağaza kartındadır.

- **Maşa:** işlem başına 1 → 2 → 3 → 4 malzeme.
- **Fritöz:** 8,5 → 6,5 → 4,8 → 3,4 → 2,4 saniye; sepet 26 → 32 → 40 → 50 → 62.
- **İçecek standı:** ilk alımda 3,2 saniye; ardından 2,2 → 1,3 → 0,6. Son seviye otomatik.
- **Bıçak:** 0,50 → 0,38 → 0,30 → 0,24 → 0,18 saniye. Her kesişte 3 et, tepsi kapasitesi **24** (18. tur: 16 → 24; dolu tepsi 6 dürüm, 8 kesiş, taban bıçakla ~3,6 sn); son seviye otomatik kesici. Önceki kesme hissi korunur.
- **Kağıt makinesi:** 0,85 → 0,40 → 0,20 saniye; son seviye otomatik sarma.

## 12 günlük ekonomi senaryosu

Bu bir **sabit iş yükü karşılaştırmasıdır**, gerçek oyuncunun hızının ölçümü değildir. Her gün 6/8/10 doğru dürüm siparişi, teslimatta %70 sabır ve güneşli hava varsayılır. İçecek açılınca her üçüncü siparişe içecek eklenir; ızgara açılınca dürümler ızgaralı hazırlanır. Gerçek servis, bahşiş, para toplama, borç, satın alma ve kayıt fonksiyonları kullanılır. Telefon/şube geliri, gece kaybı ve cezalar dahil edilmez. Hazırlama süresi ve kaçan müşteri model dışındadır; iki fiyat eğrisinde de doğru para bölüşümü kullanılır.

Satın alma önceliği: maşa, bıçak, içecek, fritöz, kağıt, depo, malzeme seçimi, ızgara, çırak, maşa 2, telefon, bıçak 2. Başka tercihlerde tarihler değişir.

| Günlük sipariş | İlk gün net (önce → sonra) | İlk maşa günü (önce → sonra) | İçecek açılışı (önce → sonra) |
| --- | --- | --- | --- |
| 6 | 84 → 113 | 4 → 1 | 12 günde yok → 4 |
| 8 | 112 → 151 | 3 → 1 | 11 → 3 |
| 10 | 139 → 189 | 3 → 1 | 9 → 3 |

Günde 6 sipariş senaryosunda ilk günün 113 net kazancı ilk maşanın 110 fiyatını karşılar. Aynı oyuncu 2. gün bıçak, 4. gün içecek, 5. gün fritöz alabilir. Otomasyonun son seviyeleri bu ilk 12 günlük sırada henüz alınmaz. Oyuncu denemeleriyle tempo yeniden değerlendirilebilir; bu sonuçlar herkes için garanti değildir.

## Nereden ayarlanır?

- `scripts/systems/recipe_system.gd`: ürün fiyatları (`PRICE`).
- `data/upg.gd`: her ekipmanın seviye fiyatı (`lv[].p`).
- `scripts/systems/equipment_tuning.gd`: gerçek süre, kapasite ve otomasyon koşulları.
- `scripts/systems/upgrade_system.gd`: satın alma doğrulaması, seviye önizlemesi ve mağaza düğmesi.
- `scripts/systems/payment_system.gd`: ödeme tutarının para parçalarına dağıtılması.

Test: `godot --headless --path . --script tests/economy.gd -- --test`.
Görsel/girdi testi: `godot --path . --script tests/economy_visual.gd -- --test --gpu-test`.
Sonuçlar: `validation/economy-results.json`, `validation/economy/visual-results.json`.
Önceki fiyatlar karşılaştırma için `tests/fixtures/economy-0.6.1.json` içinde korunur.

## Birleşik sürüm: fiyatlar yeniden yükseltildi

Kullanıcı: "upgrade maliyetleri biraz ucuz, diğer oyunda öyle değildi". Satış fiyatları (0.7.0) aynı; her ekipman seviyesi 0.7.0 fiyatı ile remake (0.6.1) fiyatının ortasına çekildi (onluğa yuvarlı). İlk seviyeler yaklaşık %75, son seviyeler yaklaşık %20 pahalandı. Sabit iş yükü simülasyonunda (6/8/10 sipariş) ilk yararlı alım 2. gün, ilk yeni ürün 5–7. gün (0.7.0: 1. gün / 3–5. gün; 0.6.1: 3–4. gün).

| Ekipman | Seviye fiyatları |
| --- | --- |
| Bıçak | 180 / 530 / 1450 / 3900 |
| Servis Maşası | 200 / 690 / 1900 |
| Patates Bıçağı | 180 / 560 / 1550 / 4100 |
| Fritöz | 240 / 740 / 1900 / 4800 |
| Kağıt Makinesi | 320 / 1650 |
| Izgara | 480 / 1350 / 3250 / 7250 |
| İçecek Standı | 410 / 1180 / 2900 / 6400 |
| Patates Porsiyon | 360 / 1520 |
| Ayran Kazanı | 530 / 1880 |
| Tatlı Tepsisi | 730 / 2500 |
| Domates & Biber | 1000 / 3300 |
| Sos Standı | 600 / 2750 |
| İskender Tabağı | 1500 / 4100 / 9750 |
| Geniş Tezgâh | 490 / 2000 |
| Çırak | 640 / 2300 / 5750 |
| Telefon & Motor | 920 / 2850 / 6650 |
| Dayı | 400 / 1320 / 3300 |
| Depo | 170 / 550 / 1450 |
| Güvenlik | 500 / 1650 / 4150 / 8500 |
| Tabela & Reklam | 350 / 1120 / 2750 |
| Dükkânı Büyüt | 790 / 2480 / 5900 |
| Malzeme Seçimi | 1520 / 4500 |
| Jeneratör | 1020 / 3200 / 7700 |
| Boya & Dekor | 140 / 440 / 1050 |

## Uzun vadeli tempo (6. tur, `tests/tempo.gd`)

Gerçek sipariş üretimi, fiyatlar, gün sonu (şube geliri + %18 borç kesintisi) ve satın alma fonksiyonlarıyla 200 günlük simülasyon. Oyuncu gelen müşterinin (`dayCfg`: `(len - 25) / rate`) belli bir oranına yetişir. Telefon, Dayı, bahşiş ve olay gelirleri yok; tarihler temkinli. Toplam 70 yükseltme seviyesi, 9 şube.

| Alım kuralı | Yetişme | İlk şube | Yükseltmeler biter | Borç biter | 60. gün kalan borç |
| --- | --- | --- | --- | --- | --- |
| En ucuz yükseltme | %55 | 35. gün | ~60. gün | 107. gün | $4,95M |
| En ucuz yükseltme | %70 | 26. gün | ~50. gün | 93. gün | $4,89M |
| En ucuz yükseltme | %85 | 24. gün | ~45. gün | 84. gün | $4,77M |
| Şubeye biriktir | %55 | 25. gün | ~80. gün | 93. gün | $4,89M |
| Şubeye biriktir | %70 | 23. gün | ~75. gün | 85. gün | $4,79M |
| Şubeye biriktir | %85 | 21. gün | ~70. gün | 78. gün | $4,54M |

Bulgular: 120 gün başarımı her profilde tutuyor. Borç ilk 60 günde %10'dan az eriyor, sonra şube geliriyle (New York 570 bin/gün) 25-30 günde bitiyor. Yani uzun süre borç çubuğu kıpırdamıyor. Yükseltmeler 45-80. günde tükeniyor, sonrasında yalnız şube alınabiliyor.

```sh
godot --headless --path . --script tests/tempo.gd --quit-after 1000000 -- --test [--gun 200]
```

Gece hırsızı dahil (`--hirsiz`, gerçek `f_rollNight`, güvenlik yükseltmesi azaltır; şubeye biriktiren oyuncu): borç 95. / 87. / 82. günde biter (hırsızsız 93 / 85 / 78). 200 günde çalınan toplam $13-88 bin, geç oyunda önemsiz. Olay sıklıkları: maç günü 8-12 günde bir (6. günden), kedi %30/gün (4. günden), elektrik kesintisi %16/gün (8. günden, 34 sn), rakip teklifi 5-8 günde bir (panelde 20 sn geri sayım), hırsız %24 ziyaret × %62 çalma (güvenliksiz), paranın %8-20'si.

## 8. tur: ilk günlerin temposu ve tekrar (oyuncu eleştirisi)

> **26. tur notu:** aşağıdaki "Tek tık = tam porsiyon" ve "Servis Maşası 2-3 ürüne birden / yan malzeme seti" maddeleri **geri alındı** (kullanıcı: "eski sisteme dönelim"; yan malzeme seti istenmeyen turşuyu da koyuyordu). Güncel kural: bkz. "26. tur" bölümü. İlk seviye fiyatları, taksidin 6. günden başlaması ve erken gün müşteri eğrisi yerinde.

Eleştiri: "En basit şeyi almak için 7-8 tur oynuyorsun; sürekli aynı şeye defalarca bastırarak keyif olmaz." Ölçüm doğruladı: ilk 3 gün 5-6 müşteri geliyordu (gün ~62 sn), günlük net $49-66; oyunu değiştiren ilk alım 7-10. güne kalıyordu. Sade dürüm ~20 tık tutuyordu, 16'sı aynı malzemeye 4'er kez basmaktı (tam porsiyon ancak maşa 3'te, toplam $2.790).

Değişenler:

- **Tek tık = tam porsiyon** (et 4, turşu 4, yoğurt 4, patates 4, iskender eti 5, domates 3, biber 2). Dürüm ~20 → ~8 tık. Stok yetmezse kalan kadar konur.
- **Servis Maşası** yeni görev (Geniş Tezgâh gerekli): 1. seviye tıklanan malzemeyi 2, 2. seviye 3 ürüne birden koyar (akıllı hedefle; siparişin istemediği malzeme gitmez). 3. seviye (porsiyon kepçesi): turşu / yoğurt / patates tıklaması üç yan malzemeyi birlikte koyar. `assembly_system.masa_yay`, test `tests/tek_tik.gd`.
- **İlk seviye fiyatları 0.7.0'a döndü**, sonraki seviyeler birleşik sürümdeki gibi pahalı (bıçak 100 / 530 / 1450 / 3900 …).
- **İlk günlerde müşteri daha sık:** `rate = max(2, min(6,8 − 0,22·gün, 4,6 − 0,08·gün)) / tabela`; ~16. günden sonra eski eğri. 1. gün 5 → 8 müşteri.
- **Borç taksiti 6. günden başlar** (`session_system.TAKSIT_GUN`); gün sonunda "BORÇ TAKSİTİ — 6. günden başlar" yazar.

Önce → sonra (tempo modeli, gelenlerin %70'ine yetişen, en ucuzdan alan oyuncu):

| | Önce | Sonra |
| --- | --- | --- |
| 1. gün müşteri / net | 5 / $66 | 8 / $120 |
| İlk 5 günde alım | 2 (boya, depo) | 6 (boya, bıçak, patates bıçağı, depo, fritöz, kâğıt) |
| Bıçak / fritöz | 7. / 11. gün | 2. / 4. gün |
| İlk yeni ürün (en ucuzdan alan) | 15. gün | 7. gün (paket patates), 8. gün içecek |
| İçeceğe biriktiren | 6. gün | 2. gün |
| Dürüm başına tık | ~20 | ~8 |

Uzun vade (`tests/tempo.gd`): borç bitişi en ucuzdan alan 107 / 93 / 84 → 98 / 87 / 78. gün, şubeye biriktiren 93 / 85 / 78 → 86 / 79 / 73. gün (%55 / %70 / %85). İlk şube 35 / 26 / 24 → 27 / 22 / 19. gün. Oyun başı hızlandığı için hepsi 5-9 gün erkene kaydı.

## Rakip bahisleri (11. tur, kullanıcı kararı)

10. günden itibaren rakip bahis önerir; kabul etmek serbest. Hedef artık gün sayısına değil, **oyuncunun son 3 gündeki ortalamasının %110'una** bağlıdır (dürüm / kasaya giren para / bahşiş); böylece bahis geç oyunda bedava para, erken oyunda ulaşılmaz olmaz. Kazanç ve ceza değişmedi: `200 + 34·gün` ($10'a yuvarlı). En düşük hedefler 4 dürüm, $100, $10 bahşiş. Geçmişi olmayan oyunda (yeni oyun / eski kayıt) eski formüller (`6 + 0,22·gün` dürüm, `160 + 26·gün` $, `30 + 6·gün` bahşiş) geçerli. Test: `tests/bahis_hedef.gd`.

## Baba'nın Defteri — kayıp tarifler (12. tur, kullanıcı kararı)

Bulunmuş ve ekipmanı olan tarifler normal müşterinin dürümünü **%14** olasılıkla adıyla ister (iskender tabağı varken ilk kalem tabak olunca karışmaz: ~%10,5). Doğru sos + doğru malzeme + tam kalite teslimde dürüm fiyatı tarifin çarpanıyla (×1,5 – ×2,0) çarpılır; her tarifin 5 / 15 / 40. servisinde usta seviyesi gelir (+%10 / seviye); menü tarifleri tüm sipariş kızdırmadan bitince toplama +%20 / +%25 ekler. Bahşiş toplam üzerinden hesaplandığı için aynı oranda artar.

Sipariş başına ortalama gelir (30 000 sipariş, aynı rastgele akış; hepsi bulunmuş, tam ekipman — `tests` dışı tek seferlik ölçüm):

| Durum | Tarifsiz | Tarifli, usta 0 | Tarifli, hepsi usta 3 |
| --- | --- | --- | --- |
| Tam ekipman, iskendersiz | $50,91 | $56,73 (**+%11,4**) | $59,71 (+%17,3) |
| Tam ekipman + iskender | $50,87 | $55,18 (+%8,5) | $57,40 (+%12,9) |
| Yalnız Sos + Malzeme Seçimi 2 | $37,25 | $41,67 (+%11,9) | $44,55 (+%19,6) |

Yorum: artış, tarif sayfaları gün 3 – 72 arasında açıldığı ve usta seviyesi tarif başına 40 doğru servis gerektirdiği için kademelidir; erken oyunda (yalnız Acılı / Sarımsaklı) etki küçük, tam kadroda ~%9-12'dir. Prim yalnız **kusursuz** teslimde alınır; yanlış sos, eksik malzeme ya da kızgın müşteri primi sıfırlar ve ek hazırlık / dikkat ister (sert kural yumuşatılmadı). Ayar noktaları: `data/tarif.gd` (`carpan`, `menu`, `gun`), `tarif_system.gd` (`SANS`, `USTA_ESIK`, `USTA_ARTIS`).


## 12. tur: tempo güncel kodla yeniden ölçüldü (`tests/tempo.gd --gun 200 --hirsiz --gunluk`)

Kullanıcı: "tempoyu güncel kodla yeniden ölç". Model aynı (gerçek sipariş üretimi, fiyat, gün sonu, yükseltme / şube alımı; oyuncu gelen müşterinin sabit bir oranına yetişir; telefon, Dayı, bahşiş, olaylar, tarif primi ve bahis YOK). Kayıp tarifler, rakip bahisleri, kesme efekti, panel / ret geri bildirimi, haptik, web sürümü sonrası ölçüldü:

| Alım kuralı | Yetişme | İlk şube | Borç biter | 60. gün kalan borç (ödenen) | 8. tur: borç biter |
| --- | --- | --- | --- | --- | --- |
| En ucuz yükseltme | %55 | 27. gün | 99. gün | $4,92M (%1,6) | 98 |
| En ucuz yükseltme | %70 | 23. gün | 87. gün | $4,80M (%4,0) | 87 |
| En ucuz yükseltme | %85 | 21. gün | 78. gün | $4,51M (%9,8) | 78 |
| Şubeye biriktir | %55 | 21. gün | 86. gün | $4,79M (%4,3) | 86 |
| Şubeye biriktir | %70 | 18. gün | 80. gün | $4,54M (%9,2) | 79 |
| Şubeye biriktir | %85 | 16. gün | 72. gün | $3,77M (%24,6) | 73 |

Gece hırsızı ile (şubeye biriktir): borç 91 / 81 / 75. günde biter (hırsızsız 86 / 80 / 72). 70 yükseltme seviyesinin tamamı: en ucuz alımda %70 ve %85 için ≤ 45. gün (%55 için ≤ 60), şubeye biriktirirken ~60. gün (%55 için 61-90).

**Bulgular**

- **Tempo 8. tur ölçümüyle ±1 gün aynı**: sonraki işler (tarif, bahis, efektler) temel akışın hızını değiştirmedi. Eski 6. tur tablosundaki "borç ilk 60 günde %10'dan az eriyor" bugün de doğru: en ucuz alımda %1,6 / %4,0 / %9,8, şubeye biriktirirken %4,3 / %9,2 / %24,6.
- **Aktif oyun ilk ~30 günde büyüyor, sonra tavan yapıyor, 50. günden sonra gelirin küçük kısmı**: `--gunluk` (beceri 0,70, en ucuz alım): elle kazanç 30. günden sonra ~$10 bin/gün'de sabit (175 gelen müşteri, 122 servis); şube geliri 40. gün $2,7 bin (%20 pay), 50. gün $18 bin (%64), 60. gün $95 bin (%90), 70. gün $282 bin (%96), 80. günden sonra $1,69 milyon/gün (%99). Yani borcun kapanma hızını 50. günden sonra neredeyse yalnız şube alım zamanlaması belirliyor.
- **Şube performans çarpanı çabuk doyuyor** (`BR_MIN` 0,35, `BR_MAX` 1,15; hedef = gelenlerin %35'i): hiç servis vermeyen gün 0,35, gelenlerin %35'ine yetişmek 0,92, %70'i 1,04, %100'ü 1,15. Yani %35 ile %100 arası beceri yalnız ~%25 fark yaratıyor.
- **Kasa anlamsızlaşıyor**: borç bittikten sonra para birikiyor (100. gün ~$41M, 120. gün ~$75M); harcanacak yer yok (yükseltmeler 45-60. günde bitiyor, malzeme bedava, kira / maaş yok).
- **Şubeye biriktirmek her yetişme oranında 6-13 gün daha hızlı** (baskın strateji).
- **Hırsız notu güncellendi**: çalınan miktar kasanın oranı (`THIEF_MIN..MAX`); 200 günde toplam $55 bin / $4 bin / $12,4 milyon (%55 / %70 / %85). Eski "13-88 bin, geç oyunda önemsiz" notu bugün yanlış okunur: oran sabit, kasa büyüdükçe mutlak tutar büyüyor; ama hep borç bittikten sonra, yani oyun üzerinde etkisi yok. Borç bitişini 1-5 gün geciktiriyor.

Model sınırları: gerçek oyunda telefon / Dayı / bahşiş / olaylar / tarif primi geliri artırır, hatalar azaltır; oyuncu sabit oranda yetişmez (becerisi yükseltmelerle büyür). Rakamlar **yön** gösterir, kesin gün vermez.

## 13. tur: icra, net şube geliri, şehir primi (`tests/tempo.gd --gun 200 --rezerv --hirsiz --beceriler 0.40,0.55,0.70,0.85,0.95,1.00`)

Kullanıcı: "önerdiğin şeyleri uygula". Ekonomiyi değiştiren üç parça; hepsi tek yerde ayarlanır:

| Parça | Sabit | Değer | Yer |
| --- | --- | --- | --- |
| İcra: ilk ziyaret / aralık | `ILK_GUN` / `HAFTA` | 13. gün sabahı / 7 gün | `icra_system.gd` |
| İcra: yuvarlama payı | `TOLERANS` | istenenin %2'si (en az $1) | `icra_system.gd` |
| İcra: ihtar zammı | `GECIKME` | eksik kalanın **%50'si** birikene eklenir | `icra_system.gd` |
| İcra: kepenk mühürü | `MUHUR_GUN` | **2 / 3 / 4** gün (sonrakiler 4) | `icra_system.gd` |
| Taksit oranı / başlangıcı | `j_DEBT_CUT` / `TAKSIT_GUN` | %18 / 6. gün (eskisiyle aynı) | `game_setup.gd`, `session_system.gd` |
| Şube hacim hedefi | `BR_HEDEF_ILK` / `BR_HEDEF_SON` | gelenin %35'i (≤ 20. gün) → %75'i (≥ 70. gün) | `progression_system.gd` |
| Şube çarpanı uçları | `BR_MIN` / `BR_MAX` | 0,35 / **1,35** (eskiden 1,15) | `game_setup.gd` |
| Zincir gideri | `BR_GIDER_SABIT` / `BR_GIDER_DEGISKEN` | taban gelirin %30'u + %18'i × performans | `progression_system.gd` |
| Şube taban gelirleri | `inc` | eski tablo **×1,6** | `game_setup.gd` |
| Şehir ziyaret primi | `ZIYARET_PRIM` | çalışılan şubenin taban geliri +%50 | `city_rules.gd` |

Şehir kuralları ve ziyaret primi tempo modeline **girmez** (model ev dükkânında oynar; kural yok, prim yok): prim yalnız başka şehirde çalışan oyuncuya ek gelir ya da (yoğun şehirde) daha büyük hedef demektir. Aynı modelin diğer sınırları 12. turdaki gibi (telefon / Dayı / bahşiş / olay / tarif primi / bahis yok). Sipariş üretimi rastgele olduğundan bir koşudan ötekine **±1-3 gün** oynama olağan.

**Dikkatli oyuncu** (icra sabahına kadar birikmiş taksiti kasada ayırır → 0 ihtar, 0 mühür): borç bitiş günü

| Yetişme | En ucuz yükseltme | Şubeye biriktir | 12. tur: en ucuz | 12. tur: biriktir |
| --- | --- | --- | --- | --- |
| %40 | 153 | 134 | – | – |
| %55 | 103 | 90 | 99 | 86 |
| %70 | 82 | 75 | 87 | 80 |
| %85 | 72 | 68 | 78 | 72 |
| %95 | 69 | 64 | – | – |
| %100 | 66 | 62 | – | – |

Beceri aralığı açıldı (%55 → %85 arası en ucuz alımda 21 gün → 31 gün, %40 → %100 arası 87 gün); ortalama oyuncu (%70) eskisinden birkaç gün **hızlı** (şube artık gelenin %75'ine kadar hizmeti ödüllendirdiği için yükseltmeler anlamlı), düşük beceri daha **yavaş**. Şube performans çarpanı (gün 40, tüm yükseltmeler, 175 gelen; hedef o gün %51): gelenin %0'ına yetişen 0,35 · %10 0,47 · %20 0,60 · %35 0,83 · %50 1,12 · %70 1,21 · %100 1,35 (eskiden %35'ten sonra düz 1,0-1,15).

**Savurgan oyuncu** (harcayabildiğini harcar, kasa her akşam boş): borç bitiş günü (ihtar / mühür / kayıp gün)

| Yetişme | En ucuz: savurgan | dikkatli | Biriktir: savurgan | dikkatli |
| --- | --- | --- | --- | --- |
| %40 | 171 (11 / 5 / 17) | 153 | 131 (5 / 1 / 2) | 134 |
| %55 | 113 (7 / 3 / 9) | 103 | 91 (3 / 1 / 2) | 90 |
| %70 | 84 (5 / 2 / 5) | 82 | 73 (1 / 0 / 0) | 75 |
| %85 | 75 (5 / 2 / 5) | 72 | 65 (3 / 0 / 0) | 68 |
| %95 | 70 (5 / 2 / 5) | 69 | 63 (0 / 0 / 0) | 64 |
| %100 | 66 (4 / 1 / 2) | 66 | 60 (2 / 0 / 0) | 62 |

Gece hırsızı ile (biriktir, savurgan): 137 / 92 / 74 / 65 / 64 / 62 (hırsızsız 131 / 91 / 73 / 65 / 63 / 60): 0-6 gün, 12. turdaki 1-5 günle aynı mertebe. Çalınan tutar kasayla orantılı, yani hep geç ve borç bittikten sonra büyük.

**Ceza ayarı nasıl seçildi.** İlk sürüm (%20 zam, mühür 1 / 2 / 3 gün) savurgan oyuncuyu neredeyse hiç yavaşlatmıyordu (en ucuz alım, %55 / %70 / %85: 110 / 82 / 73 gün; dikkatli oyuncu 103-106 / 82 / 72). Yalıtılmış kopyalarda üç sertleştirme denendi (savurgan, en ucuz alım, %55 / %70 / %85):

| Sürüm | Borç bitiş günü |
| --- | --- |
| %20 zam · 1 / 2 / 3 gün (ilk) | 110 / 82 / 73 |
| **%50 zam · 2 / 3 / 4 gün (seçilen)** | **113 / 84 / 75** |
| %35 zam · 2 / 3 / 5 gün | 114 / 84 / 75 |
| %100 zam · 2 / 3 / 4 gün | 126 / 88 / 76 |

Seçilen sürüm "ceza yumuşatılmaz" ilkesine uygun sertleşme, ama %100 zam gibi ilk kez ihtar alan yeni oyuncuya (13. gün) orantısız olurdu; mühür süresi zaten asıl acı (kaybedilen gün + gelir).

**Dürüst bulgu / risk — ihtar iyi optimize eden için kısa vadeli kredi.** "Şubeye biriktir" kuralını oynayan savurgan oyuncu cezadan **kaçıyor** (91 / 73 / 65, dikkatli oyuncu 90 / 75 / 68): birikmiş taksiti kasada ayırmak şube alımını geciktiriyor; bir ihtar (kalanın %50'si zam, borç tutarını aşmaz) bu gecikmeden ucuz; ardışık **ikinci** kusur (mühür) ise biriktirene nadiren geliyor (kasa bir hafta içinde yeniden dolar). Ceza gerçek oyuncuda hissediliyor (ihtar kartı, zam, en ucuz alımda %55 için +10 gün, %40'ta +18 gün ve 17 gün mühür), ama şubeyi gözüne kestirmiş bir optimize edici için caydırıcı değil. Kolay kaldıraçlar: `GECIKME` (zammı yalnız eksikten değil birikmiş taksit toplamından ya da günlük kazançtan hesaplamak), ihtarı tek kusurda 1 günlük mühüre çevirmek, `TOLERANS`'ı sıfırlamak. Dokunulmadı: bu, bir oyun sertliği kararı; kullanıcıya bırakıldı.

**Para sinki**: zincir gideri (taban gelirin %30-48'i) şube gelirini küçültüyor, ama borç bittikten sonra kasa hâlâ boşta birikiyor (en ucuz alımda %70 yetişmede 100. gün ~$45M, 120. gün ~$78M). Gerçek bir harcama kalemi (şube yenileme, reklam, personel) bu turda yok; ayrı karar.

## 15. tur: seri primi (`systems/seri_system.gd`, usta bot ölçümü)

Seri (üst üste kusursuz servis) artık görünür ve küçük bir prim getiriyor: 3. temiz müşteriden itibaren satış değerinin **%1'i / basamak, tavan %10** (12+ müşteri). Prim **bahşişten sonra** eklenir (bahşişe binmez), tam dolara yuvarlanır; kopunca sıfırlanır. Sabitler `seri_system.gd` başında: `ESIK` (2), `ADIM` (0,01), `TAVAN` (0,10).

**Ölçüm (usta bot, 0,6 sn insan hızı, `--gun 14` ve `--tam --ilk 60 --gun 5`; tempo modeli bahşiş / bonus saymadığı için `tests/tempo.gd` rakamları değişmez):**

| Durum | Müşteri / gün | Seri primi | Günlük kazancın payı |
| --- | --- | --- | --- |
| Erken oyun (gün 1-14) | 6-10 | $3-17 | **%0,7-3,0** (küçük siparişte yuvarlama sıfıra düşer; erken oyun korunur) |
| Geç oyun, tüm yükseltmeler (gün 60-64) | 29-40 | $156-295 | **%3,4-6,5** (satış + prim tabanına göre %3,9-8,1) |

Bot hiç müşteri kaçırmadığı (zincir gün boyu kopmadığı) için bunlar **üst sınırdır**: insan oyuncu zinciri kırar, payı daha düşük kalır. Yani mükemmel oyun geç oyunda ~%4-8 daha hızlı kazanır; bu, 13. turdaki "borç bitiş günü" tablosunda (en iyi beceri sütunu 60-66 gün) ~3-5 günlük kayma demektir. Ceza kuralları (icra, ihtar, mühür, sabır) **değişmedi**.

**Ayar kolları:** `TAVAN` (0,10 → 0,05 etkiyi yarıya indirir), `ADIM` (basamak başına oran), `ESIK` (primin başladığı zincir). Kapalı testte "seri çok mu cömert" sorusu insan oyuncuyla birlikte bakılmalı ([YAYIN.md](YAYIN.md) bölüm 7).

**Acele müşteri (aynı tur, ikinci yarı; `systems/customers/acele_system.gd`, kullanıcı onayıyla).** Sabrı normalin %55'i, ≤ 2 ürün; sabrın yarısı dolmadan servis **+%100**, geç **+%50** (bahşiş ve seri primi artırılmış değerden); kaçırınca yeni ceza yok (mevcut kural: kaçan müşteri + seri kopar). Gün ≥ 4; aynı anda tek; iki acele arası ≥ 4 müşteri; günde ≤ 4; uygun her müşteri için %10 (sıradan giren de dâhil). Sabitler `acele_system.gd` başında: `ILK_GUN`, `ORAN`, `ARA`, `GUN_MAX`, `SON_SN`, `SABIR`, `URUN_MAX`, `HIZLI_ESIK`, `ODUL`, `ODUL_HIZLI`.

**Ölçüm (usta bot; ilk tur 0,6 sn hızda, ayrıca 1,1 sn "yavaş insan"):**

| Durum | Acele (servis / gelen) | Acele ödülü, kazancın payı | Seri primi payı | Toplam (üst sınır) |
| --- | --- | --- | --- | --- |
| Erken oyun, gün 1-16 (147 müşteri) | 7 / 8 (1 kaçtı) | **%2,9** ($207) | %2,7 | ~%5,6 |
| Orta oyun, gün 25-32 (107 müşteri) | 6 / 6 | **%2,8** ($147) | %4,1 | ~%6,9 |
| Geç oyun, tüm yükseltmeler, gün 60-64 (194 müşteri) | 5 / 5 | **%1,2** ($279) | %6,6 | ~%7,8 |
| Geç oyun, **yavaş** oyuncu (1,1 sn; 80 müşteri, 27 kaçan) | 1 / 5 (4 kaçtı) | %0,8 | %1,2 | ~%2,0 |

Sıklık: erken ~0,6 acele / gün, geç ~1 / gün (gün 72-120 sn kadar kısa olduğu için; günlük tavan 4). Bot yetişkin hızda neredeyse hepsini yetiştirir, yani ödül sütunları **üst sınırdır**; yavaş oyuncu acelelerin çoğunu kaçırır (her biri yalnız bir kaçan müşteri + seri kopması, ek ceza yok) ve ödülü neredeyse hiç göremez. Yani beceri farkı büyüyor: iyi oyuncu geç oyunda seri + acele ile ~%8 daha hızlı kazanırken yavaş oyuncunun payı ~%2'de kalıyor. Ceza kuralları (icra, ihtar, mühür, sabır) **değişmedi**; `tests/tempo.gd` bahşiş / bonus saymadığı için tempo tablosu aynı.

## 16. tur: eleştirmen müşteri (`systems/customers/elestirmen_system.gd`)

Acele hızı sınar, eleştirmen kusursuzluğu: sabır normal; **tüm sipariş kusursuzsa iyi yorum** (satış değerinin **+%150'si** + **kalan gün bahşişler +%25**), **hata ya da kaçış kötü yorum** (kalan gün bahşişler **-%25**, ek ceza yok). Etki yalnız sonraki müşterileri etkiler, gün sonunda sıfırlanır. Gün ≥ 8, günde ≤ 1, iki eleştirmen arası ≥ 6 müşteri, uygun müşteri için %7, aynı anda tek özel müşteri (acele ile birlikte olmaz). Sabitler `elestirmen_system.gd` başında: `ILK_GUN`, `ORAN`, `ARA`, `ILK_BEKLE`, `GUN_MAX`, `SON_SN`, `URUN_MAX`, `ODUL`, `YORUM`.

**Ölçüm (usta bot, 0,6 sn insan hızı; bot hiç hata yapmaz, yani hep iyi yorum alır — üst sınır):**

| Durum | Eleştirmen (gün) | Not |
| --- | --- | --- |
| Erken oyun, gün 1-24 (205 müşteri) | 2 / 17 gün (~0,12) | gün 8'den önce çıkmaz; günler kısa ve müşteri az |
| Orta oyun, gün 30-37 (102 müşteri) | 2 / 8 gün (~0,25) | |
| Geç oyun, tüm yükseltmeler, gün 60-65 (229 müşteri) | 5 / 6 gün (~0,83) | günde ~38 müşteri: günlük tavan (1) belirleyici |

Eleştirmenli geç oyun günleri ~$4,8-5,1k, eleştirmensiz gün ~$4,3k (aynı koşulda küçük örnek, gürültülü): tahminen eleştirmenli günde ~%5-6 ek (kendi bonusu ~%3 + kalan günün bahşişi ~%2-3). Ortalamada geç oyun mükemmel oyun için **~%4-5**. **Toplam üst sınır** (geç oyun, mükemmel oyuncu): seri primi ~%6,6 + acele ~%1-3 + eleştirmen ~%4-5 = **~%12-14**; hata yapan / yavaş oyuncuda bu pay çok küçük, hatta eleştirmenden kötü yorum alırsa bahşişte -%25 (yani tersine döner). Ceza kuralları (icra, ihtar, mühür, sabır) değişmedi; `tests/tempo.gd` bahşiş / bonus saymadığı için tempo tablosu aynı.

**Ayar kolları:** `ODUL` (1,5 → 1,0 bonusu üçte ikiye indirir), `YORUM` (0,25 → 0,15), `ORAN` / `GUN_MAX` (sıklık). Mükemmel oyunun toplam payı kapalı testte "fazla cömert" bulunursa ilk kısılacak: eleştirmen ödülü, sonra seri tavanı.

## 17. tur: dükkân itibarı (`systems/itibar_system.gd`)

Gün notu (S/A/B/C) yalnız o günün damgasıydı; itibar onu uzun vadeli bir ölçüye çevirir: **0-5 yıldız**, yeni oyunda **2,5 (nötr)**. Her gün sonunda itibar, notun **hedefine** doğru %20 yürür (üssel ortalama ≈ son ~5 günün ağırlıklı ortalaması): **S → 5, A → 3,5, B → 2, C → 0,5**. Müşteri gelmediyse (not yok) değişmez. Dolu yıldız = ⌊itibar + 0,25⌋; **5. yıldız ≥ 4,75** ister: nötrden üst üste **11 S günü**, ve tek bir A günü bile ondan düşürür.

**Etki (nötr 2,5'ten simetrik, ceza kuralı değil çarpan):** müşteri gelme aralığı × (1 − 0,03 × (itibar − 2,5)); bahşiş × (1 + 0,05 × (itibar − 2,5)). Gelir payı: bahşiş ölçülen geç oyun günlerinde kazancın ~%11-12'si, satış ~%89.

| İtibar | Müşteri sıklığı | Bahşiş | Yaklaşık gelir |
| --- | --- | --- | --- |
| 0 | -%7,0 | -%12,5 | -%8,3 |
| 1,5 | -%2,9 | -%5 | -%3,4 |
| **2,5 (nötr)** | 0 | 0 | 0 |
| 3,5 (hep A) | +%3,1 | +%5 | +%3,7 |
| 4,5 | +%6,4 | +%10 | +%7,6 |
| 5 | +%8,1 | +%12,5 | +%9,6 |

**Gerçekte nerede oturur (usta bot, 0,6 sn insan hızı; bot hata yapmadığı için üst sınıra yakın):**

| Profil | Seyir |
| --- | --- |
| Erken oyun, gün 1-16 (günde 7-11 müşteri) | S için ≥ 10 müşteri gerekir, bu yüzden günlerin çoğu A: itibar 2,5 → 3,5-3,9'a çıkıp orada kalır (+%3-5 gelir) |
| Geç oyun, tüm yükseltmeler, gün 60-69 (35-43 müşteri) | 10 günün 5'i S, 5'i A (A günlerinde 1-3 kaçan): itibar 3,0 → 4,1; en uzun ardışık S zinciri 3 gün, her A günü itibarı geri çekiyor |
| Yavaş oyuncu (1,1 sn) | A günlerinde 3,3-3,4; kaçan müşterili B / C günlerinde 2,6-3,1'e iniyor |
| Çok yavaş (1,7 sn) | 2,5-3,2 arasında dalgalanıyor (A / B karışık), kalıcı yükseliş yok |

Yani tipik pay becerili oyuncuda **%4-8**, yavaş oyuncuda **%0-3**; **5 yıldızın tamamı yalnız (neredeyse) kusursuz seriyle** elde edilir (bot bile 10 günlük geç oyun ölçümünde 4,1'i geçemedi).

**Sabit itibar karşılaştırması (ham bot ölçümü, gürültülü):** (a) tüm yükseltmeler açık, gün 60-69 (10 gün), aynı tohum, itibar her gün başında sabit: 2,5 → 5 yıldız: gelen müşteri 36,8 → 38,2 / gün (+%3,8; formül +%8), bahşiş 613 → 744 (+%21; formül +%22: müşteri ×1,081 × bahşiş ×1,125), günlük kazanç 4781 → 4719 (-%1,3): sipariş karışımı (İskender 9,7 → 8,4 / gün; müşteri başına satış 106 → 99) günlük kazancı ±%7 oynattığı için **10 günlük örnek %10'luk toplam etkiyi çözmüyor**, kesin etki yukarıdaki formüllerdendir. (b) Suni sabit 5 yıldız ilk günden, 30 gün: kazanç +%32 (gelen +%9,5, bahşiş +%36); bunun çoğu **yeniden yatırımın bileşik etkisi** (bot her akşam parayı yükseltmeye harcar) ve olay zarı farkı; gerçek oyunda 5 yıldız bu erken dönemde mümkün değildir (11 ardışık S günü, erken günlerde S bile yok).

**Toplam üst sınır** (geç oyun, mükemmel oyuncu): seri ~%6,6 + acele ~%1-3 + eleştirmen ~%4-5 + **itibar ≤ %9,6** (tipik %4-8) = **~%21-24**; önceki ~%12-14 idi. Ceza kuralları (icra, ihtar, mühür, sabır, ceza tutarları) **değişmedi**; itibar yalnız beceriye bağlı bir çarpan. İyi oyuncuya ödül olduğu kadar **tempo baskısı**dır: 5 yıldızda aynı sürede %8 daha sık müşteri gelir; ayrıca düşük itibar müşteriyi seyrelterek kötü oynayanı rahatlatır, ama geliri de düşürür (borç baskısı artar). `tests/tempo.gd` bahşiş / bonus / itibar saymadığı için tempo tablosu aynı.

**Neden üssel ortalama:** ilk taslak günlük ± puandı (S +0,30, A +0,12, B -0,05, C -0,30). Usta botta becerili oyuncu ~3 haftada 5 yıldıza yapışıp orada kalıyordu (ilerleme çubuğu, beceri ölçüsü değil) ve "Beş Yıldız" başarımı sıradan olurdu; üssel ortalamada her şey sınırlı, kendini dengeleyen ve anlaşılır ("dükkânın son günlerde ne kadar iyiyse o kadar").

**Ayar kolları** (`itibar_system.gd` başı): `MUSTERI` (0,03 → 0,02: müşteri etkisi ±%5), `BAHSIS` (0,05 → 0,03), `ADIM` (0,20: 0,10 itibarı yavaş / kalıcı yapar), `HEDEF` (A 3,5 → 3,0 daha sert, S 5 → 4,8 5. yıldızı kolaylaştırır), `GOSTER_GUN`. Mükemmel oyunun toplam payı kapalı testte "fazla cömert" bulunursa ilk kısılacaklar sırasıyla: `BAHSIS`, `MUSTERI`.


## 18. tur: dışarıda sıra yok, süre bitince gün biter, dolu tepsi 24 (`core/game_loop.gd`, `systems/customer_system.gd`, `systems/equipment_tuning.gd`)

Kullanıcı: "dışarda müşteri sıra bekleme olayını kaldır ayrıca zaman bitince son müşterinin zaman bittikten sonra bile kalmasını kaldır zaman bitti mi gün biter müşteri biter" (ve "dolu tepsi 4-5, hatta 5-6 dürüm"). Ekonomiyi dolaylı değiştiren üç kural:

| Kural | Önce | Şimdi | Yer |
| --- | --- | --- | --- |
| Süre 0'a inince | kepenk iner, kapıdaki sıra dağılır; içerideki müşteriler servis edilene ya da sabırları tükenene kadar (en çok **45 sn**) gün sürer | gün **anında** biter; içerideki servis edilmemişler gün ile gider, **kaçan sayılmaz** | `game_loop.f_updatePlay` |
| Yer yok (tüm yerler dolu) | gelen müşteri camın önünde **sıra bekler** (`SIRA_*` kuralları), yer açılınca içeri girer; sığmayan "kapıdan dönen" sayılır | gelen müşteri **gelmez** (sessiz, kaçan sayılmaz); atlanan gelişin yerine deneme **1 sn sonra** tekrarlanır, yer açılınca yenisi hemen girer | `customer_system.YER_BEKLE` |
| Et tepsisi | 16 birim (4 dürüm) | **24** birim (6 dürüm); garnitür stokları aynı (turşu / yoğurt 24, patates sepeti 32) | `equipment_tuning.meat_cap` |
| Son müşteri penceresi | son **15 sn** yeni müşteri gelmez | aynı (`SON_MUSTERI`) | `game_loop.SON_MUSTERI` |

**Ölçüm (usta bot, 0,6 sn insan hızı; eski = bu turdan önceki commit, yeni = bu tur; aynı tohumlar, 3'er koşu, bot hep 0 betik hatası / 0 ihlal):**

| Profil | Günlük kazanç eski → yeni | Servis edilen müşteri / gün | Gelen müşteri / gün |
| --- | --- | --- | --- |
| Taze oyun, gün 1-12 | 355 → 263 (**-%26**; ilk 6 gün 210 → 179, -%15) | 8,50 → 7,44 | 8,56 → 7,89 |
| Yavaş bot (1,1 sn), gün 1-12 | 167 → 111 (**-%33**; ilk 6 gün 126 → 90, -%29) | 5,86 → 4,53 | 5,92 → 5,28 |
| Geç oyun, tüm yükseltmeler, gün 60-63 | 4566 → 4532 (**-%0,7**) | 35,5 → 35,2 | 36,3 → 36,1 |
| Demirkent, tüm yükseltmeler, gün 60-63 | 4442 → 4161 (**-%6,3**, gürültü dahil) | 32,0 → 31,4 | 33,1 → 32,6 |

**Dürüst yorum.** Erken oyunda ilerleme belirgin **yavaşlar**; geç oyunda neredeyse hiç değişmez. İki neden: (1) gün sonu uzatması kalktı: botun gün 1'deki toplam süresi 71 sn → 61 sn (eski kapanış ortalama +10 sn; gün formülü `min(210, 60 + 2·gün + 2·yükseltme)` olduğu için erken günlerde bu **~%14 çalışma süresi**, geç günlerde %5'in altı) ve gün bitiminde içeride kalan müşteri (botta günde ~0,4) servis edilemeden gidiyor; (2) kapıdaki sıra dolu dükkânın gelen müşterisini yedekliyordu, artık yer yoksa o müşteri hiç gelmiyor (erken oyunda yalnız 2 yer var; 1 sn'lik yeniden deneme farkı kısmen kapatır). Kazanç birikimli olduğu için (erken yükseltmeler gecikir) fark gün ilerledikçe büyür. `tests/tempo.gd` modeli ("oyuncu gelen müşterinin sabit oranına yetişir") kapanış uzatmasını ve yer kuralını modellemediği için **aynı kalır**; ama gerçek oyuncunun erken günlerdeki etkin yetişme oranı botta ~%12 düştü (servis edilen müşteri), yani tablo erken günler için o kadar iyimser okunmalı.

**Karar: ayar yapılmadı (kasıtlı).** İstek açık: "zaman bitti mi gün biter, müşteri biter" ve "dışarıda bekleyen olmasın"; ceza kuralları yumuşatılmaz ilkesi gereği kaybı telafi etmek için gün uzatılmadı. Gün uzatsaydık (a) son 15 sn yeni müşteri gelmediği için oyuncu gün sonunda boş kalırdı, ya da (b) gelen müşteri sayısı eski değerin üstüne çıkardı. Tavsiye edilen kol sırası (hepsi tek sabit): `progression_system.f_dayCfg` içinde gün süresi `len` (+6-8 sn erken kaybı yaklaşık kapatır, ama son 15 sn'lik pencereyle birlikte düşünülmeli); `game_loop.SON_MUSTERI` 15 → 20 (gün sonunda kesilen müşteri sayısını azaltır, ama günde ~0,9 gelen müşteri götürür); `customer_system.YER_BEKLE` (1 sn; büyütmek dolu dükkânda gelen müşteriyi azaltır, küçültmek yer açılınca girişi hızlandırır). İnsan oyuncuyla ölçülmeden önce ilk 12 günün hissi için [YAYIN.md](YAYIN.md) bölüm 7'ye madde eklendi.


## 19. tur: sarımsaklı sos Annenin tarifiyle açılır (`systems/equipment_tuning.gd`, `systems/recipe_system.gd`)

Kullanıcı: "sos standını aldım, acı sos ve sarımsak sos geldi beraber, sarımsak sos niye açık? onu annenin tarifiyle açmıyor muyduk?" Kural düzeltmesi, ekonomi değişikliği değil:

| Durum | Önce | Şimdi |
| --- | --- | --- |
| Sos Standı alındı, "Annenin Sarımsaklısı" sayfası (8. gün sonu, Baba'nın Defteri) **bulunmadı** | acı **ve** sarımsaklı sos birlikte açık, sos isteyen siparişin %60'ı acı / %40'ı sarımsaklı | yalnız **acı** açık; sos isteyen siparişlerin **hepsi acı**; sarımsak şişesi kilitli çizilir, tıklanırsa nedeni yazılır |
| Sayfa bulundu, stand **yok** | sarımsak da kapalı (stand yok) | aynı |
| Stand + sayfa | ikisi açık | ikisi açık (%60 / %40 dağılım aynı) |

**Etki:** sosun fiyat payı (`sauceBonus` $5) acı ve sarımsaklı sos için aynı; sos isteyen sipariş sayısı (`sauceOn` ve %45 zarı) ve rastgele sayı tüketimi (acı / sarımsak zarı kilitliyken de atılır) değişmedi. Yani günlük kazanç ve gün sonu istatistikleri **aynı**; yalnız standın alındığı gün ile 8. gün sonu (sayfa bulunur) arasındaki siparişler sarımsaksız olur ve Annenin tarifi ilk kez oyuncuya gerçek bir açılış sunar (sayfa bulununca "Hazır · sarımsak sosu açıldı"). Sarımsaklı tarifler (`hafif`, `sarimsakli`) sos açılmadan "yapılabilir" sayılmaz. Eski kayıtlar: sayfa zaten bulunmuşsa (gün ≥ 9) bir şey değişmez.


## 20. tur: dönerin kesme animasyonu (salt görsel; ekonomi ve oyun zamanı değişmedi)

Kullanıcı: "bütün döneri kesme animasyonu kötü". Animasyon baştan yapıldı (ayrıntı [BIRLESIK.md](BIRLESIK.md) "Yirminci tur"). **Dokunulmayanlar:** kesme kuralı (`MEAT_PER_CUT`, `shaveDist`, `shaveCd`, tepsi sınırı, stok), uçan dilimlerin **süresi ve tepsiye iniş anı** (`flyMeat[].t` / `sp`), oyunun rastgele sayı tüketimi. Animasyonun kullandığı her şey çizim katmanında (kendi deterministik sayacı `fx_rnd`, bıçak / yüz / şerit çizimi).

**Kanıt:** usta bot, 10 koşu (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 19. turla (dolayısıyla 18. turla) birebir aynı**. Test düzeyinde ayrıca `doner_kesme_fx` aynı betiği animasyonsuz taban oyunla ve animasyonlu oyunla 2 tohumda 700 kare koşturup rastgele sayı / stok / uçan dilim / tepsi durumunun aynı gittiğini sınar.

**Dürüst not:** ilk yazışta şeritlere görsel gecikme verirken oyunun `t` / `sp` alanlarını değiştirmiştim; tepsiye iniş anı kaydığı için (iniş patlaması oyunun rastgele sayısını tüketir) 10 botun 10'unda gün kayıtları 19. turdan ayrılmıştı (taze tohum 1, gün 1: kazanç 144 → 143). Kural / zorluk değişmemişti, ama "salt görsel" iddiası yanlış olurdu; gecikme yalnız görsele taşındı ve bot karşılaştırması bu yüzden yeniden koşuldu.

## 21. tur: bağımsız denetim düzeltmeleri (ekonomi etkisi yok)

Oyun kodundaki değişiklikler yazı, yerleşim, doğrulama ve araç düzeyindedir; **para, sabır, stok, fiyat, ceza ve rastgele sayı tüketimi kuralları değişmedi** (ayrıntı [BIRLESIK.md](BIRLESIK.md) "Yirmi birinci tur"). Bilerek dokunulmayanlar: eksik malzeme / "istediği gibi değil" fiyat ve sabır cezaları (yalnız **yazılar** düzeltildi: tek yazı toplam kaybı söyler; et yarım −%20 / yoğurt yarım −%45 farkı tasarım kararı olarak duruyor), hızlı kesimde 15 şerit sınırı (`cutting_system.gd:98`; kaldırmak rastgele sayı çekimlerini değiştirir).

**Öğretici:** 4. adım ("Kutuyu aç, turşu ve yoğurt doldur") artık stoku **tam** doldurtur (turşu ve yoğurt ≥ 2 × ihtiyaç). Eskiden 4'e ulaşınca bitiyor, öğretici dürümü 4'er harcayınca oyuncu ilk gerçek güne 2 turşu / 2 yoğurtla girip ilk müşteride eksik dürüm cezası yiyordu. Yalnız öğretici günü etkilenir (botlar öğreticiyi atlar; gerçek oyundaki sonraki günler aynı).

**Kanıt:** usta bot, 10 koşu (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 20. turla birebir aynı** (10 / 10; her günün kazancı, bahşişi, cezası, kaçan müşteri sayısı dahil).

## 22. tur: serbest mod (EK mod) + görsel düzeltmeler (ana oyunun ekonomisi değişmedi)

**Ana oyun (NORMAL):** para, sabır, stok, fiyat, ceza, icra ve rastgele sayı tüketimi kuralları **değişmedi**. Bu turdaki oyun-dışı görsel işler (uçan et / patates dokuları, slash, şemsiye, sokak katman sırası, döner standı) salt çizimdir; vuruş / dilim durumu (`kd_*`) oyun durumuna girmez ve rastgele sayı çekmez (kıvılcım parçacıkları `effects.f_part` ile, RNG'siz). **Kanıt:** usta bot, 10 koşu (taze 12 gün × 3 tohum, yavaş 1,1 sn × 3, tam yükseltme gün 60-63 × 2, Demirkent gün 60-63 × 2): betik hatası 0, ihlal 0 ve **gün kayıtları 21. turla birebir aynı** (10 / 10, MD5 karşılaştırması). `module_snapshot` içinde 5 sahnenin oyun durumu (rastgele sayı dahil) aynı; yalnız piksel hash'leri (başlık seçicisi, döner standı, sokak sırası) ve `save` satırı (yeni `serbest` alanı) değişti — referans bilerek yenilendi, bkz. BIRLESIK.md "Yirmi ikinci tur".

**Serbest mod (kullanıcı: "hiç icra vs olmadan direkt oynayabildiğimiz bir mod olsun: icra yok, sadece müşteriler, upgradeler vs"):** başlıkta NORMAL | SERBEST seçicisi. Serbest modda **müşteriler, tarifler, yükseltmeler, şubeler, rakip, hava, hırsız, müfettiş, itibar, seri, acele / eleştirmen aynı**; farklar yalnız şunlardır (hepsi `G.serbest` ile):

| Konu | Serbest modda |
| --- | --- |
| Borç | 0 (`f_resetProgress`: `debt = 0`); HUD'da borç kutusu yerine yeşil SERBEST etiketi; BORÇ ÖDE / taksit yok |
| İcra | hiç işlemez (`icra_system.f_aktif()` = false): taksit birikmez, memur gelmez, ihtar / kepenk mühürü / kaybedilen gün yok |
| Müfettiş / hijyen cezası | ceza **kasadan** düşer (kasa eksiye inmez); ana oyunda borca eklenir (aynen) |
| Hikâye | borç / icra kartları (icra zarfı, yarı yol, memur) çıkmaz (koşulları zaten `debt > 0` ister); prolog (Baba / borç anlatısı) atlanır, ilk gün kartı "SERBEST MOD" olur |
| Başarımlar | 3 borç başarımı (Yarı Yolda, Babanın Borcu, Erken Kapanış) açılmaz; `borc_ilk` / `borc_100k` ödeme yapılmadığı için doğal olarak kapalı; rekor panelinde borç satırları yerine mod satırı |
| Kayıt | AYRI yuva (`doner_efsanesi_v1_serbest`; 24. turdan beri gün ortası kayıt yok, eski `…_serbest_gunici` anahtarı artık okunmaz); ana oyun kaydına dokunulmaz; seçilen mod `doner_mod` anahtarında hatırlanır |

**Neden böyle (kararlar, istersen değiştirilebilir):** (1) Serbest mod ana oyunu hafifletmez, EK bir mod: ana oyun "yarışa karşı süre / icra" gerilimini aynen korur. (2) Borç 0 olduğu için hijyen cezasının gideceği yer kasadır (aksi hâlde ceza sıfırlanır ve mod ana oyundan "daha kolay" olurdu). (3) Borç başarımları serbest modda açılmaz (borç 0 "borcu bitirdin" sayılmasın). (4) Ayrı kayıt yuvası, iki modun ilerlemesini karıştırmaz; moda göre ayrı rekor.

**Kanıt (serbest mod):** `tests/serbest_mod.gd` (36 kontrol: mod seçimi, kayıt yuvaları, 60 gün boyunca icra / borç hiç oluşmaz, başarım kapıları, hijyen cezası kasadan / ana oyunda borca, başlıkta gerçek tıkla seçim); usta bot `--serbest` bayrağıyla her karede "borç / icra oluşmadı" denetler: taze 20 gün × 2 tohum, icra gününü (13., 20.) aşan 12 gün (11. günden), tam yükseltme gün 60-63: betik hatası 0, ihlal 0, hiçbir gün kaydında `icra` yok, birikim 0.

## 23. tur: serbest mod KİLİTLİ başlar, hikâye bitince açılır (ekonomi değişmedi)

Kullanıcı: "serbest mod direkt açık olmasın, hikâye modunu yani normal modu bitince açılsın, şimdilik kilitli kalsın." Ana oyunun (NORMAL) hiçbir kuralı, sabiti ya da rastgele sayı tüketimi değişmedi; kilit yalnız serbest modun **seçilebilirliğini** belirler.

| Konu | Karar |
| --- | --- |
| Başlangıç | **KİLİTLİ**: başlıkta SERBEST düğmesi yerinde (yerleşim aynı) ama soluk + asma kilit; dokununca "bad" sesi + ipucu ("Serbest mod: hikâyeyi bitirince açılır"). Kayıt yokken ipucu satırı kalıcı görünür, kayıt varken (yer yok) dokununca baloncuk çıkar. Kilitliyken `f_modSec(true)` reddedilir; açılışta kayıtlı `doner_mod = serbest` yok sayılır (kayda dokunulmaz) |
| Açılma koşulu | **Hikâye bitti = ana oyunda borç tamamen ödendi (`debt = 0`, serbest oyun değil).** Gün sonu son taksit, elle son ödeme (BORÇ ÖDE) ve geliştirici "SIFIR" aynı kayıt kapısından (`save_system.f_saveAll`) geçer; borç bitti kartında (kutlama, DEVAM ET'ten önce, atlanamaz) "SERBEST MOD AÇILDI" duyurulur |
| Kalıcılık | Ayrı anahtar `doner_serbest_acik`: bir kez açılınca **YENİ OYUN / kayıt silme geri kapatmaz**. Açılışta eski sürümde hikâyeyi bitirmiş ana kayıt (borç 0) da kilidi açar (duyurusuz). Ana yuvada duran "serbest" işaretli kayıt, serbest yuvanın borç 0'ı, bozuk / metin borç değeri **açmaz** |
| Serbest mod içi | değişmedi (borç 0, icra yok, ayrı yuva, hijyen cezası kasadan, 3 borç başarımı kapalı) |
| Test / geliştirici | `tests/usta_bot.gd --serbest` ve `tools/ekran_senaryo.gd --serbest 1` önce kilidi açar; geliştirici konsolunda "SERBEST: KİLİTLİ / AÇIK" düğmesi (hikâyeyi oynamadan denemek için; serbest oyun sürerken kapatmayı reddeder) |

**Neden böyle (kararlar, istersen değiştirilebilir):** (1) Hikâye = borcun bitmesi: oyunun kendi bitiş koşulu (kutlama + kapanış hikâyesi) bu; kapanış hikâyesini atlamak ya da yarıda bırakmak kilidi etkilemesin diye koşul "kapanış hikâyesi görüldü" değil "borç 0". (2) Kilit kalıcı: ilerlemeyi silip yeniden başlayan oyuncu ödülünü kaybetmesin. (3) Kilitli düğme gizlenmedi, görünür: oyuncuya "bitirince rahat bir mod açılıyor" hedefi verir ve ana oyunun yarış / icra gerilimini korur.

**Kanıt:** `tests/serbest_mod.gd` kilit bölümleri (varsayılan kilitli, başlık ekranı, açılma koşulları, açılışta kayıt taraması, gerçek akışlar, duyuru), `tests/dev_konsol.gd` kilit düğmesi; usta bot normal mod 10 koşu = 22. turla birebir aynı gün kayıtları (bkz. BIRLESIK.md "Yirmi üçüncü tur").

## 26. tur: kademeli doldurma, Yardımcı El, geliş ritmi (`equipment_tuning.meat_per_click`, `stock_system.f_elDoldur`, `customers/gelis_system.gd`)

Kullanıcı: "eski sisteme dönelim; malzeme 3-4 tıkta kademe kademe dolsun, maşa gibi yükseltmeyle tek tıka insin", "yardımcı el: depo açılınca eksikler kendisi dolsun", "müşteriler arasına ara; önce biri, 3-4 sn sonra diğeri, bazen iki birden; başta kalabalık olmasın". Üç parça ekonomiyi etkiler; hepsi tek yerde ayarlanır:

| Parça | Sabit | Değer | Yer |
| --- | --- | --- | --- |
| Tık başına birim (Servis Maşası seviye 0 / 1 / 2 / 3) | `meat_per_click` | **1 / 2 / 3 / 4** (tam porsiyon 4: temelde 4 tık, son seviyede 1; iskender eti 5: 5 / 3 / 2 / 2 tık) | `equipment_tuning.gd` |
| Servis Maşası fiyatı | `data/upg.gd` | **110 / 690 / 1900** (değişmedi); artık Geniş Tezgâh istemez | `data/upg.gd` |
| Yardımcı El | `hand` | **450 / 1500**; adım aralığı 0,30 / 0,14 sn; açılış bekleme 0,30 sn; bitince kapanış 0,60 sn; para harcamaz | `data/upg.gd`, `equipment_tuning.hand_step`, `stock_system.gd` |
| Gün açılışı | `ILK` / `IKINCI` / `UCUNCU` | ilk müşteri **4-6 sn**, +3-4,5 sn, +3,5-5,5 sn (gün 1 öğretici ayrı) | `gelis_system.gd` |
| Sonraki aralıklar | `NORMAL` / `NEFES` / `P_IKILI` / `P_NEFES` / `ARA_MIN` | 0,8-1,3 × ort; nefes 1,4-2,0 × ort (%20); **ikili** 0,8-1,5 sn (%16, sonrası nefes); ikili dışı en az **2,0 sn** | `gelis_system.gd` |
| Ortalama denkleme / seyreltme | `OLCEK` / `ISINMA` / `ISINMA_K` | 0,88 (ort = 0,975 × `cfg.rate` × hava × itibar × 0,88) / gün başı **30 sn** boyunca aralık 1,5'e kadar uzar | `gelis_system.gd` |

`cfg.rate` (gün + yükseltme eğrisi, `progression_system.f_dayCfg`) **değişmedi**; ritim yalnız aralıkların dağılımını ve açılışı değiştirir. Yer yokken (kapıda sıra yok, 18. tur) deneme 1 sn sonra tekrarlanır ve ritim durumu ilerlemez.

**Ritim kalibrasyonu (Monte Carlo, 120 sn'lik gün, `tools` dışı betik; `tests/gelis_ritmi.gd` aynı denetimi yapar):**

| r (`cfg.rate`) | eski varış / 120 sn | yeni varış | oran | 5 sn'de ≥3 müşteri: eski → yeni |
| --- | --- | --- | --- | --- |
| 4,5 (erken gün) | 25,6 | 25,8 | **1,01** | %0 → %0 |
| 3,0 | 38,1 | 37,0 | **0,97** | %0,4 → %3,6 |
| 2,4 | 47,5 | 44,4 | 0,93 | %16 → %13 |
| 1,9 (yoğun) | 59,9 | 51,2 | **0,86** | %64 → %29 |
| 1,5 (çok yoğun) | 75,7 | 55,7 | 0,74 | %93 → %44 |

Yani erken / orta günlerde müşteri sayısı aynı kalır (yalnız ritim doğallaşır, ilk 3 müşteri aralıklı gelir); en yoğun günlerde `ARA_MIN` yüzünden %14-26 daha seyrek gelirler (kullanıcı isteği: "patır patır gelmesinler"); **Tabela & Reklam** (`cust_mul`) yükseltmesinin etkisi bu günlerde kısmen sınırlanır.

**Usta bot ölçümü (normal mod, 12 gün; "taze" 0,6 sn / eylem, "yavaş" 1,1 sn; aynı hedefe art arda basış x0,45 = gerçek tık hızı; en ucuz yükseltmeyi alır):**

| Senaryo | Gelen | Servis | Kaçan | Kazanç (12 gün) |
| --- | --- | --- | --- | --- |
| 25. tur kodu (tek tık tam porsiyon), taze | 93-96 | 88-91 | 0 | $3.107-3.226 |
| **26. tur**, taze (tohum 1 / 2) | 87 / 84 | 79 / 78 | 0 | **$2.500 / $2.483** (-%22) |
| 25. tur kodu, yavaş | 62-65 | 54-55 | 0 | $1.310-1.369 |
| **26. tur**, yavaş (tohum 1 / 2) | 53 / 53 | 36 / 38 | 0 | **$789 / $858** (-%41) |
| 26. tur, yavaş, maşa 1. seviye ile başlar | 59 | 47 | 1 | $1.091 |

Yorum (dürüst): kademeli doldurma erken geliri düşürür (hızlı oyuncu -%22, yavaş oyuncu -%41; ilk gün 6 yerine 4-5 müşteri servis, $144 yerine ~$93); bunun nedeni gelen sayısı değil, bir dürümün ~2 kat uzun sürmesidir (ortalama servis süresi 13 -> 17-20 sn). Yer yokken müşteri gelmediği için **kaçan müşteri yok**: yavaş oyuncu ceza yemez, yalnız daha az kazanır. Maşa ilk alım olunca yavaş oyuncu +%38 toparlar. Bot "en ucuz yükseltme" alır (maşa 7. güne kalır); gerçek oyuncu maşayı 2. günde alabilir. Telafi (maşa 1. seviye fiyatı, erken gün süresi) **uygulanmadı**; karar kullanıcıda (BIRLESIK 26. tur "Senin kararın").

`tests/tempo.gd` (soyut model) `beceri` oranını bot ölçümüne göre okuyun: taze ≈ 0,9, yavaş ≈ 0,65-0,7 (ilk 12 gün).

## 28. tur: kaçak müşteri + duvardaki sopa (`systems/customers/firari_system.gd`)

Acele hızı, eleştirmen kusursuzluğu sınar; **kaçak refleksi** sınar: gün ≥ 3'ten itibaren bazen gelen bir müşteri teslimden sonra **ödemeden** kapıdan koşar (128 px/sn, uzak kenara; oyuncunun gördüğü ilk kaçak x0,75). Duvardaki sopayı kapıp vurursan **satış değerinin aynısı** bozuk para olarak düşer (bonus yok, kullanıcı kararı; toplamı = fiş), kaçırırsan **satışın tamamı gider ve seri kopar**; masum müşteriye vurmak müşteriyi kaçırır (kaçan + seri kopar). Üretim: uygun müşteri için **%9**, gün başında ilk iki müşteri hariç, iki kaçak arası ≥ 3 müşteri, günde ≤ 3, son 20 sn yok, aynı anda tek kaçak, evsiz / acele / eleştirmen / tarifli sipariş / ferman şehri (Demirkent) / kesinti / lider / öğretici dışı. Sabitler `firari_system.gd` başında: `ILK_GUN`, `ORAN`, `ARA`, `GUN_MAX`, `SON_SN`, `ILK_BEKLE`, `HIZ`, `ILK_HIZ`, `YAKALA_PRIM`, `PARA_MIN/MAX`.

**Ölçüm (usta bot, kaçak AÇIK, sopayı kapıp vurur, yakalamada bonus YOK; 27. tur kodu ile aynı tohumlar):**

| Senaryo | 27. tur (kaçaksız) kazanç | 29. tur kazanç (bonussuz) | Kaçak (çıkan / yakalanan / kaçan) |
| --- | --- | --- | --- |
| Taze, 12 gün, tohum 1 | $2.500 | $2.539 (+%2) | 6 / 6 / 0 |
| Taze, 12 gün, tohum 2 | $2.483 | $2.420 (-%3) | 6 / 6 / 0 |
| Yavaş (1,1 sn gecikme), 12 gün | $789 | $820 (+%4) | 2 / 2 / 0 |
| Tam yükseltme, gün 60-63, tohum 1 | $15.775 | $15.261 (-%3) | 7 / 6 / 0 |
| Tam yükseltme, gün 60-63, tohum 2 | $16.337 | $15.282 (-%6) | 7 / 5 / 0 |
| Demirkent (ferman şehri), gün 60-63, tohum 1 / 2 | $14.812 / $15.216 | **birebir aynı** | 0 (kural gereği) |

(Tasarımın ilk hâli yakalamada satışın **+%25 fazlasını** veriyordu; kullanıcı *"satış değerinin aynısı düşecek"* dedi, bonus kaldırıldı ve ölçüm yenilendi. İlk ölçümde aynı senaryolar -%11, -%2, +%5, -%2, -%7 çıkmıştı: bonus ~%2 değerinde, ölçüm gürültüsünün altında.)

Yorum (dürüst): (1) **Kaçaksız (`--firarisiz`) bot ile 27. tur günlük raporları tüm alanlarıyla birebir aynı** (12 günün hepsi: kazanç, gelen, servis, bekleme nedenleri, alınan yükseltmeler…; yeni `firari` alanı hariç) ve **Demirkent koşuları da aynı** — yani kaçak yokken oyunun başka hiçbir yeri kaymadı. (2) Kaçak açıkken mükemmel yakalayan bot ortalamada **~-%1** (aralık +%4 ... -%6): bonus yok, ama yakalanan satış tam geri geliyor; sopayı kapıp vurmanın ~2-3 sn'lik zaman maliyeti ile kaçağın bozuk paraları ve rastgele dizinin kayması (yakalamada paralar oyunun rastgelesini kullanır) tek tohumlu ölçümde ±%5-10 gürültü yaratıyor, yani **net etki ölçüm gürültüsü içinde**. (3) **Yakalamamak pahalı:** kaçağın satışı (ilk günlerde ~$27-45, gün gelirinin ~%10-15'i; geç oyunda ~$100, ~%3) gider ve seri kopar; hiç yakalamayan oyuncu ilk 12 günde ~6 satış (~%7) kaybeder ve her seferinde serisi kopar. Sıklık: taze oyunda ~0,5 kaçak / gün, tam yükseltmede ~1,8 / gün. Bot hiç kaçırmadığı için kaçış yolu yalnız mantık testlerinde ölçüldü (`tests/firari.gd`). **Toplam üst sınır** (mükemmel oyuncu) değişmedi: kaçak bir bonus değil **dikkat vergisi**: iyi oyuncuya ~0, kötüye eksi.

**Ayar kolları:** `ORAN` / `GUN_MAX` (sıklık; 0,09 → 0,06 daha seyrek), `HIZ` (128 → 110 daha kolay yakalanır), `ILK_HIZ`, `YAKALA_PRIM` (şimdi 0 = bonus yok, satışın aynısı geri gelir; ilk tasarım 0,25 idi, kullanıcı kaldırdı; yükseltmek sopayı daha cazip yapar), kaçış cezası seri kopması (`f_kactiGitti`). Kaçak sıklığı çok ya da yetersiz bulunursa ilk `ORAN` ayarlanır.
