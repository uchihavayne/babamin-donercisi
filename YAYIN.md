# Yayın kontrol listesi — Babamın Dönercisi / My Father's Kebab Shop

Bu liste, kod tarafında yapılabilenlerle **senin yapman gerekenleri** ayırır. Kod tarafı bu tur kapatıldı (test sonuçları: [BIRLESIK.md](BIRLESIK.md) "On dördüncü tur"); aşağıdakiler hesap, imza anahtarı, gerçek cihaz ve mağaza formu işleri.

## 1. Kod tarafı (bitti, sürüm adayı)

- [x] Tam test seti, uzun oyun (soak 6 kişilik × 250 gün; mantık düzeyinde, gün içi hizmet taklit), kaos botu (geç oyun + menü maymunu; kapıda DEĞİL, elle koşulur), usta bot, bozma denemeleri: temiz. **21. tur eki:** `tests/gercek_kare.gd` motorun GERÇEK `_process` + gerçek girdi hattında kısa bir oynatma yapar (kapıda); gerçek cihazda uzun oturum hâlâ senin testin
- [x] 6 dilde yazı taşması, çeviri taraması, kayıt gidiş-dönüş, mobil dokunma yakalama
- [x] Kayıt dosyası için son sağlam yedek (`records.json.bak`); ilk açılış dili aygıt dilini izler
- [x] Ağ yok (Android'de `INTERNET` izni kapalı), reklam yok, uygulama içi satın alma yok, veri toplanmıyor → mağaza formlarında "veri toplanmıyor"
- [x] Sürüm **1.0.0** (Android sürüm kodu 10000): `project.godot` `config/version` + `export_presets.cfg` (Android kodu = ana·10000 + ara·100 + yama). Başka numara istersen ikisini birlikte değiştir; `tests/cila.gd` eşitliği kilitler.

- [x] **Bağımsız kalite kontrol (21. tur):** `qa/` (statik + kara kutu + paket içeriği + kapı) ve 3 ayrı denetçinin raporları [qa/raporlar/DUZELTME-KAYDI.md](qa/raporlar/DUZELTME-KAYDI.md); bulunanlar düzeltildi ya da gerekçeyle kayıtlı. Paketleme: [PAKETLEME.md](PAKETLEME.md) (`tools/paketle.sh`, kapıdan geçmeden paket üretmez).
- [ ] **Ses kaynağı ve yapay zekâ beyanı (SENİN KARARIN):** `assets/audio/asset_02.mp3` dosyasının üst verisinde Suno şarkı adresi ve C2PA "yapay zekâ ile üretildi" (`trainedAlgorithmicMedia`) etiketi var (statik denetim bulur; diğer iki mp3'te iz yok). Yapılacaklar: (1) Suno hesabının planı ticari kullanımı kapsıyor muydu doğrula, plan + üretim tarihi kanıtını sakla; (2) Steam mağaza formundaki yapay zekâ içerik beyanını doldur (Google Play / Apple için de politika sayfalarını kontrol et); (3) üst veriyi gizlemek için SİLME; (4) kaynakları `assets/audio/KAYNAK.txt` içine yaz (denetim bu dosyayı arar).
- [ ] **Başlık ekranı görselleri — kaynak notu (29. tur):** başlık sahnesi (`assets/remake/acilis/arka.png`), düğme kaplamaları ve AION logosu **kodla, sıfırdan çizilir** (`art/acilis_taslak/sahne_ciz.py`; hazır görsel ve yapay zekâ görseli kullanılmadı; kullanıcının örnek görselinden piksel alınmadı, örnekler yalnız `art/referans/` altında durur ve pakete girmez). Tek dış girdi: logo harf şekilleri için sistem fontu DejaVu Serif Bold, yalnızca yumuşatmasız 1 bit **şekil kalıbı** olarak okunur (çıktıda font dosyası yok). Mağaza formunda bu görsellerle ilgili yapay zekâ beyanı GEREKMEZ; yine de logoyu ileride elle çizdirmek istersen `art/acilis_taslak/arayuz_ciz.py` içindeki `logo_ciz` tek yerdir.

## 2. Gerçek cihaz testi (kod tarafı benzetimle bitti, cihazda yapılmadı)

Masaüstü benzetimi telefonu ve oyun kolunu taklit eder; **gerçek parmak, gerçek kasa, gerçek pil** ancak cihazda görülür. En az:

- [ ] 2 Android telefon (biri düşük bellekli/eski) + 1 tablet: açılış süresi, 30 FPS, parmakla düğmeler (dükkân çubuğu, "SATIN AL", "GÜN N"), titreşim, geri tuşu, uygulamayı arka plana atıp dönme, ekran kilidi, dikey/yatay çevirme
- [ ] 1 iPhone (Xcode ile): çentik / güvenli alan, ses, geri hareketi
- [ ] Windows'ta fare + klavye + oyun kolu (Steam Deck'e hazırlık): dükkânda yön tuşları artık yükseltme rozetlerine atlar
- [ ] Ses: telefonda ilk dokunuştan sonra çalıyor mu, sessiz modda davranış
- [ ] 20 dakikalık serbest oyun: takılma, çökme, "bu bölüm sıkıcı / haksız" hissi (özellikle icra: 13. gün ilk memur)

## 3. Hesaplar ve kimlik (sen)

| Platform | Gerekenler |
| --- | --- |
| Google Play | Geliştirici hesabı; **kendi benzersiz paket kimliğin** (şu an örnek `com.myfathersdoner.game`); AAB için `Project → Install Android Build Template` + `gradle_build/use_gradle_build=true` + `export_format=1`; **kendi release keystore'un** (kaybetme!); Play Console'un güncel hedef API şartı; veri güvenliği formu ("veri toplanmıyor"); içerik derecelendirme anketi (IARC); gizlilik politikası adresi |
| App Store | Apple Developer hesabı, Team ID, provisioning, macOS + Xcode (Godot iOS profili Xcode projesi üretir); gizlilik "veri toplanmıyor"; yaş sınırı anketi |
| Steam | Steamworks hesabı + uygulama ücreti, App ID, mağaza görselleri, `steamcmd` ile depo yükleme; **başarım kimlikleri `ACH_<ID>` (69 başarım, yeni: `ACH_ACELE_5`, `ACH_ACELE_30`, `ACH_OZEL_5`, `ACH_ELESTIRMEN_5`, `ACH_ITIBAR_5`; Game Center: `<paket>.ach.<id>`) Steamworks'te önceden tanımlanmalı. UYARI (21. tur denetimi): oyun şu an Steam'e başarım GÖNDERMİYOR** — `achievement_system.gd` yalnız bir web kabuğu nesnesi (`window.steamworks`) varsa çağırır; Godot masaüstü derlemesinde Steamworks bağlantısı (GodotSteam / GDExtension) YOK. Steam yayını için ayrı iş: GodotSteam kurulumu + başarım / Steam Cloud / overlay entegrasyonu + `steam_appid.txt`; kayıt yolu `Babamin_Donercisi_Birlesik/records.json` (Steam Cloud istersen bu yolu ekle) |
| itch.io / web | `exports/babamin-donercisi.html` (tek dosya) ya da `…-web.zip` (index.html kökte). **`babamin-donercisi-dev.html` yayına konmaz:** aynı oyun, ama geliştirici konsolu (T / DEV) açık; yalnız test için (`tools/web_derle.sh --tek --dev`). Aynı kural `tools/paketle.sh`'ın ürettiği **`-DEV` dosyaları** için de geçerli (web `…-web-DEV.html`, masaüstü `…-DEV.zip` / `.tar.gz` = aynı arşiv + `dev.txt`): yayına konmaz |

Dışa aktarma şablonları: Godot 4.7.2 → **Editor → Manage Export Templates**. Komut satırı: `godot --headless --path . --export-release "Windows" exports/windows/MyFathersDoner.exe` (profil adları: Windows, macOS, Linux, Android, iOS, Web). Ayrıntı: [PLATFORMLAR.md](PLATFORMLAR.md) "Dışa aktarma".

## 4. Yasal / içerik (sen)

- [ ] **Üçüncü taraf lisansları**: Godot (MIT) bildirimi oyunda ya da dağıtım paketinde bulunmalı (Godot → Project → License bilgisi / `--license`); yazı tipleri ve **`assets/audio/` ses dosyalarının (7 dosya) lisans kaynağı** bende kayıtlı değil, kendi üretiminse sorun yok, değilse lisansı doğrula
- [ ] Gizlilik politikası: [GIZLILIK.md](GIZLILIK.md) taslağı (ağ yok, veri yok); bir adreste yayımla, mağazalara o adresi gir
- [ ] Oyun adı: uygulama adı şu an `config/name` = "My Father's Kebab Shop"; Türkiye mağazasında "Babamın Dönercisi" olarak göstermek istersen mağaza girişinde yerelleştir (iOS / Play destekler)
- [ ] Marka: "Döner" / "Kebab" adı, marka tescili çakışması kontrolü

## 4b. Simge ve mağaza görselleri

- `assets/icon.png` **192×192** (piksel-art; Godot'un Android ana simgesi için yeterli).
- Mağaza simgeleri: `art/magaza/ikon_512_buyutulmus.png` (Google Play 512×512) ve `ikon_1024_buyutulmus.png` (App Store 1024×1024, alfa yok). Bunlar 192'den **Lanczos ile büyütülmüş geçici** sürümlerdir (piksel görünümü korunuyor, kenarlar biraz yumuşak). En iyisi `blender/models/ikon_hd.py` ile Blender'da 1024'te yeniden render etmek (bu ortamda Blender yok). iOS dışa aktarmasında `icons/app_store_1024x1024` seçeneğine 1024'lüğü ver.
- Ekran görüntüleri: `tools/ekran_senaryo.gd` (6 dil, `--boyut 1200x540 --touch-preview` telefon gibi; senaryo listesi dosyanın başında). Google Play: en az 2 görüntü, yatay 16:9; App Store: cihaz boyuna göre yeniden boyutlandır.
- **Windows exe simgesi / ürün adı:** Godot 4.7.2 Windows exe kaynaklarını (simge, ürün adı, dosya açıklaması, sürüm) KENDİSİ yazar; `rcedit` GEREKMEZ (Linux'ta üretilen exe'de doğrulandı: proje simgesi gömülü, `FileDescription` / `ProductName` / `FileVersion` yazılı). Alanlar `export_presets.cfg` Windows profilinde (`application/product_name`, `file_description`, `file_version`, `product_version`). **Şirket adı ve telif (`company_name`, `copyright`) bilerek boş — senin kararın** (Steam / mağaza adıyla aynı olsun). Steam için `binary_format/embed_pck` (tek dosya) tercih meselesi (şu an `.exe` + `.pck`; PCK denetimi ikisini de okur).
- Google Play "özellik grafiği" 1024×500 ve Steam kapsülleri (header 460×215, küçük 231×87, ana 616×353, dikey 374×448): tasarım işi (logo: `assets/remake/logo/`).

## 5. Mağaza metni (taslak, düzenle)

**Kısa (80 karakter):**
- TR: Babandan kalan döner dükkânı ve 5 milyon dolarlık borç. Süre dar, müşteri sabırsız.
- EN: Dad's kebab shop and a $5M debt. The clock is tight, the queue is not patient.

**Uzun (TR):**
Babandan kalan küçük döner dükkânını ve 5 milyon dolarlık borcu devraldın. Dönerini kes, dürümünü sar, patatesini kızart, müşteriyi süre bitmeden doyur. Kazandığınla dükkânı geliştir: yeni ekipman, yeni menü, daha çok müşteri. Sonra şubeler aç: İstanbul'dan Tokyo'ya, her şehrin kendi kuralı var. Ama icra memuru her hafta kapıda: kasada taksit yoksa ihtar, ikinci seferde kepenk mühürlenir.

- 25 geliştirme hattı, 72 kademe: bıçaktan ızgaraya, sostan telefon siparişine, çıraktan Dayı'ya, depoyu kendi dolduran Yardımcı El'e
- 9 şube / şehir; her birinin kuralı (kuyruk, iddia, kusursuzluk…)
- Baba'nın Defteri: kayıp tarifleri bul, kusursuz yap, prim kazan; 69 başarım
- Hızlı arcade ritmi: üst üste kusursuz servis seri yapar (alev, prim, kilometre taşları), sabırsız "acele" müşteriler (yarı süre dolmadan servis et: çift ödeme), kusursuzluk isteyen yemek eleştirmeni (iyi yorum: bonus + bahşiş artışı), **ödemeden kaçan müşteri: duvardaki sopayı kap, vur, paralar tezgâha yağsın**, her gün sonunda S-A-B-C notu ve o notlarla yükselip düşen dükkân itibarı (5 yıldız = daha çok müşteri ve bahşiş)
- Piksel sanat + HD katman, 6 dil (TR EN DE FR ES PT)
- Dokunmatik, fare, klavye ve oyun kolu; internet gerekmez, reklam yok

**Long (EN):**
You inherited Dad's little kebab shop and a $5 million debt. Carve the doner, roll the wraps, fry the fries and serve every customer before the clock runs out. Spend what you earn on new equipment, new menu items and a bigger crowd. Then open branches, from Istanbul to Tokyo, each city with its own rule. But the bailiff is at the door every week: no cash in the till means a warning, and the second time the shutter gets sealed.

- 25 upgrade lines, 72 levels: from the knife to the grill, sauces to phone orders, an apprentice to Uncle, a Helping Hand that restocks the drawer for you
- 9 branches / cities, each with its own rule (queues, high stakes, flawless service…)
- Dad's Notebook: find lost recipes, nail them, earn bonuses; 69 achievements
- Fast arcade rhythm: serve flawlessly back to back to build a streak (flame, bonus, milestones), beat impatient rush customers (serve before half their patience is gone: double pay), win over the food critic (flawless service: a good review, bonus and bigger tips) and get an S-A-B-C grade every day that raises or lowers your shop's reputation (five stars = more customers and tips)
- Pixel art with an HD layer, 6 languages (TR EN DE FR ES PT)
- Touch, mouse, keyboard and gamepad; no internet needed, no ads

**Anahtar kelimeler:** döner, kebap, restoran yönetimi, zaman yönetimi, tycoon, piksel sanat, offline.

## 6. Yayın günü sırası

1. `GODOT=… sh tests/hepsi.sh` → "HEPSI GECTI"
2. Sürüm numarasını sabitle, `git tag v1.0.0`
3. Platform başına dışa aktar → gerçek cihazda son duman testi
4. Önce **kapalı test** (Google Play dahili test / TestFlight / Steam gizli dal): 5-10 kişi, bir hafta
5. Geri bildirimle sayı ayarları (aşağıdaki tablo) → açık yayın

## 7. Yayından sonra ilk bakılacaklar (insan oyuncu ölçümü)

Bot ve tempo modeli yön gösterir, **insan oyuncu yerine geçmez**. Kapalı testte şunlara bak:

| Soru | Nerede ayarlanır |
| --- | --- |
| İlk icra (13. gün) haksız / sürprizli mi? | `icra_system.gd`: `ILK_GUN`, `GECIKME`, `MUHUR_GUN`, `TOLERANS` |
| Şubeye biriktiren oyuncu icradan kaçıyor (ihtar ucuz kredi) | [ECONOMY.md](ECONOMY.md) "13. tur" kaldıraçları |
| Müşteri sabrı / yoğunluk (bot hızında kimse kaçmıyor) | `progression_system.f_dayCfg`, `equipment_tuning.gd` |
| Yükseltme fiyatları (ilk 10 gün) | `data/upg.gd` |
| Şehir kuralları dengeli mi (İstanbul / Manila yoğun, prim yetiyor mu) | `data/sehir_kural.gd`, `city_rules.ZIYARET_PRIM` |
| Süre bitince gün anında bitiyor (son müşteri yetişmezse kesilir): ilk 12 günde botta kazanç ~%26 düştü; erken günler fazla sert mi? | `progression_system.f_dayCfg` (gün süresi `len`), `game_loop.SON_MUSTERI`, `customer_system.YER_BEKLE`; [ECONOMY.md](ECONOMY.md) "18. tur" |
| Dükkân itibarı çok mu cömert / 5. yıldız çok mu zor (11 ardışık S günü; bir kötü gün düşürür) | `itibar_system.gd`: `HEDEF`, `ADIM`, `MUSTERI`, `BAHSIS`, `YILDIZ_PAY`; [ECONOMY.md](ECONOMY.md) "17. tur" |
| Eleştirmen çok sık / çok acımasız mı (hata yapana bahşiş -%25) | `elestirmen_system.gd`: `ORAN`, `ARA`, `GUN_MAX`, `ODUL`, `YORUM`; [ECONOMY.md](ECONOMY.md) "16. tur" |
| Kaçak müşteri çok sık / çok hızlı mı, sopa fazla mı kârlı (kaçırınca satış + seri gider) | `firari_system.gd`: `ORAN`, `GUN_MAX`, `ARA`, `HIZ`, `ILK_HIZ`, `YAKALA_PRIM`; [ECONOMY.md](ECONOMY.md) "28. tur" |
| Acele müşteri çok sık / çok zor / çok cömert mi | `acele_system.gd`: `ORAN`, `ARA`, `GUN_MAX`, `SABIR`, `ODUL`, `ODUL_HIZLI`; [ECONOMY.md](ECONOMY.md) "15. tur" |
| Seri primi çok mu cömert / seri göstergesi telefonda okunuyor mu | `seri_system.gd`: `TAVAN`, `ADIM`, `ESIK`; [ECONOMY.md](ECONOMY.md) "15. tur" |
