# Çizim konsepti (oyuna dokunmaz)

İstek: anime değil ama anime esintili; temiz, net, güzel çizim. "Her şey çizim olsun."

- `oyun_ekrani.jpg`: oyun ekranı konsepti (HUD, müşteri penceresi, döner, tezgâh, dolaplar).
- `anahtar_sahne.jpg`: akşam sokağında Babamın Dönercisi (ana sahne).

## Nasıl üretildi
Görseller bir görüntü üretim modeliyle değil **kodla** çizildi: Python SVG yazıyor, Chromium (Playwright) çiziyor.
- `cz.py`: çizim çerçevesi. İki mod var: **temiz** (varsayılan, net çizgi + pürüzsüz boya + cel gölge) ve ilk denemedeki **sulu boya** (titrek mürekkep + kâğıt dokusu; `Sahne(temiz=False)`).
- `arka.py` gökyüzü, binalar; `dukkan.py` cephe, tente, tabela, içeri, Baba; `esya.py` yemek, döner, kedi; `figur.py` sokak müşterileri; `sokak.py` kaldırım, güvercin, balonlar.
- `musteri.py`: pencere müşterileri (kız, teyze, memur) ve Baba; elle, path düzeyinde çizildi (anatomi, eller, yüzler, kenar ışığı).
- `sokak_fig.py`: sokaktaki dört müşteri (arkadan, ~6 baş oranı, dükkân ışığından sıcak kenar ışığı).
- `ekran_a.py` (duvar, pencere, müşteri yüzleri, balonlar) ve `ekran_b.py` (tezgâh, tepsiler, fritöz, dolaplar, HUD).
- `sahne1.py` ana sahneyi, `sahne2.py` oyun ekranını sıralar.

## Elle düzenleme
SVG'lerde karakterler adlı gruplardadır (`musteri_kiz`, `musteri_teyze`, `musteri_memur`, `baba`, `sokak_*`); Inkscape'te katman olarak görünür. Filtre ve karışım kipi çok az kullanıldı.

## Yeniden üretme
```
cd art/konsept_cizim
python3 sahne2.py && node render.js sahne2.svg oyun_ekrani.jpg 1920 1080 1.5
python3 sahne1.py && node render.js sahne1.svg anahtar_sahne.jpg 1920 1080 1.5
```
(Node için `playwright` ve Chromium gerekir.)

## Dürüst not
Bu bir yön konsepti: gerçek bir illüstratörün ya da görsel üretim aracının işi değildir. Oyundaki piksel sanatın yerini almaz; oyuna uygulamak için tüm sprite ve arayüz parçalarının bu stilde yeniden üretilmesi gerekir (ayrı ve büyük bir iş).
