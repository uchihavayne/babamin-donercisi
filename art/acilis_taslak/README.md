# Açılış + ana menü görselleri (oyuna BAĞLI: `scripts/rendering/ui/acilis_draw.gd`)

İstek (28.–29. tur): başlangıçta "AION GAME STUDIO" açılışı + animasyonlu, etkileyici bir ana menü; **piksel sanat**.
Kodla çizilen ilk taslaklar (yüzsüz insanlar, gürültülü gölgeler) beğenilmedi; bunun yerine kullanıcının verdiği **referans görsel**
(`kaynak/ana_ekran_referans.webp`, 1672×941, yapay zekâ ile üretilmiş piksel sanat İstanbul gecesi) gerçek arka plan olarak kullanılıyor.
Canlı efektler, düğmeler, yazılar ve açılış animasyonu oyunun içinde (GDScript) çiziliyor; yazılar oyunun kendi yazı sisteminden geldiği için
altı dilde de çalışır.

## Yeniden üretme
```
python3 art/acilis_taslak/referans_isle.py [ÇIKTI_KLASÖRÜ]     # varsayılan: assets/remake/acilis, ~10 sn, yalnız numpy + Pillow
godot --headless --path . --import                              # .import / .uid dosyaları (git'e girer)
```

## Ne üretir (`assets/remake/acilis/`)
| dosya | içerik |
|---|---|
| `arka.png` | 960×540 başlık sahnesi. Referanstaki sağ taraftaki 3 pişirilmiş düğme **silindi**, su dokusu yeniden kuruldu (karşı kıyı siluetini ve ışık yansımalarını yineleyerek); oyunun gerçek düğmeleri üstüne çizilir |
| `dugme.png` | referanstaki kırmızı + koyu düğme çerçevelerinin (içi boşaltılmış) atlası: `kirmizi`, `kirmizi_sade`, `koyu`, `koyu_sade`; oyun 9 dilimli çizer, etiketi kendi yazısıyla basar |
| `aion.png` / `aion_hale.png` / `aion_parilti.png` | açılış ekranı logosu (gökyüzünden anahtarlanmış, 2×), altın hale, parlatılmış kopya (kayan parıltı bandı) |
| `acilis.json` | atlas koordinatları |

## Dürüst notlar
- Arka plan yapay zekâ üretimi bir görseldir: Steam gibi mağazalarda "AI generated content" bildirimi gerekebilir (yayın öncesi karar: sahibi).
- Kod, bir görüntü modelinin ayrıntı seviyesinde çizemez; bu yüzden sahne resim, hareket / etkileşim koddur.
- Referansın başka sürümleri (tezgâh / yağmurlu / kalabalık) denenirse aynı hat o görselin koordinatlarıyla yeniden çalıştırılır:
  `referans_isle.py` içindeki `BOSLUK`, `YILDIZ_GOK`, `LOGO_KUTU` ve düğme kutuları görsele özeldir.
- Godot bu klasörü görmez (`art/.gdignore`).
