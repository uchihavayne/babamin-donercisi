# OZEL KARAKTER TANISMASI (birlesik surum, 16. tur): bes ozel musterinin (kuzeyli, kimyager, cirak, kralice, bilge) tezgaha ilk gelisinde
# esprili repligi bir kez gosterilir (systems/customers/tanisma_system.gd); gizli basarim "Tanidik Yuzler" (bes karakter).
#   godot --headless --path . --script tests/tanisma.gd --quit-after 3000 -- --test
extends SceneTree
const J = preload("res://scripts/js_compat.gd")
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(count := 1) -> void:
	for i in count: game.advance(1.0 / 60)

func fresh() -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = {}
	game.j_G.day = 6.0
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 1000
	game.j_G.customers = []
	game.j_G.hint = ""
	game.acele_system.zar_test = 1.0

func gelen(kalip: String) -> Dictionary:
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	c.look = c.look.duplicate()
	c.look.kalip = kalip
	return c

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/tanisma-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var T: Variant = game.tanisma_system
	var kalipler: Array = ["kuzeyli", "kimyager", "cirak", "kralice", "bilge"]
	for k in kalipler: check(game.j_KALIP_REPLIK.has(k) and game.j_OZEL_KALIP.has(k), "special character '%s' has a catchphrase" % k)
	# ---- 1) ilk gelis: replik bir kez
	fresh()
	check(T.f_sayi() == 0, "no special character met on a fresh save")
	var c1 := gelen("kuzeyli")
	T.f_geldi(c1)
	check(str(game.j_G.hint) == "\"" + str(game.j_KALIP_REPLIK.kuzeyli) + "\"", "first meeting shows the catchphrase in quotes ('%s')" % str(game.j_G.hint))
	check(T.f_sayi() == 1 and game.j_G.stats.tanisilan.kuzeyli == 1.0, "the character is recorded in the persistent stats")
	check(float(game.j_G.hintT) >= 3.0, "the line stays on screen long enough to read")
	game.j_G.hint = ""
	T.f_geldi(c1)
	check(str(game.j_G.hint) == "" and T.f_sayi() == 1, "the second meeting is silent")
	# ---- 2) siradan musteri: replik yok
	var c2 := gelen("isci")
	game.j_G.hint = ""
	T.f_geldi(c2)
	check(str(game.j_G.hint) == "" and T.f_sayi() == 1, "an ordinary customer type has no catchphrase and is not recorded")
	var c3 := gelen("")
	T.f_geldi(c3)
	check(T.f_sayi() == 1, "a customer without a type is ignored")
	# ---- 3) gercek varis akisi: tezgaha ulasinca gosterilir
	var c4 := gelen("kimyager")
	c4.state = "walkin"; c4.x = c4.tx + 30.0; c4.items = [{"kind": "wrap"}]; c4.done = [false]
	game.j_G.hint = ""
	var n := 0
	while c4.state != "wait" and n < 900:   # bazi karakterler binegini bekler (traffic_system.f_binekBekle): gelis birkac saniye surebilir
		step(1); n += 1
	check(c4.state == "wait" and str(game.j_G.hint) == "\"" + str(game.j_KALIP_REPLIK.kimyager) + "\"" and T.f_sayi() == 2, "arriving at the counter triggers the meeting ('%s')" % str(game.j_G.hint))
	# ---- 4) gizli basarim: bes karakter
	var b: Variant = game.achievement_system.f_basarimById("ozel_5")
	check(b != null and b.gizli == true and b.hedef == 5.0, "'Familiar Faces' is a hidden achievement with target 5")
	game.j_G.bs = {}
	game.achievement_system.f_basarimTara(true)
	check(not game.achievement_system.f_basarimAcik("ozel_5"), "2 of 5 characters: still locked")
	game.j_G.stats.tanisilan = {"kuzeyli": 1.0, "kimyager": 1.0, "cirak": 1.0, "kralice": 1.0}
	game.achievement_system.f_basarimTara(true)
	check(not game.achievement_system.f_basarimAcik("ozel_5"), "4 of 5 characters: still locked")
	game.j_G.stats.tanisilan.bilge = 1.0
	game.achievement_system.f_basarimTara(true)
	check(game.achievement_system.f_basarimAcik("ozel_5"), "all 5 characters unlock the achievement")
	# ---- 5) 6 dil: yeni metinler her dilde cevrilmis (replik satirlari ceviri taramasinda)
	var anahtarlar: Array = ["Tanıdık Yüzler", "Beş özel müşteriyle tanış.", "Üst üste kusursuz servis = SERİ: prim kazandırır, bozulursa sıfırlanır"]
	for k in kalipler: anahtarlar.append(str(game.j_KALIP_REPLIK[k]))
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for k in anahtarlar:
			var ceviri := str(game.localization.f_T(k))
			check(ceviri != k and ceviri != "", "%s: '%s' has a translation" % [dil, k.substr(0, 40)])
	game.localization.f_setLang("tr")
	print("TANISMA ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
