# DONER KESME ANIMASYONU (birlesik surum, 19. tur; kullanici: "bütün dönerin kesme animasyonunu daha iyi yap, iyileştir"):
# Salt gorsel cila: kesme kurali, hizi, stok ve oyunun rastgele sayi dizisi ayni kalir.
#  1) kesiste buhar / yag kivilcimi / kirinti dogar; sayi sinirli (FX_TAVAN), omrunu doldurunca temizlenir
#  2) parcaciklar oyunun rastgele ureticisine DOKUNMAZ (random_state ayni: tohumlu botlar / testler bozulmaz) ve deterministiktir
#  3) bicak kesiste doneri iter: 0 -> en cok ITME_PX -> 0; ITME_SURE sonra 0
#  4) bicak egimi dikey hizi izler (asagi cekerken sap uctan asagida), EGIM_MAX ile sinirli, durunca duzelir; fare disinda egim / iz yok
#  5) dilimler bicagin UCUNDAN cikar (eskiden donerin sol kenarindan); adet / stok ayni; dokunmada sabit sol uc
#  6) kesim izi bicagin ucuna bagli; dolu tepside hicbir sey dogmaz (sahte basari yok)
#  7) kon kesisten sonra kisa titrer ve durur; bicak izi yalniz hizliyken olusur ve hemen soner
#  8) cizim: parcaciklar gorunur (PixelCanvas), HD bicak yok iken egimli HD cizim hic cizmez (false)
#   godot --headless --path . --script tests/doner_kesme_fx.gd --quit-after 3000 -- --test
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

func fresh(mod := "mouse") -> void:
	game.controls.release_all(); game.j_G.up = {}; game.f_startDay()
	game.j_G.shutT = 0; game.j_G.tut = 99; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.meat = 0; game.j_G.hint = ""; game.j_G.hintT = 0.0; game.j_G.customers = []
	game.cut_fx.clear(); game.cut_marks.clear(); game.bicak_gecmis.clear(); game.bicak_aci = 0.0; game.bicak_son_y = -1.0
	game.controls.set_mode(mod)

func hareket(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.relative = Vector2.ZERO; game._input(mm)
	step(1)

func tur_say(tur: int) -> int:
	var n := 0
	for p in game.cut_fx:
		if int(p.k) == tur: n += 1
	return n

# tum dunya cizimi (eski PixelCanvas, 480x270): parcacik gorunurlugu icin
func tuval_ciz() -> Image:
	var canvas := preload("res://scripts/pixel_canvas.gd").new()
	canvas.width = 480; canvas.height = 270; canvas.ensure()
	var onceki: Variant = game.j_ctx
	game.j_ctx = canvas
	game.random_state = 777   # eski cizim rastgele sayiyi tuketir (doner parlamasi): her karede ayni tohum, yoksa ayni durum bile birkac piksel oynar
	game.f_drawPlay(game.j_G.t)
	game.j_ctx = onceki
	return canvas.image

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/doner-kesme-fx-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var cx: float = float(game.j_LAY.spit.cx)
	# ---- 1) dogum + sinir + omur
	fresh()
	hareket(Vector2(cx, 100))
	game.f_doSlice()
	check(game.cut_fx.size() > 0 and tur_say(0) > 0 and tur_say(1) > 0 and tur_say(2) > 0, "a real cut spawns steam, grease sparks and crumbs (%d / %d / %d)" % [tur_say(0), tur_say(1), tur_say(2)])
	check(game.cut_fx.size() <= game.FX_TAVAN, "one cut stays within the particle cap (%d)" % game.cut_fx.size())
	var ilk_x: float = game.kesim_ucu_x()
	var ilk_uc_y: float = game.bicak_y()
	var ucta := true
	for p in game.cut_fx:
		if absf(float(p.x) - ilk_x) > 6.0 or absf(float(p.y) - ilk_uc_y) > 6.0: ucta = false
	check(ucta, "the particles are born at the blade tip (%s, %s)" % [ilk_x, ilk_uc_y])
	for i in 30: game.fx_kes(cx, 100.0)
	check(game.cut_fx.size() == game.FX_TAVAN, "hammering cuts never exceeds the cap: exactly %d (got %d)" % [game.FX_TAVAN, game.cut_fx.size()])
	var yasayan := 0
	for i in 12:
		game.fx_guncelle(0.1)
		yasayan += game.cut_fx.size()
	check(game.cut_fx.is_empty(), "every particle expires within its lifetime (1.2 s later: %d left)" % game.cut_fx.size())
	game.fx_kes(cx, 100.0)
	var ilk_y: Array = []
	for p in game.cut_fx: ilk_y.append(float(p.y))
	game.fx_guncelle(0.05)
	var yukari := 0
	var asagi := 0
	for i in game.cut_fx.size():
		var p: Dictionary = game.cut_fx[i]
		if int(p.k) == 0 and float(p.y) < ilk_y[i]: yukari += 1       # buhar yukselir
		if int(p.k) == 2 and float(p.vy) > -20.0 and float(p.g) > 0.0: asagi += 1   # kirinti yercekimine uyar
	check(yukari >= 1 and asagi >= 1, "steam rises and crumbs fall (%d / %d)" % [yukari, asagi])
	# ---- 2) rastgele sayi dizisine dokunmaz + deterministik
	fresh()
	hareket(Vector2(cx, 100))
	var rs := int(game.random_state)
	for i in 5: game.fx_kes(cx, 100.0)
	game.fx_guncelle(0.1); game.draw_cut_fx()
	check(int(game.random_state) == rs, "the cut particles never touch the game RNG (random_state unchanged: %d vs %d)" % [rs, int(game.random_state)])
	game.fx_sayac = 0
	var a: Array = []
	for i in 40: a.append(game.fx_rnd())
	game.fx_sayac = 0
	var ayni := true
	var aralikta := true
	for i in 40:
		var v: float = game.fx_rnd()
		if v != a[i]: ayni = false
		if v < 0.0 or v >= 1.0: aralikta = false
	check(ayni and aralikta, "fx_rnd is deterministic and stays in [0, 1)")
	var cesit: Dictionary = {}
	for v in a: cesit[snappedf(v, 0.05)] = true
	check(cesit.size() >= 10, "and varied enough to scatter particles (%d distinct buckets)" % cesit.size())
	# ---- 3) bicak itmesi
	fresh()
	check(game.bicak_itme() == 0.0, "no thrust before any cut")
	hareket(Vector2(cx, 100))
	game.f_doSlice()
	check(game.cut_marks.size() == 1 and game.bicak_itme() == 0.0, "thrust starts at zero at the instant of the cut")
	var tepe := 0.0
	var olumsuz := true
	for yas in [0.02, 0.04, 0.06, 0.08, 0.10, 0.12, 0.14]:
		game.cut_marks[0].age = yas
		var v: float = game.bicak_itme()
		tepe = maxf(tepe, v)
		if v < 0.0 or v > game.ITME_PX + 0.0001: olumsuz = false
	check(olumsuz and tepe > game.ITME_PX * 0.9, "the blade pushes the doner up to %s px mid-cut (peak %s)" % [game.ITME_PX, tepe])
	game.cut_marks[0].age = game.ITME_SURE
	check(game.bicak_itme() == 0.0, "and is back to rest after %s s" % game.ITME_SURE)
	game.cut_marks[0].age = 0.3
	check(game.bicak_itme() == 0.0, "stays at rest while the slash fades")
	# ---- 4) egim
	var P: GDScript = load("res://scripts/platform_game.gd")
	check(P.egim_hedefi(0.0) == 0.0, "no tilt when the pointer is still")
	check(P.egim_hedefi(300.0) < 0.0 and P.egim_hedefi(-300.0) > 0.0, "tilt follows the vertical direction (down-stroke negative, up-stroke positive)")
	check(is_equal_approx(P.egim_hedefi(300.0), -P.egim_hedefi(-300.0)), "and is symmetric")
	check(is_equal_approx(P.egim_hedefi(1.0e6), -game.EGIM_MAX) and is_equal_approx(P.egim_hedefi(-1.0e6), game.EGIM_MAX), "huge speeds are clamped to +-%s rad" % game.EGIM_MAX)
	var el: Vector2 = game.uc_etrafinda(70.0, 100.0, -20.0, 0.0, P.egim_hedefi(300.0))
	check(el.y > 100.0 and el.x > 50.0 and el.x < 70.0, "down-stroke: the handle (left of the tip) swings BELOW the tip, the tip stays put (%s)" % el)
	check(game.uc_etrafinda(70.0, 100.0, 0.0, 0.0, 0.2) == Vector2(70.0, 100.0), "the tip is the pivot")
	fresh()
	hareket(Vector2(70, 60))
	for y in range(66, 140, 6): hareket(Vector2(70, y))           # saniyede ~360 px asagi
	check(game.bicak_aci < -0.03 and game.bicak_aci >= -game.EGIM_MAX - 0.0001, "dragging down tilts the blade (%s rad)" % game.bicak_aci)
	for i in 50: hareket(Vector2(70, 140))
	check(absf(game.bicak_aci) < 0.01, "and it levels out when the pointer stops (%s rad)" % game.bicak_aci)
	# ---- bicak izi: hizliyken olusur, durunca soner (tek bicak kurali icin yalniz HD'de cizilir)
	fresh()
	hareket(Vector2(70, 60))
	for y in range(66, 130, 6): hareket(Vector2(70, y))
	check(game.bicak_gecmis.size() >= 3 and game.bicak_gecmis.size() <= game.IZ_SAYI + 1, "a fast stroke leaves a short history for the ghost trail (%d)" % game.bicak_gecmis.size())
	for i in 20: hareket(Vector2(70, 130))
	check(game.bicak_gecmis.size() <= 1, "a stationary blade keeps no trail (%d)" % game.bicak_gecmis.size())
	# fare disinda: egim / iz yok
	fresh()
	hareket(Vector2(70, 60))
	for y in range(66, 130, 6): hareket(Vector2(70, y))
	hareket(Vector2(300, 120))
	for i in 40: hareket(Vector2(300, 120))
	check(absf(game.bicak_aci) < 0.01 and game.bicak_gecmis.is_empty(), "pointer away from the spit: no tilt, no trail")
	# ---- 5) dilimler bicagin ucundan cikar
	for mod in ["mouse", "touch"]:
		fresh(mod)
		if mod == "mouse": hareket(Vector2(78, 100))
		else:
			game.j_IN.x = 70.0; game.j_IN.y = 100.0
		game.j_G.flyMeat = []
		var onceki: float = float(game.j_G.meat)
		game.f_doSlice()
		var uc: float = game.kesim_ucu_x()
		var gelen: Array = game.j_G.flyMeat
		check(gelen.size() == int(float(game.j_G.meat) - onceki), "[%s] one strip per meat unit gained (%d strips for +%s)" % [mod, gelen.size(), float(game.j_G.meat) - onceki])
		var yakin := true
		var yayilim := false
		for f in gelen:
			if absf(float(f.x0) - uc) > 2.01 or absf(float(f.y0) - game.bicak_y()) > 4.01: yakin = false
		if gelen.size() >= 2 and not is_equal_approx(float(gelen[0].y0), float(gelen[1].y0)): yayilim = true
		check(yakin, "[%s] strips leave from the blade tip (x %s, y %s), not from the old fixed spot at the cone edge" % [mod, snappedf(uc, 0.1), snappedf(game.bicak_y(), 0.1)])
		check(gelen.size() < 2 or yayilim, "[%s] and fan out vertically so they stay readable" % mod)
		if mod == "touch": check(is_equal_approx(uc, cx - 8.0), "[touch] the tip is the fixed spot left of the cone")
		else: check(is_equal_approx(uc, clampf(78.0 - 5.0, cx - 16.0, cx + 14.0)), "[mouse] the tip follows the pointer (inside the cone: %s)" % uc)
		check(game.cut_marks.size() == 1 and is_equal_approx(float(game.cut_marks[0].x), uc), "[%s] the slash is anchored at the tip" % mod)
		check(float(game.j_G.meat) - onceki == 3.0, "[%s] stock gain unchanged (+3 meat per cut)" % mod)
	# kenara yakin: eski kesim hizasi bicakla 8 px ayrisiyordu; dilimler BICAGIN yuksekliginden cikmali
	fresh()
	hareket(Vector2(78, float(game.j_LAY.spit.bot)))
	game.j_G.flyMeat = []
	game.f_doSlice()
	var kenar_ok := true
	for f in game.j_G.flyMeat:
		if absf(float(f.y0) - game.bicak_y()) > 4.01: kenar_ok = false
	check(game.j_G.flyMeat.size() > 0 and kenar_ok, "strips leave from the BLADE height even at the bottom edge of the spit area")
	# ---- 6) dolu tepside sahte basari yok
	fresh()
	hareket(Vector2(cx, 100))
	game.j_G.meat = float(game.J.method(game.j_TUN, "meatCap", []))
	game.f_doSlice()
	check(game.cut_fx.is_empty() and game.cut_marks.is_empty(), "a full tray produces no particles and no slash")
	# ---- 7) kon titremesi
	fresh()
	hareket(Vector2(cx, 100))
	game.f_doSlice()
	var en_buyuk := 0.0
	for i in 8:
		game.j_G.t = float(game.j_G.t) + 0.0137   # step() oyun saatini ilerletmez; gercek karede f_frame ilerletir
		step(1)
		en_buyuk = maxf(en_buyuk, absf(game.spit_titresim))
		check(absf(game.spit_titresim) <= 0.8 + 0.0001, "cone jitter stays under 0.8 px (%s)" % game.spit_titresim)
	check(en_buyuk > 0.05, "the cone shudders right after a cut (peak %s px)" % en_buyuk)
	for i in 40:
		game.j_G.t = float(game.j_G.t) + 0.0137
		step(1)
	check(game.spit_titresim == 0.0, "and is still again soon after")
	# ---- 8) cizim
	fresh()
	hareket(Vector2(cx, 100))
	game.f_doSlice()
	for i in 4: step(1)
	var parcacikli := tuval_ciz()
	var yedek: Array = game.cut_fx.duplicate(true)
	check(yedek.size() > 0, "particles are alive a few frames after the cut (%d)" % yedek.size())
	game.cut_fx.clear()
	var parcacliksiz := tuval_ciz()
	var fark := 0
	for y in 270:
		for x in 480:
			if parcacikli.get_pixel(x, y) != parcacliksiz.get_pixel(x, y): fark += 1
	check(fark >= 3, "the particles are actually visible in the frame (%d pixels differ)" % fark)
	check(not game.f_hdBicakEgik(70.0, 100.0, 0.1, 0.0), "no tilted HD blade without the HD canvas (the old flat blade is used)")
	game.localization.f_setLang("tr")
	print("DONER KESME FX ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
