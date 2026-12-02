# Sanat tarifi: oyunu elle çizilmiş çizgi film tarzına taşımak

Hedef, `art/referans/` altındaki iki görselin tarzıdır (kullanıcının verdiği örnekler; "buna benzer, birebir aynısı değil"):
- `ref1_yumusak.jpg`: yumuşak, temiz, ince kontur, açık renkler.
- `ref2_kalin_cizgili.jpg`: daha koyu, kalın kontur, mürekkep/tarama dokusu, çizgi roman havası.

Bu kalite kodla (SVG) elde edilemedi; görseller bir **görsel üretim aracı** ya da **illüstratör** ile üretilip oyuna bağlanacak. Bu dosya o iş için tariftir.

## 1. Referanslardan ölçülen değerler
- Dış çizgi: koyu sıcak kahve `#402D20` (ref2'de `#382A23`), orta kalınlık, hafif elle çizilmiş.
- Duvar/çelik grileri: `#8E9494` `#6B7174` `#AFB2AE` `#CED0CE`
- Ahşap/et/tuğla kahveleri: `#744F2B` `#8A512A` `#8E7053` `#AC8D70` `#D1A972` `#CEB18F`
- Koyu gölge: `#2F2317` `#291A0F`; vurgular: kırmızı (fes, tabela), turkuaz/mavi (fritöz), hardal sarısı.
- Işık sol üstten; 2-3 tonlu yumuşak gölge; yüzeylerde boyalı doku (tuğla, ahşap damarı, fırçalanmış çelik, döner et lifleri).
- Karakterler: tombul, iri kafalı (yaklaşık 3 baş boyu), sade ifadeli yüzler (nokta göz, yuvarlak yanak). Anime değil, gerçekçi de değil.

## 2. Stil kilidi (her isteme en başa yapıştır, iki referans görseli de ekle)
```
Hand-drawn 2D casual game illustration, warm cartoon style. Confident dark-brown ink outlines (#402D20), medium weight, slightly irregular hand-inked. Soft 2-3 tone cel shading with gentle ambient occlusion. Painted surface texture (brick, wood grain, brushed steel, shaved meat strands). Warm earthy palette: browns, oranges, cream, steel greys, with accents of red, teal and mustard yellow. Light from the top-left. Characters are chunky with slightly oversized heads (about 3 heads tall) and simple expressive faces (small dot eyes, rounded cheeks), friendly and funny: not anime, not realistic. Match the attached reference images in line weight, colour and rendering.
```

## 3. Teknik kurallar
- Bir istem = bir varlık. Arka plan: düz, tam macenta `#FF00FF` (gradyan yok, zemin gölgesi yok); arka planı ben silerim.
- Görsel içinde yazı/logo olmasın (yazıları oyun basar).
- Çözünürlük: tek varlıklar 1024x1024, geniş sahneler 1920x1080 (oyun mantıksal 480x270, HD 960x540; ben küçültürüm).
- Dosya adı: `grup_ad_durum.png` (örn. `doner_tam.png`, `baba_el_sallama.png`).
- Tutarlılık için aynı oturumda üret, her istemde iki referansı yeniden ekle, her varlığın en iyi 1-2 sonucunu seç.
- Oyundaki yerleşim için istersen `validation/godot-play.png` (gerçek oyun ekranı) yerleşim referansı olarak eklenebilir.

## 4. Üretim listesi (1. aşama = dikey dilim)
Her satırın istemi: `[STİL KİLİDİ] + aşağıdaki konu + "isolated on flat solid #FF00FF background, no text, no ground shadow"`.

| # | Varlık | Adetler / durumlar | Konu (istem sonu) |
|---|---|---|---|
| 1 | Baba (tam boy) | 4 poz: bekleme, el sallama, şaşkın (borç), sevinç | elderly Turkish kebab shop owner, white beard and moustache, red fez, embroidered red vest, red sash, baggy blue trousers, brown shoes, full body front view |
| 2 | Döner + ısıtıcı | 3 doluluk: tam, yarım, az | vertical doner kebab cone of shaved meat on a skewer with drip tray, next to a vertical electric heater panel with glowing orange elements, front view |
| 3 | Müşteriler (bel üstü, ön) | 6 kişi x 2 ifade (sakin, kızgın): okullu kız, memur (acele), teyze, çocuk, kulaklıklı genç, eleştirmen | bust of a customer at a shop window, front view, friendly and funny |
| 4 | Yiyecek / içecek | dürüm, lavaş yığını, patates kutusu, ayran bardağı, iskender tabağı, baklava tepsisi, turşu | single food item, 3/4 top view |
| 5 | Ekipman | boş tepsi, fritöz (boş / sepetli), kesme tahtası + bıçak, sos şişeleri (3 renk), çöp kutusu, stok kasası | single kitchen equipment, front view |
| 6 | Arka plan plakası | 1 adet 1920x1080, **boş** (müşteri, yemek, tepsi doluluğu yok) | empty doner shop interior: brick walls, wooden counter, empty window frame, cabinets |
| 7 | Pencere manzarası | gündüz / akşam / gece, 1920x540 | city street seen through a shop window: shops across the road, cars, a taxi, a tree, street lamps |
| 8 | Arayüz | gün kartı, süre plakası, borç etiketi, sipariş balonu (boş), başarım şeridi, ipucu şeridi, duraklat düğmesi | game UI element in the same hand-drawn style, wood/brass/paper, no text |
| 9 | Hikâye sahneleri (sonra) | 10 adet 8:3 yatay | oyunun `assets/sprites/hikaye_*.png` sahnelerinin çizgi film karşılıkları |

## 5. Ben ne yaparım
1. Macenta zemini şeffaflaştırır, kenarı temizler, ölçekler, atlasa dizerim.
2. Oyundaki piksel sanat parçalarını aşamalı değiştiririm (oyunun çizimi büyük ölçüde kodla yapılıyor; sabit parçalar `assets/sprites/` atlaslarında): önce arka plan + döner + Baba, sonra müşteriler ve yemekler, en son arayüz.
3. Her aşamada ekran görüntüsüyle önce/sonra gösteririm; piksel sanatı geri dönülebilir şekilde yedekte tutarım.

## 6. Önce küçük bir deneme
Tam listeyi üretmeden önce 3 varlık: Baba (bekleme), döner (tam), bir müşteri (okullu kız, sakin). Gelirse oyunda önizlemesini yaparım; tutarlı görünüyorsa kalanını üretiriz.
