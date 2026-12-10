# FIRARI + SOPA: DOKUNMATIK / KUMANDA / KLAVYE YOLU (28. tur; station_actions.gd + device_input.gd; fare yolu tests/firari.gd'de).
# Sopa duvarda iken "sopa" hedefi (gorunmezken yok), alma / asma eylemleri, sopa elde iken kosan firari hedefi + "Vur!" eylemi,
# bekleyen musteriye vurmanin cezasi, geri tusu sopayi asar, dokunus (device_input.dispatch_pointer) ile alma + vurma, kumanda
# odak hedefleri (add_stations: sopa gorunurse hedef; sopa elde ise kosan firari hedef).
#   godot --headless --path . --script tests/firari_giris.gd --quit-after 3000 -- --test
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
		game.stations.refresh()
		game.stations.tick(1.0 / 60.0)
		game.controls.tick(1.0 / 60.0)
		game.advance(1.0 / 60.0)

func fresh(gun := 6.0, mod := "controller") -> void:
	game.controls.release_all()
	game.session_system.f_resetProgress()
	game.j_G.up = {}
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 10000; game.j_G.timeLeft = 10000
	game.j_G.customers = []; game.j_G.coins = []
	game.j_G.cfg.slots = 5.0
	game.firari_system.zar_test = 1.0
	game.acele_system.zar_test = 1.0; game.elestirmen_system.zar_test = 1.0
	game.controls.set_mode(mod)
	game.stations.refresh()

func musteri(x := 208.0) -> Dictionary:
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = x; c.tx = x; c.items = [{"kind": "wrap"}]; c.done = [false]; c.earn = 0; c.patience = 0.9; c.homeless = false
	c.erase("acele"); c.erase("elestirmen"); c.erase("firari")
	return c

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func firari_kos(x := 142.0) -> Dictionary:
	var c := musteri(x)
	game.firari_system.f_yap(c)
	game.j_G.hand = tam()
	game.f_deliver(c)
	return c

func hedef_var(id: String) -> bool:
	for t in game.stations.targets:
		if str(t.id) == id: return true
	return false

func firari_hedefi() -> String:
	for t in game.stations.targets:
		if str(t.id).begins_with("firari:"): return str(t.id)
	return ""

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/firari-giris-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var F: Variant = game.firari_system
	# ---- 1) sopa hedefi: gorunurse var
	fresh(6.0)
	check(hedef_var("sopa"), "controller: the wall club is a target from day %d" % F.ILK_GUN)
	game.stations.select("sopa")
	var acts: Array = game.stations.actions()
	check(acts.size() >= 1 and acts[0].id == "stick_take" and acts[0].enabled, "club target: 'take the club' is the first action")
	check(game.stations.primary().id == "stick_take", "primary action of the club is take")
	game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(F.f_elde(), "A on the club takes it")
	game.stations.refresh()
	check(game.stations.primary().id == "stick_put", "with the club in hand, the club target offers 'hang back'")
	game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(F.f_sopa().faz == "duvarda", "A again hangs it back")
	fresh(2.0)
	check(not hedef_var("sopa"), "no club target on day 2 (hidden)")
	# ---- 2) elde sopa varken kosan firari hedef; "Vur!"
	fresh(6.0)
	var r := firari_kos(142.0)
	step(20)
	check(firari_hedefi() == "", "no runner target while the club is still on the wall")
	game.stations.select("sopa"); game.stations.accept(true, "test"); game.stations.accept(false, "test")
	game.stations.refresh()
	var fid := firari_hedefi()
	check(fid != "", "with the club in hand, the running customer is a target (%s)" % fid)
	game.stations.select(fid, false)
	check(game.stations.primary().id == "stick_hit" and game.stations.actions().size() == 1, "runner target: the only action is Hit")
	game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(r.state == "sersem" and float(game.j_G.stat.earned) > 0.0, "controller hit catches him (state %s, earned %s)" % [r.state, game.j_G.stat.earned])
	check(game.j_G.coins.size() >= 3, "coins scattered (%d)" % game.j_G.coins.size())
	# ---- 3) bekleyen musteriyi vurmak cezali (kumanda yolu)
	fresh(6.0)
	var m := musteri(208.0)
	game.stations.select("sopa"); game.stations.accept(true, "test"); game.stations.accept(false, "test")
	game.stations.refresh()
	var cid := ""
	for t in game.stations.targets:
		if str(t.id).begins_with("customer:"): cid = str(t.id)
	check(cid != "", "a waiting customer is still a target (%s)" % cid)
	game.stations.select(cid, false)
	check(game.stations.primary().id == "stick_hit", "with the club in hand, hitting is the action on a waiting customer")
	var lost0: float = float(game.j_G.stat.get("lost", 0.0))
	game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(m.state == "leave" and float(game.j_G.stat.get("lost", 0.0)) == lost0 + 1.0, "an innocent customer hit storms off (lost +1)")
	# ---- 4) baska bir istasyona dokunmak sopayi asar; geri tusu da
	fresh(6.0)
	game.stations.select("sopa"); game.stations.accept(true, "test"); game.stations.accept(false, "test")
	game.stations.refresh(); game.stations.select("bread", false)
	check(game.stations.primary().id == "stick_put", "any other station with the club in hand: 'hang the club'")
	game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(F.f_sopa().faz == "duvarda", "that action hangs the club back instead of using the station")
	game.stations.select("sopa"); game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(F.f_elde() and game.stations.back(), "the back button hangs a held club")
	check(F.f_sopa().faz == "duvarda", "back: club on the wall")
	# ---- 5) elde urunle sopa almak urunu yerine koyar
	fresh(6.0)
	game.j_G.hand = {"kind": "wrap", "state": "open", "meat": 0, "pickleN": 0, "yogurtN": 0, "friesN": 0}
	game.j_G.boards = [null, null, null, null, null, null]
	game.stations.select("sopa"); game.stations.accept(true, "test"); game.stations.accept(false, "test")
	check(F.f_elde() and game.j_G.hand == null, "taking the club with an item in hand returns the item first")
	# ---- 6) dokunmatik yol: dokunus sopayi alir, kosana dokunus vurur
	fresh(6.0, "touch")
	var rt := firari_kos(142.0)
	step(20)
	var s: Dictionary = game.j_ST.sopa
	var p := Vector2(float(s.x) + float(s.w) / 2.0, float(s.y) + float(s.h) / 2.0)
	game.controls.dispatch_pointer(p, true, "touch"); game.controls.dispatch_pointer(p, false, "touch")
	check(F.f_elde(), "touch: tapping the wall club takes it")
	game.stations.refresh()
	var q := Vector2(float(rt.x), float(rt.y) - 30.0)
	game.controls.dispatch_pointer(q, true, "touch"); game.controls.dispatch_pointer(q, false, "touch")
	check(rt.state == "sersem", "touch: tapping the running customer hits him (state %s)" % rt.state)
	step(60)
	# ---- 7) kumanda odak hedefleri (device_input.add_stations)
	fresh(6.0)
	game.controls.begin_targets(); game.controls.end_targets()
	var ust: Rect2 = Rect2(float(game.j_ST.sopa.x), float(game.j_ST.sopa.y), float(game.j_ST.sopa.w), float(game.j_ST.sopa.h))
	var bulundu := false
	for t in game.controls.targets: if t.rect == ust: bulundu = true
	check(bulundu, "focus targets include the wall club when visible")
	fresh(2.0)
	game.controls.begin_targets(); game.controls.end_targets()
	bulundu = false
	for t in game.controls.targets: if t.rect == ust: bulundu = true
	check(not bulundu, "focus targets omit the club on day 2")
	fresh(6.0)
	var rk := firari_kos(142.0)
	step(10)
	game.controls.begin_targets(); game.controls.end_targets()
	var n0: int = game.controls.targets.size()
	F.f_sopaAl()
	game.controls.begin_targets(); game.controls.end_targets()
	check(game.controls.targets.size() == n0 + 1, "with the club in hand the running customer becomes a focus target (%d -> %d)" % [n0, game.controls.targets.size()])
	print("FIRARI GIRIS ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(1 if not failures.is_empty() else 0)
