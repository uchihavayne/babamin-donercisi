# DEPO (cekmece) SIMGELERI + TURSU SPRITE'I (27. + 28. tur). Kullanici: "su gorsel hic pickle / tursuya benzemiyor" (27), "bu pickle iconu olmamis yine hic pickle
# gibi degil" (28). Eskiden: taze salatalik (27 oncesi) ve koyu zeytin kornison (27): 13x10 mantiksal pikselde koyu bir leke gibi okunuyordu.
# Simdi (28): TURSU KAVANOZU (altin kapak, acik cam, tuzlu su, icinde dikey tumsekli yesil tursular); atlas: assets/remake/ikon/atlas.png, tools/ikon_tursu.py.
# DEPO satiri hazirlama seridindeki ile AYNI sprite'i kullanir.
#  1) DEPO: cekmecedeki her kalem (6 malzeme) icin atlas parcasi var, sprite 20x20'lik hucrenin icinde ve metinden (x+20) onceki alanda; hepsi satir ortasinda
#  2) turşu parcalari (mal / cip / cip_yok / yok / liste): boyut ve sabit noktalar degismedi (atlas.json ile ayni); kavanoz renkleri (kapak, cam, salamura, tursu, tumsek) var,
#     eski koyu zeytin kornison paleti YOK
#  3) "istemiyorum" cipinde kirmizi capraz cizgi simgenin USTUNDE ve kesintisiz; "istiyor" cipinde cizgi yok
#  4) yogurt cipi / halkasi (komsu cerceve) bozulmadi: yogurt hala orada
#   godot --headless --path . --script tests/depo_ikon.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

# tools/ikon_tursu.py KAV paleti (28. tur kavanoz)
const KAPAK := [Color8(0xe2, 0xa9, 0x2f), Color8(0xf6, 0xd4, 0x6a), Color8(0xa0, 0x6c, 0x18)]     # altin kapak: orta, isik, golge
const CAM := Color8(0xe2, 0xf1, 0xf2)
const SALAMURA := Color8(0xe6, 0xee, 0xa8)
const TURSU := [Color8(0x86, 0xc9, 0x3c), Color8(0x4f, 0x9a, 0x28), Color8(0x2f, 0x6a, 0x1a)]     # tursu: isik, orta, koyu
const TUMSEK := Color8(0xc8, 0xee, 0x7a)
const ESKI_KORNISON := [Color8(0x68, 0x78, 0x26), Color8(0x2a, 0x36, 0x0c), Color8(0xb9, 0xc5, 0x5c)]   # 27. tur koyu zeytin kornison (artik YOK)
const CAPRAZ := Color8(216, 72, 58)        # "istemiyor" cipinin capraz cizgisi

func sayi(im: Image, p: Array, renk: Color) -> int:
	var n := 0
	for y in range(int(p[1]), int(p[1]) + int(p[3])):
		for x in range(int(p[0]), int(p[0]) + int(p[2])):
			if im.get_pixel(x, y).is_equal_approx(renk): n += 1
	return n

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/depo-ikon-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var parcalar: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/ikon/atlas.json")).parca
	var hd := float(JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/ikon/atlas.json")).hd)
	# ---- 1) DEPO satirlari
	game.session_system.f_resetProgress()
	game.j_G.up = {"ayran": 1.0, "sweet": 1.0, "garnish": 1.0, "iskender": 1.0, "drink": 1.0, "fbox": 1.0}
	var anahtarlar: Array = []
	for oge in game.stock_system.f_crateItems(): anahtarlar.append(str(oge[0]))
	check(anahtarlar.size() == 6, "the crate lists all six ingredients when every unlock is on (%s)" % str(anahtarlar))
	var haritasiz := ""
	var tasan := ""
	var ortasiz := ""
	for k in anahtarlar:
		var ad: String = str(game.DEPO_IKON.get(k, ""))
		if ad == "" or not parcalar.has(ad): haritasiz += " " + k; continue
		var p: Array = parcalar[ad]
		var capa: Vector2 = game.depo_ikon_capa(p, hd, Vector2.ZERO)
		var kutu := Rect2(capa.x + float(p[4]), capa.y + float(p[5]), float(p[2]) / hd, float(p[3]) / hd)   # sprite'in satira gore mantik kutusu
		if kutu.position.x < 1.0 or kutu.end.x > 19.0 or kutu.position.y < 1.0 or kutu.end.y > 19.0: tasan += " %s%s" % [k, str(kutu)]
		if absf(kutu.get_center().x - 10.0) > 0.01 or absf(kutu.get_center().y - 10.0) > 0.01: ortasiz += " %s%s" % [k, str(kutu.get_center())]
	check(haritasiz == "", "every crate item has an atlas sprite:%s" % haritasiz)
	check(tasan == "", "every crate sprite stays inside the 20x20 icon cell and clear of the label (x < 20):%s" % tasan)
	check(ortasiz == "", "every crate sprite is centred in its cell:%s" % ortasiz)
	# ---- 2) turşu parcalari
	var beklenen := {"ikon_mal_pickle": [26, 21, -7.0, -4.0], "ikon_cip_pickle": [32, 30, -8.0, -7.0], "ikon_cip_pickle_yok": [32, 30, -8.0, -7.0], "ikon_yok_pickle": [26, 26, -6.5, -6.5], "ikon_pickle": [25, 12, -5.5, -2.0]}
	var boyut := ""
	for ad in beklenen:
		var p: Array = parcalar[ad]
		var b: Array = beklenen[ad]
		if int(p[2]) != b[0] or int(p[3]) != b[1] or not is_equal_approx(float(p[4]), b[2]) or not is_equal_approx(float(p[5]), b[3]): boyut += " %s%s" % [ad, str(p)]
	check(boyut == "", "the pickle atlas parts keep their size and anchor (other code positions them by these):%s" % boyut)
	var im: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/remake/ikon/atlas.png"))
	check(im != null and im.get_width() == 1024 and im.get_height() == 65, "the icon atlas is still 1024x65")
	# 28. tur: kavanoz renk sayilari (olculen degerlerin ~%60'i; "yok" cipinde / halkada capraz cizgi bir kismini orter)
	var asgari := {
		"ikon_mal_pickle": {"kapak": 30, "tursu": 60, "cam": 40, "salamura": 30, "tumsek": 4},
		"ikon_cip_pickle": {"kapak": 28, "tursu": 45, "cam": 35, "salamura": 22, "tumsek": 3},
		"ikon_cip_pickle_yok": {"kapak": 20, "tursu": 30, "cam": 25, "salamura": 15, "tumsek": 2},
		"ikon_yok_pickle": {"kapak": 12, "tursu": 10, "cam": 12, "salamura": 2, "tumsek": 0},
		"ikon_pickle": {"kapak": 8, "tursu": 8, "cam": 12, "salamura": 4, "tumsek": 0},
	}
	var doku := ""
	var eski := ""
	for ad in asgari:
		var p: Array = parcalar[ad]
		var kapak := 0
		for c in KAPAK: kapak += sayi(im, p, c)
		var tursu := 0
		for c in TURSU: tursu += sayi(im, p, c)
		var a: Dictionary = asgari[ad]
		var cam := sayi(im, p, CAM)
		var sal := sayi(im, p, SALAMURA)
		var tum := sayi(im, p, TUMSEK)
		if kapak < a.kapak or tursu < a.tursu or cam < a.cam or sal < a.salamura or tum < a.tumsek:
			doku += " %s(kapak %d, tursu %d, cam %d, salamura %d, tumsek %d)" % [ad, kapak, tursu, cam, sal, tum]
		var eskin := 0
		for c in ESKI_KORNISON: eskin += sayi(im, p, c)
		if eskin > 0: eski += " %s(%d)" % [ad, eskin]
	check(doku == "", "the pickle sprites are the pickle JAR (gold lid, glass, brine, green pickles with bumps):%s" % doku)
	check(eski == "", "the old dark-olive gherkin palette is gone from every pickle sprite:%s" % eski)
	# ---- 3) capraz cizgi
	var p_yok: Array = parcalar["ikon_cip_pickle_yok"]
	var eksik := 0
	var bant := 0
	for y in 30:
		for x in 32:
			if x + y >= 29 and x + y <= 33 and x - y >= -17 and x - y <= 17:
				bant += 1
				if not im.get_pixel(int(p_yok[0]) + x, int(p_yok[1]) + y).is_equal_approx(CAPRAZ): eksik += 1
	check(bant > 60 and eksik == 0, "the red 'no' slash is complete and on top of the pickle in the 'unwanted' chip (%d of %d band pixels missing)" % [eksik, bant])
	check(sayi(im, parcalar["ikon_cip_pickle"], CAPRAZ) == 0, "the normal chip has no slash")
	# ---- 4) komsu cerceveler
	check(sayi(im, parcalar["ikon_cip_yogurt"], Color8(90, 136, 164)) >= 20, "the yogurt chip still shows the yogurt bowl")
	check(sayi(im, parcalar["ikon_yok_yogurt"], Color8(90, 136, 164)) >= 6, "the yogurt 'no' ring still shows the bowl")
	print("DEPO IKON ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
