# Paketleme planı (PC + mobil) — Babamın Dönercisi / My Father's Kebab Shop

Bu belge **yavaş yavaş** yayına geçmek içindir: hangi paket hangi komutla çıkar, bu ortamda neyin gerçekten denendiği, neyin hesap / imza / cihaz gerektirdiği ve her aşamanın geçiş ölçütü.
Mağaza formları, hesaplar ve metinler için [YAYIN.md](YAYIN.md); ayarlar için [PLATFORMLAR.md](PLATFORMLAR.md); gizlilik taslağı [GIZLILIK.md](GIZLILIK.md); kalite kontrol [qa/README.md](qa/README.md).
**Hiçbir adım yayınlamaz, imzalamaz ya da mağazaya yüklemez** — onlar sende.

## 0. Durum özeti (dürüst tablo)

| Hedef | Durum | Nasıl doğrulandı |
| --- | --- | --- |
| Web (itch.io / kendi sitende) | **Üretildi + tarayıcıda denendi** | Gerçek Chromium'da kara kutu denetimi: açılış, 6 dil, dokunma, 11 pencere boyutu, kayıt bozma, bellek eğimi (`qa/web/kara_kutu.js`) |
| Linux x86_64 | **Üretildi + çalıştırıldı** | Paketten çıkarıldı, sanal ekranda (yazılımsal GL) açıldı, 300 kare ölçümü (`-- --olcum 300`, ≈ 8,6 ms / kare), çıkış 0 |
| Windows x86_64 | **Üretildi, Windows'ta çalıştırılmadı** | PE32+ x86_64 yürütülebilir dosya; exe içinde ürün adı, dosya açıklaması ve sürüm (1.0.0.0) okundu; PCK Linux motorunda yüklendi, oyun mantığı 120 kare hatasız çalıştı |
| macOS (universal: Intel + Apple Silicon) | **Üretildi, Mac'te çalıştırılmadı**, imzasız | `.app` yapısı, Info.plist (paket kimliği, sürüm, oyun kategorisi, en düşük macOS: Intel 11 / Apple Silicon 13), universal ikili (x86_64 + arm64); PCK 120 kare hatasız |
| Android APK / AAB | **Ön ayarlar hazır, üretilemedi** | Bu ortamda Android SDK yok (indirme sunucusuna ağ erişimi yok); yapılandırma statik denetimden geçti (INTERNET izni kapalı, arm64 açık, AAB ön ayarı var) |
| iOS | **Ön ayar hazır, üretilemedi** | Yalnız macOS + Xcode'da üretilir |
| Steam | **PC paketleri hazır**; Steamworks tarafı (App ID, başarımlar, depo yükleme) sende | — |

Bu tablo, kalite kapısından geçen **son paketler** (`exports/paketler/1.0.0/`, commit `13c953c` — 23. tur; SHA-256 ve PCK içerik denetimi tamam) üzerinde yeniden doğrulandı (Linux: paketten çıkarılıp sanal ekranda 300 kare, çıkış 0, betik hatası 0; kare süresi 23. turda ölçülmedi, 22. turda ≈ 8,0 ms / kare; Windows ve macOS paketleri 23. turda çalıştırılmadı, yalnız PCK içerik denetimi TEMİZ, 22. turda PCK'ler Linux motorunda 120 kare temiz yüklenmişti; web: gerçek Chromium'da serbest mod kilidi sınandı); paketler sürümlenmez, `tools/paketle.sh` ile yeniden üretilir. Her paketin yanındaki **`-DEV` kopyaları yalnız test içindir** (aşağıda "Test için `-DEV` dosyaları").

Paketlerin hepsi **imzasızdır** (release derlemesi, ama mağaza imzası yok); gerçek cihazda deneme olmadan "yayına hazır" denmez ([YAYIN.md](YAYIN.md) bölüm 2).

## 1. Tek komut

```sh
# bir kerelik: dışa aktarma şablonları (yalnız istenen platformlar; editörün 1,3 GB'lık paketine gerek yok)
python3 tools/web_sablon_indir.py --platform web,linux,windows,macos      # ~320 MB; android / ios için de eklenir
# paketleme (varsayılan platformlar: web,linux,windows,macos; kapı: hızlı)
GODOT=/godot/yolu sh tools/paketle.sh
# yayın adayı eşiği (tüm birim + GPU testleri dahil, YÜKSEK = 0 ister; uzun sürer)
GODOT=/godot/yolu sh tools/paketle.sh --kapi tam
```

`tools/paketle.sh` sırayla: (1) commitlenmemiş değişiklik varsa durur (paket hangi koddan çıktı belli olsun; `--kirli-izin` ile aşılır),
(2) web derlemesini üretir, (3) **kalite kapısını** koşar (statik + kara kutu; `--kapi tam` ile + tüm testler) — kapı kalırsa paket üretmez,
(4) her platformu dışa aktarır, (5) **PCK içeriğini** Godot'tan bağımsız bir ayrıştırıcıyla denetler (pakette `tests/`, `tools/`, `qa/`, `art/`, `source/`, belge, anahtar dosyası var mı),
(6) Godot MIT lisans bildirimini (`THIRD_PARTY_NOTICES.txt` + motorun kendi metninden üretilen `LICENSES-FULL.txt`) her pakete koyar,
(7) `SHA256SUMS.txt` ve `PAKET-RAPORU.md` yazar (rapor: sürüm, commit, **çalışma ağacı durumu**, kalite kapısı özeti `KALITE-OZETI.md`, her platformun paket-içeriği denetimi sonucu). Çıktı: `exports/paketler/<sürüm>/` (Git'e girmez).
Paket biçimleri: **web** `.html` + `.zip` (bildirimler zip'in içinde); **Linux** `.tar.gz`; **Windows** `.zip` (exe + pck + bildirimler); **macOS** Godot'un ürettiği `.app` zip'i **olduğu gibi** (bildirimler aynı zip'in köküne eklenir, iç içe zip yok); **Android** `.apk` / `.aab` arşive sarılmadan; **iOS** Xcode projesi zip'i. PCK `embed_pck=true` ise (tek dosya exe) `pck_denetle.py` gömülü PCK'yi de okur.

## 2. Aşama planı

Her aşama bir öncekinin çıkış ölçütü sağlanınca başlar. Geri alma her zaman mümkündür: hiçbir aşama kalıcı bir şey yayımlamaz ta ki mağaza adımına gelene kadar.

### Aşama 1 — Web (itch.io): en hızlı canlı deneme
- Ne: `exports/babamin-donercisi.html` (tek dosya) ya da `…-web.zip` (index.html kökte). **`…-dev.html` yayına konmaz** (geliştirici paneli açık).
- itch.io: "HTML5" proje türü, ZIP yükle, "play in browser" + boyut 960×540 (veya "fullscreen" düğmesi aç). Mobil tarayıcı için "Mobile friendly" kutusu.
- Not: tarayıcı sürümünde `?dev=1` geliştirici panelini açar (tasarım gereği; sızıntı değil ama oyuncu ekonomi hilesi yapabilir). Yayın sürümünde istemezsen `scripts/web_ortam.gd` içindeki `dev_istek()` dalını kaldırıp yeniden derle (karar sende).
- Çıkış ölçütü: kalite kapısı GEÇTİ; 2–3 kişi gerçek telefonda + masaüstünde açtı, ses ilk dokunuştan sonra çalıyor.
- **Test için `-DEV` dosyaları (22. tur):** `tools/paketle.sh` her web paketinin yanına `MyFathersDoner-<sürüm>-web-DEV.html` (aynı derleme + sayfa başına `window.DONER_DEV = true`: **T tuşu / DEV düğmesi** geliştirici panelini açar) ve her masaüstü arşivinin yanına `-DEV` kopyası (aynı arşiv + `dev.txt`) üretir. Masaüstünde panel `dev.txt` dosyası çalıştırılabilir dosyanın yanında (macOS'ta `.app`'in yanında) bulunca açılır; komut satırı gerekmez. **`-DEV` dosyaları yalnız test içindir, yayınlama**; yayın paketlerinde `dev.txt` yoktur (`PAKET-RAPORU.md` bunu da yazar). Sebep: yayın paketlerinde geliştirici paneli bilerek kapalıdır, bu yüzden "T tuşu çalışmıyor" aslında doğru çalışan bir yayın derlemesidir (editörden / debug derlemede açık).

### Aşama 2 — PC iç deneme (Windows, Linux, macOS)
- Ne: `MyFathersDoner-<sürüm>-windows.zip`, `-linux.tar.gz`, `-macos.zip`.
- Windows: zip'i aç, `MyFathersDoner.exe` + `MyFathersDoner.pck` aynı klasörde kalmalı. İmzasız exe için SmartScreen "Bilinmeyen yayıncı" uyarısı verir (Authenticode imzası ücretli, sende; Steam dağıtımı için şart değil).
- macOS: imzasız / noter onaysız uygulama Gatekeeper uyarısı verir ("sağ tık → Aç" ile deneme yapılır). Mağaza dışı dağıtım için Apple Developer ID imzası + notarization gerekir (sende, bkz. bölüm 6).
- Linux: `tar -xzf …; ./MyFathersDoner.x86_64` (çalıştırma izni arşivde korunur). Steam Deck: Linux sürümü ya da Windows sürümü + Proton.
- Çıkış ölçütü: üç işletim sisteminde 20 dakikalık serbest oyun (takılma, çökme, ses, kayıt), `~/.local/share/Babamin_Donercisi_Birlesik/records.json` (Linux) / `%APPDATA%\Babamin_Donercisi_Birlesik\` (Windows) yazılıyor.

### Aşama 3 — Android
Bu makinede yapılamaz; **kendi bilgisayarında** ya da CI'da:
1. JDK 17 + Android SDK (komut satırı araçları, platform-tools, build-tools, platform, NDK, CMake). **Gerekli sürümler Godot 4.7 belgesindeki "Exporting for Android" sayfasında yazandır** (sürümleri oradan al; bu belgede sabitlemiyorum).
2. Godot editörü → Editor Settings → Export → Android: `Android Sdk Path`, `Java Sdk Path`, debug keystore.
3. Şablonlar: `python3 tools/web_sablon_indir.py --platform android` (APK / gradle şablonu).
4. **Deneme APK'sı:** `GODOT=… sh tools/paketle.sh --platform android` (SDK yolu `ANDROID_HOME` / `ANDROID_SDK_ROOT` ortam değişkeninden **ya da** Godot'un editör ayarından (`export/android/android_sdk_path`) okunur) → cihaza `adb install`. APK / AAB düzeni (`assets/` altında tek tek dosyalar) bu ortamda gerçek derlemeyle doğrulanamadı: `qa/paket/pck_denetle.py` iki düzeni de dener ve tanımazsa açıkça söyler; ilk gerçek APK'da `python3 qa/paket/pck_denetle.py MyFathersDoner.apk` çıktısına bak.
5. **Google Play için AAB:** Project → *Install Android Build Template* (gradle projesi `android/build` oluşur), `export_presets.cfg` içindeki **"Android AAB"** ön ayarı (`gradle_build/use_gradle_build=true`, `export_format=1`) → `GODOT=… sh tools/paketle.sh --platform aab`.
6. **Kendi paket kimliğin:** şu an yer tutucu `com.myfathersdoner.game` (Android APK, Android AAB, iOS, macOS ön ayarlarında dördünde de). Mağazada benzersiz olmalı ve yayından sonra değiştirilemez: **yayından önce seç, dört yerde birlikte değiştir.**
7. **Kendi release keystore'un** (kaybedilirse güncelleme yayınlayamazsın; Play App Signing önerilir). Anahtarı depoya koyma (`.gitignore` `*.keystore`, `*.jks` dışlar); ön ayarda yol / parola yerine ortam değişkeni kullan.
8. Hedef API ve diğer Play şartları Google'ın güncel sayfasına bağlıdır (sende). Oyun `INTERNET` izni **istemez** (statik denetim bunu ENGEL olarak korur); yalnız titreşim izni var.
- Çıkış ölçütü: en az 2 gerçek telefonda (biri düşük bellekli) açılış, 30 FPS, parmakla tüm düğmeler, geri tuşu, arka plana atıp dönme, ses; Play Console *iç test* kanalına yüklenip kurulum.

### Aşama 4 — iOS (TestFlight)
- Yalnız macOS + Xcode'da. Apple Developer hesabı (Team ID, provisioning). `export_presets.cfg` → iOS: `application/export_project_only=true` Xcode projesi üretir; imzayı Xcode'da yap.
- Simge: `art/magaza/ikon_1024_buyutulmus.png` geçici büyütmedir ([YAYIN.md](YAYIN.md) 4b). Gizlilik: "veri toplanmıyor"; yaş derecelendirmesi anketi.
- Çıkış ölçütü: gerçek iPhone'da çentik / güvenli alan, ses, geri hareketi; TestFlight iç test.

### Aşama 5 — Steam
- Steamworks hesabı + uygulama ücreti, App ID, mağaza görselleri, depolar: Windows + Linux (+ macOS) paketleri ayrı depo olarak `steamcmd` ile yüklenir. Paket klasörünün içeriği (`MyFathersDoner/` altındaki dosyalar) depo köküne konur.
- 69 başarım kimliği (`ACH_<ID>`) Steamworks'te önceden tanımlanmalı ([YAYIN.md](YAYIN.md) bölüm 3). Steam Cloud için kayıt yolu: `Babamin_Donercisi_Birlesik/records.json`.
- Çıkış ölçütü: Steam "Review" onayı; Windows + Linux'ta temiz kurulum denemesi; Steam Deck denemesi.

## 3. Sürüm numarası

`project.godot` → `config/version` (şu an **1.0.0**) ve `export_presets.cfg` içindeki dört yer (Android APK / AAB `version/name` + `version/code`, iOS / macOS `short_version` + `version`) **birlikte** değişir; `tests/cila.gd` eşitliği kilitler, statik denetim de sürüm uyumsuzluğunu yakalar. Android sürüm kodu = ana·10000 + ara·100 + yama. Yayından sonra: `git tag v1.0.0`.

## 4. Bu pakette bilinen sınırlar / yapılabilecek iyileştirmeler

- Boyut: Windows `.exe` ≈ 104 MB (Godot'un tam şablonu; oyun kodu 5 MB'lık `.pck`'de). Zip'te 41 MB. Özel bir "yalnız 2D" Godot derlemesiyle bu ~30 MB'a inebilir (Godot'u kaynaktan derlemek gerekir; yayın sonrası iş).
- Windows `.exe` simgesi / ürün adı alanları boş: `rcedit` ayarı ([YAYIN.md](YAYIN.md) 4b). Şu an exe Godot simgesiyle çıkar.
- macOS `Info.plist` telif satırı (`NSHumanReadableCopyright`) boş; yayıncı adı kararından sonra `application/copyright` doldurulur.
- Çıkışta Godot'un "ObjectDB instances were leaked" uyarısı görülür (kapanışta; oyunu etkilemez, ama konsolu kirletir) — denetçi raporlarına bak.

## 5. Yayından önce SENİN yapacakların (kapı bunları kapatmaz, ama liste burada)

1. Benzersiz **paket kimliği** (bölüm 2 / Aşama 3 madde 6).
2. Android **release keystore**; Apple Developer hesabı (Team ID, provisioning); macOS için Developer ID + notarization.
3. `assets/audio/` (7–8 dosya) **kaynağı ve lisansı**: kendi üretimin mi? Değilse lisansı doğrula; sonra `assets/audio/KAYNAK.txt` yaz (statik denetim bu kaydı arar).
4. **Gizlilik politikası** adresi ([GIZLILIK.md](GIZLILIK.md) taslağı; e-posta ve adın eksik), yaş derecelendirme anketleri (IARC / Apple), mağaza metinleri ve görselleri.
5. Gerçek cihaz denemeleri ([YAYIN.md](YAYIN.md) bölüm 2).
6. Marka / ad çakışması kontrolü ("Döner", "Kebab", oyun adı).

## 6. Sorun giderme

- `HATA: ... sablon kurulu mu?` → `python3 tools/web_sablon_indir.py --platform <ad>`; sürüm uyuşmazlığı: şablon sürümü motor sürümüyle (4.7.2) aynı olmalı.
- macOS dışa aktarma Linux'ta imza adımında düşerse ön ayarda `codesign/codesign=0` ile dene (paketi imzasız üretir; imza Mac'te yapılır).
- Kapı kalırsa: `qa/raporlar/son/OZET.md` hangi bulgunun neden kapattığını yazar; düzeltmeden kapıyı gevşetme ([qa/OLCUTLER.md](qa/OLCUTLER.md) kural 5).
