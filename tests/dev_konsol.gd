# GELISTIRICI KONSOLU (birlesik surum, 19. tur). Kullanici: "dev konsolunu acalim, tekrardan test edelim her seyi".
# Konsol (T tusu / sag ustteki DEV) yalniz gelistirme derlemelerinde acik; HTML'de ?dev=1 ya da "-dev" HTML'i ile acilir.
# Bu tur ikinci bir dugme satiri eklendi: DEFTER+ / DEFTER HEPSI / GUN +10 / ITIBAR / ELESTIRMEN / ACELE / MUFETTIS.
#  1) mekanizma: test calistirmalarinda (--test) konsol kapali; kapaliyken T hicbir sey acmaz; WebOrtam.dev_istek() masaustunde yalniz --dev
#  2) yerlesim: yeni dugmeler panelin icinde, birbiriyle ve eski satirla cakismaz; her biri kumanda hedefi olarak kayitli
#  3) her dugme GERCEK fare tiklamasiyla beklenen sistemi sinama durumuna sokar (defter sayfasi, gun atlama, itibar dongusu, ozel musteriler, mufettis)
#   godot --headless --path . --script tests/dev_konsol.gd --quit-after 3000 -- --test
extends SceneTree
const WebOrtam = preload("res://scripts/web_ortam.gd")
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(count := 1) -> void:
	for i in count: game.advance(1.0 / 60)

func click(point: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = point; mm.relative = Vector2.ZERO; game._input(mm); step(1)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT; event.position = point; event.pressed = down
		game._input(event); step(2)

func tus_t() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_T; event.keycode = KEY_T; event.pressed = down
		game._input(event); step(1)

func fresh(gun := 3.0) -> void:
	game.session_system.f_resetProgress()
	game.controls.release_all(); game.controls.set_mode("mouse")
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.customers = []; game.j_G.hint = ""
	game.j_G.test = false
	step(3)

func panel_ac() -> void:
	if not game.J.truth(game.j_G.test): tus_t()
	step(3)

func hedef(onek: String) -> Rect2:
	for t in game.controls.targets:
		if str(t.label).begins_with(onek): return t.rect
	return Rect2()

func tikla(onek: String) -> bool:
	var r := hedef(onek)
	if r.size.x <= 0.0: return false
	click(r.get_center())
	return true

# etiketi TAM eslesen hedef ("SIFIR" ile "SIFIRLA" karismasin)
func hedef_tam(etiket: String) -> Rect2:
	for t in game.controls.targets:
		if str(t.label) == etiket: return t.rect
	return Rect2()

func bulunan() -> Array:
	return game.tarif_system.f_durum().bulunan

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/dev-konsol-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	# ---- 1) mekanizma
	check(not game.J.truth(game.j_window.__DEV_BUILD), "test runs (--test) are never dev builds, so the panel cannot leak into automated runs")
	check(WebOrtam.dev_istek() == ("--dev" in OS.get_cmdline_user_args() or WebOrtam.dev_isaret_var()), "desktop: the console opens with the --dev flag or a dev.txt next to the executable only")
	# 22. tur (kullanici: "dev konsolu T'ye basinca eskiden aciliyordu, simdi olmuyor": yayin derlemesinde kapali; -DEV arsivinde dev.txt var)
	var gecici := ProjectSettings.globalize_path("res://artifacts/dev-isaret-test")
	DirAccess.make_dir_recursive_absolute(gecici.path_join("Oyun.app/Contents/MacOS"))
	var exe := gecici.path_join("oyun.exe")
	check(not WebOrtam.dev_isaret_var(exe), "no dev.txt next to the executable: marker not found")
	var f := FileAccess.open(gecici.path_join("dev.txt"), FileAccess.WRITE)
	f.store_string("dev"); f.close()
	check(WebOrtam.dev_isaret_var(exe), "dev.txt next to the executable: marker found (Windows / Linux -DEV archive)")
	check(WebOrtam.dev_istek(exe), "dev_istek: the marker alone opens the console on desktop (no command line needed)")
	check(not WebOrtam.dev_istek(gecici.path_join("baska/oyun.exe")), "dev_istek: no marker next to that executable, console stays closed")
	check(not WebOrtam.dev_isaret_var(gecici.path_join("baska/oyun.exe")), "dev.txt in another folder does not count")
	check(WebOrtam.dev_isaret_var(gecici.path_join("Oyun.app/Contents/MacOS/Oyun")), "macOS: dev.txt next to the .app bundle: marker found")
	DirAccess.remove_absolute(gecici.path_join("dev.txt"))
	check(not WebOrtam.dev_isaret_var(gecici.path_join("Oyun.app/Contents/MacOS/Oyun")), "macOS: marker gone after removing dev.txt")
	DirAccess.remove_absolute(gecici.path_join("Oyun.app/Contents/MacOS")); DirAccess.remove_absolute(gecici.path_join("Oyun.app/Contents")); DirAccess.remove_absolute(gecici.path_join("Oyun.app")); DirAccess.remove_absolute(gecici)
	fresh()
	var kapaliyken: Dictionary = {}                      # panel kapaliyken zaten var olan hedefler (oyun dunyasi istasyonlari)
	for t in game.controls.targets: kapaliyken[str(t.label)] = true
	tus_t(); step(3)
	check(not game.J.truth(game.j_G.test), "without a dev build the T key opens nothing")
	game.j_window.__DEV_BUILD = true
	tus_t(); step(3)
	check(game.J.truth(game.j_G.test), "in a dev build the T key opens the console")
	# ---- 2) yerleşim
	var etiketler := ["DEFTER+", "DEFTER HEPS", "GÜN +10", "İTİBAR", "ELEŞTİRMEN", "ACELE", "MÜFETTİŞ", "KAÇAK"]
	var kutular: Array[Rect2] = []
	var panel := Rect2(float(game.j_TESTP.x), float(game.j_TESTP.y), float(game.j_TESTP.w), float(game.j_TESTP.h))
	for e in etiketler:
		var r := hedef(e)
		check(r.size.x > 0.0, "button '%s' is registered (visible and reachable by controller)" % e)
		check(panel.encloses(r), "button '%s' lies inside the panel %s (%s)" % [e, panel, r])
		kutular.append(r)
	for i in kutular.size():
		for j in range(i + 1, kutular.size()):
			check(not kutular[i].intersects(kutular[j]), "buttons '%s' and '%s' do not overlap" % [etiketler[i], etiketler[j]])
	# oyun dunyasi istasyonlari (kesme, ekmek, kagit...) panelin ALTINDA kalir (panel ustte cizilir, tiklamayi f_testHit yakalar): panel kontrolu degil
	for t in game.controls.targets:
		var l := str(t.label)
		var yeni := kapaliyken.has(l)
		for e in etiketler: yeni = yeni or l.begins_with(e)
		if not yeni and panel.encloses(t.rect):
			for i in kutular.size():
				check(not kutular[i].intersects(t.rect), "new button '%s' does not cover the old panel control '%s'" % [etiketler[i], l])
	# ---- 3a) DEFTER+
	fresh(); panel_ac()
	var onceki := bulunan().size()
	var toplam: int = game.tarif_system.f_liste().size()
	var adimlar := 0
	while bulunan().size() < toplam and adimlar < toplam + 2:
		var once := bulunan().size()
		check(tikla("DEFTER+") and bulunan().size() == once + 1, "DEFTER+ adds exactly one new notebook page per click (%d -> %d)" % [once, bulunan().size()])
		adimlar += 1
	check(bulunan().size() == toplam and game.tarif_system.f_durum().yeni.size() >= 1, "all %d pages found one by one, flagged NEW" % toplam)
	var son := bulunan().size()
	tikla("DEFTER+")
	check(bulunan().size() == son, "with every page found DEFTER+ does nothing more")
	# ---- 3b) DEFTER HEPSI: sarimsakli sos annenin tarifi ile acilir
	fresh(); panel_ac()
	game.j_G.up = {"sauce": 1.0}
	check(not game.J.truth(game.assembly_system.f_sauceOpen(1.0)), "before the page: garlic sauce locked even with the sauce stand")
	tikla("DEFTER HEPS")
	check(bulunan().size() == toplam, "DEFTER HEPSİ finds every page (%d / %d)" % [bulunan().size(), toplam])
	check(game.J.truth(game.assembly_system.f_sauceOpen(1.0)), "and Mom's recipe opens the garlic sauce")
	# ---- 3c) GUN +10
	fresh(); panel_ac()
	var gun: float = float(game.j_G.day)
	game.j_G.timeLeft = 5.0
	tikla("GÜN +10")
	check(float(game.j_G.day) == gun + 10.0, "GÜN +10 jumps ten days ahead (%s -> %s)" % [gun, game.j_G.day])
	check(game.j_G.scene == "play" and float(game.j_G.timeLeft) > 30.0, "and starts that day fresh (time left %s)" % game.j_G.timeLeft)
	check(game.J.truth(game.j_G.test), "the console stays open after the jump")
	# ---- 3d) ITIBAR dongusu
	fresh(); panel_ac()
	game.j_G.stats["itibar"] = 0.0
	step(2)
	var gorulen: Array = []
	for i in 6:
		tikla("İTİBAR")
		gorulen.append(snappedf(game.itibar_system.f_deger(), 0.01))
	check(gorulen == [1.5, 2.5, 3.5, 5.0, 0.0, 1.5], "İTİBAR cycles 0 -> 1.5 -> 2.5 -> 3.5 -> 5 -> 0 (%s)" % [gorulen])
	# ---- 3e) ELESTIRMEN / ACELE / MUFETTIS
	fresh(); panel_ac()
	tikla("ELEŞTİRMEN")
	check(game.j_G.customers.size() == 1 and game.J.truth(game.j_G.customers[0].get("elestirmen")), "ELEŞTİRMEN brings one critic to the counter")
	check(not game.J.truth(game.j_G.test), "and closes the console so the player can see it")
	fresh(); panel_ac()
	tikla("ACELE")
	check(game.j_G.customers.size() == 1 and game.J.truth(game.j_G.customers[0].get("acele")), "ACELE brings one rushed customer")
	check(not game.J.truth(game.j_G.test), "and closes the console")
	fresh(); panel_ac()
	game.j_G.inspect = null
	tikla("MÜFETTİŞ")
	check(game.j_G.inspect is Dictionary and str(game.j_G.inspect.state) in ["wait", "in", "check"], "MÜFETTİŞ sends the inspector to the door (%s)" % [game.j_G.inspect])
	check(not game.J.truth(game.j_G.test), "and closes the console")
	# ---- 3e2) KAÇAK (28. tur): siparis veren bir kacak musteri; sopa gorunur olur (gun 3'ten once de, kacak varken)
	fresh(2.0); panel_ac()
	game.firari_system.zar_test = 1.0   # kendiliginden kacak uretilmesin: yalniz dugme
	check(not game.firari_system.f_gorunur(), "day 2, no runaway: the wall club is hidden")
	tikla("KAÇAK")
	check(game.j_G.customers.size() == 1 and game.J.truth(game.j_G.customers[0].get("firari")), "KAÇAK brings one runaway customer")
	check(not game.J.truth(game.j_G.test), "and closes the console")
	check(game.firari_system.f_aktif() and game.firari_system.f_gorunur(), "with a runaway around the wall club shows up (even before day 3)")
	var kacak_c: Dictionary = game.j_G.customers[0]
	check(not game.J.truth(kacak_c.get("acele")) and not game.J.truth(kacak_c.get("elestirmen")) and not game.J.truth(kacak_c.get("homeless")), "the runaway is a plain customer")
	fresh(1.0); panel_ac()
	game.j_G.tut = 0   # ogretici suruyor
	tikla("KAÇAK")
	check(game.j_G.customers.is_empty() and game.J.truth(game.j_G.test), "during the tutorial KAÇAK refuses: no customer, the console stays open")
	# tezgah dolu: yeni musteri gelemez; bekleyen duz bir musteri kacak olur (adet ayni), konsol kapanir
	fresh(5.0); panel_ac()
	game.j_G.cfg.slots = 2.0
	for i in 2: game.customer_system.f_spawnCustomer()
	for c in game.j_G.customers:
		c.state = "wait"; c.homeless = false; c.erase("acele"); c.erase("elestirmen"); c.erase("firari")
	var dolu_sayi: int = game.j_G.customers.size()
	tikla("KAÇAK")
	check(game.j_G.customers.size() == dolu_sayi and game.firari_system.f_aktif() and not game.J.truth(game.j_G.test), "counter full: KAÇAK turns one of the waiting customers into the runaway (same head count)")
	# zaten bir kacak varken ikincisi olmaz: 'bad' + konsol acik
	panel_ac()
	tikla("KAÇAK")
	var kac_say := 0
	for c in game.j_G.customers:
		if game.J.truth(c.get("firari")): kac_say += 1
	check(kac_say == 1 and game.J.truth(game.j_G.test), "a second KAÇAK while one is live adds no second runaway and keeps the console open (%d)" % kac_say)
	# uygun musteri yok (hepsi evsiz) ve yer yok: kacak olmaz, konsol acik
	fresh(5.0); panel_ac()
	game.j_G.cfg.slots = 2.0
	for i in 2: game.customer_system.f_spawnCustomer()
	for c in game.j_G.customers: c.state = "wait"; c.homeless = true
	tikla("KAÇAK")
	check(not game.firari_system.f_aktif() and game.J.truth(game.j_G.test), "no eligible customer and no room: no runaway, the console stays open")
	# ---- 3g) SERBEST MOD kilidi (23. tur): borc satirindaki dugme kilidi acar / kapatir; borc "SIFIR" ana oyunda hikayeyi bitirir -> kilit de acilir
	fresh(); panel_ac()
	check(not game.serbest_acik, "SERBEST lock: a fresh game starts with free mode locked")
	var kilit_r: Rect2 = hedef_tam("SERBEST: KİLİTLİ")
	check(kilit_r.size.x > 0.0 and panel.encloses(kilit_r), "SERBEST lock button is registered and lies inside the panel (%s)" % [kilit_r])
	for t in game.controls.targets:
		if str(t.label) != "SERBEST: KİLİTLİ" and panel.encloses(t.rect):
			check(not kilit_r.intersects(t.rect), "SERBEST lock button does not overlap '%s'" % [t.label])
	tikla("SERBEST: KİLİTLİ")
	check(game.serbest_acik and not game.serbest_yeni and str(game.storage.getItem(game.session_system.SERBEST_ANAHTAR)) == "1" and hedef_tam("SERBEST: AÇIK").size.x > 0.0, "clicking it opens free mode for good (key written, label flips to AÇIK)")
	check(game.J.truth(game.j_G.test), "and keeps the console open")
	tikla("SERBEST: AÇIK")
	check(not game.serbest_acik and game.storage.getItem(game.session_system.SERBEST_ANAHTAR) == null and hedef_tam("SERBEST: KİLİTLİ").size.x > 0.0, "clicking again locks it (key removed, label flips back)")
	game.session_system.f_serbestAc(); game.session_system.f_modSec(true)
	game.j_G.scene = "play"; step(2)
	tikla("SERBEST: AÇIK")
	check(game.serbest_acik and bool(game.j_G.serbest), "while a free game is being played the lock button refuses (nothing changes)")
	game.j_G.scene = "title"
	game.session_system.f_serbestKilitle()
	fresh(); panel_ac()
	var sifir: Rect2 = hedef_tam("SIFIR")
	check(sifir.size.x > 0.0, "debt ZERO button is registered")
	check(not game.serbest_acik, "debt still owed: free mode locked")
	click(sifir.get_center())
	check(float(game.j_G.debt) == 0.0 and game.serbest_acik and game.serbest_yeni, "debt ZERO finishes the main story, so free mode unlocks too")
	check(game.J.truth(game.j_G.test), "(the console stays open)")
	# ---- 3f) dugmeler oyunu bozmaz: her biri sonrasi 150 kare oyna
	for e in ["DEFTER+", "DEFTER HEPS", "GÜN +10", "İTİBAR", "ELEŞTİRMEN", "ACELE", "MÜFETTİŞ", "KAÇAK"]:
		fresh(); panel_ac()
		tikla(e)
		step(150)
		check(game.j_G.scene in ["play", "shop", "dayEnd", "end"], "game keeps running 150 frames after '%s' (scene %s)" % [e, game.j_G.scene])
	game.j_window.__DEV_BUILD = false
	print("DEV KONSOL ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
