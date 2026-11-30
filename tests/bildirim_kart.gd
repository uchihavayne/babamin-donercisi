# BASARIM BILDIRIMI / YUKSELTME KARTI (birlesik surum, 13. tur): dukkanda alttaki yukseltme karti (fiyat, etki) acikken basarim
# bildirimi karti ORTMEZ (ust ortada durur); kart yokken ve diger sahnelerde eskisi gibi altta kalir.
#   godot --headless --path . --script tests/bildirim_kart.gd --quit-after 3000 -- --test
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

func kur(sahne: String) -> void:
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	G.day = 6.0
	G.money = 900.0
	G.prologueSeen = true
	G.dersGorulmus = true
	G.ders = null
	G.scene = sahne
	game.j_SHOP.sec = null
	game.j_BSQ.kuyruk = []
	game.j_BSQ.erase("kutu")
	game.j_SHOP.erase("kartKutu")
	step(3)

func bildir() -> void:
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	step(2)

func rozet(id: String) -> Vector2:
	for u in game.j_UPG:
		if u.id == id:
			var y: Variant = game.interface_draw.f_upgRozetYeri(u)
			return Vector2(float(y[0]), float(y[1]))
	return Vector2(-100, -100)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/bildirim-kart-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	# 1) dukkan + acik yukseltme karti: bildirim kartla kesismez, ekranin icinde, ustte
	kur("shop")
	game.j_SHOP.sec = "fryer"
	step(2)
	check(game.j_SHOP.get("kartAcik") == true and game.j_SHOP.has("kartKutu"), "the upgrade card is open")
	bildir()
	var kart: Rect2 = game.j_SHOP.kartKutu
	var kutu: Rect2 = game.j_BSQ.kutu
	check(not kart.intersects(kutu), "the achievement toast does not cover the open upgrade card (card %s, toast %s)" % [str(kart), str(kutu)])
	check(kutu.position.y < kart.position.y and kutu.position.y >= 25.0, "the toast sits at the top, below the top bar (%s)" % str(kutu))
	check(Rect2(0, 0, 480, 270).encloses(kutu), "the toast stays on screen")
	# 2) kart acik degilken (dukkan): eskisi gibi altta
	kur("shop")
	bildir()
	kutu = game.j_BSQ.kutu
	check(kutu.position.y > 150.0, "with no card the toast stays at the bottom as before (%s)" % str(kutu))
	# 3) gun sonu ve oyun sahnesi: altta (dukkanda kart acikken gunun baslamasi bayragi eski halde birakir; sahne denetimi sart)
	kur("shop")
	game.j_SHOP.sec = "fryer"
	step(2)
	check(game.j_SHOP.get("kartAcik") == true, "setup: the card is open right before the day starts")
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 1000
	step(2)
	bildir()
	kutu = game.j_BSQ.kutu
	check(str(game.j_G.scene) == "play" and kutu.position.y > 150.0, "in the play scene the toast stays at the bottom (%s)" % str(kutu))
	game.j_G.stat.earned = 500.0; game.j_G.stat.wraps = 10.0
	game.session_system.f_endDay()
	game.tarif_system.f_durum().yeni = []
	step(2)
	bildir()
	kutu = game.j_BSQ.kutu
	check(str(game.j_G.scene) == "dayend" and kutu.position.y > 150.0, "in the day-end scene the toast stays at the bottom (%s)" % str(kutu))
	# 4) kart kapaninca (secim kalkinca) bildirim tekrar altta
	kur("shop")
	game.j_SHOP.sec = "knife"
	step(2)
	game.j_SHOP.sec = null
	game.j_IN.x = 240.0; game.j_IN.y = 140.0
	step(2)
	bildir()
	kutu = game.j_BSQ.kutu
	check(game.j_SHOP.get("kartAcik") == false and kutu.position.y > 150.0, "after the card closes the toast returns to the bottom (%s)" % str(kutu))
	# 5) uc ekran en-boy yuksekligi (ust guvenli alan): bildirim yine ekran icinde ve kartla kesismez
	for ust in [0.0, 14.0]:
		kur("shop")
		game.j_VIEW.top = ust
		game.j_SHOP.sec = "fryer"
		step(2)
		bildir()
		kart = game.j_SHOP.kartKutu
		kutu = game.j_BSQ.kutu
		check(not kart.intersects(kutu) and Rect2(0, 0, 480, 270).encloses(kutu), "safe-area top %d: toast on screen and clear of the card (card %s toast %s)" % [int(ust), str(kart), str(kutu)])
		game.j_VIEW.top = 0.0
	print("BILDIRIM KART ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
