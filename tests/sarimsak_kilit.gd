# SARIMSAKLI SOS KILIDI (birlesik surum, 19. tur). Kullanici: "baba mesajı geldi acı sos açıldı, sos standını aldım acı sos ve sarımsak sos
# geldi beraber, sarımsak sos niye açık? onu annenin tarifiyle açmıyor muyduk?" -> Sos Standi yalniz ACI sosu verir; sarimsakli sos Baba'nin
# Defteri'ndeki "Annenin Sarimsaklisi" sayfasi bulununca (8. gun sonu) acilir:
#  1) kilit kurali: stand yok -> ikisi kapali; stand var, sayfa yok -> aci acik, sarimsak kilitli; ikisi de var -> ikisi acik
#  2) siparis uretimi: sarimsak kilitliyken HIC sarimsakli sos istenmez, acik olunca ikisi de istenir
#  3) tiklama (fare / istasyon): kilitliyken sos surulmez ve nedeni yazilir; acilinca surulur
#  4) kilitli sarimsakli tarif yapilabilir sayilmaz; gun 8 sonunda sayfa bulununca sos acilir
#  5) cizim: kilitliyken orta sise kilit yer, acilinca yer degil; mağaza karti metni 6 dilde
#   godot --headless --path . --script tests/sarimsak_kilit.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n:
		game.stations.refresh(); game.stations.tick(1.0/60); game.controls.tick(1.0/60)
		game.game_loop.f_updatePlay(1.0/60)
		game.effects.f_inEnd()

func fresh(up := {}, gun := 6.0) -> void:
	game.session_system.f_resetProgress()
	game.controls.release_all()
	game.j_G.up = up.duplicate()
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.shutT = 0; game.j_G.tut = 99; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.hint = ""; game.j_G.hintT = 0.0
	game.j_G.customers = []

func sayfa_ver(var_mi: bool) -> void:
	var d: Dictionary = game.tarif_system.f_durum()
	d.bulunan.erase("sarimsakli")
	if var_mi: d.bulunan.append("sarimsakli")

# 400 sipariste istenen sos sayilari
func sos_say(adet := 400) -> Dictionary:
	var say := {"hot": 0, "garlic": 0}
	for i in adet:
		var w: Dictionary = game.recipe_system.f_orderWrap(game.j_G)
		var s: Variant = w.get("sauce")
		if s in say: say[s] += 1
	return say

# tum dunya cizimi (eski PixelCanvas, 480x270)
func tuval_ciz() -> Image:
	var canvas := preload("res://scripts/pixel_canvas.gd").new()
	canvas.width = 480; canvas.height = 270; canvas.ensure()
	var onceki: Variant = game.j_ctx
	game.j_ctx = canvas
	game.random_state = 777   # eski cizim rastgele sayiyi tuketir (doner parlamasi): her karede ayni tohum, yoksa ayni durum bile birkac piksel oynar
	game.f_drawPlay(game.j_G.t)
	game.j_ctx = onceki
	return canvas.image

func sos_x(i: int) -> float:
	var s: Dictionary = game.j_ST.sauce
	return float(s.x) + float(s.w) * (float(i) + 0.5) / 3.0

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/sarimsak-kilit-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var T = game.j_TUN
	var AS = game.assembly_system
	# ---- 1) kilit kurali
	fresh({}); sayfa_ver(true)
	check(not game.J.truth(game.J.method(T, "garlicOn", [game.j_G])) and not game.J.truth(AS.f_sauceOpen(1.0)), "no sauce stand: garlic stays closed even with the page")
	fresh({"sauce": 1.0}); sayfa_ver(false)
	check(game.J.truth(AS.f_sauceOpen(0.0)) and not game.J.truth(AS.f_sauceOpen(1.0)), "sauce stand without Mom's recipe: hot sauce open, garlic LOCKED")
	check(not game.J.truth(game.J.method(T, "garlicOn", [game.j_G])), "garlicOn is false until the page is found")
	sayfa_ver(true)
	check(game.J.truth(AS.f_sauceOpen(0.0)) and game.J.truth(AS.f_sauceOpen(1.0)), "stand + Mom's recipe page: both sauces open")
	fresh({"sauce": 1.0}, 9.0); sayfa_ver(true)
	check(game.J.truth(AS.f_sauceOpen(1.0)), "page found earlier, stand bought later: both come together")
	check(game.J.truth(AS.f_sauceOpen(2.0)) == game.J.truth(game.J.method(T, "iskOn", [game.j_G])), "the butter sauce rule is unchanged (iskender)")
	# ---- 2) siparis uretimi
	fresh({"sauce": 1.0}); sayfa_ver(false)
	var kilitli := sos_say()
	check(kilitli.garlic == 0 and kilitli.hot > 20, "garlic locked: not one garlic sauce order in 400 wraps, hot sauce still asked (%s)" % kilitli)
	sayfa_ver(true)
	var acik := sos_say()
	check(acik.garlic > 20 and acik.hot > 20, "garlic open: both sauces are asked (%s)" % acik)
	# ---- 3a) fare / eski tiklama yolu
	fresh({"sauce": 1.0}); sayfa_ver(false)
	game.f_newWrap(0)
	AS.f_sauceClick(sos_x(1))
	check(game.j_G.boards[0].get("sauce") == null and str(game.j_G.hint).contains("Annenin tarifiyle"), "clicking the locked garlic bottle puts nothing on the wrap and says why ('%s')" % game.j_G.hint)
	AS.f_sauceClick(sos_x(0))
	check(game.j_G.boards[0].get("sauce") == "hot", "the hot sauce works with the stand alone")
	game.j_G.boards[0].sauce = null
	sayfa_ver(true)
	AS.f_sauceClick(sos_x(1))
	check(game.j_G.boards[0].get("sauce") == "garlic", "garlic goes on once Mom's recipe is found")
	# ---- 3b) istasyon yolu (dokunma / kumanda)
	for mod in ["touch", "controller"]:
		fresh({"sauce": 1.0}); sayfa_ver(false)
		game.controls.set_mode(mod)
		game.f_newWrap(0)
		game.stations.select("garlic"); game.stations.accept(true); step(2); game.stations.accept(false); step(3)
		check(game.j_G.boards[0].get("sauce") == null and str(game.j_G.hint).contains("Annenin tarifiyle"), "%s: locked garlic is refused with the reason ('%s')" % [mod, game.j_G.hint])
		sayfa_ver(true)
		game.stations.select("garlic"); game.stations.accept(true); step(2); game.stations.accept(false); step(3)
		check(game.j_G.boards[0].get("sauce") == "garlic", "%s: garlic works after the page" % mod)
	# ---- 3c) eylem listesi (kumanda / dokunma menusu): kilitliyken "Sarimsakli sos" eylemi KAPALI, acikken acik (acik durum + gec sos)
	for durum in ["open", "rolled"]:
		for sayfa_var in [false, true]:
			fresh({"sauce": 2.0 if durum == "rolled" else 1.0}); sayfa_ver(sayfa_var)
			game.controls.set_mode("controller")
			game.f_newWrap(0)
			if durum == "rolled": game.j_G.boards[0].state = "rolled"
			game.stations.refresh(); game.stations.select("garlic")
			var var_mi := false
			var etkin := false
			for a in game.stations.actions():
				if a.id == "garlic": var_mi = true; etkin = bool(a.enabled)
			check(var_mi, "[%s / page %s] the garlic action is listed" % [durum, sayfa_var])
			check(etkin == sayfa_var, "[%s / page %s] and is %s in the action menu" % [durum, sayfa_var, "enabled" if sayfa_var else "DISABLED while locked"])
	# ---- 4) tarif + gun sonu
	fresh({"sauce": 1.0, "secim": 1.0}); sayfa_ver(true)
	check(game.tarif_system.f_yapilabilir("sarimsakli") and game.tarif_system.f_yapilabilir("hafif"), "garlic recipes are makeable once the garlic sauce is open")
	fresh({"sauce": 1.0, "secim": 1.0}); sayfa_ver(false)
	game.tarif_system.f_durum().bulunan.append("hafif")
	check(not game.tarif_system.f_yapilabilir("hafif"), "a garlic recipe is NOT makeable while the garlic sauce is locked, even if its page is known")
	fresh({"sauce": 1.0}, 8.0)
	sayfa_ver(false)
	check(not game.J.truth(AS.f_sauceOpen(1.0)), "day 8 morning: garlic still locked")
	game.j_G.stat.wraps = 3.0; game.j_G.stat.earned = 100.0; game.j_G.stat.musteri = 3.0
	game.session_system.f_endDay()
	check(game.tarif_system.f_bulundu("sarimsakli") and game.J.truth(AS.f_sauceOpen(1.0)), "the end of day 8 finds Mom's recipe and opens the garlic sauce")
	# ---- 5) cizim: kilit
	fresh({"sauce": 1.0}); sayfa_ver(false)
	var once: int = game.preparation_draw.kilitli_cizim
	game.preparation_draw.f_kilitliSarimsak(0.0)
	check(game.preparation_draw.kilitli_cizim == once + 1, "the locked garlic bottle gets a padlock overlay")
	sayfa_ver(true)
	once = game.preparation_draw.kilitli_cizim
	game.preparation_draw.f_kilitliSarimsak(0.0)
	check(game.preparation_draw.kilitli_cizim == once, "no overlay once it is open")
	fresh({}); sayfa_ver(false)
	once = game.preparation_draw.kilitli_cizim
	game.preparation_draw.f_kilitliSarimsak(0.0)
	check(game.preparation_draw.kilitli_cizim == once, "and none without the stand (the whole stand is already locked)")
	# GERCEK piksel: sayac artmasi yetmez (ilk surumde cagri vardi ama yeni tezgah tasariminda f_lockedStation bos oldugu icin ekranda hicbir sey cizilmiyordu)
	fresh({"sauce": 1.0}); sayfa_ver(false)
	var kilitli_img := tuval_ciz()
	sayfa_ver(true)
	var acik_img := tuval_ciz()
	var st: Dictionary = game.j_ST.sauce
	var orta := Rect2i(int(float(st.x) + float(st.w) / 3.0), int(st.y), int(float(st.w) / 3.0 + 1.0), int(st.h))
	var ic := 0
	var dis := 0
	for yy in 270:
		for xx in 480:
			if kilitli_img.get_pixel(xx, yy) != acik_img.get_pixel(xx, yy):
				if orta.has_point(Vector2i(xx, yy)): ic += 1
				else: dis += 1
	check(ic >= 200, "the locked garlic bottle really looks different on screen: %d pixels change in its third of the stand %s" % [ic, orta])
	check(dis == 0, "and nothing else in the frame changes (%d pixels outside the middle third)" % dis)
	var kilit_renk := Color("#b6bec6")          # eski cizimdeki asma kilit govdesi (HD'de atlas ikonu: bu testte HD kapali)
	var kilit_px := 0
	for yy in range(orta.position.y, orta.end.y):
		for xx in range(orta.position.x, orta.end.x):
			if kilitli_img.get_pixel(xx, yy).is_equal_approx(kilit_renk): kilit_px += 1
	check(kilit_px >= 20, "the padlock itself is drawn on the bottle (%d padlock-colored pixels)" % kilit_px)
	# ---- 6) metinler 6 dilde
	var sauce_up: Dictionary = game.equipment_system.f_upgById("sauce")
	check(not str(sauce_up.desc).contains("sarımsak") and not str(sauce_up.lvName[0]).begins_with("Acı & "), "the stand card no longer promises both sauces ('%s' / '%s')" % [sauce_up.desc, sauce_up.lvName[0]])
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for anahtar in [str(sauce_up.desc), str(sauce_up.lvName[0]), "Sarımsak sosu Annenin tarifiyle açılır — Baba'nın Defteri"]:
			check(str(game.localization.f_T(anahtar)) != anahtar, "[%s] translated: %s" % [dil, anahtar])
	game.localization.f_setLang("tr")
	print("SARIMSAK KILIT ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)

