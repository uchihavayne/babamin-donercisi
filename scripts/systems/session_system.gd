# Session system. See CODE_MAP.md.
extends "res://scripts/core/game_module.gd"

# game.js:33
func f_hitST(p_k: Variant = null) -> Variant:
	var v_s: Variant = null
	var v_k: Variant = p_k
	v_s = J.getv(game.j_ST, v_k)
	return game.math_utils.f_inRect(J.getv(game.j_IN, "x"), J.getv(game.j_IN, "y"), J.getv(v_s, "x"), J.getv(v_s, "y"), J.getv(v_s, "w"), J.getv(v_s, "h"))
	return null

# BIRLESIK (6. tur, analiz madde 20): alttaki ipucu satiri surekli doluydu.
# Ogretici / onay mesajlari (hata ve olay degil) oyun basina ilk 3 kez
# gosterilir; hatalar ("Yer yok!", "Once ...") ve olaylar her zaman.
const OGRETICI := ["Yeni lavaş — malzemeler buna gidiyor", "Tabağa geçti — şimdi döner koy",
	"Kızarıyor…", "Daha doluyor…", "Daha pişiyor…", "Kutu açık — tıklayarak doldur",
	"Kutu kendi dolduruyor", "Çöpe atıldı", "Yanmış dürüm çöpe atıldı", "Çöp boşaltıldı — tertemiz!",
	"Tereyağı sosu döküldü", "Sarmak için yukarı doğru sürükle", "Kağıdı tutup dürümün üstüne sürükle",
	"Kutuyu patates tepsisine sürükle", "Pideyi doğra — tahtaya tıkla", "Ürünleri Dayıya ver",
	"Ürünü atmak için çöp kutusuna sürükle", "Ürünü atmak için basılı tut"]
const OGRETICI_EN_COK := 3
var _ogretici_sayac: Dictionary = {}

# game.js:34
func f_say(p_s: Variant = null) -> Variant:
	var v_s: Variant = p_s
	if v_s in OGRETICI:
		var n: int = _ogretici_sayac.get(v_s, 0)
		if n >= OGRETICI_EN_COK: return null
		_ogretici_sayac[v_s] = n + 1
	J.setv(game.j_G, "hint", game.localization.f_T(v_s))
	J.setv(game.j_G, "hintT", 1.8)
	game.ret_fx.f_soz()   # ayni karede 'bad' sesi varsa: reddedilen islem (X isareti + toast sallamasi)
	return null

# game.js:35
func f_stMax() -> Variant:
	return J.method(game.j_TUN, "stockMax", [game.j_G])
	return null

# game.js:38
func f_startDay() -> Variant:
	J.setv(game.j_G, "cfg", game.progression_system.f_dayCfg(J.getv(game.j_G, "day"), game.j_G))
	J.setv(game.j_G, "timeLeft", J.getv(J.getv(game.j_G, "cfg"), "len"))
	J.setv(game.j_G, "spit", {"rot": 0.0, "sliceT": 0.0, "cutDepth": 0.0, "roast": 0.85, "mass": 1.0})
	J.setv(game.j_G, "shave", {"travel": 0.0, "lastY": (-J.n(1.0)), "act": 0.0, "auto": 0.0, "cd": 0.0})
	J.setv(game.j_G, "meat", 0.0)
	J.setv(game.j_G, "cut", {"potato": false, "prog": 0.0, "cutting": false, "raw": 0.0, "autoT": 0.0, "hold": 0.0, "slash": [], "yon": 1.0, "sayac": 0.0})
	J.setv(game.j_G, "fryer", {"state": "idle", "t": 0.0, "dur": 0.0, "load": 0.0, "prog": 0.0, "basketY": (-J.n(5.0))})
	J.setv(game.j_G, "friesTray", 0.0)
	J.setv(game.j_G, "boards", [null, null, null])
	J.setv(game.j_G, "act", 0.0)
	J.setv(game.j_G, "paper", {"busy": 0.0, "dur": 1.0, "idx": 0.0})
	J.setv(game.j_G, "grill", {"slots": [], "sz": 0.0})
	J.setv(game.j_G, "drinkM", {"pour": null, "t": 0.0, "pours": {}})
	J.setv(game.j_G, "cups", {"fanta": null, "cola": null, "ayran": null})
	J.setv(game.j_G, "fbox", {"busy": 0.0, "ready": 0.0, "fly": null})
	J.setv(game.j_G, "hand", null)
	J.setv(game.j_G, "coins", [])
	J.setv(game.j_G, "customers", [])
	game.firari_system.f_sifirla()   # 28. tur: sopa duvarda, firari uretecinin gunluk tohumu
	# 26. tur: gun acilisi betikli ritim (systems/customers/gelis_system.gd): ilk musteri 4-6 sn, sonra aralikli; gun 1 ogretici (999)
	var v_ilk: float = float(game.gelis_system.f_gunBasla())
	J.setv(game.j_G, "spawnT", (999.0 if J.eq(J.getv(game.j_G, "day"), 1.0) else v_ilk))
	J.setv(game.j_G, "stat", {"wraps": 0.0, "drinks": 0.0, "boxes": 0.0, "sweets": 0.0, "isk": 0.0, "lost": 0.0, "earned": 0.0, "tips": 0.0, "debtPaid": 0.0, "branch": 0.0, "branchBrut": 0.0, "branchGider": 0.0, "ziyaretPrim": 0.0, "brPerf": 1.0, "musteri": 0.0, "seriPrim": 0.0, "seriEn": 0.0})
	J.setv(game.j_G, "sauceFx", {"hot": 0.0, "garlic": 0.0, "butter": 0.0})
	J.setv(game.j_G, "shutT", 1.0)
	J.setv(game.j_G, "shutSnd", 0.0)
	J.setv(game.j_G, "flyCoins", [])
	if (not J.truth(J.getv(game.j_G, "moto"))):
		J.setv(game.j_G, "moto", {"broken": false, "cost": 0.0})
	if ((((not J.truth(J.getv(J.getv(game.j_G, "moto"), "broken"))) and J.truth(J.method(game.j_TUN, "phoneOn", [game.j_G]))) and J.ge(J.getv(game.j_G, "day"), game.j_MOTO_DAY)) and J.truth(game.f_chance(game.j_MOTO_CHANCE))):
		J.setv(J.getv(game.j_G, "moto"), "broken", true)
		J.setv(J.getv(game.j_G, "moto"), "cost", (floor((float(J.add(260.0, (J.getv(game.j_G, "day") * 22.0))) / float(10.0)) + 0.5) * 10.0))
		J.setv(J.getv(game.j_G, "moto"), "newT", 4.0)
	J.setv(game.j_G, "chef", {"mode": "idle", "armT": 0.0})
	if (not J.truth(J.getv(game.j_G, "macHedef"))):
		J.setv(game.j_G, "macHedef", J.add(game.j_MAC_ILK, floor((game.random_unit() * 4.0))))
	J.setv(game.j_G, "macGun", J.ge(J.getv(game.j_G, "day"), J.getv(game.j_G, "macHedef")))
	if J.truth(J.getv(game.j_G, "macGun")):
		J.setv(game.j_G, "macHedef", J.add(J.add(J.getv(game.j_G, "day"), game.j_MAC_ARA_MIN), floor((game.random_unit() * J.add((game.j_MAC_ARA_MAK - game.j_MAC_ARA_MIN), 1.0)))))
	J.setv(game.j_G, "macDalga", false)
	game.rival_system.f_rakipGunBasi()
	J.setv(game.j_G, "bahisSonuc", null)
	J.setv(game.j_G, "kesinti", null)
	if ((J.ge(J.getv(game.j_G, "day"), game.j_KESINTI_GUN) and J.truth(J.method(game.j_TUN, "kesintiVar", [game.j_G]))) and J.truth(game.f_chance(game.j_KESINTI_SANS))):
		J.setv(game.j_G, "kesinti", {"faz": "bekle", "t": 0.0, "basla": game.math_utils.f_rnd(0.3, 0.7), "sure": J.method(game.j_TUN, "kesintiSure", [game.j_G]), "uyari": 0.0})
	J.setv(game.j_G, "kedi", ({"faz": "yok", "t": 0.0, "girisT": game.math_utils.f_rnd(12.0, 40.0), "x": 0.0, "doydu": false, "miyav": 0.0} if (J.ge(J.getv(game.j_G, "day"), game.j_KEDI_GUN) and J.truth(game.f_chance(game.j_KEDI_SANS))) else null))
	J.setv(game.j_G, "ozelBugun", false)
	if (not J.truth(J.getv(game.j_G, "ozelGecmis"))):
		J.setv(game.j_G, "ozelGecmis", {})
	if (not J.truth(J.getv(game.j_G, "ozelHedef"))):
		J.setv(game.j_G, "ozelHedef", J.add(game.j_OZEL_ILK_MIN, floor((game.random_unit() * J.add((game.j_OZEL_ILK_MAK - game.j_OZEL_ILK_MIN), 1.0)))))
	J.setv(game.j_G, "uncle", {"left": J.method(game.j_TUN, "uncleUses", [game.j_G]), "flashT": 0.0})
	J.setv(game.j_G, "crate", {"open": false, "t": 0.0, "popT": 0.0, "a": 0.0})
	J.setv(game.j_G, "stock", {"pickle": 0.0, "yogurt": 0.0, "ayran": 0.0, "sweet": 0.0, "tomato": 0.0, "pepper": 0.0})
	J.setv(game.j_G, "stockAnim", {"pickle": J.getv(J.getv(game.j_G, "stock"), "pickle"), "yogurt": J.getv(J.getv(game.j_G, "stock"), "yogurt"), "ayran": J.getv(J.getv(game.j_G, "stock"), "ayran"), "sweet": J.getv(J.getv(game.j_G, "stock"), "sweet"), "tomato": J.getv(J.getv(game.j_G, "stock"), "tomato"), "pepper": J.getv(J.getv(game.j_G, "stock"), "pepper")})
	J.setv(game.j_G, "fxTray", {"pickle": 0.0, "yogurt": 0.0, "fries": 0.0, "meat": 0.0, "ayran": 0.0, "sweet": 0.0, "tomato": 0.0, "pepper": 0.0})
	J.setv(game.j_G, "ferman", ({"liste": game.progression_system.f_fermanSec(J.getv(game.j_G, "day")), "ceza": 0.0, "kapandi": false, "kagit": 0.0, "kagitT": 0.0, "kayit": [], "kacan": 0.0} if J.truth(game.progression_system.f_fermanSehri(game.j_G)) else null))
	J.setv(game.j_G, "gozcu", (game.regulation_system.f_gozcuKur() if J.truth(game.progression_system.f_fermanSehri(game.j_G)) else null))
	if J.truth(game.progression_system.f_fermanSehri(game.j_G)):
		game.household_system.f_fermanEkonomiKur(false)
	J.setv(game.j_G, "lider", ({"state": "bekle", "t": game.math_utils.f_rnd(35.0, max(45.0, (J.getv(J.getv(game.j_G, "cfg"), "len") - 55.0))), "x": J.add(game.j_W, 40.0), "y": 152.0, "tx": 250.0, "sabir": 1.0, "istek": null, "sonuc": null} if (J.truth(game.progression_system.f_fermanSehri(game.j_G)) and J.truth(game.progression_system.f_liderGunu(J.getv(game.j_G, "fgun"), J.getv(game.j_G, "day")))) else null))
	J.setv(game.j_G, "tutanak", null)
	J.setv(game.j_G, "act", 0.0)
	J.setv(game.j_G, "flyIng", [])
	J.setv(game.j_G, "flyMeat", [])
	J.setv(game.j_G, "flyP", null)
	J.setv(game.j_G, "flyF", null)
	game.potato_system.f_kesimEfektTemizle()
	game.phone_system.f_phoneReset()
	game.weather_system.f_rollWeather()
	J.setv(game.j_G, "trash", 0.0)
	J.setv(game.j_G, "emptyT", 0.0)
	J.setv(game.j_G, "inspect", null)
	if (J.ge(J.getv(game.j_G, "day"), game.j_INSPECT_DAY) and J.truth(game.f_chance(game.j_INSPECT_CHANCE))):
		J.setv(game.j_G, "inspect", {"state": "wait", "t": game.math_utils.f_rnd(25.0, max(30.0, (J.getv(J.getv(game.j_G, "cfg"), "len") - 40.0))), "x": J.add(game.j_W, 26.0), "y": 152.0, "tx": game.event_system.mufettis_x(), "dirty": false, "fine": 0.0, "line": ""})
	J.setv(game.j_G, "tut", (0.0 if J.eq(J.getv(game.j_G, "day"), 1.0) else 99.0))
	if not J.eq(J.kind(game.j_TUTFX), "undefined"):
		J.setv(game.j_TUTFX, "ilk", true)
		J.setv(game.j_TUTFX, "karart", 0.0)
	J.setv(game.j_G, "gunBitti", false)   # gun basladi (kayit gunun basindan: Devam Et giris kartindan baslatir)
	J.setv(game.j_G, "scene", "play")
	J.setv(game.j_G, "sceneT", 0.0)
	return null

# BIRLESIK (8. tur): ilk 5 gun borc taksiti kesilmez; baslangic parasi yukseltmeye gider
const TAKSIT_GUN := 6.0

# ---------------------------------------------------------------------------
# SERBEST MOD (22. tur, kullanici: "hic icra vs olmadan direkt oynayabildigimiz bir mod olsun: icra yok, sadece musteriler, upgradeler vs").
# Ana oyun AYNEN kalir (acimasiz kural gevsemez); serbest mod EK bir moddur ve basliktan secilir:
#  - borc yok (G.debt = 0): HUD borc kutusu, borc ode, taksit, icra memuru / ihtar / kepenk muhru, borc hikayeleri ve borc basarimlari yok
#  - prolog (baba / borc anlatisi) atlanir, ilk gun karti serbest mod karti olur; musteriler, tarifler, gelistirmeler, subeler, rakip, hava, kurallar AYNI
#  - hijyen cezasi borca eklenemeyecegi icin KASADAN dusulur
#  - ayri kayit yuvasi: ilerleme "doner_efsanesi_v1_serbest" (ve "<anahtar>_gunici"); ana oyun kaydina dokunulmaz. Secili mod "doner_mod" anahtarinda hatirlanir.
const KAYIT_NORMAL := "doner_efsanesi_v1"
const KAYIT_SERBEST := "doner_efsanesi_v1_serbest"
const MOD_ANAHTAR := "doner_mod"
# KILIT (23. tur, kullanici: "serbest mod direkt acik olmasin, hikaye modunu yani normal modu bitince acilsin, simdilik kilitli kalsin"):
# serbest mod baslangicta KILITLIDIR; ana oyunun hikayesi bitince (borc tamamen odenince: kayitta borc 0, serbest degil) KALICI olarak acilir.
# Kalici = ayri anahtar: ana oyunda YENI OYUN / kayit silme kilidi geri kapatmaz. Kilitliyken mod secilemez / yuklenemez (f_modSec, f_modYukle).
const SERBEST_ANAHTAR := "doner_serbest_acik"

# su an oynanan oyun serbest mi (G.serbest; kayittan gelir)
func f_serbest() -> bool:
	return J.truth(J.getv(game.j_G, "serbest"))

# serbest mod secilebilir mi (hikaye bitmis mi)
func f_serbestAcik() -> bool:
	return game.serbest_acik

# kilidi KALICI olarak acar. true = bu cagriyla yeni acildi (duyuru icin game.serbest_yeni da isaretlenir); zaten aciksa false
func f_serbestAc() -> bool:
	if game.serbest_acik: return false
	game.serbest_acik = true
	game.serbest_yeni = true
	game.storage.setItem(SERBEST_ANAHTAR, "1")
	return true

# kilidi geri kapatir (YALNIZ gelistirici konsolu / test): baslikta serbest secili ise once ana oyuna doner, kayitlara dokunulmaz.
# Serbest bir oyun OYNANIRKEN (baslik disinda) reddedilir (false): ortasinda bellekteki ilerleme sifirlanirdi
func f_serbestKilitle() -> bool:
	if f_serbest() and str(J.getv(game.j_G, "scene")) != "title": return false
	if game.mod_serbest: f_modSec(false)
	game.serbest_acik = false
	game.serbest_yeni = false
	game.storage.removeItem(SERBEST_ANAHTAR)
	return true

# hikaye bitti mi: oynanan oyun ANA oyun (serbest degil) ve borc tamamen odendi (borc 0). Her kayit noktasinda (save_system.f_saveAll) sorulur;
# borc odemesi, gun sonu taksidi ve gelistirici konsolu "SIFIR" ayni kapidan gecer.
func f_hikayeBittiMi() -> bool:
	var d: Variant = J.getv(game.j_G, "debt")
	return not f_serbest() and (typeof(d) == TYPE_FLOAT or typeof(d) == TYPE_INT) and float(d) <= 0.0

# acilista kayit okunmadan: ana oyun kaydinda borc 0 ise (eski surumde hikayeyi bitirmis oyuncu) kilit acik sayilir
func _anaKayitBitmis() -> bool:
	var raw: Variant = game.storage.getItem(KAYIT_NORMAL)
	if raw == null: return false
	var parser := JSON.new()
	if parser.parse(str(raw)) != OK or not parser.data is Dictionary: return false
	var d: Dictionary = parser.data
	var borc: Variant = d.get("debt")
	return not J.truth(d.get("serbest")) and (typeof(borc) == TYPE_FLOAT or typeof(borc) == TYPE_INT) and float(borc) <= 0.0

# acilista: hatirlanan modu uygula (kayit yuvasi); bu, kayit okunmadan ONCE cagrilir. Kilitliyse hatirlanan "serbest" yok sayilir (kayitlara dokunulmaz)
func f_modYukle() -> void:
	game.serbest_acik = str(game.storage.getItem(SERBEST_ANAHTAR)) == "1"
	game.serbest_yeni = false
	if not game.serbest_acik and _anaKayitBitmis():
		f_serbestAc()
		game.serbest_yeni = false   # acilista bulunan eski ilerleme: duyuru yok (borc bitti karti zaten gosterilmisti)
	game.mod_serbest = game.serbest_acik and str(game.storage.getItem(MOD_ANAHTAR)) == "serbest"
	game.j_SAVEKEY = KAYIT_SERBEST if game.mod_serbest else KAYIT_NORMAL

# baslikta modu degistirir: kayit yuvasi doner, baslikta gorunen "en iyi gun" vb. yeni yuvadan okunur. Hicbir kayda dokunmaz (YENI OYUN degil).
# Serbest mod KILITLIYKEN serbest istegi reddedilir (false doner, mod / kayit yuvasi degismez). true = istenen mod uygulandi
func f_modSec(serbest: bool) -> bool:
	if serbest and not game.serbest_acik: return false
	if game.mod_serbest == serbest and game.j_SAVEKEY == (KAYIT_SERBEST if serbest else KAYIT_NORMAL): return true
	game.mod_serbest = serbest
	game.j_SAVEKEY = KAYIT_SERBEST if serbest else KAYIT_NORMAL
	game.storage.setItem(MOD_ANAHTAR, "serbest" if serbest else "normal")
	# Bellekteki ilerleme diger modun oyunundan kalmis olabilir (serbest oyundan ana menu -> NORMAL -> BASLA, borcsuz / serbest yukseltmeli bir "ana oyun" baslatirdi;
	# DEVAM ET'te de kayda girmeyen alanlar sizardi). Mod degisince bellek taze kurulur: soguk acilistaki gibi. Kayitlara ve gun ici anlik goruntulere DOKUNULMAZ.
	f_bellegiKayittanKur()
	return true

# bellegi SOGUK ACILIS gibi kurar: taze ilerleme + secili yuvanin kaydindan yalniz acilista okunan alanlar (rekor, prolog, sans, motor).
# Mod degisince ve gunun ortasindan cikilinca (f_gunuAt) kullanilir; kayitlara dokunmaz.
func f_bellegiKayittanKur() -> void:
	f_ilerlemeSifirla()
	var v: Variant = game.f_loadGame()
	var kayit: bool = J.truth(v)
	J.setv(game.j_G, "best", (J.getv(v, "best") if (kayit and J.truth(J.getv(v, "best"))) else (1.0 if kayit else 0.0)))
	J.setv(game.j_G, "prologueSeen", true if game.mod_serbest else (kayit and J.truth(J.getv(v, "prologueSeen"))))
	J.setv(game.j_G, "luck", (J.getv(v, "luck") if (kayit and J.truth(J.getv(v, "luck"))) else 0.0))
	if kayit and J.truth(J.getv(v, "moto")): J.setv(game.j_G, "moto", J.getv(v, "moto"))
	J.setv(game.j_G, "serbest", game.mod_serbest)

# gunun ortasi mi (oyun / mola sahnesi)? Bu sirada ilerleme KAYDEDILMEZ (24. tur: yarim gun sayilmaz; save_system.f_saveAll)
func f_gunIcinde() -> bool:
	return str(J.getv(game.j_G, "scene")) in ["play", "pause"]

# gunun ortasindan cikis (Mola > ANA MENU): o gun sayilmaz. Bellek son kayit noktasindan (gunun basi) kurulur: yarim gunun parasi / istatistigi /
# sansi / musterisi hic kalmaz. Kayitlara dokunulmaz (zaten gunun basindaki hali duruyor).
func f_gunuAt() -> void:
	f_bellegiKayittanKur()
	J.setv(game.j_G, "customers", [])   # yarim gunun musterileri de gider (gunluk durumun geri kalani f_startDay'de zaten bastan kurulur)

# gun bitmisken (gunBitti) kayittan devam: gun sonu ekraninin ardindaki dukkana donulur (gelistirme alinir, "yeni gun" ile sonraki gune gecilir)
func f_dukkaninaDon() -> void:
	J.setv(game.j_G, "gunBitti", true)   # yeni gun baslayana kadar (f_gunBaslat) bu durum korunur: dukkanda yapilan kayitlar da "gun bitti" der
	J.setv(game.j_G, "scene", "shop")
	J.setv(game.j_G, "sceneT", 0.0)
	J.setv(game.j_SHOP, "bake", null)

# BASLA (kayit yok): serbest modda taze oyun kurulur (borc yok, prolog yok); ana oyunda eskisi gibi dogrudan giris
func f_modBaslat() -> Variant:
	if game.mod_serbest or f_serbest():
		f_resetProgress()
	return f_goIntro()

# game.js:134
func f_endDay() -> Variant:
	var v_served: Variant = null
	var v_pay: Variant = null
	var v_S: Variant = null
	var v_gunAdet: Variant = null
	var v_tf2: Variant = null
	var v_tj: Variant = null
	while J.truth(J.getv(J.getv(game.j_G, "coins"), "length")):
		game.payment_system.f_collectCoin(0.0, true)
	J.setv(game.j_G, "best", max(J.getv(game.j_G, "best"), J.getv(game.j_G, "day")))
	game.rival_system.f_bahisCoz()
	game.rival_system.f_bahisGunuKaydet()   # sonraki bahis hedefleri son 3 gunun ortalamasindan
	game.tarif_system.f_sayfaBul()   # Baba'nin Defteri: gelen gune kadar bulunacak sayfalar
	v_served = J.add(J.add((J.getv(J.getv(game.j_G, "stat"), "wraps") if J.truth(J.getv(J.getv(game.j_G, "stat"), "wraps")) else 0.0), (J.getv(J.getv(game.j_G, "stat"), "boxes") if J.truth(J.getv(J.getv(game.j_G, "stat"), "boxes")) else 0.0)), (J.getv(J.getv(game.j_G, "stat"), "isk") if J.truth(J.getv(J.getv(game.j_G, "stat"), "isk")) else 0.0))
	J.setv(J.getv(game.j_G, "stat"), "brPerf", game.progression_system.f_branchPerf(v_served, (J.getv(J.getv(game.j_G, "stat"), "lost") if J.truth(J.getv(J.getv(game.j_G, "stat"), "lost")) else 0.0), J.getv(game.j_G, "day"), game.j_G))
	# BIRLESIK (12. tur): sube geliri NET'tir (brut - zincir gideri: kira + maas + malzeme; progression_system.f_branchGider)
	var v_brBase: float = J.n(game.progression_system.f_branchBase(game.j_G))
	var v_prim: float = game.city_rules.f_ziyaretTaban(game.j_G)   # calisilan subenin ziyaret primi (taban gelire eklenir; gider de buna gore)
	v_brBase += v_prim
	J.setv(J.getv(game.j_G, "stat"), "ziyaretPrim", floorf(v_prim * J.n(J.getv(J.getv(game.j_G, "stat"), "brPerf")) + 0.5))
	var v_brBrut: float = floorf(v_brBase * J.n(J.getv(J.getv(game.j_G, "stat"), "brPerf")) + 0.5)
	var v_brGider: float = minf(v_brBrut, game.progression_system.f_branchGider(v_brBase, J.getv(J.getv(game.j_G, "stat"), "brPerf")))
	if J.truth(game.progression_system.f_fermanSehri(game.j_G)):
		v_brBrut = 0.0
		v_brGider = 0.0
		J.setv(J.getv(game.j_G, "stat"), "ziyaretPrim", 0.0)
	J.setv(J.getv(game.j_G, "stat"), "branchBrut", v_brBrut)
	J.setv(J.getv(game.j_G, "stat"), "branchGider", v_brGider)
	J.setv(J.getv(game.j_G, "stat"), "branch", v_brBrut - v_brGider)
	if J.gt(J.getv(J.getv(game.j_G, "stat"), "branch"), 0.0):
		J.setv(game.j_G, "money", J.add(J.getv(game.j_G, "money"), J.getv(J.getv(game.j_G, "stat"), "branch")))
		J.setv(J.getv(game.j_G, "stat"), "earned", J.add(J.getv(J.getv(game.j_G, "stat"), "earned"), J.getv(J.getv(game.j_G, "stat"), "branch")))
	# BIRLESIK (12. tur): taksit artik gunluk kesilmez, BIRIKIR; icra gunu (haftada bir) ya da son taksitte kasadan tahsil
	# edilir; kasa yetmezse ihtar, ust uste ikincisinde kepenk muhuru (events/icra_system.gd)
	v_pay = game.icra_system.f_gunSonu()
	v_S = J.getv(game.j_G, "stats")
	J.setv(v_S, "wraps", J.add(J.getv(v_S, "wraps"), J.getv(J.getv(game.j_G, "stat"), "wraps")))
	J.setv(v_S, "drinks", J.add(J.getv(v_S, "drinks"), J.getv(J.getv(game.j_G, "stat"), "drinks")))
	J.setv(v_S, "boxes", J.add(J.getv(v_S, "boxes"), J.getv(J.getv(game.j_G, "stat"), "boxes")))
	J.setv(v_S, "sweets", J.add(J.getv(v_S, "sweets"), (J.getv(J.getv(game.j_G, "stat"), "sweets") if J.truth(J.getv(J.getv(game.j_G, "stat"), "sweets")) else 0.0)))
	J.setv(v_S, "isk", J.add((J.getv(v_S, "isk") if J.truth(J.getv(v_S, "isk")) else 0.0), (J.getv(J.getv(game.j_G, "stat"), "isk") if J.truth(J.getv(J.getv(game.j_G, "stat"), "isk")) else 0.0)))
	J.setv(v_S, "earned", J.add(J.getv(v_S, "earned"), J.getv(J.getv(game.j_G, "stat"), "earned")))
	J.setv(v_S, "lost", J.add(J.getv(v_S, "lost"), J.getv(J.getv(game.j_G, "stat"), "lost")))
	J.setv(v_S, "debtPaid", J.add(J.getv(v_S, "debtPaid"), v_pay))
	J.setv(v_S, "fines", J.add(J.getv(v_S, "fines"), (J.getv(J.getv(game.j_G, "stat"), "fine") if J.truth(J.getv(J.getv(game.j_G, "stat"), "fine")) else 0.0)))
	J.setv(v_S, "days", J.add(J.getv(v_S, "days"), 1.0))
	if J.gt(J.getv(J.getv(game.j_G, "stat"), "earned"), J.getv(v_S, "best")):
		J.setv(v_S, "best", J.getv(J.getv(game.j_G, "stat"), "earned"))
	J.setv(v_S, "bahsis", J.add((J.getv(v_S, "bahsis") if J.truth(J.getv(v_S, "bahsis")) else 0.0), (J.getv(J.getv(game.j_G, "stat"), "tips") if J.truth(J.getv(J.getv(game.j_G, "stat"), "tips")) else 0.0)))
	v_gunAdet = J.add(J.add(J.add(J.add((J.getv(J.getv(game.j_G, "stat"), "wraps") if J.truth(J.getv(J.getv(game.j_G, "stat"), "wraps")) else 0.0), (J.getv(J.getv(game.j_G, "stat"), "drinks") if J.truth(J.getv(J.getv(game.j_G, "stat"), "drinks")) else 0.0)), (J.getv(J.getv(game.j_G, "stat"), "boxes") if J.truth(J.getv(J.getv(game.j_G, "stat"), "boxes")) else 0.0)), (J.getv(J.getv(game.j_G, "stat"), "sweets") if J.truth(J.getv(J.getv(game.j_G, "stat"), "sweets")) else 0.0)), (J.getv(J.getv(game.j_G, "stat"), "isk") if J.truth(J.getv(J.getv(game.j_G, "stat"), "isk")) else 0.0))
	if J.gt(v_gunAdet, (J.getv(v_S, "gunEnCok") if J.truth(J.getv(v_S, "gunEnCok")) else 0.0)):
		J.setv(v_S, "gunEnCok", v_gunAdet)
	if (J.eq((J.getv(J.getv(game.j_G, "stat"), "lost") if J.truth(J.getv(J.getv(game.j_G, "stat"), "lost")) else 0.0), 0.0) and J.ge(v_gunAdet, 10.0)):
		J.setv(v_S, "mukemmel", J.add((J.getv(v_S, "mukemmel") if J.truth(J.getv(v_S, "mukemmel")) else 0.0), 1.0))
	J.setv(v_S, "temizSeri", (0.0 if J.gt((J.getv(J.getv(game.j_G, "stat"), "fine") if J.truth(J.getv(J.getv(game.j_G, "stat"), "fine")) else 0.0), 0.0) else J.add((J.getv(v_S, "temizSeri") if J.truth(J.getv(v_S, "temizSeri")) else 0.0), 1.0)))
	if (((J.eq(J.kind(J.ref(game.session_system.f_stMax, 0)), "function") and J.truth(J.getv(game.j_G, "stock"))) and J.ge(J.getv(J.getv(game.j_G, "stock"), "pickle"), game.session_system.f_stMax())) and J.ge(J.getv(J.getv(game.j_G, "stock"), "yogurt"), game.session_system.f_stMax())):
		J.setv(v_S, "depoTam", J.add((J.getv(v_S, "depoTam") if J.truth(J.getv(v_S, "depoTam")) else 0.0), 1.0))
	if (J.le(J.getv(game.j_G, "money"), 0.0) and (not J.truth(game.progression_system.f_fermanSehri(game.j_G)))):
		J.setv(v_S, "sifirGun", J.add((J.getv(v_S, "sifirGun") if J.truth(J.getv(v_S, "sifirGun")) else 0.0), 1.0))
	if J.truth(game.progression_system.f_fermanSehri(game.j_G)):
		if J.gt((J.getv(game.j_G, "fgun") if J.truth(J.getv(game.j_G, "fgun")) else 0.0), (J.getv(v_S, "fgunEn") if J.truth(J.getv(v_S, "fgunEn")) else 0.0)):
			J.setv(v_S, "fgunEn", (J.getv(game.j_G, "fgun") if J.truth(J.getv(game.j_G, "fgun")) else 0.0))
		if J.gt((J.getv(game.j_G, "ev") if J.truth(J.getv(game.j_G, "ev")) else 0.0), (J.getv(v_S, "evEn") if J.truth(J.getv(v_S, "evEn")) else 0.0)):
			J.setv(v_S, "evEn", (J.getv(game.j_G, "ev") if J.truth(J.getv(game.j_G, "ev")) else 0.0))
		if (((not J.truth(J.getv(game.j_G, "ferman"))) or (not J.truth(J.getv(J.getv(game.j_G, "ferman"), "kayit")))) or (not J.truth(J.getv(J.getv(J.getv(game.j_G, "ferman"), "kayit"), "length")))):
			J.setv(v_S, "temizGun", J.add((J.getv(v_S, "temizGun") if J.truth(J.getv(v_S, "temizGun")) else 0.0), 1.0))
	if (not J.truth(J.getv(v_S, "sehir"))):
		J.setv(v_S, "sehir", [])
	if (J.ge(J.getv(game.j_G, "city"), 0.0) and J.lt(J.method(J.getv(v_S, "sehir"), "indexOf", [J.getv(game.j_G, "city")]), 0.0)):
		J.method(J.getv(v_S, "sehir"), "push", [J.getv(game.j_G, "city")])
	J.setv(game.j_G, "tutanak", ({"kayit": J.method(J.getv(J.getv(game.j_G, "ferman"), "kayit"), "slice", []), "t": 0.0} if ((J.truth(J.getv(game.j_G, "ferman")) and J.truth(J.getv(J.getv(game.j_G, "ferman"), "kayit"))) and J.truth(J.getv(J.getv(J.getv(game.j_G, "ferman"), "kayit"), "length"))) else null))
	if ((((J.truth(game.phone_system.f_fermanTelefonZorunlu()) and J.truth(J.getv(game.j_G, "ferman"))) and (not J.truth(J.getv(J.getv(game.j_G, "ferman"), "kapandi")))) and J.truth(J.getv(game.j_G, "phone"))) and J.eq(J.getv(J.getv(game.j_G, "phone"), "state"), "order")):
		v_tf2 = null
		v_tj = 0.0
		while J.lt(v_tj, J.getv(J.getv(J.getv(game.j_G, "ferman"), "liste"), "length")):
			if J.eq(J.getv(J.getv(J.getv(J.getv(game.j_G, "ferman"), "liste"), v_tj), "id"), "telefon"):
				v_tf2 = J.getv(J.getv(J.getv(game.j_G, "ferman"), "liste"), v_tj)
			v_tj = J.add(v_tj, 1.0)
		game.regulation_system.f_fermanIhlal(v_tf2, (float(game.j_W) / float(2.0)), 110.0, "telefon")
	J.setv(game.j_G, "hesap", (game.household_system.f_hesapKur() if J.truth(game.progression_system.f_fermanSehri(game.j_G)) else null))
	game.itibar_system.f_gunSonu()   # 17. tur: gun notu dukkan itibarini oynatir (systems/itibar_system.gd)
	game.hikaye_system.f_tara()   # yeni saglanan hikaye kartlari (data/hikaye.gd): gun sonu ekraninda TAMAM'a kadar dukkana gecilmez
	J.setv(game.j_G, "scene", "dayend")
	J.setv(game.j_G, "sceneT", 0.0)
	J.setv(game.j_G, "gunBitti", true)   # 24. tur: bu andan "yeni gun" baslayana kadar kayit "gun bitti" der (Devam Et dukkandan devam eder)
	J.method(game.j_SFX, "shutter", [])
	J.method(game.j_SFX, "levelup", [])
	if J.eq(J.kind(J.ref(game.achievement_system.f_basarimTara, 1)), "function"):
		game.achievement_system.f_basarimTara()
	game.save_system.f_saveAll()
	return null

# ilk acilistaki tabela / dukkan gorunumu (core/game_setup.gd ile ayni)
func varsayilan_tabela() -> Dictionary:
	return {"sign": "USTA DÖNER", "sub": "EFSANE LEZZET", "poster": 1.0, "counter": 0.0}

# game.js:203
func f_resetProgress() -> Variant:
	game.save_system.gunici_sil()   # yeni oyun: eski gunun anlik goruntusu kalmaz
	return f_ilerlemeSifirla()

# bellekteki ilerlemeyi baslangic haline getirir. Kayitlara VE gun ici anlik goruntuye DOKUNMAZ (22. tur: baslikta mod degisince de bu kullanilir)
func f_ilerlemeSifirla() -> Variant:
	J.setv(game.j_G, "day", 1.0)
	J.setv(game.j_G, "money", 0.0)
	J.setv(game.j_G, "tips", 0.0)
	J.setv(game.j_G, "up", {})
	J.setv(game.j_G, "stars", {})
	J.setv(game.j_G, "dersGorulmus", false)
	J.setv(game.j_G, "ders", null)
	J.setv(game.j_G, "fpara", game.j_FP_BASLANGIC)
	J.setv(game.j_G, "fgun", 0.0)
	J.setv(game.j_G, "hane", null)
	J.setv(game.j_G, "fbatik", 0.0)
	J.setv(game.j_G, "hesap", null)
	J.setv(game.j_G, "ev", 0.0)
	J.setv(game.j_G, "best", 0.0)
	J.setv(game.j_G, "totalSold", 0.0)
	J.setv(game.j_G, "branch", 0.0)
	J.setv(game.j_G, "city", (-J.n(1.0)))
	J.setv(game.j_G, "debt", game.j_DEBT_START)
	J.setv(game.j_G, "serbest", game.mod_serbest)
	if game.mod_serbest:
		J.setv(game.j_G, "debt", 0.0)            # serbest mod: borc yok
		J.setv(game.j_G, "prologueSeen", true)   # prolog (baba / borc) yok: dogrudan ilk gun
	J.setv(game.j_G, "icra", game.icra_system.f_yeni())
	J.setv(game.j_G, "hikaye", {"gorulen": [], "sira": []})
	J.setv(game.j_G, "debtCleared", false)
	J.setv(game.j_G, "gunBitti", false)
	J.setv(game.j_G, "celeb", null)
	J.setv(game.j_G, "luck", 0.0)
	J.setv(game.j_G, "moto", {"broken": false, "cost": 0.0})
	J.setv(game.j_G, "stats", {"wraps": 0.0, "drinks": 0.0, "boxes": 0.0, "sweets": 0.0, "isk": 0.0, "earned": 0.0, "best": 0.0, "days": 0.0, "debtPaid": 0.0, "phone": 0.0, "lost": 0.0, "fines": 0.0, "stolen": 0.0, "bahsis": 0.0, "enBahsis": 0.0, "gunEnCok": 0.0, "mukemmel": 0.0, "enSeri": 0.0, "temizSeri": 0.0, "depoTam": 0.0, "buyukSiparis": 0.0, "fgunEn": 0.0, "evEn": 0.0, "lider": 0.0, "temizGun": 0.0, "kacak": 0.0, "muhur": 0.0, "yanik": 0.0, "sifirGun": 0.0, "moto": 0.0, "dayi": 0.0, "fed": 0.0, "sehir": []})
	# BIRLESIK (11. tur): eskiden null'di; Kisisellestir penceresi tabela adini
	# "null" gosteriyor, oklar calismiyordu ve yeni oyunda alt yazi / duvar susu
	# ilk acilistakinden farkli (bos) geliyordu. Yeni oyun ilk acilisla ayni baslar.
	J.setv(game.j_G, "custom", varsayilan_tabela())
	J.setv(game.j_G, "bs", {})
	J.setv(game.j_G, "rakipHedef", 0.0)
	J.setv(game.j_G, "rakipKapandi", false)
	J.setv(game.j_G, "rakipSeri", 0.0)
	J.setv(game.j_G, "rakipAcik", false)
	J.setv(game.j_G, "rakipTanisti", false)   # 12. tur: yeni oyunda rakip yeniden tanisilir (eskiden onceki oyundan kaliyor, ilk selam / hikaye karti hic cikmiyordu)
	J.setv(game.j_G, "rakip", null)
	J.setv(game.j_G, "bahis", null)
	J.setv(game.j_G, "bahisSonuc", null)
	J.setv(game.j_G, "macHedef", 0.0)
	J.setv(game.j_G, "macGun", false)
	J.setv(game.j_G, "ozelBugun", false)
	J.setv(game.j_G, "ozelGecmis", {})
	J.setv(game.j_G, "bahisGecmis", [])
	J.setv(game.j_G, "tarif", {"bulunan": [], "yeni": [], "gorulen": [], "servis": {}})
	J.setv(game.j_G, "ozelHedef", J.add(game.j_OZEL_ILK_MIN, floor((game.random_unit() * J.add((game.j_OZEL_ILK_MAK - game.j_OZEL_ILK_MIN), 1.0)))))
	return null

# ui.js:644
func f_goIntro() -> Variant:
	if ((not J.truth(J.getv(game.j_G, "prologueSeen"))) and J.eq(J.getv(game.j_G, "day"), 1.0)):
		game.story_draw.f_proStart()
		return null
	J.setv(game.j_G, "scene", "intro")
	J.setv(game.j_G, "sceneT", 0.0)
	return null

func _closure_251(_args: Array, _captures: Dictionary = {}) -> Variant:
	return J.ge(J.getv(game.j_G, "meat"), 2.0)
	return null

func _closure_252(_args: Array, _captures: Dictionary = {}) -> Variant:
	return (not (not J.truth(J.getv(J.getv(game.j_G, "boards"), 0.0))))
	return null

func _closure_253(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return (J.ge(J.getv(v_w, "meat"), game.j_MEAT_NEED) if J.truth(v_w) else v_w)
	return null

func _closure_254(_args: Array, _captures: Dictionary = {}) -> Variant:
	# 21. tur (bagimsiz denetim A-06): ogretici stoku TAM doldurtur (2 x ihtiyac = iki kutu tiklamasi). Eskiden 4'e ulasinca bitiyordu;
	# ogretici durumu 4'er harcayinca oyuncu 2 turşu / 2 yogurtla ilk gercek gune girip ilk musteride eksik durum yapip ceza yiyordu.
	var v_stok: Variant = J.getv(game.j_G, "stock")
	return J.ge(J.getv(v_stok, "pickle"), game.j_PICKLE_NEED * 2.0) and J.ge(J.getv(v_stok, "yogurt"), game.j_YOGURT_NEED * 2.0)
	return null

func _closure_255(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return (J.ge(J.getv(v_w, "pickleN"), game.j_PICKLE_NEED) if J.truth(v_w) else v_w)
	return null

func _closure_256(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return (J.ge(J.getv(v_w, "yogurtN"), game.j_YOGURT_NEED) if J.truth(v_w) else v_w)
	return null

func _closure_257(_args: Array, _captures: Dictionary = {}) -> Variant:
	return ((((J.getv(J.getv(game.j_G, "cut"), "potato") if J.truth(J.getv(J.getv(game.j_G, "cut"), "potato")) else (not (not J.truth(J.getv(game.j_G, "flyP"))))) if (J.truth(J.getv(J.getv(game.j_G, "cut"), "potato")) or (not (not J.truth(J.getv(game.j_G, "flyP"))))) else J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0)) if ((J.truth(J.getv(J.getv(game.j_G, "cut"), "potato")) or (not (not J.truth(J.getv(game.j_G, "flyP"))))) or J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0)) else J.gt(J.getv(game.j_G, "friesTray"), 0.0)) if (((J.truth(J.getv(J.getv(game.j_G, "cut"), "potato")) or (not (not J.truth(J.getv(game.j_G, "flyP"))))) or J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0)) or J.gt(J.getv(game.j_G, "friesTray"), 0.0)) else J.gt(J.getv(J.getv(game.j_G, "fryer"), "load"), 0.0))
	return null

func _closure_258(_args: Array, _captures: Dictionary = {}) -> Variant:
	return ((J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0) if J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0) else J.gt(J.getv(J.getv(game.j_G, "fryer"), "load"), 0.0)) if (J.gt(J.getv(J.getv(game.j_G, "cut"), "raw"), 0.0) or J.gt(J.getv(J.getv(game.j_G, "fryer"), "load"), 0.0)) else J.gt(J.getv(game.j_G, "friesTray"), 0.0))
	return null

func _closure_259(_args: Array, _captures: Dictionary = {}) -> Variant:
	return J.gt(J.getv(game.j_G, "friesTray"), 0.0)
	return null

func _closure_260(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return (J.ge(J.getv(v_w, "friesN"), game.j_FRIES_NEED) if J.truth(v_w) else v_w)
	return null

func _closure_261(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return ((J.eq(J.getv(v_w, "state"), "rolled") if J.eq(J.getv(v_w, "state"), "rolled") else J.eq(J.getv(v_w, "state"), "ready")) if J.truth(v_w) else v_w)
	return null

func _closure_262(_args: Array, _captures: Dictionary = {}) -> Variant:
	var v_w: Variant = null
	v_w = J.getv(J.getv(game.j_G, "boards"), 0.0)
	return (J.eq(J.getv(v_w, "state"), "ready") if J.truth(v_w) else v_w)
	return null

func _closure_263(_args: Array, _captures: Dictionary = {}) -> Variant:
	return J.ge(J.getv(J.getv(game.j_G, "stat"), "wraps"), 1.0)
	return null

func _closure_264(_args: Array, _captures: Dictionary = {}) -> Variant:
	return J.gt(J.getv(game.j_G, "money"), 0.0)
	return null
