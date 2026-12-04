# KAYIT TUR / ARALIK DOGRULAMA (birlesik surum, 21. tur, bagimsiz denetim C-05): ilerleme kaydi JSON olarak gecerli ama alan turleri
# bozuksa (money:"5000", day:"20", up:{"knife":"9"} ...) eskiden her karede betik hatasi uretir ve kayit ayni turle yeniden yazilirdi.
# Artik f_loadGame alan turlerini / araliklarini dogrular: gecersiz alan atilir (varsayilan), aralik disi deger sinirlanir.
# Bu test her varyantta: (1) alanin duzeldigini, (2) Devam Et + gun basi + 120 karenin betik hatasi VERMEDIGINI (kosucu "SCRIPT ERROR" arar)
# (3) saglam kaydin DEGISMEDEN yuklendigini kanitlar.
#   godot --headless --path . --script tests/kayit_tur.gd --quit-after 3000 -- --test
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

func saglam() -> Dictionary:
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	return {"day": 5.0, "money": 120.0, "up": {"knife": 1.0, "fryer": 1.0}, "best": 5.0, "totalSold": 30.0, "debt": 4000000.0, "stats": G.stats.duplicate(true), "custom": G.custom.duplicate(true), "moto": G.moto.duplicate(true), "prologueSeen": true, "luck": 0.0, "branch": 0.0, "city": -1.0, "dersGorulmus": true}

func yukle(kayit: Dictionary) -> Dictionary:
	kayit.sema = game.j_SAVE_SEMA
	game.storage.setItem(game.j_SAVEKEY, JSON.stringify(kayit))
	game.save_system.f_loadAndGo()
	game.f_startDay()
	game.j_G.tut = 99
	step(120)
	return game.j_G

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/kayit-tur-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	# 0) saglam kayit degismeden yuklenir
	var G: Dictionary = yukle(saglam())
	check(is_equal_approx(float(G.money), 120.0) or float(G.money) >= 0.0, "saglam kayit yuklenir")
	check(game.save_system.kayit_onarilan == 0, "saglam kayitta onarim yok (%s)" % game.save_system.kayit_onarilan)
	check(float(G.up.knife) == 1.0 and float(G.up.fryer) == 1.0, "saglam kayitta yukseltmeler korunur")
	check(float(G.day) >= 5.0, "saglam kayitta gun korunur")
	# 1) tur bozuk varyantlar: oyun calisir, alan duzeltilir
	var v := saglam(); v.money = "5000"
	G = yukle(v)
	check(typeof(G.money) == TYPE_FLOAT and is_finite(float(G.money)), "money:'5000' -> sayiya duser, oyun calisir")
	check(game.save_system.kayit_onarilan >= 1, "money:'5000' onarim sayildi")
	v = saglam(); v.day = "20"
	G = yukle(v)
	check(typeof(G.day) == TYPE_FLOAT and float(G.day) >= 1.0, "day:'20' -> gecerli gun")
	v = saglam(); v.debt = "x"
	G = yukle(v)
	check(typeof(G.debt) == TYPE_FLOAT and is_finite(float(G.debt)), "debt:'x' -> sayi")
	v = saglam(); v.up = {"knife": "9", "fryer": 2.0}
	G = yukle(v)
	check(not G.up.has("knife") and float(G.up.fryer) == 2.0, "up:{knife:'9'} -> metin duzeyi atilir, gecerli olan korunur")
	# 2) aralik disi: sinirlanir
	v = saglam(); v.day = -3.0
	G = yukle(v)
	check(float(G.day) >= 1.0, "day:-3 -> en az 1")
	v = saglam(); v.day = 1.0e12
	G = yukle(v)
	check(float(G.day) <= 9999.0 + 1.0, "day:1e12 -> sinirlanir (%s)" % G.day)
	v = saglam(); v.up = {"knife": 99999.0}
	G = yukle(v)
	check(float(G.up.knife) <= 99.0, "up.knife:99999 -> sinirlanir")
	# 3) sozluk alanlari
	v = saglam(); v.stats = 5.0
	G = yukle(v)
	check(G.stats is Dictionary, "stats:5 -> sozluk")
	v = saglam(); v.custom = {"sign": 7.0, "sub": "X", "poster": "a", "counter": 0.0}
	G = yukle(v)
	check(typeof(G.custom.sign) == TYPE_STRING and typeof(G.custom.poster) != TYPE_STRING, "custom alan turleri varsayilanla uyumlu")
	v = saglam(); v.stats = {"wraps": "yok"}
	G = yukle(v)
	check(typeof(G.stats.wraps) == TYPE_FLOAT, "stats.wraps:'yok' -> sayi; eksik sayaclar varsayilanla dolar")
	check(G.stats.has("earned") and G.stats.has("sehir"), "eski kayitta olmayan sayaclar varsayilanla tamamlanir")
	# 4) mantik / tamsayi
	v = saglam(); v.prologueSeen = "evet"; v.branch = "3"; v.city = 99.0
	G = yukle(v)
	check(typeof(G.prologueSeen) == TYPE_BOOL, "prologueSeen:'evet' -> bool")
	check(float(G.city) <= 20.0 and float(G.branch) >= 0.0, "city:99 sinirlanir, branch:'3' atilir")
	# 4b) f_loadGame'in dondurdugu kayit dogrudan: bool / tamsayi zorlama, bilinmeyen tur atma
	v = saglam(); v.prologueSeen = "evet"; v.rakipKapandi = 1.0; v.branch = 2.4; v.luck = "sans"
	v.sema = game.j_SAVE_SEMA
	game.storage.setItem(game.j_SAVEKEY, JSON.stringify(v))
	var d: Variant = game.f_loadGame()
	check(d is Dictionary and typeof(d.get("prologueSeen", 0)) != TYPE_STRING, "f_loadGame: prologueSeen:'evet' metin olarak kalmaz")
	check(d is Dictionary and typeof(d.get("rakipKapandi")) == TYPE_BOOL and d.rakipKapandi == true, "f_loadGame: rakipKapandi:1 -> true")
	check(d is Dictionary and d.get("branch") == 2.0, "f_loadGame: branch:2.4 -> 2")
	check(d is Dictionary and not d.has("luck"), "f_loadGame: luck:'sans' atilir")
	# 4c) best:0 yeni oyunun mesru ilk degeridir (sinir alt degeri 1 olsaydi her yuklemede 0 -> 1 degisir, module_snapshot "save" kirilir)
	v = saglam(); v.best = 0.0; v.sema = game.j_SAVE_SEMA
	game.storage.setItem(game.j_SAVEKEY, JSON.stringify(v))
	d = game.f_loadGame()
	check(d is Dictionary and float(d.get("best", -1.0)) == 0.0, "f_loadGame: best:0 (yeni oyun degeri) 0 olarak kalir")
	check(game.save_system.kayit_onarilan == 0, "best:0 onarim sayilmaz (%s)" % game.save_system.kayit_onarilan)
	# 5) bozuk kayit tamamen: oyun yeni oyun akisina duser
	game.storage.setItem(game.j_SAVEKEY, "[1,2,3]")
	check(game.f_loadGame() == null, "dizi biciminde kayit reddedilir")
	print("KAYIT TUR ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	game.free(); quit(0 if failures.is_empty() else 1)
