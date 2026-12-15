# Babamın Dönercisi · Gold+ 1.3.0

[**Tarayıcıda oyna**](https://uchihavayne.github.io/babamin-donercisi/?dil=tr) · [Tek HTML indir](https://github.com/uchihavayne/babamin-donercisi/releases/download/v1.3.0-web.2/Babamin-Donercisi-GoldPlus.html) · [Web paketi](https://github.com/uchihavayne/babamin-donercisi/releases/download/v1.3.0-web.2/Babamin-Donercisi-1.3.0-Web.zip)

Babandan kalan dükkânı aç, döneri kes, lavaşı doldur ve ilk dürümünü müşteriye ver. Kazandıklarınla tezgâhı geliştirip İskender ve pilav üstü istasyonlarını açabilirsin.

## Oynamak için

- **Tarayıcıda** oyunu açıp Başla’ya bas. Telefonda ekranı yatay çevir.
- **Çevrimdışı** oynamak için tek HTML dosyasını indir ve güncel bir masaüstü tarayıcısında aç. WebGL 2 ve sıkıştırılmış veriyi açabilen bir tarayıcı gerekir.
- İlerlemen tarayıcı profiline ve eriştiğin adrese bağlıdır. İnternetteki oyunla indirilen dosyanın kayıtları ayrıdır. Gizli sekmeyi kapatınca veya site verilerini silince kayıtlar kaybolabilir.

## Godot ile geliştirmek için

Bu dal GoldFinal’ın oynanabilir kaynaklarını içerir. [İlk projenin dosyalarına master dalından ulaşabilirsin](https://github.com/uchihavayne/babamin-donercisi/tree/master).

```sh
git clone --branch goldfinal --single-branch https://github.com/uchihavayne/babamin-donercisi.git babamin-donercisi-goldfinal
cd babamin-donercisi-goldfinal
```

Godot 4.7.2 ile `project.godot` dosyasını içe aktar. İlk yüklemenin ardından F5 ile çalıştır.

## Web sürümünü oluşturmak için

Godot 4.7.2 dışa aktarma şablonlarını kur. `godot` komutunu gerekirse Godot çalıştırılabilir dosyasının yoluyla değiştir. Tek HTML paketleyicisi Python 3 standart kitaplığını kullanır.

```sh
python -c "from pathlib import Path; p=Path('exports/web'); p.mkdir(parents=True, exist_ok=True); (p.parent/'.gdignore').touch()"
godot --headless --path . --import
godot --headless --path . --export-release Web exports/web/index.html
python tools/web_tek_dosya.py exports/web exports/Babamin-Donercisi-GoldPlus.html
```

`exports/web` klasörü statik sunucu içindir. Yerel sunucuyu `python -m http.server 8060 --bind 127.0.0.1 --directory exports/web` ile başlatıp [oyunu yerelde aç](http://127.0.0.1:8060/). GitHub Pages için bu klasörün içeriğini, lisans bildirimlerini ve boş bir `.nojekyll` dosyasını `gh-pages` dalının köküne koy.

[Üçüncü taraf bildirimleri](THIRD_PARTY_NOTICES.txt) · [Lisans metinleri](LICENSES-FULL.txt)

