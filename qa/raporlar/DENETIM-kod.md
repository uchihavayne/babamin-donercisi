# DENETİM — Rol C (kod, derleme, platform, paketleme; denetim araçlarının denetimi)

- Denetçi: bağımsız denetçi "C" (geliştirme oturumunun geçmişini görmeden çalıştı).
- Tarih: 2026-12-03. Depo: `/home/user/babamin-donercisi`, dal `claude/magical-gauss-iklw5k`. İş **22e4f57**'de başladı. Denetim sürerken HEAD **4e2caf9**'a ilerledi (yalnız `PAKETLEME.md`, `qa/README.md`, `qa/kabul_edilen.json` eklendi). Oyun kodu iki commit arasında değişmedi.
- Motor: Godot 4.7.2-stable (linux x86_64), headless.
- Bütün deneyler kopya üzerinde yapıldı: `…/scratchpad/denetci_c/kopya` (depo kopyası), `bozuk_statik/`, `pck_bozuk/` (hata enjekte edilmiş kopyalar). Depodaki hiçbir kaynak dosya değişmedi (`git status --porcelain` boş). Yalnız bu rapor yazıldı.
- Kısaltma: `$C` = `/tmp/claude-0/-home-user-babamin-donercisi/8d417d5f-32b6-5e5f-97bd-3e40527decb1/scratchpad/denetci_c`. `$G` = `$C/../godot/Godot_v4.7.2-stable_linux.x86_64`.

## Özet

| Ciddiyet | Ürün / yapılandırma bulguları | Denetim aracı bulguları | Toplam |
| --- | --- | --- | --- |
| ENGEL | 0 | 0 | 0 |
| YÜKSEK | 1 (C-01) | 1 (C-11) | 2 |
| ORTA | 6 (C-02 … C-07) | 6 (C-12 … C-17) | 12 |
| DÜŞÜK | 3 (C-08 … C-10) | 3 (C-18 … C-20) | 6 |

Doğrulanan, sorun çıkmayan noktalar (kanıtı aşağıda, "Neye baktım" bölümünde):

- `--headless --import` temiz.
- 146 betik `--check-only` ile hatasız.
- Paketlerin SHA-256 sağlamaları tutuyor.
- PCK içinde test / araç / kaynak dosyası yok.
- macOS Info.plist sürümleri tutarlı.
- Kendi kaos denememde (20 000 kare, gerçek kabuk) ve kendi soak denememde (gerçek kare döngüsü) betik hatası, NaN ya da bellek büyümesi görülmedi.
- Seçilen 10 testin 9'u, kaynakta yapılan bozmayı yakaladı.

---

## Bulgular (önem sırasıyla)

### C-01 — YÜKSEK — C11 — Android'de sistem "geri" tuşu oyunu kapatıyor; belge tersini söylüyor

**Ne görüldü:** `project.godot` içinde `application/config/quit_on_go_back` ayarı yok. Varsayılan değer `true`. Kodun hiçbir yerinde `quit_on_go_back = false` yapılmıyor (`grep -rn quit_on_go_back scripts` boş döner). Kabuk, `NOTIFICATION_WM_GO_BACK_REQUEST` bildirimini yakalıyor (`scripts/platform_shell.gd:272-277` açık pencereyi kapatıyor, `scripts/platform_game.gd:777-778`). Ama bildirim işlenirken motor ayrıca `SceneTree._quit = true` yapar. Sonuç: oyuncu bir paneli kapatmak için "geri"ye bastığında uygulama da kapanır.

Belge ise şunu söylüyor: `PLATFORMLAR.md:50` "Android sistem geri tuşu önce açık dış pencereyi kapatır". Bu davranış testlerle de görülemez: `platform_game._notification` test kipinde hemen döner (`scripts/platform_game.gd:773`, `if … test_mode: return`).

**Yeniden üretim:** Kopyada şu betiği koştur:

```gdscript
extends SceneTree
func _init():
    print(ProjectSettings.get_setting("application/config/quit_on_go_back"), quit_on_go_back)
    quit()
```

**Çıktı (kanıt):** `quit_on_go_back=true tree=true auto_accept_quit=true`

**Beklenen:**
- `application/config/quit_on_go_back=false`.
- "Geri" tuşu önce açık paneli ya da molayı kapatsın; çıkış yalnız başlık ekranında ve onayla olsun.
- Gün içi kayıt en çok 12 sn geriden geldiğinden, kazara çıkışta ilerleme de kaybolur.

**Kuşku notu:** Bu makinede Android SDK yok, gerçek cihazda denenmedi. Hüküm motor ayarına ve Godot'un belgelenmiş davranışına dayanıyor. YAYIN.md §2'deki cihaz listesinde "geri tuşu" maddesi var: ilk denenecek şey bu olmalı.

### C-02 — ORTA — C12 — 1.0.0 paketleri kalite kapısı atlanarak üretildi ve PCK içerik denetimi koşmadı

**Ne görüldü:** `exports/paketler/1.0.0/PAKET-RAPORU.md` şunu yazıyor:
- "Kalite kapısı: atla"
- "Commit: 5e41eb6"

Paketleyici `tools/paketle.sh` ise 22e4f57'de geldi. Yani paket, commitlenmemiş bir betikle ya da betiğin eski bir sürümüyle üretilmiş. Betik, paket klasörünü baştan silip (`tools/paketle.sh:61`) her platform için `<etiket>-pck.txt` yazar (`:80`). Klasörde hiçbir `*-pck.txt` yok: PCK denetimi bu paketler için hiç koşmamış.

OLCUTLER kapı kuralı 3 ("otomatik denetimlerin tamamı GEÇTİ") bu paketler için sağlanmadı. Paketler ise 1.0.0 adıyla ve SHA256SUMS ile hazır duruyor.

**Yeniden üretim:**
```sh
cat exports/paketler/1.0.0/PAKET-RAPORU.md
ls exports/paketler/1.0.0
```

**Hafifletici:** PCK denetimini kendim koştum: `python3 qa/paket/pck_denetle.py exports/{linux,windows}/MyFathersDoner.pck exports/macos/MyFathersDoner.zip exports/web/index.pck` → dördü de "TEMİZ" (559 dosya, 4,97 MB). `sha256sum -c SHA256SUMS.txt` → hepsi OK. İçerik sorunu görmedim, sorun süreçte.

**Beklenen:** Paketler `--kapi tam` (ya da en az `hizli`) ile temiz bir commit'ten yeniden üretilmeli. Yoksa klasör "deneme" diye adlandırılmalı.

### C-03 — ORTA — C12 — Geliştirici (hile) paneli yayın derlemesinde açılabiliyor; açılınca tarayıcıda kalıcı

**Ne görüldü:** `scripts/core/game_setup.gd:13`:

```gdscript
__DEV_BUILD = (OS.is_debug_build() or WebOrtam.dev_istek()) and not "--test" in args
```

`scripts/web_ortam.gd:23-26` iki yol açıyor:
- **Web:** `?dev=1` yeterli. Bu bayrak `localStorage['doner_dev']` içine yazılır ve sonraki açılışlarda parametre olmadan da etkin kalır.
- **Masaüstü yayın:** `-- --dev` komut satırı argümanı yeterli (Steam'de "başlatma seçenekleri").

Panel şunları yapıyor ve hepsi kayda yazılıyor (`save_system.f_saveAll`):
- +5 000 000 para (`scripts/rendering/ui/debug_draw.gd:133`)
- borcu sıfırlama ve `debtCleared` (`:169-170`)
- gün atlama ve stok doldurma

Başarımlar da bu yolla açılır.

**Yeniden üretim:** `exports/babamin-donercisi.html?dev=1` açılır. Ekranda "DEV" düğmesi ve T tuşu çalışır. Sayfa parametresiz yeniden açılınca da açık kalır (kod yolu: web_ortam.gd:25).

**Etki:** Tek oyunculu ve çevrimdışı bir oyun, bu yüzden veri / ekonomi sızıntısı yok. Ama yayında hile paneli bulunuyor. Steam başarımları ileride bağlanırsa (bkz. C-04) hileyle açılabilir. Bu davranışı hiçbir test yakalayamaz: `--test` kipinde bayrak her zaman kapalı.

**Beklenen:** Yayın şablonunda panel kodu derleme özelliğiyle (`OS.has_feature("dev")` / custom feature) tamamen kapalı olsun, ya da bilinçli kabul belgelensin.

### C-04 — ORTA — C12 — Steam / Game Center başarım entegrasyonu yok; YAYIN.md Steamworks'e 69 başarım tanımlatıyor

**Ne görüldü:** `scripts/systems/achievement_system.gd:121-129` başarımı şu nesnelere bildirmeye çalışıyor:
- `game.j_window.steamworks.activateAchievement`
- `__ACH.unlock`
- `ReactNativeWebView.postMessage`
- `parent.postMessage`

Ama `game.j_window` bir GDScript sözlüğüdür: `{"__DEV_BUILD":…, "__ERRS": []}` (`scripts/core/game_setup.gd:13`). Bu dallar hiçbir platformda çalışmaz (HTML sürümünden kalma ölü kod). Projede GodotSteam / GDExtension da yok: `variant/extensions_support=false`, `addons/` yok.

YAYIN.md:29 ise şunu söylüyor: "başarım kimlikleri `ACH_<ID>` (69 başarım…) Steamworks'te önceden tanımlanmalı; Game Center: `<paket>.ach.<id>`". Bu talimata uyulursa mağaza sayfası 69 Steam başarımı gösterir ve hiçbiri açılmaz (oyuncuyu yanıltır).

**Yeniden üretim:**
- `grep -rn "steamworks" scripts`
- `grep -n "j_window = " scripts/core/game_setup.gd`

**Beklenen:** Ya entegrasyon eklensin (GodotSteam vb.), ya da YAYIN.md'den Steam / Game Center başarım tanımı talimatı çıkarılsın.

### C-05 — ORTA — C9 — Kayıt yükleyici alan türlerini doğrulamıyor; tür bozuk ama geçerli JSON kayıt, her karede betik hatası üretiyor

**Ne görüldü:** `scripts/systems/save_system.gd:46-75` değerleri yalnız "doğruluk" (`J.truth`) ile alıyor. Tür ve aralık denetimi yok. Bu dosyada yalnız icra / tarif / hikâye modülleri kendi alanlarını sağlam doğruluyor (`icra_system.f_yukle`).

**Deney:** `$C/kopya/denetci_c_tmp/kayit_tur.gd`. Kayıt `j_localStorage` üzerinden yazıldı, Devam Et + gün başı + 600 kare oynandı:

| Varyant | Sonuç |
| --- | --- |
| taban | 0 hata |
| `money:"5000"` | 1200 `SCRIPT ERROR` (her karede: `hud_draw.gd:145`, `js_compat.gd:209` "Invalid operands 'String' and 'float'") |
| `day:"20"` | 1298 hata (`math_utils.gd:214` `ceil()`, `js_compat.gd:215`) |
| `debt:"x"` | 723 hata |
| `up:{"knife":"9"}` (yükseltme düzeyi metin) | 3154 hata |
| `day:-3`, `day:1e12` | Hatasız kabul edildi; gün sayacı −3 / 10¹² olarak oyuna girdi |
| `up:[1,2]`, `up:{"knife":99}`, `stats:5`, `custom:"x"`, `branch:99`, `city:99`, `bs:[1]` | Görünür hata yok |

**Yeniden üretim:**
```sh
cd $C/kopya
$G --headless --path . --script denetci_c_tmp/kayit_tur.gd -- --test --v para_metin
```
Loglar: `$C/kayit_tur_*.log`.

**Etki:** Bozulma ancak kayıt elle ya da bir araçla düzenlenince oluşur (JSON kesilmesi `.bak` ile kurtarılıyor, o yol sağlam). Ama bozuk tür bir kez girince oyun her karede hata verir ve kayıt aynı türle yeniden yazılır, yani kendiliğinden düzelmez.

**Beklenen:** Sayısal alanlar `float(...)` + `is_finite` + sınır ile alınsın (icra_system.f_yukle'deki gibi). Gün ≥ 1 olsun.

### C-06 — ORTA — C11 — Eski kayıt taşıma yolu Linux'ta büyük-küçük harf yüzünden çalışmıyor

**Ne görüldü:** `scripts/save_store.gd:34` şu yoldan okuyor:

```gdscript
OS.get_data_dir().path_join("Godot/app_userdata/My Father's Kebab Shop")
```

Godot'un Linux'taki kullanıcı klasörü küçük harfle `~/.local/share/godot/app_userdata/…`. Bu makinede de `~/.local/share/godot/` var, "Godot" yok. Windows / macOS'ta "Godot" doğru, Linux'ta (Steam Deck dahil) eski sürümün kaydı hiç bulunmaz ve oyuncu sessizce sıfırdan başlar.

**Yeniden üretim:** `XDG_DATA_HOME=$C/xdg_tasima` ile `godot/app_userdata/My Father's Kebab Shop/records.json` oluşturulup `$C/kopya/denetci_c_tmp/tasima.gd` koşturuldu → `tasindi=false`. Aynı dosya `Godot/…` altına kopyalanınca → `tasindi=true`.

**Beklenen:** Hem "Godot" hem "godot" denensin. Daha iyisi `OS.get_user_data_dir()` mantığıyla eski proje adının yolu hesaplansın.

**Not:** Eski sürüm Linux'ta hiç dağıtılmadıysa etkisi yoktur. Bunu doğrulayamadım.

### C-07 — ORTA — C12 — Android / iOS ön ayarlarında mağaza için eksik ya da doğrulanamayan alanlar (kuşku)

**Ne görüldü** (`export_presets.cfg`):
- **Hedef API:** `[preset.7]` "Android AAB" içinde `gradle_build/min_sdk=""` ve `target_sdk=""`. Motor varsayılanına bırakılmış. Google Play hedef API şartı her yıl yükseliyor. Godot 4.7.2'nin varsayılan hedef API değerini bu makinede doğrulayamadım (Android şablonu / SDK yok), ama hiçbir denetim de bunu sınamıyor.
- **Simgeler:** Android'de `launcher_icons/*` (uyarlanabilir ön / arka plan dahil) yok. iOS'ta `icons/*` yok. Proje simgesi 192×192 (`assets/icon.png`). Motor bunu büyütürse simge bulanık olur. YAYIN.md:44 1024'lük simgeyi elle vermeyi söylüyor, ama ön ayarda yok.
- **Diğer:** `application/targeted_device_family=2` (iPhone + iPad): App Store iPad ekran görüntüsü ister.

**Beklenen:**
- `target_sdk` Play'in güncel şartına sabitlensin ve statik denetime eklensin.
- Simge alanları doldurulsun.

**Kuşku notu:** Derleme yapılamadığından mağaza reddi kanıtlanamadı.

### C-08 — DÜŞÜK — C1 — Çıkışta "2 ObjectDB instances were leaked / 1 resources still in use"

**Ne görüldü:** `--verbose` ile ayrıntı alındı:
- `Leaked instance: AudioStreamMP3 …`
- `AudioStreamPlaybackMP3 …`
- `Resource still in use: res://assets/audio/asset_02.mp3`

Bu, sokak ambiyansı döngüsü (`street`). Oyun kapanırken `audio_loops` oynatıcısı hâlâ çalıyor ve oynatma nesnesi AudioServer'da asılı kalıyor (`scripts/native_platform.gd:272-285`). Yalnız çıkış anında oluşuyor. Oturum içinde birikme yok (bkz. soak sonucu).

**Yeniden üretim:**
```sh
cd $C/kopya
$G --headless --verbose --path . --quit-after 600
```

**Beklenen:** `NOTIFICATION_WM_CLOSE_REQUEST` / `_exit_tree` içinde döngüler durdurulsun (`stop()` + `stream = null`).

### C-09 — DÜŞÜK — C12 — Belgelerdeki eski / yanlış cümleler (gerçek yapılandırma ve paketle çelişiyor)

- **YAYIN.md:46:** "exe Godot simgesiyle çıkar, rcedit gerekir". Yanlış. `exports/windows/MyFathersDoner.exe` `.rsrc` bölümündeki 256 px simge oyunun simgesi (çıkarılan görüntü: `$C/paket_ac/win/ikon_1.png`). FileVersion / ProductVersion = 1.0.0.0 yazılmış. Asıl eksik başka: ProductName, CompanyName, FileDescription, LegalCopyright boş (PE StringFileInfo incelemesi). Windows "Ayrıntılar" sekmesi ve görev yöneticisi açıklaması boş görünür.
- **PLATFORMLAR.md:96:** "Godot 4.7.1 … bu pakette EXE/APK/IPA … yoktur". Artık 4.7.2 ve EXE / macOS / Linux paketi var. `:100` hâlâ "Godot 4.7.1" diyor.
- **GIZLILIK.md:** Diske yazılanlar "`records.json`, `device_settings.cfg`" diye sayılıyor. Gerçekte bunlar da yazılıyor:
  - `records.json.bak`
  - `records.json.tmp`
  - `logs/godot*.log` (motorun dosya günlüğü; masaüstünde varsayılan açık)
  - `shader_cache/`
  - web'de `localStorage['doner_dev']` ve `sessionStorage['yatay-kapatildi']`

  Kişisel veri değiller, ama beyan eksik.
- **YAYIN.md:7:** "uzun oyun (soak 6 kişilik × 250 gün)… kaos botu… temiz". Soak gerçek kare döngüsünü koşmuyor (bkz. C-16). Kaos testi kapı listesinde yok (bkz. C-16).

### C-10 — DÜŞÜK — C12 — Paketleme ayrıntıları

- **macOS:** Paket iç içe zip (`MyFathersDoner-1.0.0-macos.zip` → `MyFathersDoner/MyFathersDoner.zip` → `.app`). Oyuncu iki kez açmak zorunda. İmza ad-hoc (`_CodeSignature` var), noter onayı yok. Statik araç bunu "kullanıcı işi" diye zaten listeliyor.
- **Web:** Web ZIP'inde `LICENSES-FULL.txt` / `THIRD_PARTY_NOTICES.txt` yok. Godot MIT metni `index.js` başlığında duruyor (tek dosyalık HTML'de 2 kez geçiyor). FreeType vb. üçüncü taraf bildirimleri ise web dağıtımında yok. ZIP'te geliştirici betiği `web_sunucu.py` da var.
- **Şablonlar:** `tools/web_sablon_indir.py` oyuncuya giden şablonları indiriyor (Windows / macOS / Linux exe dahil). Yalnız HTTPS + zip CRC'ye güveniyor, Godot'un yayımladığı SHA512-SUMS ile doğrulamıyor.

---

## Denetim araçlarının zayıf yönleri (kanıtlı)

### C-11 — YÜKSEK (araç) — `qa/ozet_yaz.py`: tek boşluklu bir "kabul" kaydı bütün YÜKSEK bulguları susturup yayın adayını GEÇİRİYOR

**Ne görüldü:** Eşleşme alt dize ile yapılıyor (`qa/ozet_yaz.py:63`: `x["eslesme"] in b["baslik"]`). Tek doğrulama "eslesme boş değil + gerekçe ≥ 25 karakter" (`:45`). `"eslesme": " "` her başlıkla eşleşir.

**Yeniden üretim:** Enjekte edilmiş kopyada (`$C/bozuk_statik`; statik 2 YÜKSEK buldu) şunu yap:

```sh
echo '[{"eslesme": " ", "gerekce": "bilinen sorun, sonraki surumde duzeltilecek planli"}]' > qa/kabul_edilen.json
python3 qa/ozet_yaz.py $C/ozet_den2 --yayin
```

**Çıktı:** `rc=0`, "Yayın adayı … **GEÇTİ**". İki YÜKSEK de "Gerekçeyle kabul edilen bulgular" altına düştü (`$C/ozet_den2/OZET.md`).

Ayrıca `testler.json` olduğu gibi kabul ediliyor: `{"durum":"GECTI"}` yazan herhangi bir dosya "birim testleri geçti" sayılıyor.

**Beklenen:**
- Kabul kaydı bulgu **kimliği / tam başlık** ile eşleşsin.
- Bir kayıt en çok bir bulguyu kapatsın.
- Kabul edilen YÜKSEK sayısı raporda ayrıca kapıya yazılsın.

### C-12 — ORTA (araç) — Kapı eşiği ölçütle uyuşmuyor: "iç deneme" 3 YÜKSEK'e kadar gerekçesiz GEÇİYOR

**Ne görüldü:** OLCUTLER kural 2: "Geçici olarak ≤ 3 YÜKSEK, **hepsi gerekçeli 'bilinen sorun' ve plan ile**". `qa/ozet_yaz.py:86` ise `sayilar["YÜKSEK"] <= 3` diyor. Burada sayılanlar **kabul edilmemiş** (yani gerekçesiz) bulgular.

**Yeniden üretim:** `$C/ozet_den1` (statik 2 YÜKSEK, boş kara kutu) → `python3 qa/ozet_yaz.py $C/ozet_den1` → `rc=0`, "İç deneme paketi … **GEÇTİ**".

`tools/paketle.sh` varsayılan `--kapi hizli` kipinde bu iç deneme eşiğini kullanıyor (`:55`, `--yayin` yok). Birim testleri de koşmuyor.

### C-13 — ORTA (araç) — `qa/statik/denetle.py` yanlış negatifler (enjeksiyonla gösterildi)

**Yöntem:** `$C/bozuk_statik` kopyasına şu hatalar eklendi ve `python3 qa/statik/denetle.py --cikti $C/statik_bozuk2` koşturuldu. Çıkış kodu 0, toplam 2 YÜKSEK + 1 ORTA. Ayrıca bkz. C-17.

**Yakalananlar (kontrol grubu):**
- Çift tırnaklı yanlış harfli yol (`"res://Assets/icon.png"`) → YÜKSEK.
- Çift tırnaklı eksik dosya → YÜKSEK.
- `permissions/read_external_storage` → ORTA.
- Depodaki `.env` → ENGEL.

**Kaçırılanlar** (her biri raporda hiç yok):

| # | Enjekte edilen hata | Neden kaçtı |
| --- | --- | --- |
| 1 | `load('res://Assets/Icon.png')`, `load('res://tests/fixtures/x.json')` (tek tırnak) | Desen yalnız çift tırnak (`denetle.py:66`) |
| 2 | `"res://assets/Remake/" + ad + "/atlas.json"`, `"res://assets/remake/%s/" % ad` (dinamik / biçimli) | `%{*` içeren ve birleştirilen yollar atlanıyor (`:84`). Oyun bu yolda eksik atlası **sessizce** HD'siz çizer (`remake_gorsel.gd:91-100`): ne hata ne uyarı |
| 3 | `JavaScriptBridge.get_interface("window").fetch(...)`, `OS.execute("curl",…)`, `OS.create_process`, `WebRTCPeerConnection.new()` | Ağ deseni (`:265`) bunları içermiyor |
| 4 | `web/kabuk.html` içine `fetch("https://…")` + `navigator.sendBeacon(...)` | Ağ taraması yalnız `.gd` dosyalarında (`:271`) |
| 5 | `assets/*.json` içinde `"keystore_password": "…"`, `"steam_web_api_key": "…"`; `.gd` içinde `const STEAM_WEB_API_KEY := "…"`, `ghp_…` belirteci | Gizli anahtar deseni `password\s*[:=]` istiyor. JSON'da anahtar tırnaklı olduğu için asla eşleşmez (`:301`). GitHub / Steam biçimleri yok |
| 6 | AAB `gradle_build/target_sdk="28"` | Hedef API hiç denetlenmiyor |
| 7 | Android `version/code=9`, iOS `application/version="1"` (proje 1.0.0 → 10000) | Yalnız `short_version` / `version/name` karşılaştırılıyor. Kodlar yalnız `tests/cila.gd` içinde (bkz. C-15) |
| 8 | Web `variant/thread_support=true` (iframe'e gömmeyi bozar) | Denetlenmiyor (yalnız `tests/web_ortam.gd` yakalıyor) |

Ek olarak: Android'de `quit_on_go_back` (C-01) ve yayında dev paneli (C-03) gibi platform davranışlarına hiç bakılmıyor.

**Yanlış alarm:** "[Windows] uygulama simgesi atanmamış (Godot varsayılan simgesi çıkar)". Gerçek exe oyunun simgesini taşıyor (C-09).

### C-14 — ORTA (araç) — `qa/web/kara_kutu.js` boşlukları

1. **K-KAYIT "asiri-buyuk-sayi" varyantı hiçbir şey değiştirmiyor.** İlerleme kaydı `records.json` içinde **kaçışlı dize** olarak duruyor (`\"day\":1.0`). Desen `"(day|gun|money|para)"\s*:` (`kara_kutu.js:604`) bununla eşleşmez. Kanıt: gerçek kayıt dosyası (`olcum-save.json`) üzerinde aynı regex → `degisti mi: false`. Bu varyant `--hizli` kipinde zaten koşmuyor (ilk 3 varyant alınıyor), kapı da varsayılan olarak hızlı kipte çalışıyor.
2. **K-KAYIT yalnız yedekten kurtarma yolunu sınıyor.** Dosya bozulurken `records.json.bak` sağlam kalıyor, oyun hep yedekten açılıyor. Şu yollar hiç denenmiyor:
   - "ana + yedek bozuk"
   - "iç kayıt dizesi bozuk" (`f_loadGame` → "bozuk" → yeni oyun)
   - tür bozuk kayıt (C-05)
3. **K-AG WebSocket'i görmüyor.** `page.on('request')` WebSocket el sıkışmasını raporlamaz.
   - Deney: tek dosya HTML'e `new WebSocket("ws://127.0.0.2:9/kanal")` eklendi. Komut: `node qa/web/kara_kutu.js $C/kk_ws/ws.html … --hizli --sadece K-AG,K-KONSOL`. Sonuç: **K-AG bulgu vermedi**. Yalnız bağlantı başarısız olduğu için konsolda tesadüfi bir hata (YÜKSEK, ENGEL değil) çıktı (`$C/kk_ws/out_ws/kara_kutu.md`). Bağlantı başarılı olsaydı hiçbir iz kalmayacaktı.
   - Kontrol grubu: aynı yere `fetch("http://127.0.0.3:9/…")` → K-AG **ENGEL** verdi (`$C/kk_ws/out_fetch`).
4. **Ağ izleme süresi kısa.** Ağ yalnız ~1 dakikalık oturumda izleniyor. Gün sonu / başarım / gece gibi geç olaylarda yapılacak bir istek görülmez.
5. **"Açıldı" ölçütü motorun değil kabuğun.** "Açıldı" = kabuktaki `#durum` öğesinin kalkması (`engine.startGame` çözüldü). GDScript çalışma zamanı hataları yalnız konsol üzerinden yakalanıyor.

### C-15 — ORTA (araç) — `qa/paket/pck_denetle.py` yalnız ad / uzantı kara listesine bakıyor

**Deney:** `$C/pck_bozuk` kopyasına şunlar eklendi:
- `assets/yayin_anahtarlari.json` (sahte anahtar / parola; `include_filter` `assets/*.json` olduğu için pakete girer)
- `scripts/kaos_kopya.gd` (test betiği, `scripts/` altına kopyalandı)
- `assets/dev/denetle.py.txt`

Sonra `$G --headless --path . --export-pack "Linux" $C/pck_bozuk.pck` → `pck_denetle.py` → **"SONUÇ: TEMİZ", rc=0**. Liste ise şunları gösteriyor:
- `ICERIDE: assets/yayin_anahtarlari.json 88`
- `ICERIDE: scripts/kaos_kopya.gdc 10082`

Aynı kopyada statik denetim de JSON'daki anahtarı görmedi. Yalnız `.env` dosyasını adından yakaladı.

**Diğer zayıflıklar:**
- Android APK / AAB desteği docstring'de iddia ediliyor. Godot'un Android çıktısı `.pck` değil, `assets/` altında tek tek dosyalar (sürüme göre `*.sparsepck`) içerir. `ac()` yalnız `.pck` ile biten girdiyi arıyor, bu yüzden büyük olasılıkla "arşivde .pck yok" ile çıkar. **Kuşku:** SDK olmadığından denenemedi.
- Gömülü PCK (`embed_pck=true`, YAYIN.md Steam için öneriyor) "GDPC imzası yok" ile rc=2 verir, içerik denetlenemez.
- **Testlerin zayıf yanı:** `tests/cila.gd:205` `application/version` için yalnız rakamdan oluşan değerlere bakıyor. Mutasyon M11 (`"10000.0"`) yakalanmadı. Windows sürüm alanlarına hiç bakılmıyor.

### C-16 — ORTA (araç / test seti) — Kapıdaki test seti uzun oturumu ve yaşam döngüsünü gerçekte sınamıyor

- **Soak gerçek kare döngüsünü koşmuyor.** `tests/soak.gd:36-53` gün içi servisi formülle taklit ediyor (`f_makeOrder` + `f_endDay`, `advance` yok). "250 gün soak temiz" iddiası gün içi sistemler (müşteri, efekt listeleri, ses oynatıcıları, zamanlayıcılar) için kanıt değil.
- **17 test dosyası `tests/hepsi.sh` listesinde yok:** `kaos, smoke, platform_smoke, usta_bot, tempo, cutting_visual, hd_dayi_kare, hd_mikro, hd_musteri_dizi, hd_profil, hd_sahne, hd_tahta, module_performance, pencere, profile, sprite_equivalence, sprite_render`. Yani "kaos botu temiz" (YAYIN.md:7) kapıda doğrulanmıyor.
- **Test kipi yayına özgü yolları kapatıyor.** `--test` kipi şunları kapatıyor:
  - yaşam döngüsü bildirimleri (`platform_game.gd:773`)
  - dev bayrağı (`game_setup.gd:13`)
  - sesin çalınması (`native_platform.gd:269, 336`)
  - eski kayıt taşıma (`save_store.gd:33`)

  C-01, C-03 ve C-06 bu yüzden hiçbir testte görülemez.
- **`tests/hepsi.sh:26` sonunda `git checkout -q -- validation/` çalıştırıyor.** Kapı `--tam` ile koşunca `validation/` altındaki commitlenmemiş değişiklikler sessizce geri alınır (bu kural dışı bir yan etki).
- **Başka yan etkiler:** `hepsi.sh` logları ortak `/tmp/t_*.log` dosyalarına yazıyor (paralel denetçilerle çakışır). Sonucu yalnız çıkış kodu ve "SCRIPT ERROR" metniyle değerlendiriyor: hiç çalışmayıp `--quit-after` ile 0 dönen bir test geçmiş sayılır.

### C-17 — ORTA (araç) — Statik denetim yalnız ENGEL'de başarısız dönüyor; `kalite_kapisi.sh` kara kutu çıkış kodunu yok sayıyor

`denetle.py` `sys.exit(1 if ENGEL)`. Kapı kararını `ozet_yaz.py` veriyor, bu bilinçli bir tasarım. Ama `denetle.py`'yi tek başına (örneğin CI'da) koşan biri YÜKSEK bulgularda da "geçti" görür. `$C/statik_bozuk2`: 2 YÜKSEK, rc=0.

`kalite_kapisi.sh:53` kara kutunun çıkış kodunu tutmuyor. Karar `kara_kutu.json` varlığına kalıyor. Kara kutu yarıda çökerse dosya yazılmaz ve kapı "ÇALIŞMADI" der: güvenli taraf, ama nedeni yalnız `kara_kutu.log` içinde kalıyor.

### C-18 — DÜŞÜK (araç) — `tools/paketle.sh` ayrıntıları

- `:79`: macOS için PCK denetimi iç zip'e bakıyor (çalışıyor).
- `:113-117`: Android için `ANDROID_HOME` istiyor. Godot ise SDK yolunu editör ayarlarından okur. Ortam değişkeni yoksa SDK kurulu olsa da paket atlanır.
- Commit kontrolü (`:42`) `validation/`, `artifacts/`, `exports/` değişikliklerini yok sayıyor. Bu yüzden PAKET-RAPORU'ndaki "Commit" alanı, betiğin kendisi commitlenmemişken bile tutarlı görünebiliyor (bkz. C-02).

### C-19 — DÜŞÜK (araç) — `qa/statik/denetle.py` print sayacı ve test betiği

Pakete giren bir test betiği (`scripts/kaos_kopya.gd`) yalnız "print() çağrısı (DÜŞÜK)" olarak raporlanıyor. Kaynak sızıntısı olarak görülmüyor.

### C-20 — DÜŞÜK (araç) — OLCUTLER tablosundaki "yakalar" iddiaları abartılı

`statik/denetle.py` için "ağ çağrısı, sızan gizli anahtar, test / kaynak dosyalarının pakete girmesi"; `web/kara_kutu.js` için "ağ çağrısı". Bu üç iddia ancak dar desenlerde geçerli: C-13, C-14, C-15'teki enjeksiyonların hepsi kaçtı. Tablonun "yakalamaz" sütununa bu sınırlar eklenmeli.

---

## Test setinin kendisi: mutasyon denemesi (10 test, 15 bozma)

**Yöntem:** Kopyada kaynak bozuldu, tek test koşturuldu, dosya geri yüklendi.
- Sürücü: `$C/mutasyon.py`
- Loglar: `$C/mut/`
- Her testin bozulmamış kaynakta geçtiği önce doğrulandı (`taban_*.log`, hepsi rc=0).

| Kimlik | Test | Bozma | Sonuç |
| --- | --- | --- | --- |
| M01 | kayit_yedek | `flush()`: bozuk ana kayıt da yedeğin üstüne kopyalanır | Yakaladı (rc=1) |
| M02 | kayit_yedek | `_oku()` sözlük olmayanı da döndürür | Kaçtı. **Eşdeğer mutant:** `_init` ikinci kez `is Dictionary` denetliyor, davranış değişmiyor |
| M03 | ilk_dil | Desteklenmeyen aygıt dili doğrudan atanır | Yakaladı |
| M04 | web_ortam | `variant/thread_support=true` | Yakaladı |
| M05 | dev_panel | `platform_game` T tuşu → Y | Yakaladı |
| M06 | haptik | Android APK ön ayarında `permissions/vibrate=false` | Yakaladı |
| M07 | icra | `GECIKME 0.50 → 0.0` | Yakaladı |
| M08 | icra | Kayıttan yüklenen ihtar sınırsız | Yakaladı |
| M09 | gun_ici_kayit | Eski sürümün anlık görüntüsü kabul | Yakaladı |
| M10 | gun_ici_kayit | Süresi bitmiş anlık görüntü kabul | Yakaladı |
| M11 | cila | iOS `application/version="10000.0"` | **Kaçtı**: desen yalnız rakam arıyor (`tests/cila.gd:205`) |
| M12 | seri | `ADIM 0.01 → 0.02` | Yakaladı |
| M13 | seri | `TAVAN 0.10 → 0.50` | Yakaladı |
| M14 | itibar | `BAHSIS 0.05 → 0` | Yakaladı |
| M15 | itibar | `ADIM 0.20 → 0.90` | Yakaladı |

**Sonuç:** Seçilen mantık testleri sabitleri kendi kendine tekrarlamıyor, davranışı gerçekten ölçüyor (13 gerçek mutantın 12'si öldü). Zayıflık testlerin içinde değil, kapsamda:
- `--test` kipinin kapattığı yayın yolları (C-16)
- soak'ın gerçek kareyi koşmaması
- kapı listesinde olmayan testler

`tests/dev_panel.gd` sayaç tutmuyor (`checks` yok). `run()` başta çökse "SCRIPT ERROR" metni yine yakalanır, ama hiçbir iddia çalışmadan da rc=0 dönebilir.

---

## Kendi kaos / soak denemelerim

### Kaos

- Betik: `$C/kopya/denetci_c_tmp/kaos_c.gd`
- Koşum: gerçek `scenes/main.tscn` kabuğu, `--test` YOK, `--fixed-fps 60`, 20 000 kare, tohum 11.
- Girdi: her karede 0-3 rastgele girdi (fare tık / sürükle, sağ tık, 23 tuş, 3 parmak dokunma / sürükleme, kol tuşları) `Input.parse_input_event` ile.
- Bildirimler: 1500 karede bir `APPLICATION_PAUSED` / `RESUMED`, 2500 karede bir `WM_GO_BACK_REQUEST`.

**Sonuç** (`$C/kaos_c_11.log`):
- 0 `SCRIPT ERROR` / `ERROR`
- `money / debt / day / timeLeft` içinde NaN / Inf yok
- Bellek 110,5 → 130,3 MB, 10 000. kareden sonra düz (128,6 → 130,3)
- Düğüm sayısı 26-44 arasında sabit
- Dizi tepe değerleri: `flyMeat` 15, gerisi 0-3
- Ziyaret edilen sahneler: title, intro, prologue, play, pause

**Sınır:** Rastgele girdi 1. günün (öğretici) dışına çıkamadı. Dükkân, gün sonu ve şubeler bu denemede yoktu.

### Soak

- Betik: `$C/kopya/denetci_c_tmp/soak_c.gd`
- Koşum: `platform_game` + gerçek kare döngüsü (`await process_frame` + `advance`), `--test` YOK. Ses oynatıcıları gerçekten yaratılıp serbest bırakılıyor.
- Gün başına 600 kare rastgele girdi ve 120 kare kapanış.

**Sonuç** (`$C/soak_c.log`; gün 0 / 10 / 20 / 30 ölçümleri):
- Bellek 89,5 → 92,4 → 92,8 → 93,2 MB
- Nesne 2676 → 3507 → 3372 → 3348
- `AudioStreamPlayer` çocukları 4-5 (birikme yok)
- Dizi tepe değerleri küçük

Uzun oturumda sızıntı belirtisi görmedim.

**Sınır:** Ortak makinenin yükü (yük ortalaması ~11) yüzünden deneme 41 günle sınırlandı; rapor yazılırken gün 30 ölçülmüştü. 200+ günlük gerçek kare soak'ı yapılmadı.

---

## Öneriler (DÜŞÜK / cila)

1. `quit_on_go_back=false` yapılsın ve geri tuşu akışı (panel → mola → başlık → çıkış onayı) için `--test` dışı bir kabuk testi yazılsın (C-01).
2. Paketler `sh tools/paketle.sh --kapi tam` ile temiz commit'ten yeniden üretilsin. `PAKET-RAPORU.md`'ye `*-pck.txt` sonuçları ve kapı özeti eklensin (C-02).
3. Dev paneli yayında özellik bayrağıyla derleme dışı kalsın (C-03). Steam başarımları ya bağlansın ya YAYIN.md'den çıkarılsın (C-04).
4. Kayıt yükleyiciye tür ve aralık doğrulaması eklensin, kara kutuya "tür bozuk kayıt" ve "ana + yedek bozuk" varyantları eklensin (C-05, C-14).
5. Statik denetim için:
   - tek tırnaklı ve dinamik yollar için çalışma anında atlas / dosya varlık testi (eksik HD atlası sessiz kalmasın)
   - `web/*.html|js` ağ taraması
   - JSON biçimli gizli anahtar deseni
   - `target_sdk`, sürüm kodları, `thread_support`, `quit_on_go_back` kuralları

   Windows simgesi yanlış alarmı kaldırılsın (C-13).
6. `ozet_yaz.py` kabul eşleşmesi kimlikle yapılsın. "İç deneme" eşiği kabul edilmemiş YÜKSEK = 0 olsun (C-11, C-12).
7. Kara kutu K-AG `page.on('websocket')` ve `context.on('request')` (worker'lar) dinlesin (C-14).
8. `hepsi.sh` için:
   - `git checkout validation/` kaldırılsın
   - kaos / smoke en az kısa kipte listeye girsin
   - her test bir "özet satırı" basmak zorunda olsun

   `tests/soak.gd`'nin yanına gerçek kareli kısa bir soak eklensin (C-16).
9. Windows ürün adı / şirket / açıklama alanları doldurulsun. Web ZIP'ine `THIRD_PARTY_NOTICES.txt` eklensin. Şablonlar SHA512 ile doğrulansın (C-09, C-10).

---

## Neye baktım / neye bakmadım

### Baktım (çalıştırarak)

**Kod ve betikler:**
- `--headless --import` (temiz; yalnız "Unable to open Android 'build-tools' directory").
- 146 `scripts/**/*.gd` için `--check-only` (hatasız).
- Ana sahne 600 kare ve `--verbose` ile çıkış sızıntısının nedeni (C-08).

**Paketler:**
- `sha256sum -c`.
- 3 paket arşivinin içerik ve izinleri. Linux ikilisi 0755. Windows / macOS zip içi izinler 0644. macOS `.app` içi ikili 0755.
- macOS `Info.plist` ve `PrivacyInfo.xcprivacy`.
- Windows PE `.rsrc` bölümü (sürüm dizeleri, simge).
- Dört PCK'nın içerik listesi (`pck_denetle.py` ve kendi listem: `$C/pck_liste.txt`).
- Kullanılan 29 HD atlasın hepsinin PCK'da olduğu.
- Lisans dosyaları.

**Yapılandırma ve belgeler:**
- `export_presets.cfg` (8 ön ayarın hepsi) ve `project.godot`.
- GIZLILIK.md, YAYIN.md, PLATFORMLAR.md cümlelerinin yapılandırmayla karşılaştırması.

**Web:**
- Tek dosya HTML'de `DONER_DEV` yalnız dev sürümünde var.
- Web kullanıcı klasörü `/userfs/Babamin_Donercisi_Birlesik` (önceki kara kutu ölçümünden). Başka Godot oyunlarıyla çakışma yok.

**Kayıt ve platform:**
- `quit_on_go_back` değeri.
- Eski kayıt taşıma yolu.
- Tür bozuk kayıt deneyleri (12 varyant).

**Denetim araçları:**
- Hepsi okundu: `denetle.py`, `kara_kutu.js`, `kalite_kapisi.sh`, `ozet_yaz.py`, `pck_denetle.py`, `paketle.sh`, `hepsi.sh`.
- Statik, PCK, özet ve kara kutu (K-AG / K-KONSOL) için hata enjeksiyonu yapıldı.
- 10 testte 15 mutasyon.
- Kendi kaos ve soak denemelerim.

### Bakmadım / yapamadım (neden)

- **Android / iOS derlemesi:** SDK, Xcode ve şablon yok. Hedef API, simge, AAB içeriği, geri tuşu davranışı cihazda ve derlemede doğrulanmadı (C-01 ve C-07 kuşku notlu).
- **Gerçek GPU / tarayıcıda tam kara kutu:** Makine paylaşımlı ve yük yüksekti. Kara kutuyu yalnız `--sadece K-AG,K-KONSOL --hizli` ile koştum. Tam kara kutuyu ve görsel / GPU testlerini koşmadım. Önceki koşunun `qa/raporlar/son/kara_kutu.json` dosyasını yalnız IndexedDB yolu için okudum.
- **`tests/hepsi.sh`:** Görev gereği koşmadım. Mutasyon için seçtiğim 10 test dışındaki testlerin geçtiğini doğrulamadım.
- **Windows / macOS ikililerini çalıştırmadım:** Platform yok. Linux ikilisini de çalıştırmadım, oyunu kaynak projeden çalıştırdım.
- **200+ günlük gerçek kareli soak yapılmadı:** Süre ve makine yükü (bkz. soak sınırı).
- **Ölçek ve kapsam dışı kalanlar:** Ses bağlamı / otomatik oynatma, tam ekran ve çözünürlük değişimi gerçek pencerede denenmedi (headless). Kumanda yalnız kaos girdisinde sınandı. Çeviri ve görsel içerik (Rol A / B kapsamı) incelenmedi.
- **Kişisel ortam notu:** İlk ana sahne koşumum `XDG_DATA_HOME` ayarlanmadan yapıldı. Bu koşum ortak `~/.local/share/Babamin_Donercisi_Birlesik/logs/` altına bir motor günlüğü yazmış olabilir (depo dışında; `records.json` değişmedi, mtime 15 Kasım). Sonraki bütün koşumlar `$C/xdg*` altında yapıldı.
