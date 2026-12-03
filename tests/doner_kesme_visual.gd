# DONER KESME ANIMASYONU, GPU PIKSELLERI (birlesik surum, 20. tur). Kullanici: "olmamis, kesme guzel degil, butun doneri kesme animasyonu kotu".
# Mantik kilidi: tests/doner_kesme_fx.gd. Bu test GERCEK GPU tuvalinde (HD kon shader'i, HD bicak, HD seritler) pikselleri olcer; oyun donuk:
# yalniz advance(0) ile cizilir, kesim durumu elle ve kesim_guncelle() ile surulur (kon donmez, kareler arasi tek fark kesimdir).
#  1) taze yuz: kesimden hemen sonra bicagin gectigi satirlarda donerin sol kenarinda acik et pikselleri belirir; iyilesme suresi dolunca kare
#     kesimsiz kareye BIREBIR doner (artik yok)
#  2) supurme: bicak gorunmeyen kesimde taze yuz bicagin GECTIGI yerde acilir: sup. ortasinda ustte acik, bicagin henuz gelmedigi altta kapali
#  3) bicak yuzeye DEGER: fare bicaginin ucu (duz ve egik) donerin sol kenarina degen noktada biter (havada asili degil, koniyi delmez)
#  4) bicak Baba'nin portresinin ARKASINDAN cikar: portre alanindaki hicbir piksel bicakla degismez
#  5) soyulan seritler cizilir (ucusta) ve henuz soyulmamis (t < baslat) serit cizilmez
#  6) eski suzulen bicak (kesimden sonra koninin yaninda yukaridan asagi gecen) cizilmez
#   godot --path . --script tests/doner_kesme_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func goruntu() -> Image:
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

# gunu kurar: doner tam, donus sabit, hicbir musteri / tepsi karisikligi yok
func hazirla() -> void:
	g.random_state = 123456
	g.session_system.f_resetProgress()
	g.j_G.prologueSeen = true
	g.f_startDay()
	var G: Dictionary = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.meat = 0; G.flyMeat = []
	G.spit.mass = 1.0; G.spit.rot = 1.0; G.spit.sliceT = 0.0
	g.j_BSQ.kuyruk = []
	g.j_PS.clear()
	g.controls.set_mode("mouse")
	g.mouse_in_game = true
	g.cut_fx.clear(); g.cut_marks.clear(); g.kesimler.clear(); g.kesim_bantlari = []
	g.bicak_aci = 0.0; g.spit_titresim = 0.0

func uzakta() -> void:
	g.j_IN.x = 300.0; g.j_IN.y = 120.0

# donuk kareyi cizer ve goruntuyu verir
func ciz() -> Image:
	g.random_state = 777
	g.j_G.spit.sliceT = 0.0
	g.spit_titresim = 0.0
	g.advance(0.0)
	await process_frame
	return await goruntu()

func fark(a: Image, b: Image, r: Rect2i, esik: float = 0.02) -> int:
	var n := 0
	var p := r.intersection(Rect2i(0, 0, 960, 540))
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik: n += 1
	return n

# taze kesim yuzunun acik "ic et" tonu (doku kenari koyu kahve, sol yuz kademeleri r < 0.8): r yuksek, g / b orta
func acik_et(c: Color) -> bool:
	return c.r > 0.85 and c.g > 0.55 and c.b > 0.35 and c.r - c.b > 0.2

func acik_say(img: Image, r: Rect2i) -> int:
	var n := 0
	var p := r.intersection(Rect2i(0, 0, 960, 540))
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			if acik_et(img.get_pixel(x, y)): n += 1
	return n

# celik (bicak) rengi: gri-beyaz (duvar mavi, doner turuncu)
func celik(c: Color) -> bool:
	return c.r > 0.55 and absf(c.r - c.b) < 0.12 and absf(c.g - c.b) < 0.12

# satirda donerin en soldaki turuncu / kahve pikseli (HD x), yoksa -1
func doner_sol_x(img: Image, y: int, x0: int, x1: int) -> int:
	for x in range(x0, x1):
		var c: Color = img.get_pixel(x, y)
		if c.r > c.b + 0.12 and c.r > 0.25 and c.r > c.g: return x
	return -1

func sol_pencere(ya: float, yb: float) -> Rect2i:
	return Rect2i(2 * 44, int(2.0 * ya), 2 * 16, int(2.0 * (yb - ya)))

func run() -> void:
	root.size = Vector2i(960, 540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(960, 540)
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	g = shell.game
	g.set_process(false)
	g.set_process_input(false)
	shell.set_process_input(false)
	shell.set_process_unhandled_input(false)
	g.j_MUTED = true
	g.localization.f_setLang("tr")
	await process_frame
	check(g.hd_acik and g.hd_gpu(), "HD acik, GPU tuvali var")
	var cx: float = float(g.j_LAY.spit.cx)
	# ---- 1) taze yuz acilir ve kapanir
	hazirla(); uzakta()
	var A: Image = await ciz()
	g.j_IN.x = cx; g.j_IN.y = 110.0
	g.f_doSlice()
	var k: Dictionary = g.kesimler[0]
	var ust: float = float(g.koni_geo().top)
	var h: float = float(g.koni_geo().h)
	var ya: float = ust + float(k.ty0) * h
	var yb: float = ust + float(k.ty1) * h
	g.j_G.flyMeat = []; g.cut_fx.clear(); g.cut_marks.clear()
	g.kesim_guncelle(0.05)
	uzakta()
	var B: Image = await ciz()
	var pen := sol_pencere(ya, yb)
	check(g.kesim_bantlari.size() == 1, "a live band is exported to the shader")
	check(acik_say(A, pen) < 3, "no pale cut face before the cut (%d)" % acik_say(A, pen))
	check(acik_say(B, pen) >= 40, "after the cut a pale fresh face runs down the cone's left edge where the blade passed (%d px in rows %d..%d)" % [acik_say(B, pen), int(ya), int(yb)])
	# (koni govdesi shader TIME'i ile oyun durmusken de oynar: yag isiltisi, isitici parlamasi; olcum pencereleri yalniz sol kenar / sabit alanlar)
	var ustte := sol_pencere(ya - 24.0, ya - 3.0)
	var altta := sol_pencere(yb + 3.0, yb + 24.0)
	check(fark(A, B, ustte) == 0 and fark(A, B, altta) == 0, "the face opens only where the blade passed: the edge above and below the band is untouched (%d / %d px)" % [fark(A, B, ustte), fark(A, B, altta)])
	# iyilesme: taze yuz zamanla kapanir: 0,25 sn sonra (iyilesme suresi 0,34 sn) acik et sayisi yariya iner
	g.kesim_guncelle(0.25)
	var B2: Image = await ciz()
	check(acik_say(B2, pen) < acik_say(B, pen) * 0.5, "the fresh face closes up while healing (%d px -> %d px)" % [acik_say(B, pen), acik_say(B2, pen)])
	g.kesim_guncelle(1.0)
	var C: Image = await ciz()
	var kenar_tum := Rect2i(2 * 30, 2 * 60, 2 * 32, 2 * 110)
	check(fark(A, C, kenar_tum) == 0, "once healed the cone's edge is pixel-identical to the uncut frame (%d px differ)" % fark(A, C, kenar_tum))
	# ---- 2) supurme: taze yuz bicagin gectigi yerde acilir
	hazirla(); uzakta()
	var A2: Image = await ciz()
	g.f_doSlice()
	g.j_G.flyMeat = []; g.cut_fx.clear(); g.cut_marks.clear()
	var ks: Dictionary = g.kesimler[0]
	var ya2: float = ust + float(ks.ty0) * h
	var yb2: float = ust + float(ks.ty1) * h
	g.kesim_guncelle(float(ks.sure) * 0.4)
	var S: Image = await ciz()
	var ust_pen := sol_pencere(ya2 + 4.0, lerpf(ya2, yb2, 0.30))
	var alt_pen := sol_pencere(lerpf(ya2, yb2, 0.62), yb2 - 4.0)
	var sd: Dictionary = g.bicak_durumu()
	check(str(sd.get("tur", "")) == "supurme", "the unseen cut shows the sweeping blade")
	check(acik_say(S, ust_pen) - acik_say(A2, ust_pen) >= 10, "40%% into the sweep the face is open above the blade (%d px)" % (acik_say(S, ust_pen) - acik_say(A2, ust_pen)))
	check(fark(A2, S, Rect2i(2 * 44, int(2.0 * lerpf(ya2, yb2, 0.62)), 2 * 12, int(2.0 * (yb2 - lerpf(ya2, yb2, 0.62)) - 8.0))) == 0 or acik_say(S, alt_pen) - acik_say(A2, alt_pen) < 3, "and the rows below the blade are still closed (%d px)" % (acik_say(S, alt_pen) - acik_say(A2, alt_pen)))
	# bicak sweep'te yuzeye degiyor: ucu = donerin sol kenari
	var satir := int(2.0 * float(sd.y))
	var ucx := -1
	for x in range(2 * 6, 2 * 80):
		if celik(S.get_pixel(x, satir)): ucx = x
	var solx := doner_sol_x(S, satir, 2 * 30, 2 * 70)
	check(ucx >= 0 and solx >= 0 and absi(ucx - solx) <= 8, "the sweeping blade's tip touches the doner's left surface (blade tip x %d, doner x %d, HD px)" % [ucx, solx])
	# ---- 3) fare bicagi yuzeye degiyor (duz ve egik)
	for aci in [0.0, -0.18, 0.18]:
		hazirla()
		g.j_IN.x = cx - 8.0; g.j_IN.y = 105.0
		g.bicak_aci = aci
		var F: Image = await ciz()
		var d: Dictionary = g.bicak_durumu()
		var satir2 := int(2.0 * float(d.y))
		var tipx := -1
		for x in range(2 * 8, 2 * 80):
			if celik(F.get_pixel(x, satir2)): tipx = x
		var sol2 := doner_sol_x(F, satir2, 2 * 30, 2 * 70)
		check(str(d.get("tur", "")) == "fare" and tipx >= 0 and sol2 >= 0 and tipx >= sol2 - 8 and tipx <= sol2 + 14, "[tilt %s] the mouse blade's tip ends at the doner surface (tip %d, surface %d, HD px)" % [aci, tipx, sol2])
		check(absf(float(tipx) - 2.0 * float(d.x)) <= 3.0, "[tilt %s] and exactly where the game puts it (drawn tip %d vs computed %s, HD px)" % [aci, tipx, 2.0 * float(d.x)])
	# dokunma / kumanda bicagi (basili tutma, 1,35x buyuk HD sprite): ucu da yuzeye degmeli
	hazirla()
	g.controls.set_mode("touch")
	g.j_IN.x = cx - 8.0; g.j_IN.y = 105.0; g.j_IN.down = true
	var FT: Image = await ciz()
	var dt: Dictionary = g.bicak_durumu()
	var satir3 := int(2.0 * float(dt.y))
	var tipx3 := -1
	for x in range(2 * 8, 2 * 80):
		if celik(FT.get_pixel(x, satir3)): tipx3 = x
	var sol3 := doner_sol_x(FT, satir3, 2 * 30, 2 * 70)
	check(str(dt.get("tur", "")) == "tut" and tipx3 >= 0 and sol3 >= 0 and tipx3 >= sol3 - 8 and tipx3 <= sol3 + 14, "the large hold blade's tip also ends at the doner surface (tip %d, surface %d, HD px)" % [tipx3, sol3])
	check(absf(float(tipx3) - 2.0 * float(dt.x)) <= 3.0, "and exactly where the game puts it (drawn tip %d vs computed %s, HD px)" % [tipx3, 2.0 * float(dt.x)])
	g.j_IN.down = false
	g.controls.set_mode("mouse")
	# ---- 4) bicak Baba'nin portresinin arkasindan cikar
	hazirla(); uzakta()
	var G0: Image = await ciz()
	var ur: Dictionary = g.j_ST.uncle
	for aci in [0.0, -0.2]:
		g.j_IN.x = cx - 8.0; g.j_IN.y = 150.0
		g.bicak_aci = aci
		var G1: Image = await ciz()
		check(float(g.bicak_ucu().y) > float(ur.y), "the blade is level with the portrait (y %s vs %s)" % [g.bicak_ucu().y, ur.y])
		var portre := Rect2i(2 * int(ur.x), 2 * int(ur.y), 2 * int(ur.w) + 2, 2 * int(ur.h))
		check(fark(G0, G1, portre) == 0, "[tilt %s] the knife handle never covers Father's portrait (%d px changed)" % [aci, fark(G0, G1, portre)])
		# ... ama bicak yine gorunur (kirpma bicagi silmiyor): portrenin SAG kenarinin yaninda celik pikseller var
		var sag := 0
		for y in range(2 * int(g.bicak_ucu().y) - 12, 2 * int(g.bicak_ucu().y) + 12):
			for x in range(2 * (int(ur.x) + int(ur.w)) + 4, 2 * 70):
				if celik(G1.get_pixel(x, y)): sag += 1
		check(sag >= 4, "[tilt %s] and the part of the blade to the right of the portrait is still drawn (%d px)" % [aci, sag])
	g.bicak_aci = 0.0
	# dokunma / kumanda bicagi (basili tutma, 1,35x buyuk) da portrenin arkasindan cikar
	hazirla(); uzakta()
	var T0: Image = await ciz()
	g.controls.set_mode("touch")
	g.j_IN.x = cx - 8.0; g.j_IN.y = 150.0; g.j_IN.down = true
	var T1: Image = await ciz()
	var portre_t := Rect2i(2 * int(ur.x), 2 * int(ur.y), 2 * int(ur.w) + 2, 2 * int(ur.h))
	check(str(g.bicak_durumu().get("tur", "")) == "tut", "a finger held on the doner shows the large hold blade")
	check(fark(T0, T1, portre_t) == 0, "the hold blade never covers Father's portrait either (%d px changed)" % fark(T0, T1, portre_t))
	var sag_t := 0
	for y in range(2 * 140, 2 * 160):
		for x in range(2 * (int(ur.x) + int(ur.w)) + 4, 2 * 70):
			if celik(T1.get_pixel(x, y)): sag_t += 1
	check(sag_t >= 4, "and the part of it to the right of the portrait is still drawn (%d px)" % sag_t)
	g.j_IN.down = false
	g.controls.set_mode("mouse")
	# ---- 5) seritler
	hazirla(); uzakta()
	var N: Image = await ciz()
	g.j_IN.x = cx; g.j_IN.y = 110.0
	g.f_doSlice()
	g.cut_fx.clear(); g.cut_marks.clear(); g.kesimler.clear(); g.kesim_bantlari = []
	uzakta()
	var seritler: Array = g.j_G.flyMeat
	check(seritler.size() == 3, "a cut peels three strips (%d)" % seritler.size())
	for f in seritler: f.t = 0.2; f.baslat = 0.6          # henuz soyulmadi (oyunun t'si baslat'tan kucuk)
	var bekleyen: Image = await ciz()
	var kenar_pen := Rect2i(2 * 44, 2 * 90, 2 * 20, 2 * 50)        # soyulacaklari yer: donerin sol kenari (TIME'dan etkilenmeyen bolge)
	check(fark(N, bekleyen, kenar_pen) == 0, "strips that are not peeled yet are invisible, not even at their start point (%d px)" % fark(N, bekleyen, kenar_pen))
	# ucustaki seritler: kon govdesi ile tepsi arasindaki koridor (tepsi pencereye girmez: tepsideki et sayisi kesimle degisir)
	for f in seritler: f.t = 0.3; f.baslat = 0.0
	var ucan: Image = await ciz()
	var koridor := Rect2i(2 * 44, 2 * 60, 2 * 60, 2 * 80)
	var fs := fark(N, ucan, koridor)
	check(fs >= 60, "peeled strips in flight are drawn (%d px)" % fs)
	# ---- 6) eski suzulen bicak yok
	hazirla(); uzakta()
	var K0: Image = await ciz()
	g.random_state = 777
	g.advance(0.0)
	g.j_G.spit.sliceT = 1.0        # eski kod bu durumda koninin yanindan yukaridan asagi suzulen bir bicak cizerdi
	g.advance(0.0)
	await process_frame
	var K1: Image = await goruntu()
	check(fark(K0, K1, Rect2i(2 * 8, 2 * 60, 2 * 36, 2 * 60)) == 0, "no old knife glides beside the cone after a cut (%d px)" % fark(K0, K1, Rect2i(2 * 8, 2 * 60, 2 * 36, 2 * 60)))
	# ... ve eski BEYAZ kivilcimlar da dogmaz (kesimden hemen sonra kon cizilirken eski kod %50 sansla beyaz kivilcim eklerdi; donerin kendi
	# yag damlasi / isitici kivilcimi baska renktedir ve bu testin konusu degil)
	g.j_PS.clear()
	var beyaz := 0
	for i in 24:
		g.j_G.spit.sliceT = 1.0
		g.advance(0.0)
		await process_frame
		for p in g.j_PS:
			if str(p.get("col", "")) == "#ffffff": beyaz += 1
		g.j_PS.clear()
	check(beyaz == 0, "drawing the cone right after a cut adds no legacy white sparks (%d)" % beyaz)
	g.j_G.spit.sliceT = 0.0
	for f in failures: push_error(f)
	print("DONER KESME GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
