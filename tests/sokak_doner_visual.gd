# SOKAK KATMANI + SEMSIYE + DONER STANDI, GPU PIKSELLERI (22. tur). Kullanici: "arkaplandaki insanlar esyalarin ustunden yuruyormus gibi gorunuyor",
# "semsiye halen olmamis", "doner standa iyi oturmuyor". Hepsi salt cizimdir (oyun mantigi / rastgele sayi degismez); bu test GERCEK GPU
# tuvalinde pikselleri olcer (oyun donuk: yalniz advance(0) ile cizilir; ayni durum ayni kareyi verir):
#  1) KATMAN: yaya sokak esyalarinin (lamba diregi, posta kutusu, agac govdesi, trafik isigi diregi) ARKASINDAN gecer. Olcum: esyali kare (B) ile esyasiz
#     kare (C) farki "esya maskesi"dir (yalniz IC pikseller: kenar yumusatmasi sayilmaz); yayali kare (A) ile yayasiz kare (B) maskede AYNI olmali.
#     Eski sirada (yayalar esyalardan sonra cizilirdi) her konumda onlarca / yuzlerce maske pikseli bozuluyordu. Yaya gercekten gorunuyor ve esyayla
#     ust uste biniyor olmali (bos bir olcum gecmesin).
#  2) SEMSIYE (yagmur): sap acik tahta tonlu, en az 2 HD piksel kalinliginda ve >= 8 mantik px uzunlugunda dikey bir cizgi olarak gorunur ve KISININ
#     ORTASINDAN GECMEZ (kafayi delmez: sapin ortasi kisinin ortasindan >= 4 HD px uzakta); iki yonde de ayni. Semsiyesiz yayada ayni olcum bos.
#  3) DONER STANDI: baski plakasi etin kirmizi kapaginin ustune oturur (boyun halkasi + plaka govdesi + isik / golge cizgisi), alt tutucu kup konin
#     alt ucunu tutar; et azaldikca ikisi de et ile birlikte iner (tam / yarim / az kalmis); eski havada duran kucuk plakanin yeri bos kalir.
#   godot --path . --script tests/sokak_doner_visual.gd --quit-after 3000 -- --test --gpu-test
extends SceneTree
var shell: Control
var g: Node
var failures: Array[String] = []
var checks := 0
var olc := {}
var asil_sokak: Variant
var altsinif: GDScript

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func goruntu() -> Image:
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

# durumu donuk olarak cizer ve goruntuyu verir (rastgele sayi / fare konumu sabit: ayni durum -> ayni kare)
func ciz() -> Image:
	g.random_state = 777
	g.j_IN.x = 2.0; g.j_IN.y = 2.0
	g.advance(0.0)
	await process_frame
	return await goruntu()

func gun_kur(hava: String) -> void:
	g.random_state = 123456
	g.session_system.f_resetProgress()
	g.j_G.prologueSeen = true
	g.f_startDay()
	var G: Dictionary = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.hintT = 0; G.timeLeft = 100000
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = hava

# sokak esyalarini (direk, posta kutusu, agac, trafik isigi, durak) acar / kapatir: kapaliyken ayni sinifin esyasiz kopyasi kullanilir
func esya(acik: bool) -> void:
	g.street_draw = asil_sokak if acik else altsinif.new(g)

# tek yaya: x mantik px'te DURAN (hiz 0) yaya
func yaya(x: float, k: float, dir: float) -> void:
	var M: Dictionary = g.street_background.f_stM()
	var gx: float = float(M.gx)
	var gw: float = float(M.gw)
	var aralik: float = gw + 110.0
	var off: float = (x - (gx - 24.0)) / aralik if dir > 0.0 else (gx + gw + 24.0 - x) / aralik
	g.j_WALKERS = [{"dir": dir, "k": k, "off": off, "sp": 0.0}]

func fark(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)

# B ile C arasinda "guclu" fark: esyanin (yari saydam degil) pikseli
func guclu_maske(B: Image, C: Image) -> PackedByteArray:
	var w := B.get_width()
	var h := B.get_height()
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		for x in w:
			m[y * w + x] = 1 if fark(B.get_pixel(x, y), C.get_pixel(x, y)) > 0.35 else 0
	return m

# maskenin IC pikseli: (x, y) ve 5x5 komsulugu hep maskede (kenar yumusatmasi / yari saydam kenar sayilmaz)
func ic_mi(m: PackedByteArray, w: int, h: int, x: int, y: int) -> bool:
	if x < 2 or y < 2 or x >= w - 2 or y >= h - 2: return false
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if m[(y + dy) * w + x + dx] == 0: return false
	return true

func yakin(c: Color, hex: String, tol: float = 0.05) -> bool:
	return fark(c, Color(hex)) <= tol

func hd_piksel(img: Image, x: float, y: float) -> Color:
	return img.get_pixel(int(2.0 * x + 1.0), int(2.0 * y + 1.0))

# ------------------------------------------------------------------ 1) katman
func katman_olc() -> void:
	gun_kur("sun")
	var M: Dictionary = g.street_background.f_stM()
	var gx: float = float(M.gx)
	var yy: float = float(M.walkY)
	g.j_WALKERS = []
	esya(true)
	var B: Image = await ciz()
	esya(false)
	var C: Image = await ciz()
	var w := B.get_width()
	var h := B.get_height()
	var maske := guclu_maske(B, C)
	var toplam := 0
	for v in maske: toplam += v
	check(toplam > 3000, "sokak esyalari goruntude var (esyali ve esyasiz kare belirgin farkli: %d guclu piksel)" % toplam)
	for konum in [["lamba diregi", 46.0], ["posta kutusu", 78.0], ["agac govdesi", 118.0], ["trafik isigi diregi", 224.0]]:
		for dir in [1.0, -1.0]:
			esya(true)
			yaya(gx + float(konum[1]), 2.0, dir)
			var A: Image = await ciz()
			var bolge := Rect2i(int((gx + float(konum[1]) - 14.0) * 2.0), int((yy - 34.0) * 2.0), 56, 80)
			var ic := 0
			var ihlal := 0
			var yaya_px := 0
			for y in range(bolge.position.y, bolge.end.y):
				for x in range(bolge.position.x, bolge.end.x):
					var degisti: bool = fark(A.get_pixel(x, y), B.get_pixel(x, y)) > 0.02
					if degisti: yaya_px += 1
					if maske[y * w + x] == 1 and ic_mi(maske, w, h, x, y):
						ic += 1
						if degisti: ihlal += 1
			var ad := "%s, yon %d" % [konum[0], int(dir)]
			olc["katman %s" % ad] = [ic, yaya_px, ihlal]
			check(yaya_px >= 20, "yaya gorunuyor (%s): %d piksel" % [ad, yaya_px])
			check(ic >= 100, "yaya esyayla ust uste biniyor (%s): %d ic esya pikseli (bos olcum degil)" % [ad, ic])
			check(ihlal == 0, "yaya esyanin ARKASINDAN geciyor (%s): esyanin %d ic pikseli yayayla ezilmis" % [ad, ihlal])
	g.j_WALKERS = []

# ------------------------------------------------------------------ 2) semsiye
# yayanin renkli (semsiye / giysi) piksellerinden sap tonlari: acik tahta (r > g > b, orta doygunluk). Dondurur: {kolon (HD x): sayi}
func sap_kolonlari(A: Image, R: Image, bolge: Rect2i) -> Dictionary:
	var kolon := {}
	for y in range(bolge.position.y, bolge.end.y):
		for x in range(bolge.position.x, bolge.end.x):
			var a: Color = A.get_pixel(x, y)
			if fark(a, R.get_pixel(x, y)) <= 0.02: continue
			var d: float = a.r - a.b
			if a.r > a.g and a.g > a.b and d > 0.12 and d < 0.40: kolon[x] = int(kolon.get(x, 0)) + 1
	return kolon

func semsiye_olc() -> void:
	gun_kur("rain")
	var M: Dictionary = g.street_background.f_stM()
	var gx: float = float(M.gx)
	var yy: float = float(M.walkY)
	var x0: float = gx + 160.0          # iki pencere pervazi (dikme) arasinda, sokak esyalarindan uzak
	g.j_WALKERS = []
	esya(false)
	var R: Image = await ciz()          # yayasiz, esyasiz yagmurlu kare
	var semsiyeli := -1.0
	var semsiyesiz: Array = []
	for k in range(0, 10):
		var s: bool = float(g.f_hash1(float(k) * 1.37)) < 0.8       # street_draw: yagmurda yayalarin %80'i semsiye tasir
		if s and semsiyeli < 0.0: semsiyeli = float(k)
		if not s: semsiyesiz.append(float(k))
	check(semsiyeli >= 0.0 and not semsiyesiz.is_empty(), "olcum icin hem semsiyeli hem semsiyesiz yaya tipi var")
	var bolge := Rect2i(int((x0 - 14.0) * 2.0), int((yy - 34.0) * 2.0), 56, 80)
	for dir in [1.0, -1.0]:
		yaya(x0, semsiyeli, dir)
		var A: Image = await ciz()
		var kolon := sap_kolonlari(A, R, bolge)
		var sap: Array = []
		for x in kolon:
			if int(kolon[x]) >= 16: sap.append(int(x))      # >= 8 mantik px boyunda dikey acik tahta cizgisi
		sap.sort()
		olc["semsiye yon %d" % int(dir)] = [sap, kolon.size()]
		check(sap.size() >= 2 and sap.size() <= 4, "semsiye sapi gorunur: >= 2 (1 mantik px) ve <= 4 HD piksel kalinliginda acik tahta dikey cizgi (yon %d): %s" % [int(dir), str(sap)])
		if sap.size() >= 2:
			var orta: float = (float(sap[0]) + float(sap[sap.size() - 1])) * 0.5 + 0.5
			var kisi: float = x0 * 2.0
			check(absf(orta - kisi) >= 4.0, "sap kisinin ortasindan gecmiyor (kafayi delmez): sap ortasi %.1f, kisi ortasi %.1f (yon %d)" % [orta, kisi, int(dir)])
			check(absf(orta - kisi) <= 9.0, "sap eldeki yerinde (kisiden en cok 4,5 mantik px uzakta): %.1f (yon %d)" % [absf(orta - kisi), int(dir)])
	# kontrol: olcum ayirt edici mi? Semsiyesiz yayalardan en az biri (giysisi sap tonunda uzun bir sutun yapmayan) her iki yonde sap benzeri cizgi VERMEZ
	var temiz_k := -1.0
	for k in semsiyesiz:
		var uzun := 0
		for dir in [1.0, -1.0]:
			yaya(x0, k, dir)
			var Z: Image = await ciz()
			var kolon0 := sap_kolonlari(Z, R, bolge)
			for x in kolon0:
				if int(kolon0[x]) >= 16: uzun += 1
		if uzun == 0 and temiz_k < 0.0: temiz_k = k
	check(temiz_k >= 0.0, "kontrol: semsiyesiz bir yayada sap benzeri dikey cizgi bulunmuyor (olcum ayirt edici)")
	g.j_WALKERS = []

# ------------------------------------------------------------------ 3) doner standi
func doner_olc() -> void:
	gun_kur("sun")
	g.j_WALKERS = []
	esya(true)
	var G: Dictionary = g.j_G
	var P: Dictionary = g.j_P
	var ust: float = float(g.j_LAY.spit.top)
	for kutle in [1.0, 0.5, 0.2]:
		G.spit.mass = kutle
		G.spit.sliceT = 0.0; G.spit.cutDepth = 0.0
		var D: Image = await ciz()
		var geo: Dictionary = g.koni_geo()
		var cx: float = float(geo.cx)
		var ct: float = float(geo.top)         # etin ust kenari (kapak)
		var kup: float = ct + float(geo.h) - 6.0
		var ad := "kutle %.1f" % kutle
		check(yakin(hd_piksel(D, cx - 4.0, ct - 5.0), P.mt2) and yakin(hd_piksel(D, cx + 4.0, ct - 5.0), P.mt2), "baski plakasi kapagin ustunde (%s): govde metal tonu" % ad)
		check(yakin(hd_piksel(D, cx - 4.0, ct - 6.0), P.mt0) and yakin(hd_piksel(D, cx + 4.0, ct - 6.0), P.mt0), "baski plakasinin ust kenari isikli (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 4.0, ct - 4.0), P.mt4) and yakin(hd_piksel(D, cx + 4.0, ct - 4.0), P.mt4), "baski plakasinin alt kenari golgeli (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 2.0, ct - 7.0), P.mt3) and yakin(hd_piksel(D, cx + 2.0, ct - 7.0), P.mt3), "plaka boyun halkasi plakanin hemen ustunde (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 2.0, kup), P.mt0) and yakin(hd_piksel(D, cx + 2.0, kup), P.mt0), "alt tutucu kupun agzi konin alt ucunda, isikli (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 3.0, kup + 3.0), P.mt2) and yakin(hd_piksel(D, cx + 3.0, kup + 3.0), P.mt2), "alt tutucu kupun govdesi metal (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 5.0, kup + 3.0), P.mt1) and yakin(hd_piksel(D, cx + 5.0, kup + 3.0), P.mt4), "kupun sol kenari isikli, sag kenari golgeli (%s)" % ad)
		check(yakin(hd_piksel(D, cx - 3.0, kup + 5.0), P.mt4) and yakin(hd_piksel(D, cx + 3.0, kup + 5.0), P.mt4), "kupun tabani golgeli (%s)" % ad)
		# eski havada duran kucuk plakanin yeri (mil govdesinin iki yani) artik bos: duvar rengi, metal degil
		var bos := true
		for yq in [ust - 14.0, ust - 13.0, ust - 12.0]:
			for xq in [cx - 4.0, cx + 4.0]:
				var c: Color = hd_piksel(D, xq, yq)
				for ton in ["mt0", "mt1", "mt2", "mt3"]:
					if yakin(c, P[ton], 0.04): bos = false
		check(bos, "eski havada duran plaka yok (%s)" % ad)
		# mil, ust plakadan tepsiye kesintisiz iner (merkez sutununda metal tonlari)
		var mil_kesik := 0
		for yq in range(int(ust) - 14, int(float(g.j_LAY.spit.bot)) + 2, 3):
			var c2: Color = hd_piksel(D, cx, float(yq))
			var metal := false
			for ton in ["mt1", "mt2", "mt3", "mt4"]:
				if yakin(c2, P[ton], 0.06): metal = true
			if not metal and float(yq) < ct - 8.0: mil_kesik += 1      # kapagin ustunde mil gorunmeli
		check(mil_kesik == 0, "mil ust plakadan baski plakasina kesintisiz (%s): %d kesik" % [ad, mil_kesik])
		olc["doner %s" % ad] = [ct, kup]
	esya(true)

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
	asil_sokak = g.street_draw
	altsinif = GDScript.new()
	altsinif.source_code = "extends \"res://scripts/rendering/street_draw.gd\"\nfunc f_drawStreetProps(_t = null, _l = null) -> Variant:\n\treturn null\n"
	check(altsinif.reload() == OK, "olcum icin esyasiz sokak sinifi kuruldu")
	await katman_olc()
	await semsiye_olc()
	await doner_olc()
	g.street_draw = asil_sokak
	print("OLCUM ", JSON.stringify(olc))
	for f in failures: push_error(f)
	print("SOKAK DONER GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
