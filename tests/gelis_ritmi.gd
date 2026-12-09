# GELIS RITMI (26. tur, kullanici: "musterilerin arasina biraz ara verelim; patir patir arda arda gelmesinler; once biri, 3-4 sn sonra bir
# tanesi, bazen iki birden, rastgele ama basta kalabalik olmasin; amac yine ne kadar cok musteri o kadar iyi").
# Gercek kare dongusu (core/game_loop.gd) + ritim modulu (systems/customers/gelis_system.gd):
#  1) gun acilisi betikli: ilk musteri 4-6 sn, ikincisi +3-4,5, ucuncusu +3,5-5,5 (3 tohum gercek oyun dongusunde; 18 sn'de ucuncu mutlaka gelir; ilk 12 sn'de en cok 3)
#  2) rastgele araliklar: ikili disinda araliklar en az ARA_MIN; ikili (~%16) sonrasinda nefes; ikililer var, uc birlikte yok
#  3) kalibrasyon: erken / orta gunlerde (r >= 3) ortalama varis sayisi eski modelle esit (+-%8), yogun gunlerde (r = 1,9) %7-%20 az; 5 sn'de uc musteri
#     yigilmasi eski modelin cok altinda (r = 1,5: eski ~%92)
#  4) yer yoksa gelis sessizce ertelenir (kapida sira yok) ve ritim durumu ilerlemez; yer acilinca yeni musteri 1 sn icinde gelir
#  5) gun 1 ogretici kendi yolunda (spawnT 999); hava carpani araligi uzatir (yagmur x1,75); ayni tohum ayni dizi
#   godot --headless --path . --script tests/gelis_ritmi.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var failures: Array[String] = []
var kontrol := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	kontrol += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func gun_kur(gun: float, up := {}) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = up.duplicate()
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.hintT = 0
	game.j_G.weather = "sun"; game.j_G.ferman = null; game.j_G.lider = null; game.j_G.kesinti = null; game.j_G.kedi = null; game.j_G.rakip = null
	game.j_G.timeLeft = 100000.0

# pure model: bir gunun varis zamanlari (sn), eski modelle karsilastirma icin
func yeni_gun(r: float, sure: float) -> Array:
	var t: float = float(game.gelis_system.f_gunBasla())
	var z: Array = [t]
	while t < sure + 30.0:
		t += float(game.gelis_system.f_aralik(0.975 * r, t))
		z.append(t)
	return z

func eski_gun(r: float, sure: float) -> Array:
	var t := 10.0
	var z: Array = [t]
	while t < sure + 30.0:
		t += float(game.math_utils.f_rnd(0.75 * r, 1.2 * r))
		z.append(t)
	return z

func say(z: Array, sure: float) -> int:
	var n := 0
	for x in z: if float(x) <= sure: n += 1
	return n

# 5 sn'lik pencerelerde en az uc varis olan pencerelerin orani (pencere baslangici surekli; i. ve i+2. varis 5 sn'den yakinsa
# [z[i+2]-5, z[i]] araligindaki her pencere kumedir; araliklar birlestirilir, O(n))
func yigilma(z: Array, sure: float) -> float:
	var toplam := sure - 5.0
	var kume := 0.0
	var son_bitis := 0.0
	for i in range(0, z.size() - 2):
		if float(z[i]) > toplam: break
		if float(z[i + 2]) - float(z[i]) >= 5.0: continue
		var bas := maxf(son_bitis, maxf(0.0, float(z[i + 2]) - 5.0))
		var bit := minf(float(z[i]), toplam)
		if bit > bas:
			kume += bit - bas
			son_bitis = bit
	return kume / toplam

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/gelis-ritmi-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var S: Script = load("res://scripts/systems/customers/gelis_system.gd")
	var ARA_MIN: float = float(S.ARA_MIN)

	# 1) acilis betigi: gercek oyun dongusunde 20 tohum
	var ilk_iyi := true; var ikinci_iyi := true; var ucuncu_iyi := true; var erken_en_cok := 0
	var ornek_zaman: Array = []
	for tohum in 3:
		game.random_state = 1000 + tohum * 37
		gun_kur(6.0, {"expand": 3})   # bes yer: yer darligi acilisi bozmasin
		for c in game.j_G.customers: c.patMax = 99999.0
		var varis: Array = []
		var onceki := 0
		for kare in 1000:   # 16,7 sn (ucuncu musteri en gec 6 + 4,5 + 5,5 = 16 sn)
			step(1)
			for c in game.j_G.customers: c.patMax = 99999.0
			if game.j_G.customers.size() > onceki:
				for k in game.j_G.customers.size() - onceki: varis.append(float(kare + 1) / 60.0)
				onceki = game.j_G.customers.size()
		if varis.size() < 3: check(false, "16,7 sn'de en az 3 musteri gelmeli (tohum %d): %s" % [tohum, varis]); continue
		if tohum == 0: ornek_zaman = varis
		check(int(game.j_G.gelis.n) == varis.size(), "kare dongusu her gelisten sonra ritim durumunu ilerletir (tohum %d: n %s, gelen %d)" % [tohum, game.j_G.gelis.n, varis.size()])
		if varis[0] < 4.0 - 0.05 or varis[0] > 6.0 + 0.05: ilk_iyi = false
		if varis[1] - varis[0] < 3.0 - 0.05 or varis[1] - varis[0] > 4.5 + 0.05: ikinci_iyi = false
		if varis[2] - varis[1] < 3.5 - 0.05 or varis[2] - varis[1] > 5.5 + 0.05: ucuncu_iyi = false
		erken_en_cok = maxi(erken_en_cok, say(varis, 12.0))
	check(ilk_iyi, "ilk musteri 4-6 sn")
	check(ikinci_iyi, "ikinci musteri ilkten 3-4,5 sn sonra")
	check(ucuncu_iyi, "ucuncu musteri ikinciden 3,5-5,5 sn sonra")
	check(erken_en_cok <= 3, "ilk 12 sn'de en cok 3 musteri (yigilma yok): %d" % erken_en_cok)
	check(ornek_zaman.size() >= 3 and float(ornek_zaman[0]) < float(ornek_zaman[1]), "ornek varis zamanlari: %s" % [ornek_zaman.slice(0, 6)])

	# 2) rastgele araliklar: en az ARA_MIN (ikili haric), ikili sonrasi nefes, ikili var ama uclu yok
	game.random_state = 5150
	gun_kur(6.0)
	var ikili_sayi := 0; var toplam := 0; var ihlal := 0; var sonrasi_kisa := 0; var uclu := 0
	var onceki_ikili := false; var onceki_onceki_ikili := false
	for gun in 240:
		game.gelis_system.f_gunBasla()
		var t := 0.0
		onceki_ikili = false
		var ort_gun := 3.0 if gun % 2 == 0 else 1.46   # cift gunler r = 3,0; tek gunler r = 1,5 (ARA_MIN'in baglayici oldugu yogun gun)
		for i in 60:
			var a := float(game.gelis_system.f_aralik(ort_gun, t))
			t += a
			if i < 2: continue   # acilis betigi
			toplam += 1
			var ikili: bool = a <= 1.5 + 0.0001
			if ikili: ikili_sayi += 1
			elif a < ARA_MIN - 0.0001: ihlal += 1
			if onceki_ikili and a < ARA_MIN - 0.0001: sonrasi_kisa += 1
			if ikili and onceki_ikili: uclu += 1
			onceki_onceki_ikili = onceki_ikili
			onceki_ikili = ikili
	var oran := float(ikili_sayi) / float(toplam)
	check(ihlal == 0, "ikili disinda hicbir aralik ARA_MIN (%s sn) altinda degil: %d ihlal" % [ARA_MIN, ihlal])
	check(oran > 0.08 and oran < 0.20, "ikili gelis orani %%8-%%20: %.3f" % oran)
	check(sonrasi_kisa == 0 and uclu == 0, "ikiliden sonra hep nefes, art arda iki ikili yok (kisa %d, art arda %d)" % [sonrasi_kisa, uclu])

	# 3) kalibrasyon: eski modelle karsilastir
	game.random_state = 8675309
	var tablo := {}
	for r in [4.5, 3.0, 1.9, 1.5]:
		var yn := 0.0; var en := 0.0; var yy := 0.0; var ey := 0.0
		for gun in 150:
			var zy := yeni_gun(r, 120.0); var ze := eski_gun(r, 120.0)
			yn += say(zy, 120.0); en += say(ze, 120.0)
			yy += yigilma(zy, 120.0); ey += yigilma(ze, 120.0)
		tablo[r] = {"oran": yn / en, "yy": yy / 150.0, "ey": ey / 150.0}
	check(tablo[4.5].oran > 0.93 and tablo[4.5].oran < 1.08, "r=4,5: varis sayisi eski modelle esit (%.3f)" % tablo[4.5].oran)
	check(tablo[3.0].oran > 0.92 and tablo[3.0].oran < 1.06, "r=3,0: varis sayisi eski modelle esit (%.3f)" % tablo[3.0].oran)
	check(tablo[1.9].oran > 0.80 and tablo[1.9].oran < 0.93, "r=1,9 (yogun): %%7-%%20 daha seyrek (%.3f)" % tablo[1.9].oran)
	check(tablo[1.5].oran > 0.66 and tablo[1.5].oran < 0.84, "r=1,5 (cok yogun): %%16-%%34 daha seyrek (%.3f)" % tablo[1.5].oran)
	check(float(tablo[1.5].ey) > 0.8 and float(tablo[1.5].yy) < 0.62, "r=1,5: 5 sn'de uc musteri yigilmasi %.2f -> %.2f" % [tablo[1.5].ey, tablo[1.5].yy])
	check(float(tablo[1.9].yy) < 0.42 and float(tablo[3.0].yy) < 0.1, "r=1,9 ve r=3: yigilma az (%.2f / %.2f)" % [tablo[1.9].yy, tablo[3.0].yy])

	# 4) yer yoksa gelis ertelenir, ritim ilerlemez; yer acilinca yeni musteri 1 sn icinde
	game.random_state = 31337
	gun_kur(6.0)   # 2 yer
	for i in 2:
		game.customer_system.f_spawnCustomer()
	for c in game.j_G.customers: c.patMax = 99999.0; c.state = "wait"; c.x = c.tx
	game.j_G.spawnT = 0.0
	game.j_G.gelis = {"n": 5, "ikili": false}
	step(300)   # 5 sn: yer yok
	check(game.j_G.customers.size() == 2, "yer yokken musteri gelmez")
	check(int(game.j_G.gelis.n) == 5, "yer yokken ritim durumu ilerlemez (n = %s)" % game.j_G.gelis.n)
	game.j_G.customers[0].state = "leave"; game.j_G.customers[0].leaveDir = 1.0
	step(150)
	var yeni_gelen := 0
	for c in game.j_G.customers: if c.state != "leave": yeni_gelen += 1
	check(yeni_gelen == 2 and int(game.j_G.gelis.n) == 6, "yer acilinca musteri geldi ve ritim bir adim ilerledi (n = %s, canli %d)" % [game.j_G.gelis.n, yeni_gelen])

	# 4b) hava carpani gercek dongude (spawnT atamasi): ayni tohum + ayni kare; yagmur (x1,75) araligi tam 1,75 kat uzatir
	var spawn_sonra := {}
	for hava in ["sun", "rain"]:
		game.random_state = 2718
		gun_kur(6.0, {"expand": 3})
		game.j_G.weather = hava
		game.j_G.gelis = {"n": 6, "ikili": false}
		game.j_G.timeLeft = float(game.j_G.cfg.len) - 35.0   # gun basi seyreltmesi (30 sn) bitmis
		game.j_G.spawnT = 0.0
		step(1)
		spawn_sonra[hava] = float(game.j_G.spawnT)
	check(float(spawn_sonra.sun) > 2.0 and absf(float(spawn_sonra.rain) / float(spawn_sonra.sun) - 1.75) < 0.02, "yagmur carpani kare dongusunde de uygulanir: gunes %.3f, yagmur %.3f" % [spawn_sonra.sun, spawn_sonra.rain])

	# 5) gun 1 ogretici, hava, tohum
	gun_kur(1.0)
	check(float(game.j_G.spawnT) >= 900.0, "gun 1: ogretici musteriyi kendisi getirir (spawnT %s)" % game.j_G.spawnT)
	game.random_state = 99
	var A: Array = []
	game.gelis_system.f_gunBasla()
	for i in 12: A.append(float(game.gelis_system.f_aralik(3.0, 40.0)))
	game.random_state = 99
	var B: Array = []
	game.gelis_system.f_gunBasla()
	for i in 12: B.append(float(game.gelis_system.f_aralik(3.0, 40.0)))
	check(A == B, "ayni tohum ayni aralik dizisi")
	game.random_state = 4242
	var hafif := 0.0; var agir := 0.0
	game.gelis_system.f_gunBasla(); game.gelis_system.f_aralik(1.0, 40.0); game.gelis_system.f_aralik(1.0, 40.0)
	for i in 600:
		hafif += float(game.gelis_system.f_aralik(3.0, 40.0))
		agir += float(game.gelis_system.f_aralik(3.0 * 1.75, 40.0))
	check(agir / hafif > 1.45 and agir / hafif < 1.85, "yagmur carpani (x1,75) araliklari uzatir: %.2f" % (agir / hafif))
	check(float(game.gelis_system.f_isinma(0.0)) == 1.5 and float(game.gelis_system.f_isinma(15.0)) == 1.25 and float(game.gelis_system.f_isinma(30.0)) == 1.0 and float(game.gelis_system.f_isinma(200.0)) == 1.0, "gun basi seyreltme 1,5 -> 1,0 (30 sn)")

	print("GELIS RITMI ", JSON.stringify({"kontrol": kontrol, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
