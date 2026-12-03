# DONER ALANI (birlesik surum, 19. tur, kullanici ekran goruntusu: dönerin sol yarisi daire icinde, "böyle tıklayamıyorum, olmuyor"):
#  1) fare ile ACIK depo donerin kesilmesini engellemez (eskiden depoyu acik birakinca doner SESSIZCE kesilmiyordu, imlec bicak olmuyordu)
#  2) elde urun varken doner uzerinde fare gezdirmek nedenini yazar ("Elin dolu — kesmek için önce bırak"), kesmez; tekrar tekrar yazmaz
#  3) etkin alan donerin tamamini ve kenar payini kapsar (x 44-96); disinda kesmez; Baba (uncle) alaniyla ortusmez
#  4) bos elle ve depo kapaliyken eski davranis aynen: kesilir
#   godot --headless --path . --script tests/doner_alan.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n:
		game.stations.refresh(); game.stations.tick(1.0/60); game.controls.tick(1.0/60)
		game.game_loop.f_updatePlay(1.0/60)
		game.effects.f_inEnd()

func fresh() -> void:
	game.controls.release_all(); game.j_G.up = {}; game.f_startDay()
	game.j_G.shutT = 0; game.j_G.tut = 99; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.meat = 0; game.j_G.hint = ""; game.j_G.hintT = 0.0
	game.controls.set_mode("mouse")

func hareket(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.relative = Vector2.ZERO; game._input(mm)
	step(1)

# dikey fircalama: 3 kez asagi-yukari; kazanilan et birimi
func firca(x: float) -> float:
	hareket(Vector2(x, 30))
	for r in 3:
		for y in range(60, 150, 6): hareket(Vector2(x, y))
		for y in range(150, 60, -6): hareket(Vector2(x, y))
	return float(game.j_G.meat)

func hazir_durum() -> Dictionary:
	return {"kind": "wrap", "state": "ready", "meat": 4.0, "pickleN": 4.0, "yogurtN": 4.0, "friesN": 4.0, "sauce": null, "paper": true, "born": 0.0, "pop": 0.0}

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/doner-alan-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var sp: Dictionary = game.j_ST.spit
	# ---- 3) alan: tamami + kenar payi; Baba ile ortusmez
	check(float(sp.x) <= 46.0 and float(sp.x) + float(sp.w) >= 94.0, "the spit target covers the whole visible cone with a margin (x %s-%s)" % [sp.x, float(sp.x) + float(sp.w)])
	check(float(game.j_ST.uncle.x) + float(game.j_ST.uncle.w) <= float(sp.x), "and does not overlap the chef (uncle) target")
	# ---- 4) eski davranis: bos el, depo kapali -> her x'te keser (alanin icinde), disinda kesmez
	var ici: Array[String] = []
	var disi: Array[String] = []
	for x in [44.0, 52.0, 60.0, 68.0, 76.0, 84.0, 92.0, 95.0]:
		fresh()
		if firca(x) <= 0.0: ici.append(str(x))
	for x in [30.0, 40.0, 98.0, 106.0]:
		fresh()
		if firca(x) > 0.0: disi.append(str(x))
	check(ici.is_empty(), "rubbing anywhere inside the spit area cuts meat (no dead column: %s)" % ", ".join(ici))
	check(disi.is_empty(), "and nothing is cut outside it (%s)" % ", ".join(disi))
	# ---- 1) acik depo (fare): kesilir
	fresh(); game.j_G.crate.open = true; game.j_G.crate.a = 1.0
	check(game.can_manual_cut(), "with the depot open the mouse may still cut")
	var et_depo := firca(66.0)
	check(et_depo > 0.0, "rubbing the spit with the depot panel open cuts meat (%s)" % et_depo)
	check(not str(game.j_G.hint).contains("Elin dolu"), "with an empty hand there is no 'hand full' hint ('%s')" % game.j_G.hint)
	check(game.j_G.crate.open, "and the depot panel is left as it was")
	# kumanda / klavye / dokunmada acik depo kisayolu hala engeller (mevcut tasarim: tests/cutting.gd)
	fresh(); game.j_G.crate.open = true; game.controls.set_mode("controller")
	check(not game.can_manual_cut(), "controller keeps the open depot blocking the slice shortcut (existing design)")
	fresh(); game.j_G.crate.open = true; game.controls.set_mode("touch")
	check(not game.can_manual_cut(), "touch keeps the open depot blocking too")
	# ---- 2) elde urun: kesmez, nedenini yazar, spam yapmaz
	fresh(); game.j_G.hand = hazir_durum()
	var et_el := firca(66.0)
	check(et_el == 0.0 and game.j_G.hand is Dictionary, "holding an item nothing is cut and the item stays in hand")
	check(str(game.j_G.hint).contains("Elin dolu"), "and the player is told why ('%s')" % game.j_G.hint)
	game.j_G.hint = ""; game.j_G.hintT = 1.5
	for y in range(60, 150, 6): hareket(Vector2(66, y))
	check(str(game.j_G.hint) == "", "the hint is not repeated while an earlier hint is still showing")
	fresh(); game.j_G.hand = hazir_durum()
	hareket(Vector2(300, 100)); hareket(Vector2(305, 110)); hareket(Vector2(310, 100))
	check(str(game.j_G.hint) == "", "no hint when the pointer is not over the spit")
	game.localization.f_setLang("tr")
	print("DONER ALAN ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
