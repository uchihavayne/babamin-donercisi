# Açılış + ana menü görselleri (oyuna BAĞLI: `scripts/rendering/ui/acilis_draw.gd`)

İstek (28.–29. tur): başlangıçta "AION GAME STUDIO" açılışı + animasyonlu, etkileyici bir ana menü; **piksel sanat**.

**Bu klasördeki görsellerin hepsi KODLA, sıfırdan çizilir** (yapay zekâ görseli yok, hazır görsel yok, kullanıcının örnek
görselinden hiçbir piksel alınmıyor). Örnek görseller yalnız "stil / hava" için bakılan referanstır
(`art/referans/baslik_ekrani_ornek.webp`; oyuna, üretim hattına ve pakete girmez). Sahne **"Boğaz'da gece"**: soldaki taş dükkân
("BABAMIN DÖNERCİSİ" tabelası, kırmızı-beyaz tente, tezgâhta fesli Dayı, lale çinileri, begonvil), sağda ay ışığında Boğaz,
karşı kıyıda Galata Kulesi + camii siluetleri, vapur, tekne, yelkenli, sokak feneri, uyuyan kedi, çay masası.
Canlı efektler (yıldız parlaması, pencere ışıkları, ip ışıkları, ay halesi, suda ışıltı, kayan yıldız), düğmelerin yazıları ve
açılış animasyonu oyunun içinde (GDScript) çizilir; yazılar oyunun kendi yazı sisteminden geldiği için altı dilde de çalışır.

## Yeniden üretme
```
python3 art/acilis_taslak/sahne_ciz.py [ÇIKTI_KLASÖRÜ] [--onizle DOSYA.png]   # varsayılan: assets/remake/acilis, ~1 sn, yalnız numpy + Pillow
godot --headless --path . --import                                            # .import / .uid dosyaları (git'e girer)
```
Üretim **belirlenimlidir** (sabit tohum 20261210): aynı kod her çalışmada AYNI piksel içeriğini verir.
`tests/hepsi.sh` içindeki `acilis_uretim` adımı betiği geçici klasöre çalıştırıp `assets/remake/acilis/` ile `karsilastir.py` üzerinden karşılaştırır (PNG'ler piksel içeriğiyle, json ayrıştırılmış haliyle; sıkıştırma baytları zlib sürümüne göre değişebilir);
koddaki bir değişiklik çıktıyı değiştirip dosyalar yeniden üretilip eklenmezse test kırılır (Python / numpy / Pillow yoksa adım not düşüp atlanır).

## Dosyalar
| dosya | görevi |
|---|---|
| `piksel.py` | araç kutusu: `Tuval` (renk + maske + toplamsal ışık katmanı), Bayer 8×8 titremeli (dither) degradeler, çokgen / elips / çizgi / ışık, 5×7 piksel yazı tipi (`GLIF`, `yazi_maske`), en yakın komşu büyütme |
| `paletler.py` | elle seçilmiş renk rampaları (gök, sıcak ışık, kireç, çatı, ahşap, kırmızı, turkuaz, yeşil, pembe, altın) |
| `dukkan.py` | `DukkanMixin`: dükkân parçaları (tabela, tente, döner, kilim, raf, avize, Dayı, tezgâh önü, korkuluk, direk lamba, masa, kedi, bayrak, sarmaşık, çatı / baca / pencereler) |
| `sahne_ciz.py` | `Sahne`: gökyüzü, ay, yıldızlar, karşı kıyı siluetleri, su + yansımalar, vapur / tekne / yelkenli, kaldırım, ışık katmanı, son işlem (kenara duyarlı titreme, vinyet, 128 renge indirgeme), `acilis.json` yazımı, `main()` |
| `karsilastir.py` | iki varlık klasörünü piksel / json içeriğiyle karşılaştırır (`acilis_uretim` adımı kullanır) |
| `gorsel_isle.py` | HAZIR bir 16:9 sahne görselini (örn. kullanıcının kendi görsel üretecinden aldığı) 960×540'a keskin indirir ve canlı efekt noktalarını bulur (bkz. `GORSEL_ISTEMI.md`) |
| `arayuz_ciz.py` | düğme çerçeveleri (kırmızı / koyu, altın kenarlı) ve AION logosu (madalyon, defne dalı, altın "AION", "GAME STUDIO") |

## Ne üretir (`assets/remake/acilis/`)
| dosya | içerik |
|---|---|
| `arka.png` | 960×540 başlık sahnesi (480×270 mantık çözünürlükte çizilir, 2× en yakın komşu büyütülür → net, bulanıksız piksel). Düğmeler **resmin içinde değil**: oyunun gerçek düğmeleri sağdaki su kolonuna (mantık x≈338–476, y≈104–228) çizilir; dil kutusu altta ortada (x≈156–323, y≈243–263), sağ-alt köşe "En iyi / sürüm" yazısına ayrılmıştır — sahnedeki eşyalar bu alanlara girmeyecek şekilde yerleştirildi |
| `dugme.png` | 4 düğme kaplaması atlası: `kirmizi`, `kirmizi_sade`, `koyu`, `koyu_sade` (101×116 mantık → 202×232 HD); oyun 9 dilimli çizer, etiketi kendi yazısıyla basar (merkez sütun yatayda düzgün olmalı: 9 dilim yöntemi bunu varsayar) |
| `aion.png` / `aion_hale.png` / `aion_parilti.png` | açılış ekranı logosu (682×340), altın hale (40 px pay), parlatılmış kopya (kayan parıltı bandı) |
| `acilis.json` | atlas dilimleri + canlı efekt konumları (`canli`: yıldızlar, pencere ışıkları, tente ampulleri, ay, su ışıltısı dikdörtgenleri, kayan yıldız bölgesi; `aion.isilti`: logo parıltı noktaları) |

## Yöntem (kısaca)
- Her şey sayılarla çizilir: degradeler Bayer titremesiyle, ışık toplamsal katmanda yarıçap sönümüyle, yansımalar aynalanıp dalgalandırılmış satırlarla.
- Palet disiplini: ışık eklendikten sonra tüm resim 128 renge (Pillow MEDIANCUT, titremesiz) indirilir; yazı ve kenarlar bozulmasın diye titreme yalnız parlama bölgelerinde ve kenar olmayan yerlerde uygulanır.
- Yıldızlar indirgemeden sonra yeniden damgalanır (oyundaki `acilis_draw.gd` parıltı efekti arka plandaki parlak bir noktaya oturur; testler bunu doğrular).

## Dürüst notlar
- Bu, **kodla çizilmiş piksel sanat**tır; bir görüntü modelinin ya da elle çizen bir sanatçının ayrıntı / doku seviyesi değildir. Beğenilmezse en kolay ayarlar: renk rampaları (`paletler.py`), eşya yerleri (`sahne_ciz.py`: `dukkan_ciz`, `dis_nesneler`), tabela yazısı, Dayı, ışık sayısı. Her ayardan sonra betiği çalıştırıp `godot --headless --path . --import` yeterli.
- Logo harfleri için sistem fontu **DejaVu Serif Bold** yalnızca ŞEKİL KALIBI olarak kullanılır (yumuşatmasız 1 bit maskeye çevrilir; altın dolgu, kabartma, kontur ve gölge kodla çizilir). Çıktıda font dosyası yok; font lisansı (Bitstream Vera türevi, serbest) çıktı görsele bulaşmaz. Yayın öncesi bu satır istenirse ayrıca elle çizilmiş bir logoyla değiştirilebilir.
- "BABAMIN DÖNERCİSİ" tabelası ve AION logosu resmin / logonun içindedir (çevrilmez).
- Godot bu klasörü görmez (`art/.gdignore`); `art/referans/` altındaki örnekler de pakete girmez.
