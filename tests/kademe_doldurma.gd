# KADEMELI DOLDURMA + "TIKLANANDAN BASKASI KONMAZ" (26. tur). Kullanici: "eski sisteme donelim: malzeme uc dort tikta kademe kademe
# dolsun; masa (maşa) yukseltmesiyle tek tika insin" ve "turşu istemeyen musteriye, turşuya degil baska malzemeye bassak bile
# turşu konuyor: gerizekali gibi". Kok neden: 8. turdaki masa seti (YAN = turşu / yogurt / patates) ayni tikla uc malzemeyi birden koyuyordu.
# Gercek ekleme fonksiyonlariyla ve gercek fare olaylariyla:
#  1) temelde tik basina 1 birim: her malzeme 4 tikta dolar, 5. tik reddedilir, stok tam tik kadar azalir
#  2) masa seviyesi 0..3: tik basina 1 / 2 / 3 / 4 birim; tam porsiyon icin gereken tik 4 / 2 / 2 / 1; iskender eti 5 / 3 / 2 / 2
#  3) DEGISMEZ KURAL (rastgele 600 oyun, her masa seviyesi, 1-3 tahta, siparisli / siparissiz): bir tik YALNIZ tiklanan malzemeyi,
#     YALNIZ tek bir urune koyar; baska malzemenin alani / deposu degismez; alan ihtiyaci asmaz, depo eksiye dusmez
#  4) turşusuz siparis: masa 3 + tam yukseltme dahil, et / yogurt / patates tiklamak turşu koymaz (gercek fare olaylariyla da)
#  5) eski setin ve yayma kodunun kaldirildigi (tuning ve assembly modullerinde yok)
#   godot --headless --path . --script tests/kademe_doldurma.gd --quit-after 3000 -- --test
extends SceneTree
const ALAN := {"meat": "meat", "pickle": "pickleN", "yogurt": "yogurtN", "fries": "friesN"}
const MALZEME := ["meat", "pickle", "yogurt", "fries"]
var game: Node
var failures: Array[String] = []
var kontrol := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	kontrol += 1
	if not ok: failures.append(label); push_error(label)

func fresh(up := {}, lavas := 1) -> Array:
	game.session_system.f_resetProgress()
	game.j_G.up = up.duplicate()
	game.j_G.day = 6.0
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 100000
	game.j_G.customers = []
	game.j_G.meat = 24.0; game.j_G.friesTray = 30.0
	game.j_G.stock.pickle = 24.0; game.j_G.stock.yogurt = 24.0
	for i in lavas:
		game.j_G.t = float(i)
		game.wrap_system.f_newWrap(i)
	game.j_G.act = 0.0
	return game.j_G.boards

func tik(k: String) -> void:
	if k == "meat": game.assembly_system.f_addMeat()
	else: game.assembly_system.f_addIng(k)

func depo(k: String) -> float:
	if k == "meat": return float(game.j_G.meat)
	if k == "fries": return float(game.j_G.friesTray)
	return float(game.j_G.stock[k])

func alan(w: Variant, k: String) -> float:
	return float(w.get(ALAN[k], 0.0)) if w is Dictionary else 0.0

# etkin tahtada k dolana kadar kac tik gerekir (en cok 20)
func tik_say(k: String, hedef: float) -> int:
	var n := 0
	while alan(game.j_G.boards[int(game.j_G.act)], k) < hedef and n < 20:
		tik(k); n += 1
	return n

func gorunum() -> Dictionary:
	var out := {"depo": {}, "tahta": []}
	for k in MALZEME: out.depo[k] = depo(k)
	for w in game.j_G.boards:
		var d := {}
		if w is Dictionary: for k in MALZEME: d[k] = alan(w, k)
		out.tahta.append(d)
	return out

# k tiklandi: yalniz k'nin alani (en cok bir tahtada) ve deposu degisti mi? Degisim miktarini dondurur (-1: kural bozuldu)
func yalniz_k(once: Dictionary, sonra: Dictionary, k: String, en_cok: float) -> float:
	for d in MALZEME:
		if d != k and absf(float(once.depo[d]) - float(sonra.depo[d])) > 0.0001: return -1.0
	var degisen_tahta := 0
	var toplam := 0.0
	for i in once.tahta.size():
		for d in MALZEME:
			var fark: float = float(sonra.tahta[i].get(d, 0.0)) - float(once.tahta[i].get(d, 0.0))
			if absf(fark) < 0.0001: continue
			if d != k or fark < 0.0: return -1.0
			degisen_tahta += 1; toplam += fark
	if degisen_tahta > 1 or toplam > en_cok + 0.0001: return -1.0
	if absf((float(once.depo[k]) - float(sonra.depo[k])) - toplam) > 0.0001: return -1.0
	return toplam

# ---- gercek fare olaylari (tests/fare_akisi.gd ile ayni yardimcilar)
func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func merkez(anahtar: String) -> Vector2:
	var s: Dictionary = game.j_ST[anahtar]
	return Vector2(s.x + s.w / 2, s.y + s.h / 2)

func fare(p: Vector2, asagi: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p; e.pressed = asagi; e.button_index = MOUSE_BUTTON_LEFT
	game._input(e); step(2)

func dokun(p: Vector2) -> void:
	fare(p, true); fare(p, false); step(6)

func musteri(yok: Array) -> Dictionary:
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = [{"kind": "wrap", "yok": yok.duplicate(), "sauce": null}]; c.done = [false]; c.patience = 1.0
	return c

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/kademe-doldurma-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var gerek := {"meat": float(game.j_MEAT_NEED), "pickle": float(game.j_PICKLE_NEED), "yogurt": float(game.j_YOGURT_NEED), "fries": float(game.j_FRIES_NEED)}
	check(gerek.meat == 4.0 and gerek.pickle == 4.0 and gerek.yogurt == 4.0 and gerek.fries == 4.0, "tam porsiyon dort birim: %s" % gerek)

	# 1) temel: tik basina 1 birim, 4 tikta tam, 5. tik reddedilir, stok tik kadar azalir
	for k in MALZEME:
		var b := fresh()
		var d0 := depo(k)
		tik(k)
		check(alan(b[0], k) == 1.0 and depo(k) == d0 - 1.0, "%s: ilk tik yalniz 1 birim koyar (alan %s, depo %s)" % [k, alan(b[0], k), depo(k)])
		tik(k); tik(k)
		check(alan(b[0], k) == 3.0, "%s: ucuncu tikta 3 birim" % k)
		tik(k)
		check(alan(b[0], k) == 4.0 and depo(k) == d0 - 4.0, "%s: dorduncu tikta tam porsiyon, depo tam 4 azaldi" % k)
		var once := gorunum()
		tik(k)
		check(gorunum() == once, "%s: tam porsiyondan sonraki tik hicbir seyi degistirmez" % k)
	# dort malzeme birbirinden bagimsiz dolar
	var tam := fresh()
	for i in 4:
		for k in MALZEME: tik(k)
		for k in MALZEME: check(alan(tam[0], k) == float(i + 1), "dort malzeme birlikte kademe kademe doluyor: tur %d %s" % [i + 1, k])

	# 2) maşa seviyeleri: 1 / 2 / 3 / 4 birim; gereken tik 4 / 2 / 2 / 1
	var birim := [1.0, 2.0, 3.0, 4.0]
	var tik_beklenen := [4, 2, 2, 1]
	for lv in 4:
		fresh({"tongs": lv} if lv > 0 else {})
		check(float(game.J.method(game.j_TUN, "meatPerClick", [game.j_G])) == birim[lv], "masa %d: tik basina %s birim" % [lv, birim[lv]])
		for k in MALZEME:
			var b2 := fresh({"tongs": lv} if lv > 0 else {})
			var n := tik_say(k, 4.0)
			check(n == tik_beklenen[lv] and alan(b2[0], k) == 4.0, "masa %d: %s %d tikta tam (beklenen %d)" % [lv, k, n, tik_beklenen[lv]])
	# masa yukseltmesinin onizlemesi tik basina birimi gosterir (ADET 1 > 2 ...)
	var masa: Dictionary = game.equipment_system.f_upgById("tongs")
	for lv in 3:
		game.j_G.up = {"tongs": lv} if lv > 0 else {}
		var yazi: String = str(game.upgrade_system.preview(masa))
		check(yazi == "ADET %d > %d" % [int(birim[lv]), int(birim[lv + 1])], "masa %d -> %d onizlemesi: %s" % [lv, lv + 1, yazi])
	check(not masa.has("gerek"), "masa baska yukseltme istemez (Genis Tezgah gerekmez)")
	check(game.upgrade_system.buy("tongs") == false, "dukkan disinda alinmaz (sahne play)")

	# iskender tabagi: eti tik tik doldurur (5 / 3 / 2 / 2 tik), yogurdu da
	for lv in 4:
		var up := {"iskender": 1}
		if lv > 0: up["tongs"] = lv
		fresh(up)
		var p := {"kind": "plate", "pide": true, "meat": 0.0, "butter": false, "yogurt": false, "yogurtN": 0.0, "tomato": 0.0, "pepper": 0.0, "state": "open", "pop": 0.0, "born": 0.0}
		game.j_G.boards[0] = p; game.j_G.act = 0.0
		var isk := float(game.J.method(game.j_TUN, "iskMeat", [game.j_G]))
		var say := 0
		while float(p.meat) < isk and say < 20: game.assembly_system.f_addMeat(); say += 1
		var beklenen := int(ceil(isk / birim[lv]))
		check(say == beklenen and float(p.meat) == isk, "iskender eti masa %d: %d tikta tam (beklenen %d, gerek %s)" % [lv, say, beklenen, isk])
		var dort := 0
		while float(p.yogurtN) < float(game.j_PLATE_YOGURT) and dort < 20: game.assembly_system.f_addIng("yogurt"); dort += 1
		check(dort == int(ceil(float(game.j_PLATE_YOGURT) / birim[lv])), "iskender yogurdu masa %d: %d tik" % [lv, dort])

	# 3) DEGISMEZ KURAL: rastgele oyunlar
	var rng := RandomNumberGenerator.new(); rng.seed = 26026
	var ihlal := 0
	var toplam_tik := 0
	var degisen_tik := 0
	for deneme in 600:
		var lv := rng.randi_range(0, 3)
		var tahta_sayisi := rng.randi_range(1, 3)
		var up2 := {"board": tahta_sayisi - 1} if tahta_sayisi > 1 else {}
		if lv > 0: up2["tongs"] = lv
		var tahtalar := fresh(up2, tahta_sayisi)
		# rastgele siparisler: bazilari turşusuz / yogurtsuz / patatessiz; bazi tahtalar bagli, bazilari bagsiz
		var musteri_sayisi := rng.randi_range(0, 3)
		for m in musteri_sayisi:
			var yok: Array = []
			for k2 in ["pickle", "yogurt", "fries"]:
				if rng.randf() < 0.4: yok.append(k2)
			var c := musteri(yok)
			if rng.randf() < 0.7 and m < tahta_sayisi and tahtalar[m] is Dictionary:
				game.order_system.order_bind(tahtalar[m], c, 0)
		if rng.randf() < 0.5: game.chosen_order = game.j_G.customers.back() if not game.j_G.customers.is_empty() else {}
		# depolar bazen tukenmek uzere
		if rng.randf() < 0.3: game.j_G.stock.pickle = float(rng.randi_range(0, 5))
		if rng.randf() < 0.3: game.j_G.friesTray = float(rng.randi_range(0, 5))
		for adim in 40:
			if rng.randf() < 0.15: game.j_G.act = float(rng.randi_range(0, tahta_sayisi - 1))
			var k3: String = MALZEME[rng.randi_range(0, 3)]
			var once2 := gorunum()
			tik(k3)
			var fark := yalniz_k(once2, gorunum(), k3, birim[lv])
			toplam_tik += 1
			if fark < 0.0:
				ihlal += 1
				if ihlal <= 3: check(false, "tiklanandan baskasi degisti: deneme %d adim %d (%s, masa %d)\nonce %s\nsonra %s" % [deneme, adim, k3, lv, once2, gorunum()])
			elif fark > 0.0: degisen_tik += 1
			for i in tahta_sayisi:
				var w: Variant = game.j_G.boards[i]
				if w is Dictionary:
					for k4 in MALZEME:
						if alan(w, k4) > gerek[k4] + 0.0001 or alan(w, k4) < 0.0:
							ihlal += 1
							if ihlal <= 3: check(false, "alan siniri asildi: %s %s" % [k4, alan(w, k4)])
			for k5 in MALZEME:
				if depo(k5) < 0.0:
					ihlal += 1
					if ihlal <= 3: check(false, "depo eksiye dustu: %s %s" % [k5, depo(k5)])
	check(ihlal == 0, "rastgele %d tikta degismez kural ihlali: %d" % [toplam_tik, ihlal])
	check(degisen_tik > toplam_tik / 3, "rastgele oyun gercekten malzeme koydu (%d / %d)" % [degisen_tik, toplam_tik])

	# 4) kullanici senaryosu: turşusuz siparis; patates / et / yogurt tiklamak turşu koymaz (en kotu durum: masa 3 + tam yukseltme)
	for lv in [0, 3]:
		var up3 := {}
		for u in game.j_UPG: up3[u.id] = float(u.lv.size())
		if lv == 0: up3 = {"board": 2}
		fresh(up3, 0)
		musteri(["pickle"])
		game.order_system.f_newWrap(0)
		var w2: Dictionary = game.j_G.boards[0]
		check(w2.has("_order_recipe") and "pickle" in w2._order_recipe.yok, "yeni durum turşusuz siparise baglandi (masa %d)" % lv)
		for k in ["fries", "meat", "yogurt", "fries", "yogurt", "meat"]: tik(k)
		check(alan(w2, "pickle") == 0.0, "turşusuz siparis: baska malzemeye basmak turşu koymaz (yukseltme seti %d): %s" % [lv, [alan(w2, "pickle"), alan(w2, "fries"), alan(w2, "yogurt")]])
		check(alan(w2, "fries") > 0.0 and alan(w2, "yogurt") > 0.0 and alan(w2, "meat") > 0.0, "tiklanan malzemeler konmaya devam eder")
		# siparissiz (baglanmamis) durumda da yalniz tiklanan konur
		fresh(up3, 1)
		var w3: Dictionary = game.j_G.boards[0]
		check(not w3.has("_order_recipe"), "siparissiz durum bagli degil")
		tik("fries")
		check(alan(w3, "pickle") == 0.0 and alan(w3, "yogurt") == 0.0 and alan(w3, "meat") == 0.0 and alan(w3, "fries") > 0.0, "siparissiz: patates tiklamak yalniz patates koyar (yukseltme seti %d)" % lv)
	# gercek fare olaylariyla (arayuz yolu): tam yukseltme, turşusuz siparis; patates / et / yogurt istasyonlarina dokun
	var tum := {}
	for u in game.j_UPG: tum[u.id] = float(u.lv.size())
	fresh(tum, 0)
	game.j_G.scene = "play"
	game.controls.set_mode("mouse")
	musteri(["pickle"])
	dokun(merkez("bread")); step(4)
	var w4: Variant = game.j_G.boards[0]
	check(w4 is Dictionary and w4.kind == "wrap", "lavas istasyonuna dokunmak tahtaya lavas acar")
	if w4 is Dictionary:
		for k in ["friesT", "meat", "yogurt", "friesT"]: dokun(merkez(k))
		check(alan(w4, "pickle") == 0.0 and alan(w4, "yogurt") > 0.0 and alan(w4, "fries") > 0.0 and alan(w4, "meat") > 0.0,
			"gercek fare: turşusuz siparise baska malzemeye dokununca turşu konmadi (turşu %s, yogurt %s, patates %s, et %s)" % [alan(w4, "pickle"), alan(w4, "yogurt"), alan(w4, "fries"), alan(w4, "meat")])
		# turşuya dokununca turşu konur (oyuncu kendisi yaptiysa kural onu engellemez; yanlis siparis teslimde cezalanir)
		var once4 := alan(w4, "pickle")
		dokun(merkez("pickle"))
		check(alan(w4, "pickle") > once4, "turşuya dokunmak turşu koyar (oyuncu secimi)")

	# 5) eski set ve yayma kodu kaldirildi
	check(not game.j_TUN.has("tongsSet") and not game.j_TUN.has("tongsTargets"), "TUN'da eski masa seti / yayma kalmadi")
	check(not game.assembly_system.has_method("masa_yay") and not game.assembly_system.has_method("sessiz_ekle"), "assembly_system'de masa_yay / sessiz_ekle kalmadi")
	check(not game.equipment_tuning.has_method("tongs_set") and not game.equipment_tuning.has_method("tongs_targets"), "equipment_tuning'de masa seti kalmadi")
	print("KADEME DOLDURMA ", JSON.stringify({"kontrol": kontrol, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
