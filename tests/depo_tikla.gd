# DEPO TIKLAMA (birlesik surum, 19. tur, kullanici ekran goruntusu: "turşuya basıyorum bazen doldurmuyor, üstüne başka bir şey mi geliyor"):
# acik DEPO paneli tezgahin USTUNE cizilir ama altindaki kagit makinesi (298,208) ve tahtadaki acik durum (x 249-280) basisi
# SURUKLEME olarak yutuyordu: satirlarin ortasinda / solunda "olu bolge" vardi (fare yolu; dokunmada yoktu). Ayrica dokunma /
# kumanda yolunda elde urun varken depo hic acilmiyor / dolmuyordu (fare elindekini geri birakip dolduruyordu).
#  1) fare ve dokunma, GERCEK olaylarla: iki satirin (turşu, yoğurt) her noktasi doldurur; depo acik kalir, surukleme / sarma baslamaz
#     (bos tezgah ve iki tahtada acik durum ile)
#  2) elde urun varken depo istasyonuna dokunmak (fare / dokunma / kumanda) elindekini geri birakir ve depoyu acar; acik depoyu
#     doldurmak eldekine dokunmaz (fare yolundaki gibi)
#  3) geri birakacak yer yoksa uyarir, hicbir sey olmaz (depo acilmaz, el korunur)
#  4) ayni kural diger istasyonlarda da (patates cuvali) her aygitta ayni
#   godot --headless --path . --script tests/depo_tikla.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []
var senaryo := "bos"

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(count := 1) -> void:
	for i in count:
		game.stations.refresh(); game.stations.tick(1.0/60); game.controls.tick(1.0/60)
		game.game_loop.f_updatePlay(1.0/60)
		game.effects.f_inEnd()

func fresh(up := {}) -> void:
	game.controls.release_all()
	game.j_G.up = up.duplicate()
	game.f_startDay()
	game.j_G.shutT = 0; game.j_G.tut = 99; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.stock.pickle = 0; game.j_G.stock.yogurt = 0; game.j_G.money = 100000
	game.j_G.hint = ""

# senaryo "tahtada_durum": iki tahtanin ikisinde de ICINDE malzeme olan acik durum (surukleyerek sarilabilir)
func kur() -> void:
	fresh({"board": 2.0} if senaryo != "bos" else {})
	if senaryo != "bos":
		for bi in game.j_G.boards.size():
			game.f_newWrap(bi)
			game.j_G.boards[bi].meat = 2.0

func tikla(mod: String, p: Vector2) -> void:
	game.controls.set_mode(mod)
	if mod == "touch":
		var e := InputEventScreenTouch.new(); e.position = p; e.pressed = true; e.index = 0; game._input(e)
		step(2)
		var u := InputEventScreenTouch.new(); u.position = p; u.pressed = false; u.index = 0; game._input(u)
	else:
		var mm := InputEventMouseMotion.new(); mm.position = p; mm.relative = Vector2.ZERO; game._input(mm); step(2)
		var m := InputEventMouseButton.new(); m.position = p; m.pressed = true; m.button_index = MOUSE_BUTTON_LEFT; game._input(m)
		step(2)
		var r := InputEventMouseButton.new(); r.position = p; r.pressed = false; r.button_index = MOUSE_BUTTON_LEFT; game._input(r)
	step(4)

func kumanda(id: String) -> void:
	game.controls.set_mode("controller")
	game.stations.select(id)
	game.stations.accept(true); step(2); game.stations.accept(false); step(3)

func hazir_durum() -> Dictionary:
	return {"kind": "wrap", "state": "ready", "meat": 4.0, "pickleN": 4.0, "yogurtN": 4.0, "friesN": 4.0, "sauce": null, "paper": true, "born": 0.0, "pop": 0.0}

func merkez(key: String) -> Vector2:
	var s: Dictionary = game.j_ST[key]
	return Vector2(s.x + s.w / 2.0, s.y + s.h / 2.0)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/depo-tikla-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	# ---- 1) iki satirin her noktasi (fare + dokunma; bos tezgah + tahtada durum)
	for sen in ["bos", "tahtada_durum"]:
		senaryo = sen
		for mod in ["mouse", "touch"]:
			for i in 2:
				var anahtar: String = ["pickle", "yogurt"][i]
				kur()
				var rr: Array = game.stock_system.f_crateSlotRect(i)
				var deneme := 0
				var olu: Array[String] = []
				var surukle := 0
				for yy in range(int(rr[1]) + 2, int(rr[1] + rr[3]), 6):
					for xx in range(int(rr[0]) + 2, int(rr[0] + rr[2]), 8):
						kur(); game.j_G.crate.open = true; game.j_G.crate.a = 1.0
						var onceki: float = float(game.j_G.stock[anahtar])
						tikla(mod, Vector2(xx, yy))
						deneme += 1
						if not float(game.j_G.stock[anahtar]) > onceki: olu.append("%d,%d" % [xx, yy])
						if game.j_G.drag != null or not game.j_G.crate.open: surukle += 1
						if senaryo != "bos":
							for b in game.j_G.boards:
								if b is Dictionary and float(b.get("roll", 0.0)) > 0.0: surukle += 1
				check(olu.is_empty(), "[%s / %s] %s satiri: her nokta doldurur (%d denemede olu bolge: %s)" % [sen, mod, anahtar, deneme, ", ".join(olu.slice(0, 6))])
				check(surukle == 0, "[%s / %s] %s satiri: surukleme / sarma baslamaz, depo kapanmaz (%d)" % [sen, mod, anahtar, surukle])
	# ---- 2) elde urun varken depo: ac -> doldur (uc aygit)
	senaryo = "bos"
	for mod in ["mouse", "touch", "controller"]:
		fresh()
		game.controls.set_mode(mod)
		game.j_G.hand = hazir_durum()
		if mod == "controller": kumanda("crate")
		else: tikla(mod, merkez("crate"))
		check(game.j_G.crate.open and game.j_G.hand == null, "%s: elde durum varken depoya dokunmak elindekini geri birakir ve depoyu acar" % mod)
		check(game.j_G.boards[0] is Dictionary and game.j_G.boards[0].state == "ready", "%s: geri birakilan durum bos tahtada" % mod)
		game.j_G.hand = hazir_durum(); game.j_G.boards[0] = null
		var s0: Array = game.stock_system.f_crateSlotRect(0)
		if mod == "controller": kumanda("refill:pickle")
		else: tikla(mod, Vector2(s0[0] + 20, s0[1] + 10))
		check(float(game.j_G.stock.pickle) > 0.0 and game.j_G.hand is Dictionary and game.j_G.crate.open, "%s: acik depoyu doldurmak eldeki duruma dokunmaz (stok %s)" % [mod, game.j_G.stock.pickle])
	# ---- 3) yer yok: depo acilmaz, el korunur, nedeni yazilir (uc aygit)
	for mod in ["mouse", "touch", "controller"]:
		fresh()
		game.controls.set_mode(mod)
		var dolu: Dictionary = hazir_durum(); dolu.state = "rolled"
		game.j_G.boards[0] = dolu
		game.j_G.hand = hazir_durum()
		if mod == "controller": kumanda("crate")
		else: tikla(mod, merkez("crate"))
		check(not game.j_G.crate.open and game.j_G.hand is Dictionary and game.j_G.boards[0] == dolu, "%s: geri birakacak yer yoksa depo acilmaz, el ve tahta korunur" % mod)
		check(str(game.j_G.hint).contains("yer"), "%s: ve nedeni yazilir ('%s')" % [mod, game.j_G.hint])
	# ---- 4) patates cuvali: elde urun varken (uc aygit) once geri birakir, sonra patates alinir
	for mod in ["mouse", "touch", "controller"]:
		fresh()
		game.controls.set_mode(mod)
		game.j_G.hand = hazir_durum()
		if mod == "controller": kumanda("potato")
		else: tikla(mod, merkez("potato"))
		check(game.j_G.hand == null and (game.j_G.cut.potato or game.J.truth(game.j_G.get("flyP"))), "%s: elde durum varken patates cuvalina basmak elindekini birakir ve patates alir" % mod)
	game.localization.f_setLang("tr")
	print("DEPO TIKLA ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
