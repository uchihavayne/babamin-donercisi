# OGRETICI KARARTMASI, GPU PIKSELLERI (27. tur). Kullanici: "ogretici icin ekrani karartinca ust taraf acik kaliyor; ilk gunden beri boyle, fark edip
# duzeltmedin; her detayina kadar test edip bakacaksin". Kok neden: ui/tutorial_draw.gd f_drawTut ust 24 px'i (HUDH) karartmiyordu; HD cizimde HUD yuzen
# parcalardir, arkasinda duvar gorundugu icin ekranin ustunde sert bir parlak serit kaliyordu.
# Bu test GERCEK GPU tuvalinde olcer (oyun donuk: yalniz advance(0)). Her adim icin iki kare ayni durumda: ogretici ACIK ve KAPALI (G.tut = 99):
#  1) ogreticinin 14 adiminin HEPSI (+ acik depo), fare ve dokunmatik metniyle: ekranin UST seridi (0..24 mantiksal px = 0..48 HD px), ALT seridi, sol ve sag
#     kenar sutunlari karartilmis (acik / kapali ortalama parlaklik orani <= 0.60; vurgulanan kutunun sutunlari haric)
#  2) hicbir 12 px'lik yatay bant (vurgu kutusunun disinda) karartmasiz kalmaz: yalnizca balon / ok / vurgu bandi 0,75'i asabilir (en cok 5 bant)
#  3) vurgulanan kutunun ICI karartilmaz (parlak kalir: acik >= 0.9 x kapali)
#   godot --path . --script tests/ogretici_karartma_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var G: Dictionary
var failures: Array[String] = []
var checks := 0
const W := 960
const H := 540

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func goruntu() -> Image:
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

func hazirla(adim: int, depo_acik: bool) -> void:
	g.random_state = 123456
	g.session_system.f_resetProgress()
	g.j_G.prologueSeen = true
	g.f_startDay()
	G = g.j_G
	G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.coins = []
	G.tut = float(adim)
	G.crate.open = depo_acik
	g.j_TUTFX.ilk = true; g.j_TUTFX.karart = 0.0
	g.j_BSQ.kuyruk = []
	g.j_PS.clear(); g.j_FT.clear()
	g.j_IN.x = 5.0; g.j_IN.y = 5.0
	if adim == 12:
		g.customer_system.f_spawnCustomer()
		var c: Dictionary = G.customers.back()
		c.state = "wait"; c.x = c.tx; c.bubble = 1.0; c.patMax = 9999.0
	if adim == 13:
		G.coins = [{"x": 300.0, "y": 150.0, "vy": 0.0, "vx": 0.0, "v": 5.0, "t": 0.0, "landed": 1.0, "life": 0.0, "ph": 0.0}]

func kare(n: int) -> Image:
	for i in n:
		g.random_state = 777
		g.advance(0.0)
		await process_frame
	return await goruntu()

func parlak(im: Image, x0: int, y0: int, x1: int, y1: int, haric: Rect2i) -> float:
	var t := 0.0
	for y in range(maxi(0, y0), mini(H, y1)):
		for x in range(maxi(0, x0), mini(W, x1)):
			if haric.size.x > 0 and haric.has_point(Vector2i(x, y)): continue
			var c: Color = im.get_pixel(x, y)
			t += 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
	return t

func oran(a: Image, b: Image, x0: int, y0: int, x1: int, y1: int, haric: Rect2i) -> float:
	var pb := parlak(b, x0, y0, x1, y1, haric)
	return parlak(a, x0, y0, x1, y1, haric) / pb if pb > 1.0 else 0.0

func adim_dene(etiket: String, adim: int, depo_acik: bool) -> void:
	hazirla(adim, depo_acik)
	var acik: Image = await kare(40)
	# vurgu kutusu (mantiksal -> HD px, 8 px pay): o sutunlar / alan karartilmaz
	var kx := int(float(g.j_TUTFX.x) * 2.0) - 8
	var ky := int(float(g.j_TUTFX.y) * 2.0) - 8
	var kw := int(float(g.j_TUTFX.w) * 2.0) + 16
	var kh := int(float(g.j_TUTFX.h) * 2.0) + 16
	var kutu := Rect2i(kx, ky, kw, kh)
	hazirla(adim, depo_acik)
	G.tut = 99.0
	var kapali: Image = await kare(6)
	# 1) kenar seritleri
	var ust := oran(acik, kapali, 0, 0, W, 48, kutu)
	var alt := oran(acik, kapali, 0, H - 48, W, H, kutu)
	var sol := oran(acik, kapali, 0, 0, 14, H, kutu)
	var sag := oran(acik, kapali, W - 14, 0, W, H, kutu)
	check(ust <= 0.60, "%s: UST serit (0..24 mantiksal px) karartilmis (oran %.2f; > 0.60 = karartma disi)" % [etiket, ust])
	check(alt <= 0.60, "%s: alt serit karartilmis (oran %.2f)" % [etiket, alt])
	check(sol <= 0.60 and sag <= 0.60, "%s: sol / sag kenar karartilmis (%.2f / %.2f)" % [etiket, sol, sag])
	# 2) hicbir 12 px'lik yatay bant karartmasiz kalmaz (balon / ok bandi haric: en cok 5 bant)
	var acik_bant := 0
	var en_kotu := 0.0
	for y in range(0, H, 12):
		var o := oran(acik, kapali, 0, y, W, y + 12, kutu)
		if o > 0.75: acik_bant += 1
		en_kotu = maxf(en_kotu, o)
	check(acik_bant <= 5, "%s: karartmasiz yatay bant sayisi %d (en kotu oran %.2f; en cok 5 = balon / ok / vurgu)" % [etiket, acik_bant, en_kotu])
	# 3) vurgulanan kutunun ici parlak kalir
	if kw > 40 and kh > 40:
		var ic := Rect2i(kx + 12, ky + 12, kw - 24, kh - 24).intersection(Rect2i(0, 0, W, H))
		if ic.size.x > 4 and ic.size.y > 4:
			var o_ic := oran(acik, kapali, ic.position.x, ic.position.y, ic.end.x, ic.end.y, Rect2i())
			check(o_ic >= 0.85, "%s: vurgulanan kutunun ici karartilmaz (oran %.2f)" % [etiket, o_ic])

func run() -> void:
	root.size = Vector2i(W, H)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(W, H)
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
	check(g.hd_acik and g.hd_gpu(), "HD acik ve GPU tuvali var")
	var adet: int = g.j_TUT.size()
	check(adet == 14, "ogretici 14 adim (%d)" % adet)
	for dokunma in [false, true]:
		g.j_TOUCH = dokunma
		var kip := "dokunmatik" if dokunma else "fare"
		for adim in adet:
			await adim_dene("%s / adim %d" % [kip, adim + 1], adim, false)
		await adim_dene("%s / adim 4 (depo ACIK)" % kip, 3, true)
	g.j_TOUCH = false
	for f in failures: push_error(f)
	print("OGRETICI KARARTMA GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
