# CEZA YAZILARI (birlesik surum, 21. tur, bagimsiz denetim A-01 / A-02): ayni teslimde dogan ceza yazilari ayni noktaya biniyor ve
# eksik malzemede "istedigi gibi degil" sozu yaniltiyordu. PARA / SABIR kurallari DEGISMEDI (testte ayrica kilitli); yalniz yazilar:
#  1) yalnizca EKSIK malzeme (musteri bir seyi istemedigi halde eklenmemis): TEK yazi "EKSIK! -%N", N = gercek toplam kayip
#     ("istedigi gibi degil" YOK, cunku musteri tercih belirtmedi)
#  2) musterinin ISTEMEDIGI malzeme eklenmisse "ISTEDIGI GIBI DEGIL!" gorunur
#  3) ayni teslimde birden cok yazi: her biri oncekinin 12 px ustunde (ust uste binmez): EKSIK + SOS, ISTEDIGI GIBI DEGIL + SOS
#  4) para: eksik malzeme = kalite carpani x secim carpani (0,6), degismedi
#   godot --headless --path . --script tests/ceza_yazisi.gd --quit-after 3000 -- --test
extends SceneTree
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

func musteri(items: Array) -> Dictionary:
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = items; c.done = []; c.earn = 0; c.patience = 0.9; c.homeless = false
	for i in items: c.done.append(false)
	return c

func durum(yoghurt: int, sos: Variant = null, tursu: int = 4) -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": tursu, "yogurtN": yoghurt, "friesN": 4, "sauce": sos, "state": "ready", "paper": true, "grilled": false, "burnt": false}

# teslimde dogan yazilar (EKSIK! / ISTEDIGI GIBI DEGIL! / SOS YANLIS!)
func teslim(items: Array, w: Dictionary) -> Dictionary:
	fresh()
	var c := musteri(items)
	game.j_FT.clear()
	game.j_G.hand = w
	game.f_deliver(c)
	var yazilar: Array = []
	for f in game.j_FT:
		var s := str(f.s)
		if s.begins_with("EKSİK!") or s == "İSTEDİĞİ GİBİ DEĞİL!" or s == "SOS YANLIŞ!": yazilar.append({"s": s, "y": float(f.y)})
	return {"c": c, "yazilar": yazilar, "tam": float(game.recipe_system.f_itemPrice({"kind": "wrap", "grilled": false, "sauce": null}, game.j_G))}

func say(yazilar: Array, baslangic: String) -> int:
	var n := 0
	for y in yazilar:
		if str(y.s).begins_with(baslangic): n += 1
	return n

func yazi_y(yazilar: Array, baslangic: String) -> float:
	for y in yazilar:
		if str(y.s).begins_with(baslangic): return float(y.y)
	return NAN

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/ceza-yazisi-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")   # yazilar dile gore degisir; metinler Turkce kaynakla karsilastirilir
	# 1) yalniz eksik (yogurt 2/4), musteri tercih belirtmedi
	var w := durum(2)
	var r: Dictionary = teslim([{"kind": "wrap"}], w)
	var c: Dictionary = r.c
	var y: Array = r.yazilar
	check(say(y, "EKSİK!") == 1, "yalniz eksik: tek EKSIK yazisi (%s)" % [y])
	check(say(y, "İSTEDİĞİ") == 0, "yalniz eksik: 'istedigi gibi degil' yazisi YOK (musteri tercih belirtmedi)")
	var q := float(w.quality)
	var beklenen := maxf(2.0, floor(maxf(2.0, floor(float(r.tam) * q + 0.5)) * 0.6 + 0.5))
	check(is_equal_approx(float(c.earn), beklenen), "para degismedi: kalite carpani x 0,6 (%s == %s)" % [c.earn, beklenen])
	var gercek_kayip := int(floor((1.0 - float(c.earn) / float(r.tam)) * 100.0 + 0.5))
	var yazi_pct := -1
	for e in y:
		if str(e.s).begins_with("EKSİK!"):
			var rakam := ""
			for ch in str(e.s):
				if ch >= "0" and ch <= "9": rakam += ch
			if rakam != "": yazi_pct = int(rakam)
	check(yazi_pct == gercek_kayip, "EKSIK yazisi GERCEK toplam kaybi gosterir (%s == %s)" % [yazi_pct, gercek_kayip])
	# 2) musterinin istemedigi malzeme eklenmis (turşu istenmiyor ama var)
	r = teslim([{"kind": "wrap", "yok": ["pickle"]}], durum(4, null, 4))
	y = r.yazilar
	check(say(y, "İSTEDİĞİ") == 1, "istenmeyen malzeme eklendi: 'istedigi gibi degil' yazisi var")
	# 3) yazilar ust uste binmez: EKSIK + SOS
	r = teslim([{"kind": "wrap", "sauce": "hot"}], durum(2))
	y = r.yazilar
	check(say(y, "EKSİK!") == 1 and say(y, "SOS") == 1, "eksik + sos yanlis: iki ayri yazi (%s)" % [y])
	var fark := absf(yazi_y(y, "EKSİK!") - yazi_y(y, "SOS"))
	check(is_equal_approx(fark, 12.0), "EKSIK ve SOS yazilari 12 px arayla (%s)" % fark)
	# ISTEDIGI GIBI DEGIL + SOS
	r = teslim([{"kind": "wrap", "yok": ["pickle"], "sauce": "hot"}], durum(4, null, 4))
	y = r.yazilar
	check(say(y, "İSTEDİĞİ") == 1 and say(y, "SOS") == 1, "istenmeyen + sos yanlis: iki yazi (%s)" % [y])
	check(is_equal_approx(absf(yazi_y(y, "İSTEDİĞİ") - yazi_y(y, "SOS")), 12.0), "ISTEDIGI GIBI DEGIL ve SOS yazilari 12 px arayla")
	# 4) kusursuz teslim: ceza yazisi yok
	r = teslim([{"kind": "wrap"}], durum(4))
	check(r.yazilar.is_empty(), "kusursuz teslimde ceza yazisi yok")
	print("CEZA YAZISI ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	game.free(); quit(0 if failures.is_empty() else 1)
