# ANDROID GERI TUSU (birlesik surum, 21. tur, bagimsiz denetim bulgusu C-01): project.godot'ta quit_on_go_back varsayilani (true)
# oyunu, geri tusu bir paneli kapatsa BILE kapatiyordu. Artik quit_on_go_back=false; kabuk geri istegini kendisi isler:
#  1) acik pencere (modal) / panel / mola ONCE kapanir; bunlar cikis uretmez
#  2) oyunda (play) geri = mola, molada geri = devam
#  3) baslik ekraninda ve yapilacak baska sey yokken geri = uygulamadan cik (kok ekranda Android'in alisik oldugu davranis)
#  4) dukkan / diger sahnelerde geri asla cikis degildir (gun ici kayip riski, kazara cikis yok)
#  5) _notification(WM_GO_BACK_REQUEST) gercekten geri_istegi'ne baglidir (test kipinde platform_game._notification calismaz, kabuk calisir)
#   godot --headless --path . --script tests/geri_tusu.gd --quit-after 3000 -- --test
extends SceneTree
var shell: Control
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func settle() -> void:
	for i in 3: await process_frame

func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func oyun_gunu() -> void:
	game.session_system.f_resetProgress()
	game.f_startDay()
	game.j_G.tut = 99
	game.j_G.shutT = 0.0
	step(2)

func dukkan() -> void:
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	G.day = 6.0
	G.money = 500.0
	G.prologueSeen = true
	G.dersGorulmus = true
	G.ders = null
	G.scene = "shop"
	game.j_SHOP.sec = null
	step(3)

func panelleri_kapat() -> void:
	for k in ["CUSTOM", "PAYP", "BRP", "SESP", "STATS", "BSP", "TARIFP"]: game.get("j_" + k).open = false
	game.j_G.crate.open = false

func run() -> void:
	check(ProjectSettings.get_setting("application/config/quit_on_go_back", true) == false, "project.godot: quit_on_go_back=false (motor geri tusunda kendiliginden kapatmaz)")
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	await settle()
	game = shell.game
	game.j_MUTED = true
	check(shell.has_method("geri_istegi"), "kabukta geri_istegi var")
	# 1) baslik ekrani
	game.j_G.scene = "title"
	panelleri_kapat()
	step(2)
	check(shell.geri_istegi(), "baslik ekrani, hicbir sey acik degil: geri = cik")
	# ses paneli acik: once kapanir, cikis degil; ikincisi cikis
	game.j_SESP.open = true
	check(not shell.geri_istegi() and not game.j_SESP.open, "baslikta panel acik: geri paneli kapatir, cikmaz")
	check(shell.geri_istegi(), "panel kapandiktan sonra ikinci geri: cik")
	# yardim penceresi (modal)
	shell.show_help()
	check(shell.modal.visible, "yardim penceresi acildi")
	check(not shell.geri_istegi() and not shell.modal.visible, "acik pencere: geri pencereyi kapatir, cikmaz")
	check(shell.geri_istegi(), "pencere kapaninca baslikta geri yine cik")
	# 2) oyun: play -> pause -> play, hicbiri cikis degil
	oyun_gunu()
	panelleri_kapat()
	check(game.j_G.scene == "play", "gun basladi (play)")
	check(not shell.geri_istegi() and game.j_G.scene == "pause", "oyunda geri = mola (cikmaz)")
	check(not shell.geri_istegi() and game.j_G.scene == "play", "molada geri = devam (cikmaz)")
	# oyunda acik panel: once panel kapanir, mola acilmaz
	game.j_SESP.open = true
	check(not shell.geri_istegi() and not game.j_SESP.open and game.j_G.scene == "play", "oyunda panel acik: geri yalniz paneli kapatir")
	# 4) dukkan: asla cikis degil
	dukkan()
	panelleri_kapat()
	check(not shell.geri_istegi(), "dukkan sahnesinde geri cikis uretmez")
	var dukkan_sahnesi: String = str(game.j_G.scene)
	check(dukkan_sahnesi == "shop", "dukkandaki geri sahneyi bozmaz")
	for sahne in ["prologue", "intro", "end", "night", "report"]:
		game.j_G.scene = sahne
		check(not shell.geri_istegi(), "sahne '%s': geri cikis uretmez" % sahne)
	# back() sozlesmesi: true = bir sey yapti, false = yapilacak bir sey yoktu
	oyun_gunu()
	panelleri_kapat()
	check(game.controls.back() == true and game.j_G.scene == "pause", "controls.back(): oyunda mola acar ve true doner")
	check(game.controls.back() == true and game.j_G.scene == "play", "controls.back(): molayi kapatir ve true doner")
	game.j_G.scene = "title"
	panelleri_kapat()
	check(game.controls.back() == false, "controls.back(): baslikta yapilacak bir sey yok, false doner")
	# 5) _notification baglantisi: oyundayken WM_GO_BACK_REQUEST molaya alir (ve uygulamayi KAPATMAZ: bu test hala calisiyor)
	oyun_gunu()
	panelleri_kapat()
	shell._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.j_G.scene == "pause", "WM_GO_BACK_REQUEST kabuk uzerinden molaya alir")
	shell._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.j_G.scene == "play", "ikinci WM_GO_BACK_REQUEST oyuna doner")
	print("GERI TUSU: ", checks, " kontrol, ", failures.size(), " hata")
	if not failures.is_empty():
		for f in failures: print("  HATA: ", f)
		quit(1)
		return
	print("GERI TUSU TAMAM")
	quit(0)
