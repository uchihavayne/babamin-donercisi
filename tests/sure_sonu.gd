# SURE SONU + DISARIDA SIRA YOK (birlesik surum, 18. tur, kullanici: "zaman bitti mi gun biter, musteri biter" ve "disarda musteri
# sira bekleme olayini kaldir"):
#  1) sure 0'a inince gun ANINDA biter; iceridekiler (servis edilmemisler dahil) gunle birlikte biter, kacan sayilmaz, kepenk /
#     "son musteriler" asamasi ve yazisi yok; son 15 sn yeni musteri hala gelmez
#  2) yer yokken gelen musteri hic gelmez (camin onunde / kapida sira yok): sessizce, kacan da sayilmaz; gelis denemesi kisa sure
#     (YER_BEKLE) sonra tekrarlanir, yer bosalinca yeni musteri hemen bos yere girer; gun sonu kartinda "kapidan donen" satiri yok
#   godot --headless --path . --script tests/sure_sonu.gd --quit-after 3000 -- --test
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

func fresh(up := {}) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = up.duplicate()
	game.j_G.day = 6.0
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 10000; game.j_G.timeLeft = 100
	game.j_G.customers = []
	game.j_G.inspect = null; game.j_G.kedi = null; game.j_G.rakip = null; game.j_G.kesinti = null
	game.j_FT.clear()

func bekleyen(items := [{"kind": "wrap", "sauce": null}], sabir := 0.9) -> Dictionary:
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	# patMax buyuk: bekleyenin sabri testin icinde tukenip kacan sayilmasin
	c.state = "wait"; c.x = c.tx; c.items = items; c.done = []; c.patience = sabir; c.patMax = 9999.0
	for i in items: c.done.append(false)
	return c

func yazilar() -> Array:
	var out: Array = []
	for f in game.j_FT: out.append(str(f.s))
	return out

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/sure-sonu-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var CS = game.customer_system
	var GL = game.game_loop
	# ---- 1a) son 15 saniyede yeni musteri gelmez; sure varken gelir
	check(GL.SON_MUSTERI == 15.0, "the no-new-customers window is still the last 15 s")
	fresh()
	game.j_G.timeLeft = 14.0; game.j_G.spawnT = 0.01
	step(60)
	check(game.j_G.customers.is_empty(), "no new customer in the last 15 s")
	game.j_G.timeLeft = 20.0; game.j_G.spawnT = 0.01
	step(5)
	check(game.j_G.customers.size() == 1, "customers still arrive while there is time")
	# ---- 1b) sure dolunca bekleyen musteri olsa da gun HEMEN biter (kapanis asamasi yok)
	fresh()
	var c := bekleyen()
	game.j_G.timeLeft = 0.05
	step(10)
	check(game.j_G.scene == "dayend", "time up with a waiting customer: the day ends at once (scene %s)" % game.j_G.scene)
	check(float(game.j_G.stat.lost) == 0.0 and float(game.j_G.stat.wraps) == 0.0, "the customer still inside is neither lost nor served (lost %s)" % game.j_G.stat.lost)
	check(not game.j_G.has("kapanis") or game.j_G.get("kapanis") == null, "there is no closing phase state any more")
	check(not yazilar().has("SON MÜŞTERİLER") and not str(game.j_G.hint).contains("Kepenk"), "and no 'last customers' / shutter message is shown")
	# ---- 1c) birkac musteri ve yarim urunlerle de ayni: ilk karede biter, tekrar tekrar bitmez
	fresh()
	bekleyen(); bekleyen()
	game.j_G.hand = tam()
	game.j_G.timeLeft = 0.01
	var gun0: float = float(game.j_G.stats.days)
	step(1)
	check(game.j_G.scene == "dayend" and float(game.j_G.stats.days) == gun0 + 1.0, "even with two customers and a ready wrap in hand the day ends in one frame")
	step(120)
	check(game.j_G.scene == "dayend" and float(game.j_G.stats.days) == gun0 + 1.0, "and is booked exactly once")
	# ---- 1d) sure dolmadan hemen onceki servis sayilir
	fresh()
	c = bekleyen()
	game.j_G.hand = tam()
	game.j_G.timeLeft = 0.5
	game.f_deliver(c)
	step(60)
	check(game.j_G.scene == "dayend" and float(game.j_G.stat.wraps) == 1.0, "a serve just before time up still counts")
	# ---- 1e) ogretici gununde sure islemez (gun bitmez)
	fresh()
	game.j_G.day = 1.0
	game.j_G.timeLeft = 0.05
	game.j_G.tut = 3
	step(30)
	check(game.j_G.scene == "play", "the tutorial still holds the clock (scene %s)" % game.j_G.scene)
	# ---- 2a) yer yok: gelen musteri hic gelmez; sira durumu hic olusmaz
	fresh()
	var yer := int(game.j_G.cfg.slots)
	for i in yer: bekleyen()
	var n: int = game.j_G.customers.size()
	game.customer_system.f_spawnCustomer()
	check(n == yer and game.j_G.customers.size() == n, "all %d places taken: the arrival simply does not come (%d customers)" % [yer, game.j_G.customers.size()])
	var sira := 0
	for g in game.j_G.customers:
		if str(g.state) in ["sira", "sira_gir", "sira_git"]: sira += 1
	check(sira == 0, "nobody waits outside in a queue")
	check(not game.j_G.stat.has("yerYok") and float(game.j_G.stat.lost) == 0.0, "nothing is counted: no 'turned away' tally, no lost customer")
	check(not CS.has_method("sira_musterileri") and not CS.has_method("sira_guncelle") and not CS.has_method("kapidan_don") and not CS.has_method("sokakta"), "the queue code is gone from the customer system")
	# ---- 2b) gercek dongu: atlanan gelisten sonra sayac KISA sureye (YER_BEKLE) kurulur: yer acilinca uzun beklemeden yeni musteri
	#          girsin (eskiden kapidaki sira bu akisi saglardi), ama kimse disarida beklemesin
	check(is_equal_approx(CS.YER_BEKLE, 1.0), "the retry delay for a skipped arrival is one second")
	game.j_G.spawnT = 0.0001
	game.j_G.timeLeft = 300.0
	step(2)
	check(float(game.j_G.spawnT) > 0.5 and float(game.j_G.spawnT) <= CS.YER_BEKLE and game.j_G.customers.size() == n, "a skipped arrival retries soon (timer %.2f s), nobody was added" % float(game.j_G.spawnT))
	# ---- 2c) bir yer bosalinca sonraki gelis (zamanlayicinin kendi akisiyla, ~1 sn icinde) bos yere girer: siradan degil, kapidan yururken
	var giden: Dictionary = game.j_G.customers[0]
	var yer_no := int(giden.slot)
	game.j_G.customers.remove_at(0)
	step(75)
	var yeni: Dictionary = game.j_G.customers.back()
	check(game.j_G.customers.size() == n and int(yeni.slot) == yer_no and str(yeni.state) in ["walkin", "wait"], "when a place frees up the next arrival takes it within ~1 s (slot %s, %s)" % [yeni.slot, yeni.state])
	check(float(game.j_G.stat.lost) == 0.0, "and still nothing is counted as lost")
	# ---- 2d) cikmakta olan musteri (leave) yerini birakmistir: dolu dukkanda yeni musteri o yere girer; bekleyen yerini birakmaz
	fresh()
	for i in yer: bekleyen()
	var kalan0: Dictionary = game.j_G.customers[0]
	var cikan: Dictionary = game.j_G.customers[1] if yer > 1 else game.j_G.customers[0]
	cikan.state = "leave"; cikan.leaveDir = 1.0
	var bos_slot := int(cikan.slot)
	var say0: int = game.j_G.customers.size()
	game.customer_system.f_spawnCustomer()
	var gelen2: Dictionary = game.j_G.customers.back()
	check(game.j_G.customers.size() == say0 + 1 and int(gelen2.slot) == bos_slot and str(gelen2.state) == "walkin", "a leaving customer frees the place for the next arrival (slot %s -> %s)" % [bos_slot, gelen2.slot])
	check(yer < 2 or int(gelen2.slot) != int(kalan0.slot), "and the arrival never takes a place that is still occupied")
	# ---- 2e) gun sonu karti: "kapidan donen" satiri yok
	fresh()
	game.j_G.stat.lost = 5.0; game.j_G.stat.wraps = 20.0; game.j_G.stat.earned = 900.0; game.j_G.stat.musteri = 20.0
	game.session_system.f_endDay()
	game.j_G.sceneT = 5.0
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	var yazi := JSON.stringify(game.text_draw.izle)
	game.text_draw.izle = null
	check(game.j_G.scene == "dayend" and yazi.contains("Kaçan müşteri") and not yazi.contains("kapıdan dönen") and not yazi.contains("kapidan"), "the day-end card shows lost customers but no 'turned away at the door' line")
	# ---- 2f) lider (Demirkent) gelince icerideki musteriler gider; sira kodu yok sayilir
	fresh()
	bekleyen(); bekleyen()
	game.j_G.ferman = {"liste": [], "ceza": 0.0, "kapandi": false, "kagit": 0.0, "kagitT": 0.0, "kayit": [], "kacan": 0.0}
	game.j_G.lider = {"state": "bekle", "t": 0.0, "x": game.j_W + 40.0, "y": 152.0, "tx": 250.0, "sabir": 1.0, "istek": null, "sonuc": null}
	game.leader_system.f_updateLider(1.0 / 60)
	var gidiyor := 0
	for g in game.j_G.customers:
		if str(g.state) == "leave": gidiyor += 1
	check(gidiyor == 2, "when the leader arrives the customers inside leave as before (%d)" % gidiyor)
	print("SURE SONU ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
