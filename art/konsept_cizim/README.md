# Çizim konsepti (oyuna dokunmaz)

Kullanıcı isteği: anime değil; ince çizgili, elle çizilmiş gibi güzel bir illüstrasyon, "her şey çizim olsun".

`anahtar_sahne.jpg`: akşam sokağında Babamın Dönercisi (1920x1080 mantıksal, 1.5x render). Ince mürekkep çizgi + sulu boya lekesi + kâğıt dokusu.

## Nasıl üretildi
Görsel, bir görüntü üretim modeliyle değil **kodla** çizildi: Python ile SVG yazılıyor, Chromium (Playwright) çiziyor.
- `cz.py`: çizim çerçevesi (sulu boya filtresi: dalgalı kenar + pigment yoğunluğu + koyu kenar; mürekkep filtresi: el titremesi + kalınlık değişimi; kâğıt dokusu, yırtık kâğıt kenarı).
- `arka.py` gökyüzü, cami siluet, yan binalar, pencereler; `dukkan.py` cephe, tente, tabela, içerisi, Baba, tezgâh; `esya.py` yemek, döner, kedi; `figur.py` müşteriler; `sokak.py` kaldırım, güvercin, balonlar.
- `sahne1.py`: bütün sahneyi sıralar.

## Yeniden üretme
```
cd art/konsept_cizim
python3 sahne1.py
node render.js sahne1.svg anahtar_sahne.jpg 1920 1080 1.5
```
(Node için `playwright` ve Chromium gerekir.)

## Dürüst not
Bu, yön göstermek için bir konsept: gerçek bir illüstratörün işi değildir. Oyundaki piksel sanatın yerini almaz; oyuna uygulamak için tüm sprite ve arayüz parçalarının bu stilde yeniden üretilmesi gerekir (ayrı ve büyük bir iş).
