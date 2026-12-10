# Açılış + ana menü taslağı (yalnız görsel — oyuna BAĞLI DEĞİL)

İstek (28. tur): başlangıç ara sahnesi / ana menü daha etkileyici ve animasyonlu olsun, dükkânın sokaktan görünüşü,
başlangıçta "AION GAME STUDIO" güzel yazılsın, **piksel sanat** olsun; önce yalnız görsel, onaylanırsa oyuna uygulanır.

Kareler **kodla** çizildi (Python + numpy + Pillow); oyunun gerçek parçaları kullanıldı: logo plakası + dönen döner + ısıtıcı
(`assets/remake/logo`), Baba'nın kafa / gövde / kol parçaları (`assets/remake/prolog`). Gökyüzü, binalar, dükkân cephesi, sokak,
insanlar, güvercinler, kedi, ışıklar, menü tahtası ve AION açılışı bu klasörde sıfırdan çizilir. 480×270 mantıksal piksel, 2× büyütülür
(HD parçalar 960×540'ta üstüne biner). Godot bu klasörü görmez (`art/.gdignore`).

## Dosyalar
- `arac.py` çizim araçları (tuval, dikdörtgen, çizgi, çokgen, adımlı ışık), `yazi.py` 5×7 piksel yazı tipi (Türkçe dahil) + büyük AION harfleri
- `sahne.py` gökyüzü, yıldız, ay, bulut, uzak siluet (cami); `sahne2.py` binalar; `sahne3.py` dükkân + sokak + lamba
- `sahne4.py` hareketli öğeler (döner, ısıtıcı, kedi, insanlar, güvercin, ip ışıklar, buhar)
- `arayuz.py` menü tahtası + düğmeler + bayraklar + AION açılışı; `kare2.py` kare kompozisyonu; `film.py` zaman çizelgesi + logo
- `uret.py` kareleri çok işlemle üretir; `ek.py` BAŞLA geçişi + prolog ara sahne örneği

## Yeniden üretme
```
cd art/acilis_taslak
python3 uret.py ÇIKTI_KLASÖRÜ 30 18        # 540 kare (30 fps, 18 sn), ~40 sn
ffmpeg -framerate 30 -i ÇIKTI_KLASÖRÜ/f_%05d.png -c:v libx264 -crf 17 -pix_fmt yuv420p acilis.mp4
```

## Zaman çizelgesi (18 sn)
0–4.4 AION açılışı · 4.1–7.2 kamera gökten sokağa iner · 5–8 ışıklar / pencereler / tente / neon yanar · 7–10 müşteriler gelir ·
9.9 tabela (oyunun logosu) düşer ve sekmeler · 12.4 menü tahtası iner, düğmeler sırayla gelir · sonrası döngü (ana menü).

## Dürüst notlar
- Ses yok (taslak); oyunda kısa bir sentezlenmiş jingle + dükkân sesi öneriliyor.
- Oyuna uygulanırsa katmanlar atlas olarak dışa aktarılır, hareket / ışık GDScript'e taşınır; bu klasördeki kod oyunda çalışmaz.
- Yazı tipi burada 5×7 el yapımı; oyunda oyunun kendi yazı sistemi kullanılır.
