# BASARIM BILDIRIMI / YUKSELTME KARTI (birlesik surum, 13. tur): dukkandaki yukseltme karti (fiyat, etki) acikken basarim bildirimi karti ORTMEZ;
# kart yokken (dukkan) eskisi gibi altta kalir. 27. tur: kart rozetin yaninda acildigi icin bildirim yalniz kartla KESISIRSE uste cikar.
# 21. tur (bagimsiz denetim B-03): OYUN sirasinda da ust ortada durur (altta DEPO panelinin alt satirlarini / DOGRA etiketini ortuyordu);
# MOLA, gun sonu karti ya da shell penceresi acikken BEKLER (karartmanin ustunde parlak duruyor, suresi akip gidiyordu).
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
	check(Rect2(0, 0, 480, 270).encloses(kutu), "the toast stays on screen")
	# 27. tur: kart rozetin YANINDA acilir (artik hep altta degil): fritoz karti pencere bandinda, bildirim varsayilan yerinde (altta) kalir
	check(kutu.position.y > 150.0, "the fryer card sits above its badge, so the toast keeps its normal place at the bottom (%s)" % str(kutu))
	# kart altta ise (depo rozeti ekranin alt kenarinda) bildirim uste cikar
	kur("shop")
	game.j_SHOP.sec = "store"
	step(2)
	bildir()
	kart = game.j_SHOP.kartKutu
	kutu = game.j_BSQ.kutu
	check(kart.position.y > 150.0 and not kart.intersects(kutu) and kutu.position.y < kart.position.y and kutu.position.y >= 25.0, "a card at the bottom pushes the toast to the top, below the top bar (card %s, toast %s)" % [str(kart), str(kutu)])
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
	check(str(game.j_G.scene) == "play" and kutu.position.y < 60.0 and kutu.position.y >= 25.0, "in the play scene the toast sits at the top, below the HUD band (%s)" % str(kutu))
	# oyun sirasinda alt serit (DEPO paneli / DOGRA etiketi / hazirlik tezgahi, y >= 200) bildirimle ortusmez
	check(kutu.end.y < 200.0, "the play-scene toast clears the bottom strip (%s)" % str(kutu))
	# mola: bildirim bekler (zaman akmaz, cizilmez)
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	game.j_G.scene = "pause"
	game.j_BSQ.erase("kutu")
	step(30)
	check(not game.j_BSQ.has("kutu") and is_equal_approx(float(game.j_BSQ.kuyruk[0].t), 1.0), "the toast waits during the pause (no drawing, timer frozen)")
	game.j_G.scene = "play"
	step(2)
	check(game.j_BSQ.has("kutu") and float(game.j_BSQ.kuyruk[0].t) > 1.0, "the toast resumes after the pause")
	# shell penceresi (yardim / ayarlar) acik: bekler
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	game.overlay_open = true
	game.j_BSQ.erase("kutu")
	step(30)
	check(not game.j_BSQ.has("kutu") and is_equal_approx(float(game.j_BSQ.kuyruk[0].t), 1.0), "the toast waits while a shell window is open")
	game.overlay_open = false
	game.j_G.stat.earned = 500.0; game.j_G.stat.wraps = 10.0
	game.session_system.f_endDay()
	game.tarif_system.f_durum().yeni = []
	step(2)
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	game.j_BSQ.erase("kutu")
	step(30)
	check(str(game.j_G.scene) == "dayend" and not game.j_BSQ.has("kutu") and is_equal_approx(float(game.j_BSQ.kuyruk[0].t), 1.0), "in the day-end scene the toast waits for the card to close")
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
	# 6) 27. tur ("her detayina kadar bak"): ogretici (oyun) ve dukkan dersi acikken bildirim BEKLER. "Ilk Durum" basarimi ogreticinin SON adiminda
	# ("Paralari topla") acilir; ust ortadaki bildirim o seridin TAMAMINI ortuyordu (tools/ekran_senaryo.gd ogretici_hepsi --basarim 1).
	kur("shop")
	game.f_startDay()
	game.j_G.tut = 0.0; game.j_G.shutT = 0; game.j_G.spawnT = 100000   # 1. adim girdi bekler: kendiliginden ilerlemez
	step(2)
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	game.j_BSQ.erase("kutu")
	step(30)
	check(str(game.j_G.scene) == "play" and not game.j_BSQ.has("kutu") and is_equal_approx(float(game.j_BSQ.kuyruk[0].t), 1.0), "the toast waits while the tutorial runs (it used to cover the tutorial banner)")
	game.j_G.tut = 99.0
	step(2)
	check(game.j_BSQ.has("kutu") and float(game.j_BSQ.kuyruk[0].t) > 1.0, "the toast shows once the tutorial is over")
	# dukkan dersi (ilk dukkan ziyareti): panelin ustune binmesin
	kur("shop")
	game.j_G.dersGorulmus = false
	game.j_G.ders = {"adim": 0.0, "t": 1.0, "verildi": false}
	game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
	game.j_BSQ.erase("kutu")
	step(30)
	check(not game.j_BSQ.has("kutu") and is_equal_approx(float(game.j_BSQ.kuyruk[0].t), 1.0), "the toast waits while the shop lesson panel is open")
	game.j_G.ders = null; game.j_G.dersGorulmus = true
	step(2)
	check(game.j_BSQ.has("kutu") and float(game.j_BSQ.kuyruk[0].t) > 1.0, "the toast shows once the shop lesson is over")
	print("BILDIRIM KART ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
