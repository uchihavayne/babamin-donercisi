# DOKUNMATIK YAKALAMA (birlesik surum, 13. tur, "mobil once"): arayuz dugmeleri 15-17 mantiksal px (telefonda ~3-4 mm), parmak ucu
# 8-10 mm. Dokunmatik kipte arayuz sahnelerinde hicbir hedefin icine dusmeyen ama en yakin hedefe <= TOUCH_SNAP px olan dokunus
# o hedefe yapistirilir (device_input.snap_touch); fare / oyun sahnesi / prolog / giris karti degismez. Dukkandaki yukseltme
# rozetleri de gezinme hedefidir (kol / klavye yon tuslari rozetlere atlar).
#   godot --headless --path . --script tests/dokunma_yakala.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func dokun(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0; e.position = p; e.pressed = down
	game._input(e); step(2)

func tap(p: Vector2) -> void:
	dokun(p, true); dokun(p, false)

func tikla(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p; e.pressed = down; e.button_index = MOUSE_BUTTON_LEFT
		game._input(e); step(2)

func dukkan(para := 500.0) -> void:
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	G.day = 6.0
	G.money = para
	G.prologueSeen = true
	G.dersGorulmus = true
	G.ders = null
	G.scene = "shop"
	for k in ["CUSTOM", "BSP", "TARIFP", "STATS", "SESP", "BRP", "PAYP"]: game.get("j_" + k).open = false
	game.j_SHOP.sec = null
	step(3)

func hedef(etiket_basi: String) -> Rect2:
	for t in game.controls.targets:
		if str(t.label).begins_with(etiket_basi): return t.rect
	return Rect2()

func rozet(id: String) -> Vector2:
	for u in game.j_UPG:
		if u.id == id:
			var y: Variant = game.interface_draw.f_upgRozetYeri(u)
			return Vector2(float(y[0]), float(y[1]))
	return Vector2(-100, -100)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/dokunma-yakala-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	game.controls.set_mode("touch")
	# ---- 1) dukkan: GUN dugmesinin hemen disina (4 px) dokunmak gunu baslatir
	dukkan()
	var gun: Rect2 = hedef("GÜN")
	check(gun.size.x > 0.0, "the day button is a registered target (%s)" % str(gun))
	var yan := Vector2(gun.end.x + 4.0, gun.position.y + gun.size.y / 2.0)
	check(not gun.has_point(yan), "the test tap really lands outside the button")
	tap(yan)
	check(str(game.j_G.scene) != "shop", "a tap 4 px outside the day button still starts the day (scene %s)" % str(game.j_G.scene))
	# ---- 2) menzil disi (12 px): hicbir sey olmaz
	dukkan()
	gun = hedef("GÜN")
	tap(Vector2(gun.end.x + 12.0, gun.position.y + gun.size.y / 2.0))
	check(str(game.j_G.scene) == "shop", "a tap 12 px away from every target does nothing")
	tap(Vector2(240, 150))
	check(str(game.j_G.scene) == "shop", "a tap on empty counter space does nothing")
	# ---- 3) yukseltme rozeti: 4 px disaridan secilir (rozet 18x18)
	dukkan()
	var r: Vector2 = rozet("knife")
	tap(r + Vector2(9.0 + 4.0, 0.0))
	check(game.j_SHOP.sec == "knife", "a tap 4 px outside an upgrade badge selects it (sec %s)" % str(game.j_SHOP.sec))
	# ---- 4) iki dugme arasi bosluk: en yakin kazanir (SUBELER 164-218 | KISISELLESTIR 222-306)
	dukkan(150.0)
	var subeler: Rect2 = hedef("ŞUBELER")
	var kisisel: Rect2 = hedef("KİŞİSELLEŞTİR")
	check(subeler.size.x > 0.0 and kisisel.size.x > 0.0 and absf(kisisel.position.x - subeler.end.x - 4.0) < 0.5, "layout assumption: 4 px gap between SUBELER and KISISELLESTIR (%s %s)" % [str(subeler), str(kisisel)])
	tap(Vector2(subeler.end.x + 1.0, subeler.position.y + 8.0))
	check(game.j_BRP.open and not game.j_CUSTOM.open, "a tap in the gap, 1 px from SUBELER, opens SUBELER")
	game.j_BRP.open = false; step(3)
	tap(Vector2(kisisel.position.x - 1.0, kisisel.position.y + 8.0))
	check(game.j_CUSTOM.open and not game.j_BRP.open, "a tap in the gap, 1 px from KISISELLESTIR, opens KISISELLESTIR")
	# ---- 5) fare degismez: 4 px disaridaki tiklama hicbir sey yapmaz
	game.controls.set_mode("mouse")
	dukkan()
	gun = hedef("GÜN")
	tikla(Vector2(gun.end.x + 4.0, gun.position.y + gun.size.y / 2.0))
	check(str(game.j_G.scene) == "shop", "the mouse is NOT snapped: a click 4 px outside the day button does nothing")
	tikla(Vector2(gun.end.x - 4.0, gun.position.y + gun.size.y / 2.0))
	check(str(game.j_G.scene) != "shop", "a mouse click inside the day button still works")
	# ---- 6) oyun sahnesi / prolog / giris kartinda yakalama yok
	game.controls.set_mode("touch")
	dukkan()
	gun = hedef("GÜN")
	var disarda := Vector2(gun.end.x + 4.0, gun.position.y + gun.size.y / 2.0)
	for sahne in ["play", "prologue", "intro"]:
		game.j_G.scene = sahne
		check(game.controls.snap_touch(disarda) == disarda, "no snapping in the '%s' scene" % sahne)
	game.j_G.scene = "shop"
	check(game.controls.snap_touch(disarda) != disarda, "snapping is active in the shop")
	# yapisan nokta hedefin icinde ve menzil icinde kalir
	var s: Vector2 = game.controls.snap_touch(disarda)
	check(gun.has_point(s) and s.distance_to(disarda) <= game.controls.TOUCH_SNAP + 0.5, "the snapped point is inside the button and within the snap range (%s -> %s)" % [str(disarda), str(s)])
	# hedefin icindeki dokunus oldugu gibi kalir
	var ic := gun.get_center()
	check(game.controls.snap_touch(ic) == ic, "a tap already inside a target is left alone")
	# ---- 7) yazi girisi sirasinda yakalama yok
	game.j_TEXTIN.active = true
	check(game.controls.snap_touch(disarda) == disarda, "no snapping while text is being typed")
	game.j_TEXTIN.active = false
	# ---- 8) rozetler gezinme hedefi: kol / klavye yon tuslari dukkanda rozetlere ulasir
	dukkan()
	var rozet_hedef := 0
	for t in game.controls.targets:
		if str(t.label) == "upgrade": rozet_hedef += 1
	check(rozet_hedef == game.j_UPG.size(), "every upgrade badge is a navigation target (%d of %d)" % [rozet_hedef, game.j_UPG.size()])
	game.controls.set_mode("controller")
	game.pointer(Vector2(gun.get_center()))
	game.controls.focus_direction(Vector2.DOWN)
	check(game.controls.target_index >= 0 and str(game.controls.targets[game.controls.target_index].label) == "upgrade", "D-pad down from the day button lands on an upgrade badge")
	# ---- 9) ders (ogretici) acikken rozet hedefi eklenmez (ders kendi tiklamasini yonetir)
	game.controls.set_mode("touch")
	dukkan()
	game.j_G.dersGorulmus = false
	game.j_G.ders = {"adim": 0.0, "t": 0.0, "verildi": false}
	step(3)
	var rozet_ders := 0
	for t in game.controls.targets:
		if str(t.label) == "upgrade": rozet_ders += 1
	check(rozet_ders == 0, "no upgrade-badge targets while the lesson overlay is open")
	print("DOKUNMA YAKALA ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
