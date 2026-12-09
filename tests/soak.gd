# SOAK (birlesik surum, 13. tur, yayin oncesi): uzun oyun, gercek gun sonu / satin alma / sube / sehir / icra / hikaye / kayit;
# her gun degismezlik denetimi ve kayit-yukleme gidis-donus. Gun ici hizmeti tempo modeli gibi taklit eder (gelen musterinin
# beceri kadari servis edilir); gercek gun ici icin usta_bot / kaos kullanilir. Amac: uzun vadede (250 gun, 9 sube, Demirkent,
# milyarlik sayilar, icra ihtar / muhur dongusu, hikaye kartlari) NaN / eksi bakiye / sicrayan sayac / buyuyen kayit / yukleme
# kaybi yakalamak.
#   godot --headless --path . --script tests/soak.gd --quit-after 100000 -- --test [--gun 250] [--tohum 1] [--kisilik 0-5]
# kisilik: 0 en ucuz yukseltme + dikkatli  1 subeye biriktir + savurgan  2 rastgele alim + elle borc  3 sehir gezgini
#          4 dusuk beceri (0.4) savurgan  5 yuksek beceri (1.0) dikkatli
extends SceneTree
const J = preload("res://scripts/js_compat.gd")
var game: Node
var G: Dictionary
var rng := RandomNumberGenerator.new()
var checks := 0
var ihlaller := {}
var en_buyuk_kayit := 0
var son_gun := 0.0
var istatistik := {"icra_ihtar": 0, "icra_muhur": 0, "hikaye_kart": 0, "sube": 0, "sehir_degisim": 0, "kayit_donus": 0, "elle_borc": 0, "ferman_gunu": 0, "hirsiz": 0}

func _initialize() -> void: call_deferred("run")

func arg(ad: String, v: String) -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(ad)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else v

func ihlal(ok: bool, m: String) -> void:
	checks += 1
	if ok: return
	var k := "gun %d: %s" % [int(G.get("day", -1)), m]
	ihlaller[k] = int(ihlaller.get(k, 0)) + 1

func sayi_mi(v: Variant) -> bool:
	return (v is float or v is int) and not is_nan(float(v)) and not is_inf(float(v))

func hizmet(beceri: float) -> void:
	game.f_startDay()
	G.lider = null
	var cfg: Dictionary = G.cfg
	var gelen := int(floor((float(cfg.len) - 25.0) / float(cfg.rate)))
	var servis := int(round(gelen * clampf(beceri + rng.randf_range(-0.08, 0.08), 0.05, 1.0)))
	var izgara := J.truth(J.method(game.j_TUN, "grillOn", [G]))
	var ciro := 0.0
	for i in servis:
		for it in game.recipe_system.f_makeOrder(G):
			var f: Variant = it
			if it.kind == "wrap": f = {"kind": "wrap", "grilled": izgara, "sauce": it.get("sauce")}
			ciro += float(game.recipe_system.f_itemPrice(f, G))
	G.money += ciro
	G.stat.earned = ciro
	G.stat.wraps = float(servis)
	G.stat.lost = float(gelen - servis)
	game.session_system.f_endDay()
	# gun sonu kartlari: hikaye / tarif / kutlama bir kerede kapatilir (arayuz akisi: tests/hikaye.gd, tests/icra.gd)
	var emniyet := 0
	while game.hikaye_system.f_kartAcik() and emniyet < 20:
		game.hikaye_system.f_kartKapat(); istatistik.hikaye_kart += 1; emniyet += 1
	ihlal(emniyet < 20, "hikaye karti kuyrugu bitmiyor")
	G.tutanak = null
	G.celeb = false
	game.tarif_system.f_durum().yeni = []
	G.scene = "shop"

func alim(kisilik: int) -> void:
	var hedef := 0.0
	var n := int(J.n(G.get("branch", 0)))
	var biriktir := kisilik == 1 or kisilik == 3
	if kisilik in [0, 5] and game.icra_system.f_aktif():
		var k: int = game.icra_system.f_kalanGun()
		if k >= 1 and k <= 3: hedef = float(game.icra_system.f_birikim()) * 1.05
	if n < game.j_BRANCH.size():
		var b: Dictionary = game.j_BRANCH[n]
		if not J.truth(game.progression_system.f_branchLocked(n, G)):
			if G.money - hedef >= b.p:
				G.money -= b.p
				G.branch = float(n + 1)
				istatistik.sube += 1
			elif biriktir: hedef = maxf(hedef, b.p)
	var tur := 0
	while tur < 40:
		tur += 1
		var aday: Array = []
		for u in game.j_UPG:
			var p: Variant = game.upgrade_system.price(u)
			if p == null: continue
			if u.has("gerek") and int(G.up.get(u.gerek, 0)) <= 0: continue
			if G.money - float(p) < hedef: continue
			aday.append(u)
		if aday.is_empty(): break
		var u2: Dictionary = aday[0]
		if kisilik == 2: u2 = aday[rng.randi_range(0, aday.size() - 1)]
		else:
			for u3 in aday:
				if float(game.upgrade_system.price(u3)) < float(game.upgrade_system.price(u2)): u2 = u3
		ihlal(game.upgrade_system.buy(u2.id), "satin alma reddedildi: " + str(u2.id))
	# elle borc odemesi (kisilik 2)
	if kisilik == 2 and J.n(G.debt) > 0.0 and G.money >= 100.0 and rng.randf() < 0.3:
		var tutar := floorf(minf(G.money * rng.randf_range(0.1, 0.9), J.n(G.debt)))
		if tutar >= 1.0:
			game.branch_draw.f_payDebt(tutar); istatistik.elle_borc += 1
	# sehir gezgini (kisilik 3): acik sehirler arasinda gecer, Demirkent dahil
	if kisilik == 3 and n > 0 and rng.randf() < 0.35:
		var hedef_sehir := rng.randi_range(-1, int(J.n(G.branch)) - 1)
		if hedef_sehir >= 0 or rng.randf() < 0.3:
			if hedef_sehir < 0: G.city = -1.0
			else: game.branch_draw.f_sehreGit(float(hedef_sehir))
			istatistik.sehir_degisim += 1
	# yeni sube / sehir acildiysa ev dukkanina ya da ziyaret sehrine donme (rastgele)
	if kisilik != 3 and n > 0 and rng.randf() < 0.05:
		G.city = float(rng.randi_range(-1, int(J.n(G.branch)) - 1))

func sabah() -> void:
	# icra sabahi (dukkan cubugundaki GUN N dugmesi): memur kasadan alir, kart kapatilir, takvim muhur kadar atlar
	if game.icra_system.f_sabahZiyareti():
		var S: Variant = game.icra_system.f_durum().get("sonuc")
		if S is Dictionary:
			if S.durum == "ihtar": istatistik.icra_ihtar += 1
			elif S.durum == "muhur": istatistik.icra_muhur += 1
		game.icra_system.f_kartKapat()
	G.day += game.icra_system.f_gunAtla()
	if rng.randf() < 0.3:
		game.event_system.f_rollNight()
		var N: Variant = G.get("night")
		if N is Dictionary and J.truth(N.stole):
			G.money = maxf(0.0, G.money - float(N.amount)); istatistik.hirsiz += 1
		G.night = null

func denetle(onceki_gun: float) -> void:
	for k in ["money", "debt", "day", "branch", "city"]:
		ihlal(sayi_mi(G.get(k)), "%s sayi degil: %s" % [k, str(G.get(k))])
	if sayi_mi(G.get("money")): ihlal(float(G.money) >= 0.0, "para eksi: %s" % G.money)
	if sayi_mi(G.get("debt")): ihlal(float(G.debt) >= 0.0, "borc eksi: %s" % G.debt)
	if sayi_mi(G.get("branch")): ihlal(float(G.branch) >= 0.0 and float(G.branch) <= float(game.j_BRANCH.size()), "sube sayisi aralik disi: %s" % G.branch)
	if sayi_mi(G.get("city")) and sayi_mi(G.get("branch")): ihlal(float(G.city) >= -1.0 and float(G.city) <= float(G.branch) - 1.0, "sehir acik subelerin disinda: %s / %s sube" % [G.city, G.branch])
	if sayi_mi(G.get("day")): ihlal(float(G.day) > onceki_gun, "gun geri gitti / durdu: %s -> %s" % [onceki_gun, G.day])
	var I: Dictionary = game.icra_system.f_durum()
	for k in ["birikim", "sonraki", "ihtar", "muhur", "atla", "ziyaret", "ihtarSayisi"]:
		ihlal(sayi_mi(I.get(k)), "icra.%s sayi degil" % k)
	if sayi_mi(I.get("birikim")) and sayi_mi(G.get("debt")): ihlal(float(I.birikim) >= 0.0 and float(I.birikim) <= float(G.debt) + 0.5, "icra birikim 0..borc disinda: %s / borc %s" % [I.birikim, G.debt])
	if sayi_mi(I.get("ihtar")): ihlal(float(I.ihtar) == 0.0 or float(I.ihtar) == 1.0, "ihtar 0/1 degil: %s" % I.ihtar)
	var H: Dictionary = game.hikaye_system.f_durum()
	ihlal(H.gorulen is Array and H.sira is Array and H.sira.size() <= 12, "hikaye durumu bozuk / kuyruk buyuyor")
	ihlal(G.get("bahisGecmis") is Array and (G.bahisGecmis as Array).size() <= 60, "bahis gecmisi sinirsiz buyuyor: %d" % (G.bahisGecmis as Array).size() if G.get("bahisGecmis") is Array else -1)
	ihlal(G.stats is Dictionary and G.stats.size() < 300, "istatistik sozlugu cok buyudu")

# tam sayi / ondalik farkini yok sayar (JSON gidis-donusunde 1 -> 1.0)
func kanon(v: Variant) -> Variant:
	if v is int: return float(v)
	if v is Array:
		var a: Array = []
		for e in v: a.append(kanon(e))
		return a
	if v is Dictionary:
		var d := {}
		for k in v.keys(): d[str(k)] = kanon(v[k])
		return d
	return v

func kayit_donus() -> void:
	# 24. tur: gun ORTASINDA (oyun / mola sahnesi) kayit yazilmaz; bu test bir KAYIT NOKTASINDAN (dukkan) kaydeder
	game.j_G.scene = "shop"
	game.save_system.f_saveAll()
	var onceki := {
		"day": G.day, "money": G.money, "debt": G.debt, "branch": G.branch, "city": G.city,
		"up": G.up.duplicate(), "icra": game.icra_system.f_kayit().duplicate(), "gorulen": game.hikaye_system.f_durum().gorulen.duplicate(),
		"tarif": game.tarif_system.f_durum().bulunan.duplicate(),
	}
	var ham: String = game.storage.getItem(game.j_SAVEKEY) if game.storage.getItem(game.j_SAVEKEY) is String else JSON.stringify(game.storage.getItem(game.j_SAVEKEY))
	en_buyuk_kayit = maxi(en_buyuk_kayit, ham.length())
	ihlal(ham.length() < 300000, "kayit cok buyudu: %d bayt" % ham.length())
	# bozup yukle
	G.money = -1.0; G.day = 1.0; G.debt = 1.0; G.branch = 0.0; G.city = -1.0; G.up = {}
	game.icra_system.f_yukle(null, 1.0)
	game.hikaye_system.f_yukle(null)
	game.save_system.f_loadAndGo()
	G = game.j_G
	var sonra := {
		"day": G.day, "money": G.money, "debt": G.debt, "branch": G.branch, "city": G.city,
		"up": G.up, "icra": game.icra_system.f_kayit(), "gorulen": game.hikaye_system.f_durum().gorulen,
		"tarif": game.tarif_system.f_durum().bulunan,
	}
	for k in onceki.keys():
		ihlal(JSON.stringify(kanon(onceki[k])) == JSON.stringify(kanon(sonra[k])), "kayit-yukleme farki '%s': %s -> %s" % [k, JSON.stringify(kanon(onceki[k])).left(120), JSON.stringify(kanon(sonra[k])).left(120)])
	istatistik.kayit_donus += 1
	G.scene = "shop"

func oyna(kisilik: int, tohum: int, gunler: int) -> void:
	rng.seed = tohum
	checks = 0
	en_buyuk_kayit = 0
	son_gun = 0.0
	for k in istatistik.keys(): istatistik[k] = 0
	var beceri: float = [0.7, 0.7, 0.6, 0.8, 0.4, 1.0][kisilik]
	game.session_system.f_resetProgress()
	game.storage.values = {}
	G = game.j_G
	G.prologueSeen = true
	G.dersGorulmus = true
	G.day = 1.0
	var sonuc_borc := -1
	var oynanan := 0
	var bellek0 := OS.get_static_memory_usage()
	while int(G.day) <= gunler:
		var onceki := float(G.day)
		hizmet(beceri)
		oynanan += 1
		if sonuc_borc < 0 and J.n(G.debt) <= 0.0: sonuc_borc = int(onceki)
		if J.truth(game.progression_system.f_fermanSehri(G)): istatistik.ferman_gunu += 1
		alim(kisilik)
		sabah()
		denetle(onceki)
		if oynanan % 3 == 0 or rng.randf() < 0.2: kayit_donus()
		son_gun = float(G.day)
	var buyume := (OS.get_static_memory_usage() - bellek0) / 1048576.0
	ihlal(buyume < 48.0, "bellek %.1f MB buyudu (sizinti?)" % buyume)
	print("SOAK ", JSON.stringify({"kisilik": kisilik, "tohum": tohum, "gun": int(son_gun), "oynanan": oynanan, "borc_bitti": sonuc_borc, "denetim": checks, "bellek_artisi_mb": snappedf(buyume, 0.1),
		"en_buyuk_kayit": en_buyuk_kayit, "para": int(G.money), "sube": int(G.branch), "istatistik": istatistik}))

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/soak-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var gunler := int(arg("--gun", "250"))
	var tohum := int(arg("--tohum", "1"))
	# --kisilik verilmediyse alti kisiligin hepsi (suit icin ~20 sn)
	if arg("--kisilik", "") != "":
		oyna(int(arg("--kisilik", "0")), tohum, gunler)
	else:
		for k in 6: oyna(k, tohum * 100 + k, gunler)
	print("IHLAL ", JSON.stringify(ihlaller))
	game.free(); quit(0 if ihlaller.is_empty() else 1)
