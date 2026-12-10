# DEPO SIMGELERI, GPU PIKSELLERI (27. tur). Mantik / atlas kilidi: tests/depo_ikon.gd. Kullanici: "storagedaki seyler hic turşuya benzemiyor".
# Bu test GERCEK GPU tuvalinde olcer (oyun donuk: yalniz advance(0) ile cizilir). Karsilastirma: ayni kare, "cip" kancasi acik (yeni: atlas sprite'lari)
# ve kapali (eski: elle cizilmis ovaller; yalniz o kanca kapanir, gerisi HD kalir):
#  1) cekmece 6 satir (turşu, yogurt, ayran, tatli, domates, biber); her satirin simge hucresi iki karede FARKLI (yeni sprite cizildi)
#  2) farklar yalniz simge hucrelerinin icinde: panelin geri kalani (metin, cubuk, cerceve) iki karede BIREBIR ayni
#  3) turşu satirinda atlas sprite'inin KAVANOZ pikselleri (altin kapak, yesil turşu) tam renkte var; eski cizimde yok (28. tur: kavanoz)
#  4) her simge hucrenin icinde ve metinden (x+20) once biter; satir arka planindan farkli pikseller yeterince cok (bos hucre yok)
#   godot --path . --script tests/depo_ikon_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var G: Dictionary
var failures: Array[String] = []
var checks := 0
const KAPAK := Color8(0xe2, 0xa9, 0x2f)    # tools/ikon_tursu.py KAV: altin kapak
const TURSU := Color8(0x4f, 0x9a, 0x28)    # kavanozdaki turşunun orta yesili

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
	for u in g.j_UPG: g.j_G.up[u.id] = float(u.lv.size())
	g.j_G.up["hand"] = 0.0                    # yardimci el altin cerceveyi / eli cizmesin
	g.f_startDay()
	G = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.meat = 12; G.friesTray = 12
	var oranlar := [1.0, 0.7, 0.45, 0.2, 0.9, 0.5]
	var i := 0
	for k in ["pickle", "yogurt", "ayran", "sweet", "tomato", "pepper"]:
		G.stock[k] = floorf(float(g.stock_system.f_crateMax(k)) * float(oranlar[i])); G.stockAnim[k] = G.stock[k]
		i += 1
	G.boards = [null, null, null]
	G.hand = null; G.drag = null
	G.bs = null
	g.j_BSQ.kuyruk = []
	G.crate.open = true; G.crate.a = 1.0
	g.j_PS.clear()
	g.j_FT.clear()
	g.j_IN.x = 5.0; g.j_IN.y = 5.0            # imlec satirlarin uzaginda (hover rengi simgeyi etkilemesin)

func ciz() -> Image:
	g.random_state = 777
	g.advance(0.0)
	await process_frame
	return await goruntu()

func say(im: Image, p: Rect2i, renk: Color, esik: float = 0.03) -> int:
	var n := 0
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			var c: Color = im.get_pixel(x, y)
			if absf(c.r - renk.r) + absf(c.g - renk.g) + absf(c.b - renk.b) <= esik: n += 1
	return n

func fark(a: Image, b: Image, p: Rect2i, esik: float = 0.02) -> int:
	var n := 0
	for y in range(p.position.y, p.end.y):
		for x in range(p.position.x, p.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik: n += 1
	return n

func hd_rect(r: Array, x0: float, y0: float, w: float, h: float) -> Rect2i:
	return Rect2i(int(round((float(r[0]) + x0) * 2.0)), int(round((float(r[1]) + y0) * 2.0)), int(round(w * 2.0)), int(round(h * 2.0)))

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
	check(g.hd_acik and g.hd_gpu(), "HD acik ve GPU tuvali var")
	hazirla()
	var yeni: Image = await ciz()
	g._hd_kapali = PackedStringArray(["cip"])
	hazirla()
	var eski: Image = await ciz()
	g._hd_kapali = PackedStringArray()
	var items: Array = g.stock_system.f_crateItems()
	check(items.size() == 6, "cekmecede 6 satir (%d)" % items.size())
	var panel: Array = g.stock_system.f_cratePanelRect()
	var panel_hd := hd_rect(panel, 0.0, 0.0, float(panel[2]), float(panel[3]))
	var hucre_fark := 0
	var bos_hucre := ""
	var tasan := ""
	var hucreler: Array[Rect2i] = []
	for i in items.size():
		var r: Array = g.stock_system.f_crateSlotRect(i)
		var hucre := hd_rect(r, 0.0, 0.0, 20.0, 20.0)       # simge hucresi: satirin sol 20 px'i (metin x+20'de baslar)
		hucreler.append(hucre)
		var d := fark(yeni, eski, hucre)
		check(d >= 30, "satir %d (%s): HD simge eski cizimden farkli (%d piksel)" % [i, str(items[i][0]), d])
		hucre_fark += d
		# metin alani (x+20..) iki karede ayni: simge hucresinin disina tasma yok
		var metin := hd_rect(r, 20.0, 0.0, 84.0, 20.0)
		var dm := fark(yeni, eski, metin)
		if dm != 0: tasan += " %s(%d)" % [str(items[i][0]), dm]
		# satir arka planindan farkli piksel: hucre bos degil
		var zemin: Color = yeni.get_pixel(hucre.position.x + 1, hucre.position.y + hucre.size.y - 2)
		var dolu := 0
		for y in range(hucre.position.y, hucre.end.y):
			for x in range(hucre.position.x, hucre.end.x):
				if absf(yeni.get_pixel(x, y).r - zemin.r) + absf(yeni.get_pixel(x, y).g - zemin.g) + absf(yeni.get_pixel(x, y).b - zemin.b) > 0.12: dolu += 1
		if dolu < 40: bos_hucre += " %s(%d)" % [str(items[i][0]), dolu]
	check(tasan == "", "simge metin alanina (x+20) tasmaz:%s" % tasan)
	check(bos_hucre == "", "her simge hucresi dolu (>= 40 piksel):%s" % bos_hucre)
	# panelin geri kalani (hucreler disinda) birebir ayni
	var disinda := 0
	for y in range(panel_hd.position.y, panel_hd.end.y):
		for x in range(panel_hd.position.x, panel_hd.end.x):
			var icinde := false
			for h in hucreler:
				if h.has_point(Vector2i(x, y)): icinde = true; break
			if icinde: continue
			var ca: Color = yeni.get_pixel(x, y)
			var cb: Color = eski.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.02: disinda += 1
	check(disinda == 0, "yalniz simge hucreleri degisti: panelin geri kalani iki karede ayni (%d farkli piksel)" % disinda)
	# turşu satiri: atlas sprite'inin tumsek pikselleri tam renkte
	var tursu := hucreler[0]
	var kb := say(yeni, tursu, KAPAK)
	var ac := say(yeni, tursu, TURSU)
	check(kb >= 10 and ac >= 30, "turşu satirinda atlas kavanozunun pikselleri (altin kapak %d, yesil turşu %d)" % [kb, ac])
	check(say(eski, tursu, KAPAK) == 0 and say(eski, tursu, TURSU) == 0, "eski elle cizilmis turşu ovalinde kavanoz pikseli yok (%d / %d)" % [say(eski, tursu, KAPAK), say(eski, tursu, TURSU)])
	print("DEPO IKON GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	for f in failures: push_error(f)
	quit(0 if failures.is_empty() else 1)
