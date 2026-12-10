# FIRARI MUSTERI + SOPA, GPU PIKSELLERI (28. tur; mantik: tests/firari.gd, giris: tests/firari_giris.gd). Gercek GPU tuvalinde pikselleri olcer
# (oyun donuk: yalniz advance(0) ile cizilir; sopa / firari durumu elle surulur). Hem HD hem eski (LD) cizim:
#  1) duvardaki sopa: gun >= 3'te sag ust duvarda cizilir; gorunmezken (gun 2) YOK; fark YALNIZ sopa istasyonunun dikdortgeninde
#     ("cizilen alan = tiklanan alan"); odun + kirmizi tutus pikselleri var
#  2) firari varken: altin nabiz cercevesi (sopa kutusunda sari piksel artar)
#  3) sopa elde: duvarda yok (yerinde sonuk iz), imlecin yaninda odun / kirmizi pikseller; vurus: carpma yildizi (sari / beyaz) vurus noktasinda
#  4) kosan firari: kirmizi "!" rozeti basinin ustunde; vurulan: sari yildizlar
#  5) ayni durum ayni goruntuyu verir
#   godot --path . --script tests/firari_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var F: Variant
var G: Dictionary
var failures: Array[String] = []
var checks := 0
const IMLEC := Vector2(300, 118)    # mantiksal px (pencere ortasi: duvardan uzak)

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func goruntu() -> Image:
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

func hazirla(gun := 8.0) -> void:
	g.random_state = 123456
	g.session_system.f_resetProgress()
	g.j_G.prologueSeen = true
	G = g.j_G
	G.day = gun
	g.f_startDay()
	G = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.meat = 12; G.friesTray = 12
	G.boards = [null, null, null]
	G.hand = null; G.drag = null
	g.j_PS.clear(); g.j_FT.clear()
	F.zar_test = 1.0

func ciz(imlec := IMLEC) -> Image:
	g.random_state = 777
	g.j_IN.x = imlec.x; g.j_IN.y = imlec.y
	g.advance(0.0)
	await process_frame
	return await goruntu()

func fark(a: Image, b: Image, p: Rect2i, esik: float = 0.02) -> int:
	var n := 0
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	for y in range(w.position.y, w.end.y):
		for x in range(w.position.x, w.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik: n += 1
	return n

func fark_kutusu(a: Image, b: Image, p: Rect2i, esik: float = 0.02) -> Rect2i:
	var x0 := 100000; var y0 := 100000; var x1 := -1; var y1 := -1
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	for y in range(w.position.y, w.end.y):
		for x in range(w.position.x, w.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1) if x1 >= 0 else Rect2i()

# pencere icinde olcut saglayan piksel sayisi
func say(im: Image, p: Rect2i, kosul: Callable) -> int:
	var n := 0
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	for y in range(w.position.y, w.end.y):
		for x in range(w.position.x, w.end.x):
			if kosul.call(im.get_pixel(x, y)): n += 1
	return n

func odun(c: Color) -> bool: return c.r > 0.55 and c.g > 0.32 and c.g < 0.70 and c.b < 0.42 and c.r - c.b > 0.25   # sopa agaci (acik / orta kahve)
func kirmizi(c: Color) -> bool: return c.r > 0.65 and c.g < 0.32 and c.b < 0.32
func sari(c: Color) -> bool: return c.r > 0.85 and c.g > 0.75 and c.b < 0.60
func beyaz(c: Color) -> bool: return c.r > 0.92 and c.g > 0.92 and c.b > 0.80

func sopa_pencere() -> Rect2i:
	var s: Dictionary = g.j_ST.sopa
	return Rect2i(int(s.x * 2.0) - 8, int(s.y * 2.0) - 8, int(s.w * 2.0) + 16, int(s.h * 2.0) + 16)

func serisini_dene(etiket: String, hd: bool) -> void:
	g.hd_acik = hd
	var P := sopa_pencere()
	var Sk := Rect2i(int(g.j_ST.sopa.x * 2.0) - 4, int(g.j_ST.sopa.y * 2.0) - 4, int(g.j_ST.sopa.w * 2.0) + 8, int(g.j_ST.sopa.h * 2.0) + 8)
	var DUVAR := Rect2i(780, 60, 170, 130)   # sag ust duvar (tugla): sopa istasyonu + cevresi; yalniz sopa degisir
	# 1) duvardaki sopa: gun 8 gorunur, gun 2 gizli
	hazirla(8.0)
	var var_: Image = await ciz()
	hazirla(2.0)
	var yok: Image = await ciz()
	var kutu: Rect2i = fark_kutusu(var_, yok, DUVAR)
	check(kutu.size.x > 0 and Sk.encloses(kutu), "%s: duvar sopasinin cizimi sopa istasyonunun icinde (%s, istasyon %s)" % [etiket, str(kutu), str(Sk)])
	check(say(var_, P, odun) >= 25 and say(var_, P, kirmizi) >= 6, "%s: sopa odun (%d) + kirmizi tutus (%d) pikselleri" % [etiket, say(var_, P, odun), say(var_, P, kirmizi)])
	check(say(yok, P, kirmizi) < 6, "%s: gun 2'de sopa yok (kirmizi %d)" % [etiket, say(yok, P, kirmizi)])
	var ist: Dictionary = g.j_ST.sopa
	var Bas := Rect2i(int((float(ist.x) + float(ist.w) * 0.5 - 5.0) * 2.0), int((float(ist.y) + 4.0) * 2.0), 20, 34)   # sopa basi (varil): 10 x 17 mantiksal piksel
	var bas_odun: int = say(var_, Bas, odun)
	print("SOPA BASI ", etiket, " odun ", bas_odun)
	check(bas_odun >= 300, "%s: sopa basi (varil) agac renginde (%d odun pikseli)" % [etiket, bas_odun])
	# 2) firari varken altin nabiz
	hazirla(8.0)
	var c: Dictionary = {}
	g.customer_system.f_spawnCustomer()
	c = G.customers.back()
	c.state = "wait"; c.x = 142.0; c.tx = 142.0; c.bubble = 1.0; c.patMax = 9999.0
	F.f_yap(c)
	var nabiz_yok: Image = await ciz()
	# nabiz aci: sin(t*3.2) tepe noktasi; her kare ayni t cizer (G.t sabit)
	G.t = 0.5
	var nabiz: Image = await ciz()
	var sari_a: int = say(nabiz, P, sari)
	var sari_b: int = say(var_, P, sari)
	check(sari_a >= sari_b, "%s: firari varken sopa cercevesi (sari %d >= %d)" % [etiket, sari_a, sari_b])
	check(fark(nabiz, var_, DUVAR) > 0, "%s: firari varken duvar kutusu degisir (nabiz)" % etiket)
	# 3) sopa elde: duvarda yok; imlecin yaninda odun
	hazirla(8.0)
	F.f_sopaAl()
	var elde: Image = await ciz()
	check(say(elde, P, kirmizi) < say(var_, P, kirmizi), "%s: sopa elde: duvardaki kirmizi tutus azalir (%d < %d)" % [etiket, say(elde, P, kirmizi), say(var_, P, kirmizi)])
	var Pim := Rect2i(int((IMLEC.x - 20.0) * 2.0), int((IMLEC.y - 20.0) * 2.0), 120, 130)
	check(say(elde, Pim, odun) >= 30 and say(elde, Pim, kirmizi) >= 6, "%s: elde sopa imlecin yaninda (odun %d, kirmizi %d)" % [etiket, say(elde, Pim, odun), say(elde, Pim, kirmizi)])
	# vurus: carpma yildizi (p = 0.45 civari)
	var sp: Dictionary = F.f_sopa()
	sp.faz = "vurus"; sp.t = F.VURUS_SN * 0.45; sp.x = IMLEC.x; sp.y = IMLEC.y; sp.sonuc = "yakala"
	var vurus: Image = await ciz()
	var Pv := Rect2i(int((IMLEC.x - 24.0) * 2.0), int((IMLEC.y - 24.0) * 2.0), 96, 96)
	check(say(vurus, Pv, sari) + say(vurus, Pv, beyaz) >= 12, "%s: carpma yildizi vurus noktasinda (sari %d + beyaz %d)" % [etiket, say(vurus, Pv, sari), say(vurus, Pv, beyaz)])
	check(fark(vurus, elde, Pv) > 20, "%s: vurus karesi elde-hazir karesinden farkli" % etiket)
	sp.sonuc = "bos"
	var bos: Image = await ciz()
	check(fark(bos, vurus, Pv) > 5, "%s: bos vurus (toz) yildizdan farkli cizilir" % etiket)
	# vurus bitince sopa duvara doner: duvar kirmizisi geri
	sp.faz = "duvarda"; sp.t = 0.0
	var geri: Image = await ciz(Vector2(120, 200))
	check(say(geri, P, kirmizi) >= 6, "%s: sopa duvara dondu (kirmizi %d)" % [etiket, say(geri, P, kirmizi)])
	# 4) kosan firari: kirmizi "!" rozeti
	hazirla(8.0)
	g.customer_system.f_spawnCustomer()
	var k: Dictionary = G.customers.back()
	k.state = "wait"; k.x = 242.0; k.tx = 242.0; k.bubble = 1.0; k.patMax = 9999.0; k.earn = 60.0
	F.f_yap(k); F.f_odemeKesildi(k)
	k.frT = 1.0; k.x = 242.0
	var normal_yok: Image = await ciz()   # firari kosuyor ama "!" yanip sondugu icin iki kare dene
	G.t = 0.0
	var rozet_a: Image = await ciz()
	G.t = 0.09
	var rozet_b: Image = await ciz()
	var Pr := Rect2i(int((k.x - 12.0) * 2.0), int((float(k.y) - 90.0) * 2.0), 40, 40)
	var kr: int = maxi(say(rozet_a, Pr, kirmizi), say(rozet_b, Pr, kirmizi))
	check(kr >= 8, "%s: kosan firarinin basinda kirmizi '!' rozeti (%d kirmizi piksel)" % [etiket, kr])
	# 5) sersem: yildizlar
	k.state = "sersem"; k.sersemT = 0.1
	G.t = 0.3
	var sers: Image = await ciz()
	var Ps := Rect2i(int((k.x - 20.0) * 2.0), int((float(k.y) - 66.0) * 2.0), 80, 30)
	check(say(sers, Ps, sari) >= 5, "%s: vurulan firarinin basinda yildizlar (sari %d)" % [etiket, say(sers, Ps, sari)])
	# 6) determinizm: ayni durum ayni goruntu
	G.t = 0.3
	var sers2: Image = await ciz()
	# (sokak sahnesi ve doner gölgelendiricisi kareler arasi kendiliginden oynar: olcum yildiz + sopa pencerelerinde)
	check(fark(sers, sers2, Ps) == 0 and fark(sers, sers2, P) == 0, "%s: ayni durum ayni goruntuyu verir (yildiz %d, sopa %d)" % [etiket, fark(sers, sers2, Ps), fark(sers, sers2, P)])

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
	F = g.firari_system
	await process_frame
	check(g.hd_acik and g.hd_gpu(), "HD acik ve GPU tuvali var")
	await serisini_dene("HD", true)
	await serisini_dene("eski", false)
	g.hd_acik = true
	for f in failures: push_error(f)
	print("FIRARI GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
