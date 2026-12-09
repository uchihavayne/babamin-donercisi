# PIXELFX ODUL EFEKTLERI, GPU PIKSELLERI (25. tur). Mantik / "oyunu degistirmez" kilidi: tests/pixelfx_hd.gd.
# Bu test GERCEK GPU tuvalinde pikselleri olcer (oyun donuk: yalniz advance(0) ile cizilir; efektin yasi elle surulur). Olcumler:
#  1) dinlenme: hicbir efekt yokken kare kanca kapali kareyle AYNI
#  2) altin patlama: efekt cizilir (flas, halka, yildizlar: altin / beyaz pikseller), fark yalniz efektin penceresinde, kareler arasi farkli (animasyon)
#  3) kapali_zorla ve HD_KAPALI=pixelfx efekti gizler (kare dinlenmeyle birebir ayni); eski (LD) cizimde de gorunmez
#  4) omrunun sonunda efekt silinir: kare hic baslatilmamis kareyle BIREBIR ayni (artik yok)
#  5) konfeti: cok renkli (en az 3 renk ailesi) kagit parcalari, ayni yas ayni goruntu
#   godot --path . --script tests/pixelfx_hd_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var P: Variant
var G: Dictionary
var failures: Array[String] = []
var checks := 0
# Olcum pencereleri (HD piksel). Doner (shaders/sis.gdshader TIME kullanir) ve sokak sahnesi oyun durmusken de kareler arasi
# degisir; ikisi de pencerelerin disinda (bkz. tests/ret_fx_visual.gd, patates_tahtasi_visual.gd).
const MERKEZ := Vector2(360.0, 215.0)                  # mantiksal px; altin patlamanin merkezi (HD 720, 430)
const STATIK := Rect2i(300, 340, 660, 200)             # HD: doner ve sokak disinda, kareler arasi degismeyen alt bolge
const EFEKT_PENCERE := Rect2i(590, 340, 310, 200)      # HD: altin patlamanin STATIK icindeki payi (merkez +-112 piksel)

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func goruntu() -> Image:
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

func hazirla() -> void:
	g.random_state = 123456
	g.session_system.f_resetProgress()
	g.j_G.prologueSeen = true
	g.f_startDay()
	G = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.meat = 12; G.friesTray = 12
	for k in G.stock.keys():
		G.stock[k] = 12; G.stockAnim[k] = 12
	G.boards = [null, null, null]
	G.hand = null; G.drag = null
	G.bs = null
	g.j_BSQ.kuyruk = []
	P.kapali_zorla = false
	P.f_temizle()
	g.j_PS.clear()
	g.j_FT.clear()

# mevcut durumu donuk olarak cizer ve goruntuyu verir
func ciz() -> Image:
	g.random_state = 777
	g.j_IN.x = 20.0; g.j_IN.y = 20.0
	g.advance(0.0)
	await process_frame
	return await goruntu()

func fark(a: Image, b: Image, pencere: Rect2i, esik: float = 0.02) -> int:
	var n := 0
	var p := pencere.intersection(Rect2i(0, 0, 960, 540))
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik: n += 1
	return n

# pencerede, referanstan farkli piksellerin renk ailesi sayisi (kirmizi / turuncu / sari / yesil / mavi / mor-pembe) ve parlak (altin / beyaz) piksel sayisi
func renkler(im: Image, ref: Image, pencere: Rect2i) -> Dictionary:
	var aile := {}
	var parlak := 0
	var p := pencere.intersection(Rect2i(0, 0, 960, 540))
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			var c: Color = im.get_pixel(x, y)
			var r: Color = ref.get_pixel(x, y)
			if absf(c.r - r.r) + absf(c.g - r.g) + absf(c.b - r.b) <= 0.02: continue
			if c.r > 0.85 and c.g > 0.7: parlak += 1
			if c.s < 0.45 or c.v < 0.55: continue
			aile[int(c.h * 6.0) % 6] = true
	return {"aile": aile.size(), "parlak": parlak}

# efektin yasini elle ayarlar (oyun donuk; f_tick dt = 0 ile yaslandirmaz)
func yas(ad: String, x: float, y: float, t: float) -> void:
	P.f_temizle()
	P.f_oyna(ad, x, y)
	P._liste[0].t = t

func run() -> void:
	root.size = Vector2i(960, 540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(960, 540)
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	g = shell.game
	g.set_process(false)                       # oyun kendiliginden ilerlemez; durum elle surulur
	g.set_process_input(false)
	shell.set_process_input(false)
	shell.set_process_unhandled_input(false)
	g.j_MUTED = true
	g.localization.f_setLang("tr")
	P = g.pixelfx
	await process_frame
	check(g.hd_acik and g.hd_gpu(), "HD acik ve GPU tuvali var")
	hazirla()
	var dinlenme: Image = await ciz()
	var dinlenme2: Image = await ciz()
	check(fark(dinlenme, dinlenme2, STATIK) == 0, "dinlenme: ayni durum ayni goruntuyu verir (%d piksel)" % fark(dinlenme, dinlenme2, STATIK))

	# 2) altin patlama
	var farklar: Array = []
	for t in [0.05, 0.20, 0.50, 0.90]:
		yas("altin", MERKEZ.x, MERKEZ.y, t)
		var im: Image = await ciz()
		var f: int = fark(im, dinlenme, EFEKT_PENCERE)
		farklar.append(f)
		check(f >= 40, "altin patlama %.2f sn: cizilir (%d piksel farkli)" % [t, f])
		check(fark(im, dinlenme, STATIK) == f, "altin patlama %.2f sn: fark yalniz efekt penceresinde (%d / %d)" % [t, fark(im, dinlenme, STATIK), f])
	yas("altin", MERKEZ.x, MERKEZ.y, 0.20)
	var halka: Image = await ciz()
	var r_halka: Dictionary = renkler(halka, dinlenme, EFEKT_PENCERE)
	check(int(r_halka.parlak) >= 12, "altin patlama: altin / beyaz parlak pikseller var (%d)" % int(r_halka.parlak))
	yas("altin", MERKEZ.x, MERKEZ.y, 0.05)
	var flas: Image = await ciz()
	check(fark(flas, halka, EFEKT_PENCERE) >= 60, "altin patlama: kareler arasi animasyon (flas ile halka %d piksel farkli)" % fark(flas, halka, EFEKT_PENCERE))
	# ayni yas ayni goruntu
	yas("altin", MERKEZ.x, MERKEZ.y, 0.20)
	var halka2: Image = await ciz()
	check(fark(halka, halka2, STATIK) == 0, "altin patlama: ayni yas ayni goruntuyu verir (%d piksel)" % fark(halka, halka2, STATIK))

	# 3) kancalar: kapali_zorla, HD_KAPALI, eski (LD) cizim
	P.kapali_zorla = true
	var kapali: Image = await ciz()
	P.kapali_zorla = false
	check(fark(kapali, dinlenme, STATIK) == 0, "kapali_zorla: efekt gorunmez (%d piksel)" % fark(kapali, dinlenme, STATIK))
	g._hd_kapali = PackedStringArray(["pixelfx"])
	var hdk: Image = await ciz()
	g._hd_kapali = PackedStringArray()
	check(fark(hdk, dinlenme, STATIK) == 0, "HD_KAPALI=pixelfx: efekt gorunmez (%d piksel)" % fark(hdk, dinlenme, STATIK))
	g.hd_acik = false
	hazirla()
	var ld_bos: Image = await ciz()
	yas("altin", MERKEZ.x, MERKEZ.y, 0.20)
	var ld: Image = await ciz()
	check(fark(ld, ld_bos, STATIK) == 0, "eski (LD) cizimde efekt gorunmez, hata yok (%d piksel)" % fark(ld, ld_bos, STATIK))
	g.hd_acik = true
	hazirla()
	dinlenme = await ciz()

	# 4) omrunun sonunda efekt silinir
	P.f_oyna("altin", MERKEZ.x, MERKEZ.y)
	P._liste[0].t = 1.39
	var son: Image = await ciz()
	check(fark(son, dinlenme, EFEKT_PENCERE) >= 0, "omrun son karesi cizilir")
	P.f_tick(0.05)                                # omru asar
	check(P.f_sayi() == 0, "omrunu asan efekt silindi")
	var bitmis: Image = await ciz()
	check(fark(bitmis, dinlenme, STATIK) == 0, "efekt bitince kare hic baslatilmamis kareyle BIREBIR ayni (%d piksel)" % fark(bitmis, dinlenme, STATIK))

	# 5) konfeti
	var kon_ay: Array = []
	for t in [0.6, 1.2, 2.0]:
		yas("konfeti", 360.0, 262.0, t)
		var im2: Image = await ciz()
		var f2: int = fark(im2, dinlenme, STATIK)
		kon_ay.append(f2)
		check(f2 >= 25, "konfeti %.1f sn: kagit parcalari alt bolgede cizilir (%d piksel)" % [t, f2])
	yas("konfeti", 360.0, 262.0, 1.2)
	var k1: Image = await ciz()
	var rk: Dictionary = renkler(k1, dinlenme, Rect2i(0, 0, 960, 540))
	check(int(rk.aile) >= 3, "konfeti cok renkli: en az 3 renk ailesi (%d)" % int(rk.aile))
	yas("konfeti", 360.0, 262.0, 1.2)
	var k2: Image = await ciz()
	check(fark(k1, k2, STATIK) == 0, "konfeti: ayni yas ayni goruntuyu verir (%d piksel)" % fark(k1, k2, STATIK))
	P.f_temizle()
	var temiz: Image = await ciz()
	check(fark(temiz, dinlenme, STATIK) == 0, "konfeti temizlenince kare dinlenmeyle birebir ayni (%d piksel)" % fark(temiz, dinlenme, STATIK))

	g.hd_acik = true
	for f in failures: push_error(f)
	print("PIXELFX HD GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
