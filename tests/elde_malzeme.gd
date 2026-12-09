# ELDE URUN VARKEN MALZEME (birlesik surum, 18. tur, kullanici: "turşuya basiyorum bazen doldurmuyor"): dokunmatik / kumanda /
# klavye yolunda elde urun varken malzeme ya da lavas istasyonuna dokunmak SESSIZCE hicbir sey yapmiyordu; fare yolu ise elindekini
# tezgaha geri birakip malzemeyi ekliyordu. Simdi uc aygitta da ayni: elindeki geri birakilir, sonra eylem yapilir; yer yoksa
# "Koyacak yer yok" uyarisi verilir ve hicbir sey tuketilmez. Gercek fare / dokunma olaylari ve gercek istasyon eylemleri.
#   godot --headless --path . --script tests/elde_malzeme.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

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
	game.controls.release_all(); game.j_G.up = up; game.f_startDay()
	game.j_G.shutT = 0; game.j_G.tut = 99; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.meat = 16; game.j_G.stock.pickle = 16; game.j_G.stock.yogurt = 16; game.j_G.friesTray = 16
	game.j_G.hint = ""

func center(key: String) -> Vector2:
	var s: Dictionary = game.j_ST[key]
	return Vector2(s.x + s.w / 2.0, s.y + s.h / 2.0)

# bir "dokunus": secili aygitta istasyonun ortasina basip birakir
func dokun(mod: String, key: String) -> void:
	game.controls.set_mode(mod)
	if mod == "controller":
		game.stations.select(key.replace("friesT", "friesT"))
		game.stations.accept(true); step(2); game.stations.accept(false); step(3)
		return
	var p := center(key)
	if mod == "touch":
		var e := InputEventScreenTouch.new(); e.position = p; e.pressed = true; e.index = 0; game._input(e)
		step(2)
		var u := InputEventScreenTouch.new(); u.position = p; u.pressed = false; u.index = 0; game._input(u)
	else:
		var m := InputEventMouseButton.new(); m.position = p; m.pressed = true; m.button_index = MOUSE_BUTTON_LEFT; game._input(m)
		step(2)
		var r := InputEventMouseButton.new(); r.position = p; r.pressed = false; r.button_index = MOUSE_BUTTON_LEFT; game._input(r)
	step(3)

func hazir_durum() -> Dictionary:
	return {"kind": "wrap", "state": "ready", "meat": 4.0, "pickleN": 4.0, "yogurtN": 4.0, "friesN": 4.0, "sauce": null, "paper": true, "born": 0.0, "pop": 0.0}

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/elde-malzeme-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	for mod in ["mouse", "touch", "controller"]:
		# 1) iki tahta: biri acik (turşu bekliyor), elde hazir durum -> elindeki bos tahtaya doner, turşu acik duruma gider
		fresh({"board": 1.0}); game.controls.set_mode(mod)
		game.f_newWrap(0)
		game.j_G.hand = hazir_durum()
		dokun(mod, "pickle")
		var w: Variant = game.j_G.boards[0]
		check(game.j_G.hand == null, "%s: tapping pickles with a finished wrap in hand puts it back first" % mod)
		check(game.j_G.boards[1] is Dictionary and game.j_G.boards[1].state == "ready", "%s: the held wrap came back to the free board" % mod)
		# 26. tur: kademeli doldurma: bir dokunus 1 birim koyar (maşa yok)
		check(w is Dictionary and w.pickleN == 1 and game.j_G.stock.pickle == 15, "%s: and the pickle still went onto the open wrap (one unit: stock 16 -> 15)" % mod)
		# 2) tek tahta bos, tek durum elde: geri birakilir; turşu alacak acik urun yok -> nedeni soylenir, stok harcanmaz
		fresh(); game.controls.set_mode(mod)
		game.j_G.hand = hazir_durum()
		dokun(mod, "pickle")
		check(game.j_G.hand == null and game.j_G.boards[0] is Dictionary, "%s: the lone held wrap is put back on the empty board" % mod)
		check(game.j_G.stock.pickle == 16, "%s: no pickles are used up when there is no open wrap to put them on" % mod)
		if mod != "mouse":
			check(str(game.j_G.hint) != "", "%s: and the player is told why (hint '%s')" % [mod, game.j_G.hint])
		# 3) hic bos tahta yok: elindeki geri birakilamaz -> yazili uyari, hicbir sey degismez
		fresh(); game.controls.set_mode(mod)
		var dolu: Dictionary = hazir_durum(); dolu.state = "rolled"
		game.j_G.boards[0] = dolu
		game.j_G.hand = hazir_durum()
		dokun(mod, "pickle")
		check(game.j_G.hand is Dictionary and game.j_G.boards[0] == dolu, "%s: with no room to put it down the held wrap stays in hand" % mod)
		check(str(game.j_G.hint).contains("yer"), "%s: and says there is no room ('%s')" % [mod, game.j_G.hint])
		check(game.j_G.stock.pickle == 16, "%s: nothing is consumed" % mod)
		# 3b) hic bos tahta yok AMA acik durum malzeme bekliyor: yer yoksa malzeme de EKLENMEZ (fare yolu eskiden de boyleydi)
		fresh({"board": 1.0}); game.controls.set_mode(mod)
		game.f_newWrap(0)
		var dolu2: Dictionary = hazir_durum(); dolu2.state = "rolled"
		game.j_G.boards[1] = dolu2
		game.j_G.hand = hazir_durum()
		dokun(mod, "pickle")
		check(game.j_G.hand is Dictionary and game.j_G.boards[1] == dolu2, "%s: no room to put the held wrap down -> it stays in hand even with an open wrap waiting" % mod)
		check(game.j_G.boards[0].pickleN == 0 and game.j_G.stock.pickle == 16 and str(game.j_G.hint).contains("yer"), "%s: and no pickles go on / are used up, the player is told there is no room ('%s')" % [mod, game.j_G.hint])
		# 4) lavas: elde durum, iki bos tahta -> elindeki bir tahtaya doner, yeni lavas digerine alinir
		fresh({"board": 1.0}); game.controls.set_mode(mod)
		game.j_G.hand = hazir_durum()
		dokun(mod, "bread")
		check(game.j_G.hand == null and game.j_G.boards[0] is Dictionary and game.j_G.boards[1] is Dictionary, "%s: tapping the flatbread with a wrap in hand puts it back, then takes a new flatbread" % mod)
		# 5) el bossa hicbir sey degismez (eski davranis): dogrudan ekler
		fresh(); game.controls.set_mode(mod)
		game.f_newWrap(0)
		dokun(mod, "pickle")
		check(game.j_G.boards[0].pickleN == 1 and game.j_G.stock.pickle == 15, "%s: with an empty hand pickles go on as before (one unit per tap)" % mod)
	game.localization.f_setLang("tr")
	print("ELDE MALZEME ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
