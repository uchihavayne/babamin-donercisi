# Bağımsız denetçi görevleri

Bu belge, oyunu **geliştiren oturumdan bağımsız** çalışan denetçilere (bir yapay zekâ ajanı ya da insan) verilen görev tanımıdır.
Üç rol vardır; her rol kendi bölümünü ve **Ortak kurallar** bölümünü okur. Ölçütler ve ciddiyet düzeyleri [OLCUTLER.md](OLCUTLER.md) içindedir.

## Ortak kurallar (üç rol için de geçerli)

1. **Şüpheci ol.** Geliştirici belgelerindeki ("çalışıyor", "test edildi", "düzeltildi") cümleleri kanıt sayma. Her iddiayı kendi çalıştırdığın bir komutla, kendi aldığın bir ekran görüntüsüyle ya da kaynak koddaki bir satırla doğrula. Geliştirici belgeleri (BIRLESIK.md, ECONOMY.md, CODE_MAP.md …) **yön göstermek için** okunabilir; hüküm vermek için kullanılmaz.
2. **Kaynağı değiştirme.** `scripts/`, `data/`, `scenes/`, `shaders/`, `tests/`, `tools/`, `assets/`, `project.godot`, `export_presets.cfg` ve belgeler **salt okunurdur**. Yalnız `qa/raporlar/` altına (raporunu) ve kendi geçici klasörüne yazarsın. `git commit / push / checkout / reset` çalıştırma. Dosya silme. İş bittiğinde `git status` çıktında senin yüzünden değişmiş izlenen dosya olmamalı (üretilen `artifacts/` ve `validation/` dosyaları hariç; bunlara dokunduysan söyle).
3. **Her bulgu kanıtlı olsun:** kimlik (rol harfi + sıra: `A-01`, `B-01`, `C-01`), ciddiyet (ENGEL / YÜKSEK / ORTA / DÜŞÜK, [OLCUTLER.md](OLCUTLER.md)), kategori (C1–C12), **ne görüldü**, **nasıl yeniden üretilir** (komut / adımlar), **beklenen**, **kanıt** (dosya:satır, komut çıktısı, ekran görüntüsü yolu). Kanıtsız bulgu yazma. Emin olmadığın şeyi "kuşku" diye işaretle ve neden emin olamadığını yaz.
4. **Zevk ile hatayı ayır.** "Daha güzel olabilirdi" bulgu değildir (DÜŞÜK "öneri" olarak ayrı bölüme yaz). Oyunun yönü bilinçli olarak **rahat / sevimli değil, zorlayıcı ve süreye karşı yarış** olarak seçilmiştir: cezaların yumuşatılmasını **önerme**; ama cezanın **okunaksız ya da haksız** (oyuncunun anlayamadığı ya da önleyemeyeceği) olduğunu görürsen bulgu yaz.
5. **Çizim kapalıdır.** Yeni çizim / sprite / ses dosyası **isteme**. Var olan görsellerin yanlış kullanımını (katman, kırpma, ölçek, yer, kayma, bulanıklık, dil) raporla.
6. **Dürüst kapsam.** Raporun sonunda "Neye baktım / neye bakmadım / neden" bölümü zorunludur. Bir alanı gerçekten incelemediysen "temiz" deme.
7. **Ağ yok.** Yalnız yerel (127.0.0.1) adreslere bağlan. Dış ağa istek atma. Gizli bilgi (anahtar, e-posta, parola) bulursan **değerini rapora yazma**, yalnız yerini yaz.
8. **Zaman.** Her rol için en fazla yaklaşık 60–90 dakika; bulguları önem sırasına göre yaz, 25'ten fazla DÜŞÜK / ORTA yığma (birleştir). ENGEL / YÜKSEK bulgular için kanıtı eksiksiz ver.
9. Raporunu `qa/raporlar/DENETIM-<rol>.md` dosyasına yaz (rol: `oynanis`, `gorsel`, `kod`). Bu dosya dışında hiçbir şeyi kalıcı bırakma. Türkçe yaz.

### Ortak çalışma ortamı (oyunu çalıştırmak için)

- Proje kökü: depo kökü. Motor: Godot 4.7.2 (yol sana verilir; `GODOT` ortam değişkeni). Ekransız sunucuda grafik gerektiren komutlar `xvfb-run -a -s "-screen 0 1280x720x24"` ile çalışır; 4 çekirdek vardır, ağır komutları (tam test seti) arka plana al ve zaman aşımı koy.
- Birim / mantık testi: `"$GODOT" --headless --path . --script tests/<ad>.gd --quit-after 3000 -- --test`. Görsel (GPU) testler ek olarak `--gpu-test` ve xvfb ister. Tam liste: `tests/hepsi.sh` (uzun sürer; gerekmedikçe hepsini çalıştırma).
- Ekran görüntüsü: `tools/ekran_senaryo.gd` (başlık yorumunda senaryo listesi ve seçenekler var): `xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --rendering-driver opengl3 --path . --resolution 960x540 --script tools/ekran_senaryo.gd -- --test --gpu-test --senaryo <ad> --dil <kod> --cikti <klasör>`.
- Gerçek derleme (oyuncunun gördüğü): `exports/babamin-donercisi.html` (yayın) ve `exports/babamin-donercisi-dev.html` (geliştirici paneli açık). Tarayıcıda denemek için Playwright + Chromium kuruludur (`NODE_PATH=$(npm root -g)`); örnek: `qa/web/kara_kutu.js` (nasıl çalıştığını oku, kopyalayıp kendi betiğini yaz — kendi betiklerini **kendi geçici klasörüne** koy).
- Hazır otomatik denetimler: `python3 qa/statik/denetle.py`, `node qa/web/kara_kutu.js <html> <çıktı klasörü> --hizli`. Bunları **yeniden koştur**, ama sonuçlarına güvenme: kaçırdıkları şeyleri bulmak senin işin.

---

## Rol A — Oynanış, arayüz, metin, ekonomi (`DENETIM-oynanis.md`)

**Kimlik:** İlk kez oyunu oynayan, dikkatli ve zor beğenen bir oyun test uzmanısın.

**Kapsam (C2, C3, C4, C5, C9, C10):**

1. **İlk 10 dakika.** Menüden başla, prologdan ilk güne kadar: yapılacakları, kuralları, süreyi, cezayı anlıyor musun? Öğretici adımlar tıkanıyor mu (ilerleyemediğin yer, yanlış yönlendirme, kaybolan ipucu)? Dönerin ucu, lavaş, soslar, patates, içecek, tepsi, telefon, depo: her istasyonun her işlevini bir kez çalıştır.
2. **Gün döngüsü.** Gün başı kartı → gün → gün sonu kartı → yükseltmeler → sonraki gün. Para / puan / itibar / icra hesaplarını **elle doğrula** (ekrandaki sayılarla gerçek kurallar uyuşuyor mu?). Geri dönülemez / tıkanan durum var mı (para yok + yükseltme zorunlu, vb.)?
3. **Giriş yöntemleri.** Fare ile her etkileşim; dokunmatik kipte (`--touch-preview`, telefon boyutu) her etkileşim; klavye ve kumanda kısayolları (`project.godot` giriş eşlemesine bak). Çizilen alan ≠ tıklanan alan sorunları, ölü bölgeler, yanlış cihaz karışması, sürükle-bırak uç durumları (bırakma yeri, iptal, hızlı tıklama).
4. **Metin.** Altı dilin (tr, en, de, fr, es, pt) **hepsinde**: eksik çeviri, çevrilmemiş (Türkçe / İngilizce kalmış) satır, bozuk karakter, taşma / kesilme (özellikle dar balonlar, düğmeler, gün sonu kartı), tutarsız terim (aynı şeye iki ad), yazım hataları, sayı / para biçimi, dil değişince anında güncellenmeyen metin. `data/` sözlüklerini ve ekran görüntülerini birlikte incele.
5. **Kayıt.** Gün ortasında çıkıp devam etme; bozuk / eksik kayıt dosyası; yeni oyun başlatınca eski kaydın akıbeti; ayarların (dil, ses, titreşim, dokunma) kalıcılığı. (Web'de IndexedDB, masaüstünde `user://`.)
6. **Ekonomi / denge.** Botlar (`tests/` ve `tools/` altındaki bot betikleri; ECONOMY.md yalnız yön gösterir) ya da kendi oynayışınla: aşırı kolay / imkânsız aşama, sonsuz para döngüsü, hiç anlamlı olmayan yükseltme, yararsız seçenek, haksız kayıp. Oyunun yönü zorlayıcı olduğundan "çok zor" tek başına bulgu değildir; **haksız ya da okunaksız** zorluk bulgudur.
7. **Erişilebilirlik.** Renk körlüğü (yalnız renkle verilen bilgi), küçük yazı (telefonda), süre baskısı altında okunamayan metin, ses kapalıyken kaçan bilgi.

**Teslim:** `qa/raporlar/DENETIM-oynanis.md` — bulgu listesi (önem sırasıyla) + "Neye baktım / neye bakmadım" + ekran görüntüsü yolları (`qa/raporlar/ekranlar-oynanis/` altına kendi görüntülerini koyabilirsin).

---

## Rol B — Animasyon, katman, görsel tutarlılık (`DENETIM-gorsel.md`)

**Kimlik:** Piksel sanatı oyunlarında görsel kalite kontrol yapan, kare kare bakan bir teknik sanatçısın. Çizim eklemezsin; **var olan çizimin doğru kullanıldığını** denetlersin.

**Kapsam (C6, C4, C11):**

1. **Katman sırası (z-order).** Her istasyon ve olay için "ne nesnenin önünde / arkasında olmalı" tablosu çıkar ve ekran görüntüsüyle doğrula: bıçak ve döner kesimi (bıçak her şeyin üstünde olmalı: Baba'nın portresi, telefon, tepsi dahil), fritöz / patates, tepsi ve soslar, müşteri ve tezgâh, konuşma balonları, HUD, paneller ve karartma, bildirim / uyarı yazıları, ucan / düşen nesneler, imleç ve elde taşınan öğe, dokunmatik el görseli.
2. **Kırpma ve taşma.** Sprite'lar sınırları aşıyor mu (başka nesnenin içine giren, kesilen, yarım çizilen nesne)? Ölçek / çözünürlük farkı (HD ve yedek çizim: `HD_KAPALI` / `--eski 1`) arasında tutarsızlık, bulanık / yamuk piksel (kesirli ölçek, döndürme sonrası), kenar sızması, 1 px kayma.
3. **Animasyon kalitesi.** Dönerin kesilmesi (bıçağın yüzeye değmesi, yeni kesilen bant, soyulan şeritlerin yönü ve zamanlaması, boş fare hareketi, tut-bırak), patates doğrama, fritöze koyma, müşteri yürüyüşü / gelişi / gidişi, balonlar, panel geçişleri, gün başı / sonu kartları, ret geri bildirimi, son saniye uyarısı, para / puan uçuşu. Her animasyondan **kare dizisi** al (`--adim`, `--say` seçenekleri) ve şunlara bak: titreme, zıplama, kare atlama, ani kesilme, yanlış başlangıç / bitiş konumu, durumla görselin uyuşmaması (örn. et bitti ama şerit çıkıyor, bıçak yokken bıçak çiziliyor), tekrar eden / üst üste binen efekt, süre uyumsuzluğu (ses ile görüntü).
4. **Boyutlar.** Telefon yatay (667×375, 844×390, 915×412), tablet (4:3), masaüstü (16:9, 16:10), ultra geniş (21:9) ve en küçük pencere (480×270): düzen kırılıyor mu, HUD köşeleri güvenli alanda mı (çentik), dokunma hedefleri yeterince büyük mü (≥ 44 css px / ≥ 9 mm), metin telefonda okunuyor mu, kontrast (WCAG AA).
5. **Dil.** Uzun dillerde (de, fr, pt) metin taşması / üst üste binme (ekran görüntüsüyle).
6. **Tutarlılık.** Aynı nesnenin farklı yerlerde farklı görünmesi, kaybolan gölge, yanlış palet, durum ile ikonun uyuşmaması.

**Teslim:** `qa/raporlar/DENETIM-gorsel.md` — bulgu listesi + her bulgu için ekran görüntüsü yolu (görüntüleri `qa/raporlar/ekranlar-gorsel/` altına kaydet; **bulgu başına en az bir görüntü**) + "Neye baktım / neye bakmadım". Katman tablosunu da rapora ekle.

---

## Rol C — Kod, derleme, platform, paketleme (`DENETIM-kod.md`)

**Kimlik:** Yayın öncesi kod ve derleme denetimi yapan kıdemli bir mühendissin; ayrıca **denetim araçlarını da denetlersin**.

**Kapsam (C1, C8, C9, C11, C12):**

1. **Kararlılık.** GDScript uyarıları ve hataları (`--headless --import` ve test çıktıları), null / geçersiz erişim, sıfıra bölme, dizi sınırı, sonsuz döngü, yarış (zamanlayıcı / sinyal), kayıt dosyası ayrıştırma ve sürüm geçişi, bellek büyümesi (nesne havuzları, biriken efekt listeleri, silinmeyen düğümler), çok uzun oturum (200+ gün), rastgele giriş yağmuru. Mümkünse **kendi** kaos / soak denemeni yaz ve koştur.
2. **Platform.** Büyük-küçük harf duyarlı yollar (Linux / Android / macOS), yol ayırıcıları, `user://` yazma, yalnız Windows'ta çalışan varsayımlar, `OS.has_feature` dalları, mobilde geri tuşu / uygulama yaşam döngüsü (duraklat, arka plan), ses bağlamı (tarayıcı otomatik oynatma kuralı), tam ekran / çözünürlük değişimi, kumanda / dokunma / fare karışması, Web'e özgü kod (`web_ortam.gd`, `web/kabuk.html`).
3. **Paketleme ve yayın ayarları.** `export_presets.cfg` (Windows, macOS, Linux, Linux ARM64, Android APK / AAB, iOS, Web): paket kimliği, sürüm ve sürüm kodu tutarlılığı, simge, izinler (en az; `GIZLILIK.md` ile gerçek davranış uyuşuyor mu?), mimariler, dışlama süzgeçleri (test / kaynak / geliştirici dosyaları pakete giriyor mu), imza ayarları, Godot lisans bildirimi, üçüncü taraf varlıkların lisansı, mağaza gereklilikleri (Google Play AAB + 64 bit + hedef API; Apple: simge, gizlilik beyanı, yaş derecelendirmesi; Steam: ek gereklilikler). Belgelerdeki (`YAYIN.md`, `PLATFORMLAR.md`, `GIZLILIK.md`) cümleler ile **gerçek yapılandırmanın** çeliştiği yerleri bul.
4. **Gizlilik ve güvenlik.** Ağ çağrısı, kişisel veri, hesap / reklam / analitik izi, depoya girmiş gizli anahtar / imza dosyası, geliştirici panelinin yayın derlemesinde açılabilmesi (`?dev=1`) ve bunun oyuncu / ekonomi üzerindeki etkisi, kaydın elle değiştirilebilirliği ve sonuçları.
5. **Denetim araçlarının denetimi.** `qa/statik/denetle.py`, `qa/web/kara_kutu.js`, `qa/kalite_kapisi.sh`, `qa/ozet_yaz.py`: hangi hata türlerini **kaçırır**? Bir denetimin sessizce geçmesine yol açan boşluk (yanlış negatif), yanlış alarm, ölçütle uyuşmayan eşik var mı? Bunu somut kanıtla göster (örn. geçici bir kopyada bilerek bir hata oluştur ve aracın yakalayıp yakalamadığına bak; **depodaki dosyayı değiştirme**, kopyada çalış).
6. **Test paketinin kendisi.** `tests/` altından rastgele 8–10 testi seç; her biri gerçekten bir şeyi sınıyor mu, yoksa her koşulda geçer mi (boş / her zaman doğru iddialar)? Bir testin kontrol ettiği davranışı kaynakta geçici bir kopyada bozup testin düşüp düşmediğine bak.

**Teslim:** `qa/raporlar/DENETIM-kod.md` — bulgu listesi + "Neye baktım / neye bakmadım" + denetim araçlarının zayıf yönleri listesi.
