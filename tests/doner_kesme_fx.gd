# DONER KESME ANIMASYONU (birlesik surum; 19. tur cilasi + 20. tur yeniden tasarimi).
# Kullanici (20. tur, bicagin yukaridan asagi gectigi yeri isaretleyerek): "olmamis, kesme guzel degil, butun doneri kesme animasyonu kotu".
# Eski animasyon: bicak koninin YANINDAN hicbir seye degmeden suzuluyordu; ustune soluk diyagonal cizgi, cubuk gibi dilimler ve bicakla ilgisiz
# kivilcimlar biniyordu. Yeni animasyon TEK sey anlatir: bicak donerin YUZEYINE degerek gezer, gectigi yerde taze kesim yuzu (kon shader'inda
# "kesim bandi") acilir ve kapanir, yuzeyden et seritleri SOYULUP tepsiye ucar. SALT GORSEL: kesme kurali, hizi, stok ve oyunun rastgele sayi
# dizisi ayni kalir.
#  1) kesiste buhar / yag kivilcimi / kirinti bicagin ucundan dogar; sayi sinirli (FX_TAVAN), omrunu doldurunca temizlenir
#  2) parcaciklar oyunun rastgele ureticisine DOKUNMAZ ve deterministiktir
#  3) bicak kesiste doneri iter: 0 -> en cok ITME_PX -> 0
#  4) bicak egimi dikey hizi izler (asagi cekerken sap uctan asagida), EGIM_MAX ile sinirli, durunca duzelir
#  5) KONI GEOMETRISI: koni_sol_x silüetin sol kenari (kutleyle ve alta dogru daralir, donusle oynar); bicagin ucu bu yuzeye OTURUR (bicak_ucu)
#  6) KESIM BANDI: taze yuz bicagin gectigi satirda acilir, bicak gelmeden acilmaz, iyilesme suresinde kapanir; en cok 2 canli bant; shader'a gider
#  7) SOYULAN SERITLER: bicagin ucundan (fare / dokunma; ust uste binmeden, gecikmeli) ya da yol boyunca (gorunmeyen bicak); adet / stok ayni
#  8) SUPURME: bicagin gorunmedigi kesimde bicak tum doner boyunca YUZEYE degerek suzulur, kivilcim saçar, sonra kaybolur
#  9) TEMIZLIK: eski suzulen bicak / soluk diyagonal cizgi / bicakla ilgisiz parcacik YOK; dolu tepside hicbir sey dogmaz; bicak HER SEYIN USTUNDE (Baba'nin portresi dahil)
# 10) kon kesisten sonra kisa titrer ve durur; cizim: parcaciklar gorunur, henuz soyulmamis (t < 0) serit cizilmez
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
	game.j_G.flyMeat = []; game.j_G.spit.rot = 0.0; game.j_G.spit.mass = 1.0
	game.cut_fx.clear(); game.cut_marks.clear(); game.kesimler.clear(); game.kesim_bantlari = []
	game.bicak_aci = 0.0; game.bicak_son_y = -1.0; game.kesim_yon = 1.0
	game.controls.set_mode(mod)
	game.j_IN.down = false

func hareket(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.relative = Vector2.ZERO; game._input(mm)
	step(1)

# hareketle kendiliginden tetiklenen kesimleri sil (bir sonraki durum temiz baslasin)
func temizle() -> void:
	game.kesimler.clear(); game.kesim_bantlari = []; game.cut_fx.clear(); game.cut_marks.clear(); game.j_G.flyMeat = []; game.j_G.meat = 0.0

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

func piksel_fark(a: Image, b: Image) -> int:
	var n := 0
	for y in 270:
		for x in 480:
			if a.get_pixel(x, y) != b.get_pixel(x, y): n += 1
	return n

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/doner-kesme-fx-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var cx: float = float(game.j_LAY.spit.cx)
	var top: float = float(game.j_LAY.spit.top)
	var bot: float = float(game.j_LAY.spit.bot)
	# ---- 1) dogum + sinir + omur
	fresh()
	hareket(Vector2(cx, 100)); temizle()
	var ps0: int = game.j_PS.size()
	game.f_doSlice()
	check(game.cut_fx.size() > 0 and tur_say(0) > 0 and tur_say(1) > 0 and tur_say(2) > 0, "a real cut spawns steam, grease sparks and crumbs (%d / %d / %d)" % [tur_say(0), tur_say(1), tur_say(2)])
	check(game.cut_fx.size() <= game.FX_TAVAN, "one cut stays within the particle cap (%d)" % game.cut_fx.size())
	check(game.j_PS.size() == ps0, "the old centre-of-cone chips of the base cut are gone (particle list %d -> %d)" % [ps0, game.j_PS.size()])
	var uc: Vector2 = game.bicak_ucu()
	var ucta := true
	var buhar_yolda := true
	for p in game.cut_fx:
		if int(p.k) == 0:      # buhar: taze yuzun (bicagin gectigi yolun) ustunden yukselir
			if absf(float(p.x) - uc.x) > 6.0 or absf(float(p.y) - uc.y) > game.KESIM_UZUNLUK + 6.0: buhar_yolda = false
		elif absf(float(p.x) - uc.x) > 6.0 or absf(float(p.y) - uc.y) > 6.0: ucta = false
	check(ucta, "sparks and crumbs are born at the blade tip (%s)" % uc)
	check(buhar_yolda, "steam rises from the fresh face along the blade's path")
	for i in 30: game.fx_kes(cx, 100.0)
	check(game.cut_fx.size() == game.FX_TAVAN, "hammering cuts never exceeds the cap: exactly %d (got %d)" % [game.FX_TAVAN, game.cut_fx.size()])
	for i in 12: game.fx_guncelle(0.1)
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
	hareket(Vector2(cx, 100)); temizle()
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
	hareket(Vector2(cx, 100)); temizle()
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
	check(game.kesim_yon > 0.0, "and the cut direction follows the stroke (down)")
	for i in 50: hareket(Vector2(70, 140))
	check(absf(game.bicak_aci) < 0.01, "and it levels out when the pointer stops (%s rad)" % game.bicak_aci)
	fresh()
	hareket(Vector2(70, 150))
	for y in range(144, 70, -6): hareket(Vector2(70, y))
	check(game.kesim_yon < 0.0 and game.bicak_aci > 0.03, "an up-stroke flips the cut direction and tilts the other way (%s, %s rad)" % [game.kesim_yon, game.bicak_aci])
	fresh()
	hareket(Vector2(70, 60))
	for y in range(66, 130, 6): hareket(Vector2(70, y))
	hareket(Vector2(300, 120))
	for i in 40: hareket(Vector2(300, 120))
	check(absf(game.bicak_aci) < 0.01, "pointer away from the spit: no tilt")
	# ---- 5) koni geometrisi: silüet + bicagin ucu yuzeye oturur
	fresh()
	var h: float = bot - top
	var orta: float = game.koni_sol_x(top + h * 0.4)
	check(orta < cx - 16.0 and orta > cx - 21.0, "the cone's left edge at mid height is ~19 px left of the axis (%s vs %s)" % [orta, cx])
	var ust: float = game.koni_sol_x(top + h * 0.03)
	check(ust > orta + 3.0 and ust < cx - 8.0, "the top shoulder is narrower than the middle (%s vs %s)" % [ust, orta])
	var alt: float = game.koni_sol_x(top + h * 0.95)
	check(alt > cx - 8.0 and alt < cx - 0.4, "and the bottom tapers to a point (%s)" % alt)
	game.j_G.spit.mass = 0.5
	var ince: float = game.koni_sol_x(top + h * 0.4)
	check(ince > orta + 2.0, "a smaller doner (half the meat) has its edge closer to the axis (%s vs %s)" % [ince, orta])
	game.j_G.spit.mass = 1.0
	var kenarlar: Dictionary = {}
	for r in [0.0, 0.8, 1.6, 2.4, 3.2, 4.0, 4.8, 5.6]:
		game.j_G.spit.rot = r
		kenarlar[snappedf(game.koni_sol_x(top + h * 0.4), 0.05)] = true
	check(kenarlar.size() >= 2, "the silhouette shifts as the doner rotates (%d distinct left edges)" % kenarlar.size())
	game.j_G.spit.rot = 0.0
	# bicagin ucu: imlec donerin neresinde olursa olsun YUZEYE oturur (silüet + taze yuz + bastirma + itme)
	for p in [Vector2(cx, 70), Vector2(cx - 12, 100), Vector2(cx + 10, 140), Vector2(cx - 20, 170)]:
		fresh(); hareket(p); temizle(); game.cut_marks.clear()
		var u: Vector2 = game.bicak_ucu()
		var sx: float = game.koni_sol_x(u.y)
		check(u.is_finite() and u.x >= sx + 0.99 and u.x <= sx + game.KESIM_DERIN + 3.0 + game.ITME_PX + 0.01, "the blade tip rests on the doner surface for the pointer at %s (tip %s, edge %s)" % [p, u, sx])
		check(is_equal_approx(u.y, clampf(p.y, top + 8.0, bot - 12.0)), "and at the pointer's height (%s)" % u.y)
		check(str(game.bicak_durumu().tur) == "fare", "the blade kind is 'fare' while the mouse is over the spit")
	fresh(); hareket(Vector2(300, 120))
	check(game.bicak_ucu() == Vector2.INF and game.bicak_durumu().is_empty(), "no blade at all while the pointer is away and nothing is being cut")
	# kesimden sonra bicagin ucu acilan oyugun DIBINDE durur (taze yuzun icinde asili degil, koniyi delmez)
	fresh(); hareket(Vector2(46.0, 105)); temizle()      # imlec koninin SOL kenarinda: bastirma payi yok, ucun konumu yalniz yuzey + oyuk
	game.kesim_yon = 1.0
	game.f_doSlice()
	var dip: Vector2 = game.bicak_ucu()
	check(game.kesim_derin_y(dip.y) >= 2.0, "the fresh face is open at the blade row right after the cut (%s px)" % game.kesim_derin_y(dip.y))
	check(dip.x >= game.koni_sol_x(dip.y) + game.kesim_derin_y(dip.y) - 0.01, "so the blade tip rests at the bottom of the open groove (tip %s, edge %s + %s)" % [dip.x, game.koni_sol_x(dip.y), game.kesim_derin_y(dip.y)])
	# ---- 6) kesim bandi (taze yuz)
	fresh()
	var kb := {"ty0": 0.2, "ty1": 0.6, "t": 0.05, "sure": 0.10, "yon": 1.0, "derin": 5.0, "iyilesme": 0.34, "supurme": false}
	check(game.kesim_derin(kb, 0.1) == 0.0 and game.kesim_derin(kb, 0.7) == 0.0, "no fresh face outside the band")
	check(game.kesim_derin(kb, 0.52) == 0.0, "rows the blade has not reached yet stay closed (%s)" % game.kesim_derin(kb, 0.52))
	check(game.kesim_derin(kb, 0.32) > 3.0, "rows the blade just passed are open (%s px)" % game.kesim_derin(kb, 0.32))
	var ku: Dictionary = kb.duplicate(); ku.yon = -1.0
	check(game.kesim_derin(ku, 0.52) > 3.0 and game.kesim_derin(ku, 0.28) == 0.0, "an up-stroke opens from the bottom (%s / %s)" % [game.kesim_derin(ku, 0.52), game.kesim_derin(ku, 0.28)])
	kb.t = 0.10
	check(game.kesim_derin(kb, 0.4) > game.kesim_derin(kb, 0.21) + 1.5, "the face is deepest in the middle and thins out at the ends (%s vs %s)" % [game.kesim_derin(kb, 0.4), game.kesim_derin(kb, 0.21)])
	var onceki_d: float = game.kesim_derin(kb, 0.4)
	kb.t = 0.22
	check(game.kesim_derin(kb, 0.4) < onceki_d, "the face closes over time (%s -> %s)" % [onceki_d, game.kesim_derin(kb, 0.4)])
	kb.t = 0.10 + 0.34
	var kapali := true
	for ty in [0.2, 0.3, 0.4, 0.5, 0.6]:
		if game.kesim_derin(kb, ty) != 0.0: kapali = false
	check(kapali, "and is fully closed after the healing time")
	# canli bant sayisi + shader'a giden liste
	fresh(); hareket(Vector2(cx, 100)); temizle()
	game.f_doSlice()
	check(game.kesimler.size() == 1 and game.kesim_bantlari.size() == 1, "a cut opens one live band and hands it to the shader (%d / %d)" % [game.kesimler.size(), game.kesim_bantlari.size()])
	var bn: Dictionary = game.kesim_bantlari[0]
	check(float(bn.ty0) >= 0.0 and float(bn.ty1) <= 1.0 and float(bn.ty1) > float(bn.ty0) and float(bn.derin) == game.KESIM_DERIN and float(bn.iyilesme) == game.KESIM_IYILESME, "the exported band is a valid row range with the face depth and healing time (%s)" % bn)
	game.j_G.meat = 0.0; game.f_doSlice(); game.j_G.meat = 0.0; game.f_doSlice()
	check(game.kesimler.size() == 2 and game.kesim_bantlari.size() == 2, "never more than two live bands, however fast the cuts (%d)" % game.kesimler.size())
	game.kesim_guncelle(2.0)
	check(game.kesimler.is_empty() and game.kesim_bantlari.is_empty(), "every band is gone once healed")
	# kenara yakin kesimde taze yuz (hareket yonunde bicagin ARKASINDA) yeterince uzun gorunur; arkasinda yer yoksa (en ustte asagi / en altta yukari
	# cekis) yuz kisa kalir ama gecerli aralikta durur (bicagin onunde yuz acilmaz)
	for durum in [[top + 2.0, 1.0, false], [bot - 2.0, 1.0, true], [top + 2.0, -1.0, true], [bot - 2.0, -1.0, false]]:
		fresh(); hareket(Vector2(cx, float(durum[0]))); temizle()
		game.kesim_yon = float(durum[1])
		game.f_doSlice()
		var kk: Dictionary = game.kesim_bantlari[0]
		var uzun: float = (float(kk.ty1) - float(kk.ty0)) * float(game.koni_geo().h)
		check(float(kk.ty0) >= 0.0 and float(kk.ty1) <= 1.0 and uzun > 0.0, "the fresh face stays inside the doner at the edge (pointer y %s, direction %s)" % [durum[0], durum[1]])
		if bool(durum[2]): check(uzun >= 27.9, "and is long enough to read when there is room behind the blade (%s px, pointer y %s, direction %s)" % [uzun, durum[0], durum[1]])
	# yeni gun yarim kalmis bandi tasimaz
	fresh(); hareket(Vector2(cx, 100)); temizle(); game.f_doSlice()
	game.f_startDay()
	check(game.kesimler.is_empty() and game.kesim_bantlari.is_empty() and game.cut_fx.is_empty(), "a new day starts without the old day's half-healed cut")
	# ---- 7) soyulan seritler
	for mod in ["mouse", "touch"]:
		fresh(mod)
		if mod == "mouse": hareket(Vector2(78, 100))
		else:
			game.j_IN.x = 70.0; game.j_IN.y = 100.0; game.j_IN.down = true
		temizle()
		var onceki: float = float(game.j_G.meat)
		game.f_doSlice()
		var tip: Vector2 = game.bicak_ucu()
		var gelen: Array = game.j_G.flyMeat
		check(gelen.size() == int(float(game.j_G.meat) - onceki), "[%s] one strip per meat unit gained (%d strips for +%s)" % [mod, gelen.size(), float(game.j_G.meat) - onceki])
		check(str(game.bicak_durumu().tur) == ("fare" if mod == "mouse" else "tut"), "[%s] the visible blade kind (%s)" % [mod, game.bicak_durumu().get("tur", "")])
		var yakin := true
		for f in gelen:
			if absf(float(f.x0) - tip.x) > 1.01 or absf(float(f.y0) - tip.y) > 6.01: yakin = false
		check(yakin, "[%s] strips peel off at the blade tip (%s), not from the old fixed spot at the cone edge" % [mod, tip])
		var yayilim := gelen.size() < 2 or (not is_equal_approx(float(gelen[0].y0), float(gelen[1].y0)))
		check(yayilim, "[%s] and are spaced vertically so they stay readable" % mod)
		var sirali := true
		for i in range(1, gelen.size()):
			if float(gelen[i].baslat) <= float(gelen[i - 1].baslat): sirali = false
		check(sirali and float(gelen[0].baslat) == 0.0 and float(gelen[gelen.size() - 1].baslat) > 0.0, "[%s] and leave one after another, not all at once (start delay: %s)" % [mod, gelen.map(func(f): return snappedf(float(f.baslat), 0.01))])
		var zaman_ok := true
		for f in gelen:
			if float(f.t) != 0.0 or float(f.sp) < 1.15 or float(f.sp) > 1.5: zaman_ok = false
		check(zaman_ok, "[%s] the game's own flight timeline (t, sp) is untouched: landing moment, tray flash and the landing burst's RNG draws stay as in the base game" % mod)
		check(game.cut_marks.size() == 1 and is_equal_approx(float(game.cut_marks[0].x), tip.x), "[%s] the cut mark is anchored at the tip" % mod)
		check(float(game.j_G.meat) - onceki == 3.0, "[%s] stock gain unchanged (+3 meat per cut)" % mod)
		var kosul: bool = float(gelen[0].sz) >= 1.35 and float(gelen[0].sz) <= 1.75
		check(kosul, "[%s] strips are chunky (size %s), not thin sticks" % [mod, gelen[0].sz])
	# parmak bastirmadan dokunma modunda bicak gorunmez: kesim suzulur
	fresh("touch"); game.j_IN.x = 70.0; game.j_IN.y = 100.0; game.j_IN.down = false
	check(game.bicak_ucu() == Vector2.INF, "touch without a finger down shows no blade")
	# kenara yakin: serit yuksekligi bicagin yuksekliginde
	fresh()
	hareket(Vector2(78, bot)); temizle()
	game.f_doSlice()
	var tip2: Vector2 = game.bicak_ucu()
	var kenar_ok := true
	for f in game.j_G.flyMeat:
		if absf(float(f.y0) - tip2.y) > 6.01: kenar_ok = false
	check(game.j_G.flyMeat.size() > 0 and kenar_ok, "strips leave from the BLADE height even at the bottom edge of the spit area")
	# ---- 8) supurme: bicagin gorunmedigi kesim
	fresh()
	hareket(Vector2(300, 120)); temizle()
	game.f_doSlice()
	check(game.kesimler.size() == 1 and bool(game.kesimler[0].supurme), "a cut with no visible blade (shortcut / auto cutter) sweeps the whole doner")
	check(float(game.kesimler[0].ty0) < 0.12 and float(game.kesimler[0].ty1) > 0.8, "and covers (almost) the full height (%s .. %s)" % [game.kesimler[0].ty0, game.kesimler[0].ty1])
	check(str(game.bicak_durumu().get("tur", "")) == "supurme", "the sweeping blade is shown")
	var ys: Array = []
	var yuzeyde := true
	for i in 7:
		var d: Dictionary = game.bicak_durumu()
		if d.is_empty(): break
		ys.append(float(d.y))
		var sx2: float = game.koni_sol_x(float(d.y))
		if float(d.x) < sx2 + 0.99 or float(d.x) > sx2 + game.KESIM_DERIN + 0.51: yuzeyde = false
		game.kesim_guncelle(game.KESIM_SUPURME / 6.0)
	var iniyor := ys.size() >= 6
	for i in range(1, ys.size()):
		if ys[i] <= ys[i - 1]: iniyor = false
	check(iniyor and yuzeyde, "the sweeping blade descends ALONG the doner surface, touching it (%d samples, on surface: %s)" % [ys.size(), yuzeyde])
	check(game.cut_fx.size() > 0 and tur_say(1) > 0, "and sheds sparks on the way (%d particles)" % game.cut_fx.size())
	game.kesim_guncelle(0.25)
	check(game.bicak_durumu().is_empty(), "the blade disappears after the sweep")
	game.kesim_guncelle(1.0)
	check(game.kesimler.is_empty() and game.kesim_bantlari.is_empty(), "and the band heals completely")
	# supurmede seritler yol boyunca soyulur (hepsi gecikmeli)
	fresh(); hareket(Vector2(300, 120)); temizle()
	game.f_doSlice()
	var sg: Array = game.j_G.flyMeat
	var yolda := sg.size() == 3
	var onceki_y := -1.0
	var onceki_b := 0.0
	for f in sg:
		var sx3: float = game.koni_sol_x(float(f.y0))
		if float(f.x0) < sx3 - 0.01 or float(f.x0) > sx3 + game.KESIM_DERIN + 2.01: yolda = false
		if float(f.y0) <= onceki_y or float(f.baslat) <= onceki_b or float(f.t) != 0.0: yolda = false
		onceki_y = float(f.y0); onceki_b = float(f.baslat)
	check(yolda, "an unseen cut peels its strips at successive heights along the surface, each starting later (y0 / start delay: %s)" % [sg.map(func(f): return Vector2(snappedf(float(f.y0), 0.1), snappedf(float(f.baslat), 0.01)))])
	# ---- 9) temizlik: eski suzulen bicak, diyagonal cizgi, bicakla ilgisiz parcaciklar yok
	fresh()
	var bos := preload("res://scripts/pixel_canvas.gd").new()
	bos.width = 480; bos.height = 270; bos.ensure()
	var tuval := preload("res://scripts/pixel_canvas.gd").new()
	tuval.width = 480; tuval.height = 270; tuval.ensure()
	var onceki_ctx: Variant = game.j_ctx
	game.j_ctx = tuval
	var donus: Variant = game.f_drawSpitCutKnife(60.0, 100.0, 0.0)
	game.j_ctx = onceki_ctx
	check(donus == null and piksel_fark(bos.image, tuval.image) == 0, "the old gliding knife beside the cone is gone (nothing drawn)")
	game.cut_marks.append({"age": 0.0, "y": 100.0, "amount": 3, "x": 50.0})
	game.j_ctx = tuval
	game.draw_cut_feedback()
	game.j_ctx = onceki_ctx
	var disarida := 0
	var kutu := Rect2(cx - 41.0, 100.0 - 26.0 - 1.0, 24.0, 16.0)       # yalniz "+N" rozeti
	for y in 270:
		for x in 480:
			if tuval.image.get_pixel(x, y).a > 0.0 and not kutu.has_point(Vector2(x, y)): disarida += 1
	check(disarida == 0, "a cut leaves only the +N badge as a flat overlay: no pale diagonal slash line (%d stray pixels)" % disarida)
	fresh(); hareket(Vector2(cx, 100)); temizle()
	game.j_G.spit.sliceT = 1.0
	var ps_once: int = game.j_PS.size()
	tuval_ciz()
	check(game.j_PS.size() == ps_once, "drawing the cone right after a cut adds no legacy white sparks (%d -> %d)" % [ps_once, game.j_PS.size()])
	game.j_G.spit.sliceT = 0.0
	# bicak HER SEYIN USTUNDE (21. tur): Baba'nin portresinin uzerinden de cizilir (eski cizim, 480x270 kanvas)
	game.j_G.up = {"uncle": 1.0}
	fresh(); game.j_G.up = {"uncle": 1.0}
	hareket(Vector2(300, 120)); temizle()
	var bicaksiz := tuval_ciz()
	hareket(Vector2(cx - 8.0, 150.0)); temizle()
	game.cut_fx.clear()
	var bicakli := tuval_ciz()
	var u2: Dictionary = game.j_ST.uncle
	var portre := Rect2i(int(u2.x), int(u2.y), int(u2.w), int(u2.h))
	var ustte := 0
	for y in range(portre.position.y, portre.end.y):
		for x in range(portre.position.x, portre.end.x):
			if bicaksiz.get_pixel(x, y) != bicakli.get_pixel(x, y): ustte += 1
	check(float(game.bicak_ucu().y) > float(u2.y) and ustte >= 40, "the blade is drawn above Father's portrait: it changes the portrait's pixels (%d px, tip y %s, portrait y %s)" % [ustte, game.bicak_ucu().y, u2.y])
	check(not game.has_method("bicak_kirpma"), "no portrait clipping remains (the knife layer is topmost)")
	# alttaki bir kesimde "+N" rozeti Baba'nin portre cercevesinin ustune binmez
	var bos2 := preload("res://scripts/pixel_canvas.gd").new()
	bos2.width = 480; bos2.height = 270; bos2.ensure()
	var onceki_ctx2: Variant = game.j_ctx
	game.j_ctx = bos2
	game.cut_marks.clear(); game.cut_fx.clear()
	game.cut_marks.append({"age": 0.0, "y": 150.0, "amount": 3, "x": 50.0})
	game.draw_cut_feedback()
	game.j_ctx = onceki_ctx2
	var rozet_portrede := 0
	for y in range(portre.position.y, portre.end.y):
		for x in range(portre.position.x, portre.end.x):
			if bos2.image.get_pixel(x, y).a > 0.0: rozet_portrede += 1
	check(rozet_portrede == 0, "the +N badge of a low cut stays off Father's portrait frame (%d px inside it)" % rozet_portrede)
	# ---- 6b) dolu tepside sahte basari yok
	fresh()
	hareket(Vector2(cx, 100)); temizle()
	game.j_G.meat = float(game.J.method(game.j_TUN, "meatCap", []))
	game.f_doSlice()
	check(game.cut_fx.is_empty() and game.cut_marks.is_empty() and game.kesimler.is_empty() and game.kesim_bantlari.is_empty() and game.j_G.flyMeat.is_empty(), "a full tray produces no particles, no slash, no band and no strips")
	# ---- 10) kon titremesi
	fresh()
	hareket(Vector2(cx, 100)); temizle()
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
	# ---- cizim
	fresh()
	hareket(Vector2(cx, 100)); temizle()
	game.f_doSlice()
	for i in 4: step(1)
	var parcacikli := tuval_ciz()
	var yedek: Array = game.cut_fx.duplicate(true)
	check(yedek.size() > 0, "particles are alive a few frames after the cut (%d)" % yedek.size())
	game.cut_fx.clear()
	var parcacliksiz := tuval_ciz()
	check(piksel_fark(parcacikli, parcacliksiz) >= 3, "the particles are actually visible in the frame (%d pixels differ)" % piksel_fark(parcacikli, parcacliksiz))
	# henuz soyulmamis serit (t < 0) cizilmez; soyulmus olan cizilir
	fresh(); hareket(Vector2(cx, 100)); temizle()
	game.f_doSlice()
	var serit: Dictionary = game.j_G.flyMeat[0].duplicate()
	game.j_G.flyMeat = []; game.cut_fx.clear(); game.cut_marks.clear(); game.kesimler.clear(); game.kesim_bantlari = []
	var cizimsiz := tuval_ciz()
	serit.t = 0.2; serit.baslat = 0.4; serit.x0 = 100.0; serit.y0 = 100.0; serit.x1 = 110.0; serit.y1 = 120.0      # kisa yol: yanlislikla cizilse bile kare icinde kalir
	game.j_G.flyMeat = [serit.duplicate()]
	var bekleyen := tuval_ciz()
	check(piksel_fark(cizimsiz, bekleyen) == 0, "a strip that has not been peeled yet (t < its start delay) is not drawn (%d pixels differ)" % piksel_fark(cizimsiz, bekleyen))
	serit.t = 0.5; serit.baslat = 0.0
	game.j_G.flyMeat = [serit.duplicate()]
	var ucan := tuval_ciz()
	check(piksel_fark(cizimsiz, ucan) >= 4, "while a peeled strip in flight is drawn (%d pixels)" % piksel_fark(cizimsiz, ucan))
	# gorsel ilerleme: oyunun t'sinden turetilir, inis ani (t = 1) degismez
	check(P.serit_ilerleme({"t": 0.2, "baslat": 0.4}) == -1.0, "a strip is hidden until its start delay has passed")
	check(is_equal_approx(P.serit_ilerleme({"t": 0.7, "baslat": 0.4}), 0.5), "then flies the remaining timeline (t 0.7 of delay 0.4 -> halfway)")
	check(P.serit_ilerleme({"t": 1.0, "baslat": 0.4}) == 1.0 and P.serit_ilerleme({"t": 1.3, "baslat": 0.4}) == 1.0, "and arrives exactly when the game lands it (t = 1)")
	check(is_equal_approx(P.serit_ilerleme({"t": 0.3}), 0.3) and P.serit_ilerleme({"t": 0.0}) == 0.0, "without a delay the progress is the game's t (as the old drawing)")
	check(not game.f_hdBicakEgik(70.0, 100.0, 0.1, 0.0), "no tilted HD blade without the HD canvas (the old flat blade is used)")
	check(not game.f_ucanEtHD(game.j_G.t), "and no HD strip drawing without the HD canvas (the old strip drawing is used)")
	# ---- 11) SAFLIK: animasyon oyunun zamanini / rastgele sayisini degistirmez (tohumlu oyun / botlar kaymaz)
	# Ayni betik iki oyunda kosulur: animasyonlu platform_game ve animasyonsuz taban (order_flow). Kesimler, serit inisleri (inista tepsi parlamasi +
	# ses + patlama oyunun rastgele sayisini tuketir), efektler ve cizim 700 kare: rastgele sayi, stok, ucan dilim sayisi, tepsi durumu ayni gitmeli.
	for tohum in [11, 4242]:
		var izler: Array = []
		for sinif in ["res://scripts/order_flow.gd", "res://scripts/platform_game.gd"]:
			var g2: Node = load(sinif).new()
			g2.storage.path = "res://artifacts/doner-kesme-fx-saflik.json"; g2.storage.values = {}
			root.add_child(g2); g2.set_process(false); g2.j_MUTED = true
			g2.localization.f_setLang("tr")
			g2.f_startDay()
			g2.random_state = tohum
			g2.j_G.tut = 99; g2.j_G.shutT = 0; g2.j_G.spawnT = 10000; g2.j_G.timeLeft = 10000; g2.j_G.customers = []
			g2.j_IN.x = 300.0; g2.j_IN.y = 200.0
			var iz: Array = []
			for kare in 700:
				if kare % 37 == 5:
					g2.j_G.meat = 0.0
					g2.f_doSlice()
				g2.advance(1.0 / 60)
				if kare % 25 == 24: iz.append([g2.random_state, snappedf(float(g2.j_G.meat), 0.001), g2.j_G.flyMeat.size(), JSON.stringify(g2.j_G.fxTray)])
			izler.append(iz)
			g2.free()
		check(izler[0] == izler[1], "seed %d: the cut animation changes neither the game's random numbers nor stock nor landing moments (base vs animated, 700 frames; first mismatch at sample %s)" % [tohum, str(izler[0].size() if izler[0] == izler[1] else (range(izler[0].size()).filter(func(i): return izler[0][i] != izler[1][i]) + [-1])[0])])
	game.localization.f_setLang("tr")
	print("DONER KESME FX ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
