# KAOS TURU (birlesik surum): oyunu HD acik, tam yukseltmeli, gercek kabukla
# (main.tscn) acar ve her birkac karede istasyon sisteminden RASTGELE gecerli
# bir eylem secer; arada rastgele fare tiklamalari ve zorla olaylar (yagmur,
# kesinti, bahis teklifi, kedi, telefon siparisi, gece hirsizi, gun sonu /
# dukkan gecisi). Amac: calisma zamani hatalarini (SCRIPT ERROR) ve gorsel
# kusurlari yakalamak. Ara ara ekran goruntusu kaydeder.
#   godot --path . --resolution 960x540 --script tests/kaos.gd -- --test --gpu-test [--kare 9000] [--tohum 7] [--cikti klasor]
#       [--gec 1]  (13. tur) geç oyun durumları: gün 2-130, 0-9 şube, rastgele şehir, borç / icra birikimi / ihtar, bol / az para, hikâye kartları
#       [--menu 1] (13. tur) oyun dışı sahnelerde (başlık, giriş, dükkân, gün sonu, kartlar, paneller) rastgele fare / DOKUNMA / tuş + takılma denetimi;
#                  her karede değişmezlik denetimi (para / borç / gün sayı, icra durumu); ihlal varsa çıkış kodu 1
extends SceneTree

var shell: Control
var g: Node
var rng := RandomNumberGenerator.new()
var sayac := {}
var gec := false
var menu := false
var ihlaller := {}
var sahne_kare := 0          # bulunulan oyun disi sahnede ust uste gecen kare
var son_sahne := ""

func arg(ad: String, varsayilan: String = "") -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(ad)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else varsayilan

func _initialize() -> void:
	create_timer(900.0).timeout.connect(func() -> void: print("BEKCI: zaman asimi"); quit(2))
	call_deferred("calis")

func say(k: String) -> void:
	sayac[k] = int(sayac.get(k, 0)) + 1

func tikla(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = shell.game_rect.position + p * shell.game_rect.size / Vector2(480, 270)
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		g.advance(1.0 / 60.0)

func tam_yukselt() -> void:
	g.j_G.up = {}
	for u in g.j_UPG:
		g.j_G.up[u.id] = float(rng.randi_range(0, u.lv.size()))

func stoklar() -> void:
	g.j_G.meat = maxf(g.j_G.meat, 6.0)
	for k in g.j_G.stock.keys():
		g.j_G.stock[k] = maxf(float(g.j_G.stock[k]), 6.0)

func gec_durum() -> void:
	var G: Dictionary = g.j_G
	G.day = float(rng.randi_range(2, 130))
	var sube := rng.randi_range(0, g.j_BRANCH.size())
	G.branch = float(sube)
	G.city = float(rng.randi_range(-1, sube - 1)) if sube > 0 else -1.0
	var r := rng.randf()
	G.money = 0.0 if r < 0.1 else floorf(pow(10.0, rng.randf_range(1.0, 8.5)))
	G.debt = 0.0 if rng.randf() < 0.15 else floorf(rng.randf_range(1000.0, 5000000.0))
	var I: Dictionary = g.icra_system.f_durum()
	I.birikim = minf(float(G.debt), floorf(rng.randf_range(0.0, 400000.0)))
	I.sonraki = float(G.day) + float(rng.randi_range(0, 8))
	I.ihtar = float(rng.randi_range(0, 1))
	I.atla = 0.0
	I.sonuc = null
	var H: Dictionary = g.hikaye_system.f_durum()
	H.gorulen = []
	for k in g.j_HIKAYE.size():
		if rng.randf() < 0.5: H.gorulen.append(str(g.j_HIKAYE[k].id))
	H.sira = []

func gun_basla() -> void:
	tam_yukselt()
	g.j_G.day = float(rng.randi_range(2, 14))
	if gec: gec_durum()
	# Baba'nin Defteri: rastgele sayida sayfa bulunmus (tarifli siparisler, defter dugmesi, yeni sayfa karti)
	var tarif_d: Dictionary = g.tarif_system.f_durum()
	tarif_d.bulunan = []; tarif_d.yeni = []; tarif_d.gorulen = []
	for i in rng.randi_range(0, g.j_TARIF.size()): tarif_d.bulunan.append(str(g.j_TARIF[i].id))
	g.f_startDay()
	g.j_G.tut = 99; g.j_G.shutT = 0
	stoklar()
	say("gun")

func olay() -> void:
	match rng.randi_range(0, 9):
		0:
			g.j_G.weather = "rain" if g.j_G.weather != "rain" else "sun"; g.j_G.rainT = 30.0; say("olay_yagmur")
		1:
			g.j_G.kesinti = {"faz": "kesik", "t": 0.0, "sure": 6.0, "uyari": 0.0}; say("olay_kesinti")
		2:
			if g.j_BAHIS.size() > 0:
				var t: Dictionary = g.j_BAHIS[rng.randi_range(0, g.j_BAHIS.size() - 1)]
				g.j_G.rakip = {"faz": "teklif", "t": 0.0, "girisT": 0.0, "x": 300.0, "tip": t.id,
					"hedef": g.J.method(t, "hedef", [g.j_G]), "para": 300.0, "selam": "Selam", "ilk": false}
				say("olay_bahis")
		3:
			var M: Dictionary = g.street_background.f_stM()
			g.j_G.kedi = {"faz": "gelis", "t": 0.0, "girisT": 0.0, "miyav": 0.0, "x": M.gx + M.gw + 10.0}; say("olay_kedi")
		4:
			if g.j_G.phone is Dictionary and g.j_G.phone.get("state") == "idle":
				g.j_G.phone.state = "ring"; g.j_G.phone.t = 0.0; say("olay_telefon")
		5:
			g.j_G.timeLeft = 0.5; say("olay_gun_sonu")
		_:
			pass

func ihlal(ok: bool, m: String) -> void:
	if ok: return
	var k := "sahne %s gun %d: %s" % [str(g.j_G.scene), int(g.j_G.day), m]
	ihlaller[k] = int(ihlaller.get(k, 0)) + 1

func sayi_mi(v: Variant) -> bool:
	return (v is float or v is int) and not is_nan(float(v)) and not is_inf(float(v))

func denetle() -> void:
	var G: Dictionary = g.j_G
	for k in ["money", "debt", "day", "branch", "timeLeft"]:
		ihlal(sayi_mi(G.get(k)), k + " sayi degil: " + str(G.get(k)))
	if sayi_mi(G.get("money")): ihlal(float(G.money) >= 0.0, "para eksi")
	if sayi_mi(G.get("debt")): ihlal(float(G.debt) >= 0.0, "borc eksi")
	var I: Variant = G.get("icra")
	if I is Dictionary:
		for k in ["birikim", "sonraki", "ihtar", "muhur", "atla"]:
			ihlal(sayi_mi(I.get(k)), "icra." + k + " sayi degil")
		if sayi_mi(I.get("birikim")): ihlal(float(I.birikim) >= 0.0, "icra birikim eksi")
		if sayi_mi(I.get("ihtar")): ihlal(float(I.ihtar) == 0.0 or float(I.ihtar) == 1.0, "ihtar 0/1 degil")
		if sayi_mi(I.get("atla")): ihlal(float(I.atla) >= 0.0, "atla eksi")

func tus(k: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		g.advance(1.0 / 60.0)

func dokun(p: Vector2, idx: int, surukle: bool) -> void:
	var yer: Vector2 = shell.game_rect.position + p * shell.game_rect.size / Vector2(480, 270)
	var d := InputEventScreenTouch.new()
	d.index = idx
	d.position = yer
	d.pressed = true
	Input.parse_input_event(d)
	await process_frame
	g.advance(1.0 / 60.0)
	if surukle:
		var m := InputEventScreenDrag.new()
		m.index = idx
		m.position = yer + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
		m.relative = m.position - yer
		Input.parse_input_event(m)
		await process_frame
		g.advance(1.0 / 60.0)
	d = InputEventScreenTouch.new()
	d.index = idx
	d.position = yer
	d.pressed = false
	Input.parse_input_event(d)
	await process_frame
	g.advance(1.0 / 60.0)

# oyun disi sahnelerde (baslik / giris / dukkan / gun sonu / kartlar / paneller): rastgele fare, dokunma ve tus
func menu_maymunu(sahne: String) -> void:
	var r := rng.randf()
	var p := Vector2(rng.randf_range(2, 478), rng.randf_range(2, 268))
	# bilinen onemli yerler: ust cubuk (GUN N / paneller), kart ortasi (TAMAM / DUKKANA GIT), baslik
	var h := rng.randf()
	if h < 0.18: p = Vector2(rng.randf_range(100, 475), rng.randf_range(4, 22))
	elif h < 0.36: p = Vector2(rng.randf_range(180, 300), rng.randf_range(150, 215))
	elif h < 0.46 and sahne == "shop":
		var u: Dictionary = g.j_UPG[rng.randi_range(0, g.j_UPG.size() - 1)]
		var yer: Variant = g.interface_draw.f_upgRozetYeri(u)
		p = Vector2(float(yer[0]), float(yer[1]))
	if r < 0.45: await tikla(p); say("m_fare")
	elif r < 0.75: await dokun(p, rng.randi_range(0, 2), rng.randf() < 0.4); say("m_dokunma")
	elif r < 0.9:
		var t: Array = [KEY_ESCAPE, KEY_ENTER, KEY_SPACE, KEY_P, KEY_TAB, KEY_E, KEY_Q, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_F1]
		await tus(t[rng.randi_range(0, t.size() - 1)]); say("m_tus")
	else:
		# dukkanda gercek satin alma yolu (kart dugmesi dahil degil: durum duzeyinde) ve gun/arka plan
		if sahne == "shop":
			var u2: Dictionary = g.j_UPG[rng.randi_range(0, g.j_UPG.size() - 1)]
			if g.upgrade_system.buy(str(u2.id)): say("m_alim")

func eylem() -> void:
	var st = g.stations
	if st == null: return
	st.refresh()
	if st.targets.is_empty(): return
	var t: Dictionary = st.targets[rng.randi_range(0, st.targets.size() - 1)]
	st.select(t.id)
	var secenek: Array = []
	for a in st.actions():
		if a.enabled: secenek.append(a)
	if secenek.is_empty():
		say("eylem_yok")
		return
	var a: Dictionary = secenek[rng.randi_range(0, secenek.size() - 1)]
	st.press(a.id, "kaos")
	say("eylem_" + str(a.id))
	if not st.holding.is_empty():
		for i in rng.randi_range(5, 40):
			await process_frame
			g.advance(1.0 / 60.0)
		st.release("kaos")

func calis() -> void:
	root.size = Vector2i(960, 540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(960, 540)
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	# kabuk ayarlari (F1 yardim penceresinde bosluk / enter bir ayari degistirebilir) baska testlerin paylastigi
	# res://artifacts/platform-settings.cfg dosyasina YAZILMASIN: menu maymunu "dogrudan dokunma" ayarini kapatip
	# sonraki kabuk testlerini (counter_design_visual, ingredient_input_visual) sessizce bozuyordu
	shell.settings_path = arg("--cikti", "res://artifacts/kaos") + "/kaos-ayar.cfg"
	shell.game.stations.enabled = true
	g = shell.game
	g.j_MUTED = true
	g.localization.f_setLang("tr")
	rng.seed = int(arg("--tohum", "7"))
	gec = arg("--gec", "0") == "1"
	menu = arg("--menu", "0") == "1"
	var kare := int(arg("--kare", "9000"))
	var klasor := arg("--cikti", "res://artifacts/kaos")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(klasor))
	gun_basla()
	var ekran := 0
	for n in kare:
		await process_frame
		g.advance(1.0 / 60.0)
		var sahne: String = str(g.j_G.scene)
		if menu and n % 3 == 0: denetle()
		if sahne == son_sahne: sahne_kare += 1
		else:
			son_sahne = sahne
			sahne_kare = 0
		if sahne != "play":
			say("sahne_" + sahne)
			if menu:
				# oyun disi sahne: yoğun fare / dokunma / tus; takilma (3600 kare ~ 1 dk) olursa kaydet ve yeni gun kur
				if n % 4 == 0: await menu_maymunu(sahne)
				if sahne_kare > 3600:
					say("TAKILDI_" + sahne)
					ihlal(false, "sahnede takildi (3600 kare): " + sahne)
					sahne_kare = 0
					gun_basla()
				elif rng.randf() < 0.0008:
					gun_basla()
				continue
			if sahne == "shop" and rng.randf() < 0.2 and g.tarif_system.f_bulunanSayi() > 0:
				g.j_TARIFP.open = not g.j_TARIFP.open; g.j_TARIFP.sec = rng.randi_range(0, g.j_TARIF.size() - 1); say("defter")
			if sahne == "dayend" and rng.randf() < 0.2 and g.tarif_system.f_bulunanSayi() > 0:
				g.tarif_system.f_durum().yeni = [str(g.j_TARIF[rng.randi_range(0, g.j_TARIF.size() - 1)].id)]; say("yeni_sayfa")
			# gun sonu / dukkan / gece / duraklat: birkac kare goster, sonra yeni gun
			if rng.randf() < 0.02:
				if sahne == "dayend" and rng.randf() < 0.5:
					g.j_G.scene = "shop"
				else:
					gun_basla()
			continue
		stoklar()
		if n % 7 == 0: await eylem()
		if n % 53 == 0: await tikla(Vector2(rng.randf_range(4, 476), rng.randf_range(20, 266)))
		if n % 400 == 0: olay()
		if menu and sahne_kare > 900 and n % 50 == 0 and rng.randf() < 0.5: g.j_G.timeLeft = 0.5; say("olay_gun_sonu_zorla")   # menu turunda dukkan / gun sonu sahneleri de sik gorulsun
		if n % 997 == 0 and rng.randf() < 0.3:
			g.j_G.scene = "pause"; say("sahne_pause_zorla")
		if n % 750 == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(klasor + "/kaos_%02d.png" % ekran)
			ekran += 1
	print("KAOS ", JSON.stringify(sayac))
	print("IHLAL ", JSON.stringify(ihlaller))
	quit(0 if ihlaller.is_empty() else 1)
