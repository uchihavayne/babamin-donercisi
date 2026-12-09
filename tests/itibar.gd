# DUKKAN ITIBARI (birlesik surum, 17. tur): systems/itibar_system.gd. Gun notu (S/A/B/C) itibari bir hedefe dogru yuruten ussel ortalama
# (0-5 yildiz; notr 2,5); musteri gelis araligi ve bahsis +-: tasarim sabitleri, saf carpanlar, ussel ortalama ozellikleri (yakinsama,
# bes yildizin bedeli, tek kotu gunun etkisi, rastgele dizi = bagimsiz referans), gun sonu (gercek f_endDay), bahsis ve musteri sikligi
# kancalari (gercek akis), kayit gidis-donus, gun giris karti satiri + yerlesim (6 dil), basarim, 6 dilde ceviri.
#   godot --headless --path . --script tests/itibar.gd --quit-after 3000 -- --test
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

func fresh(gun := 10.0) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = {}
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 1000
	game.j_G.customers = []
	game.j_G.weather = "clear"
	game.j_FT.clear()
	game.j_G.hint = ""
	game.acele_system.zar_test = 1.0
	game.elestirmen_system.zar_test = 1.0

func musteri(items: Array = [{"kind": "wrap"}], pat := 0.9) -> Dictionary:
	var st: Dictionary = game.j_G.stat
	var eski := {}
	for k in ["aceleBekle", "aceleVar", "elestirmenBekle", "elestirmenVar"]: eski[k] = st.get(k)
	game.customer_system.f_spawnCustomer()
	for k in eski:
		if eski[k] == null: st.erase(k)
		else: st[k] = eski[k]
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = items.duplicate(true); c.done = []; c.earn = 0; c.patience = pat; c.homeless = false
	c.erase("acele"); c.erase("elestirmen"); c.mac = false
	for i in items: c.done.append(false)
	return c

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func bahsis_olc(itibar: float) -> float:
	fresh(10.0)
	game.j_G.stats.itibar = itibar
	var st: Dictionary = game.j_G.stat
	var c := musteri([{"kind": "wrap"}], 0.9)
	game.j_G.hand = tam()
	var t0: float = float(st.tips)
	game.f_deliver(c)
	return float(st.tips) - t0

# gun sonu notu: kayip / ceza / musteri sayisiyla istenen notu kur, f_gunSonu cagir
func gun_notu_kur(musteri_n: float, kayip: float, ceza := 0.0) -> void:
	game.j_G.stat.musteri = musteri_n; game.j_G.stat.lost = kayip; game.j_G.stat.fine = ceza

# sabit hava + sabit gunde bir musteri dogurup sonraki geliş zamanini oku (kancali gercek dongu)
func ort_aralik(itibar: float, n := 160) -> float:
	fresh(10.0)
	game.j_G.stats.itibar = itibar
	game.j_G.timeLeft = 300.0
	var top := 0.0
	for i in n:
		game.j_G.customers = []
		game.j_G.spawnT = 0.0001
		step(1)
		top += float(game.j_G.spawnT)
	return top / float(n)

func yazi_var(onek: String) -> bool:
	for f in game.j_FT:
		if str(f.s).begins_with(onek): return true
	return false

func yazi_ogesi(onek: String) -> Variant:
	for f in game.j_FT:
		if str(f.s).begins_with(onek): return f
	return null

func yazi_renk(onek: String) -> Variant:
	for f in game.j_FT:
		if str(f.s).begins_with(onek): return f.col
	return null

# gun giris karti: bir kare cizer (yazi + pencere + dugme kayitlari ve yildiz alani doner)
func intro_kare(gun: float, itibar: float, hava: String, mac: bool, sehir := -1) -> Dictionary:
	fresh(gun)
	var G: Dictionary = game.j_G
	if sehir >= 0:
		G.branch = float(sehir + 2)
		game.branch_draw.f_sehreGit(float(sehir))
		G = game.j_G
	G.stats.itibar = itibar
	game.session_system.f_goIntro()
	G.weather = hava
	G.macGun = mac
	G.sceneT = 5.0
	var I: Variant = game.itibar_system
	I.yildiz_say = 0; I.yildiz_dolu = 0; I.yildiz_alan = Rect2()
	game.text_draw.izle = []
	game.title_draw.f_drawIntro(G.t)
	var kayit: Array = game.text_draw.izle
	game.text_draw.izle = null
	return {"kayit": kayit, "etki": I.f_etkiMetni(), "alan": I.yildiz_alan, "say": I.yildiz_say, "dolu": I.yildiz_dolu}

# itibar satiri kartin icinde, baska yaziyla ust uste degil, dugme de kartin icinde kaliyor mu
func kart_alani(r: Dictionary) -> Rect2:
	var panel := Rect2()
	for k in r.kayit:
		if k.has("panel") and (k.panel as Rect2).get_area() > panel.get_area(): panel = k.panel
	return panel

func intro_denetle(dil: String, ad: String, r: Dictionary) -> void:
	var kayit: Array = r.kayit
	var panel := Rect2()
	var dugme := Rect2()
	var etki: Variant = null
	for k in kayit:
		if k.has("panel"):
			if (k.panel as Rect2).get_area() > panel.get_area(): panel = k.panel
		elif k.has("dugme"): dugme = k.dugme
		elif k.has("s") and k.s == r.etki: etki = k
	var et := "%s / %s" % [dil, ad]
	check(panel.size.x > 0.0, "%s: the intro card panel is drawn" % et)
	check(etki != null, "%s: the effect text is drawn ('%s')" % [et, r.etki])
	if etki == null or panel.size.x <= 0.0: return
	var x0: float = float(etki.x)
	var x1: float = x0 + float(etki.w)
	var y: float = float(etki.y)
	var a: Rect2 = r.alan
	check(r.say == 5 and is_equal_approx(a.size.x, 44.0) and is_equal_approx(a.size.y, 8.0), "%s: five stars drawn, 9 px apart (%d, %s)" % [et, r.say, a.size])
	check(x0 >= panel.position.x + 10.0 and x1 <= panel.end.x - 10.0, "%s: effect text fits the card width with the usual side margin (%d..%d in %d..%d)" % [et, int(x0), int(x1), int(panel.position.x), int(panel.end.x)])
	check(y >= panel.position.y and y + 8.0 <= panel.end.y - 2.0, "%s: effect text sits inside the card height (y %d, card %d..%d)" % [et, int(y), int(panel.position.y), int(panel.end.y)])
	check(a.position.x >= panel.position.x + 10.0 and a.end.x <= panel.end.x - 10.0 and a.position.y >= panel.position.y + 2.0 and a.end.y <= panel.end.y - 2.0, "%s: the star row fits the card with the usual side margin" % et)
	check(x0 >= a.end.x + 4.0 and absf(a.position.y + 1.0 - y) < 0.01, "%s: effect text is to the right of the stars on the same row" % et)
	for k in kayit:
		if k.has("panel") or k.has("dugme") or not k.has("s") or k.s == r.etki: continue
		if absf(float(k.y) - y) < 7.0 and x0 < float(k.x) + float(k.w) - 2.0 and float(k.x) < x1 - 2.0:
			check(false, "%s: the reputation row overlaps '%s'" % [et, k.s])
	if dugme.size.x > 0.0: check(dugme.end.y <= panel.end.y - 2.0, "%s: the open-shop button stays inside the card (%d <= %d)" % [et, int(dugme.end.y), int(panel.end.y)])
	check(panel.position.y >= 0.0 and panel.end.y <= 270.0, "%s: the card stays on screen (%d..%d)" % [et, int(panel.position.y), int(panel.end.y)])

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))   # temiz kopyada / yeni klonda kayit klasoru olmayabilir
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/itibar-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var I: Variant = game.itibar_system
	# ---- 0) tasarim sabitleri kilitli
	check(I.BASLA == 2.5 and I.NOTR == 2.5 and I.TAVAN == 5.0 and I.MUSTERI == 0.03 and I.BAHSIS == 0.05 and I.GOSTER_GUN == 3 and I.FARK_GOSTER == 0.05 and I.ADIM == 0.20 and I.YILDIZ_PAY == 0.25, "the reputation design constants are the agreed ones")
	check(I.HEDEF == {"S": 5.0, "A": 3.5, "B": 2.0, "C": 0.5}, "target reputation by grade: S 5, A 3.5, B 2, C 0.5")
	# ---- 1) saf carpanlar
	check(is_equal_approx(I.f_aralik(2.5), 1.0) and is_equal_approx(I.f_aralik(5.0), 0.925) and is_equal_approx(I.f_aralik(0.0), 1.075), "customer gap multiplier: 1.0 at neutral, 0.925 at 5 stars, 1.075 at 0 stars")
	check(is_equal_approx(I.f_bahsisCarpan(2.5), 1.0) and is_equal_approx(I.f_bahsisCarpan(5.0), 1.125) and is_equal_approx(I.f_bahsisCarpan(0.0), 0.875), "tip multiplier: 1.0 / 1.125 / 0.875")
	game.j_G.stats.itibar = 5.0
	check(I.f_bahsis(20.0) == 23.0 and I.f_bahsis(3.0) == 3.0 and I.f_bahsis(0.0) == 0.0 and I.f_bahsis(-4.0) == -4.0, "5 stars: tip 20 -> 23 (rounded), 3 -> 3, zero / negative untouched")
	game.j_G.stats.itibar = 0.0
	check(I.f_bahsis(20.0) == 18.0 and I.f_bahsis(3.0) == 3.0 and I.f_bahsis(10.0) == 9.0, "0 stars: tip 20 -> 18, 3 -> 3, 10 -> 9")
	game.j_G.stats.itibar = 2.5
	check(I.f_bahsis(20.0) == 20.0 and I.f_bahsis(7.0) == 7.0, "neutral: tips untouched")
	check(I.f_hedef("S") == 5.0 and I.f_hedef("A") == 3.5 and I.f_hedef("B") == 2.0 and I.f_hedef("C") == 0.5 and I.f_hedef("") == -1.0 and I.f_hedef("X") == -1.0, "grade -> target table (empty / unknown grade = no target)")
	check(is_equal_approx(I.f_degisim("S"), 0.5) and is_equal_approx(I.f_degisim("A"), 0.2) and is_equal_approx(I.f_degisim("B"), -0.1) and is_equal_approx(I.f_degisim("C"), -0.4) and I.f_degisim("") == 0.0 and I.f_degisim("X") == 0.0, "from neutral a day moves reputation 20%% of the way to its target: +0.5 / +0.2 / -0.1 / -0.4")
	check(I.f_degisim("A", 3.5) == 0.0 and is_equal_approx(I.f_degisim("A", 4.0), -0.1) and is_equal_approx(I.f_degisim("S", 0.0), 1.0) and I.f_degisim("S", 5.0) == 0.0, "a grade pulls from either side and does nothing once at its target")
	check(I.f_musteriYuzde() == 0 and I.f_bahsisYuzde() == 0, "neutral shows +0% / +0%")
	game.j_G.stats.itibar = 3.5
	check(I.f_musteriYuzde() == 3 and I.f_bahsisYuzde() == 5, "3.5 stars: customers +3%%, tips +5%% (%d / %d)" % [I.f_musteriYuzde(), I.f_bahsisYuzde()])
	game.j_G.stats.itibar = 1.5
	check(I.f_musteriYuzde() == -3 and I.f_bahsisYuzde() == -5, "1.5 stars: customers -3%%, tips -5%% (%d / %d)" % [I.f_musteriYuzde(), I.f_bahsisYuzde()])
	game.j_G.stats.itibar = 5.0
	check(I.f_musteriYuzde() == 8 and I.f_bahsisYuzde() == 13, "5 stars: customers +8%% (1/0.925), tips +13%% (%d / %d)" % [I.f_musteriYuzde(), I.f_bahsisYuzde()])
	game.j_G.stats.itibar = 0.0
	check(I.f_musteriYuzde() == -7 and I.f_bahsisYuzde() == -13, "0 stars: customers -7%% (1/1.075), tips -13%% (%d / %d)" % [I.f_musteriYuzde(), I.f_bahsisYuzde()])
	check(I.f_bahsis(-4.0) == -4.0 and I.f_bahsis(0.0) == 0.0, "0 stars: zero / negative tips are left alone")
	# ---- 2) deger / sinir / yildiz sayisi
	fresh(6.0)
	check(I.f_deger() == 2.5, "a new game starts at neutral reputation")
	game.j_G.stats.erase("itibar")
	check(I.f_deger() == 2.5, "an old save without the field reads as neutral")
	game.j_G.stats.itibar = 9.0
	check(I.f_deger() == 5.0, "reputation is clamped to 5")
	game.j_G.stats.itibar = -2.0
	check(I.f_deger() == 0.0, "reputation is clamped to 0")
	var sayi := {0.0: 0, 0.74: 0, 0.75: 1, 1.74: 1, 1.75: 2, 2.5: 2, 2.74: 2, 2.75: 3, 3.74: 3, 3.75: 4, 4.74: 4, 4.75: 5, 5.0: 5}
	for d in sayi:
		game.j_G.stats.itibar = d
		check(I.f_yildizSayi() == sayi[d] and I.f_yildizSayi(d) == sayi[d], "%s reputation lights %d stars (%d / %d)" % [d, sayi[d], I.f_yildizSayi(), I.f_yildizSayi(d)])
	# ---- 3) gun sonu degisimi (hedefe dogru %20, sinir, itibarEn, musteri yoksa degismez)
	for tur in [["S", 10.0, 0.0, 0.0, 3.0], ["A", 9.0, 1.0, 0.0, 2.7], ["B", 8.0, 2.0, 0.0, 2.4], ["C", 5.0, 5.0, 0.0, 2.1]]:
		fresh(6.0)
		gun_notu_kur(tur[1], tur[2], tur[3])
		check(game.seri_system.f_gunNotu(game.j_G.stat) == tur[0], "(sanity) the day setup gives grade %s" % tur[0])
		I.f_gunSonu()
		check(is_equal_approx(I.f_deger(), tur[4]), "a grade-%s day moves reputation 2.5 -> %s (%s)" % [tur[0], tur[4], I.f_deger()])
		check(is_equal_approx(float(game.j_G.stat.get("itibarFark", 99.0)), tur[4] - 2.5), "the day's change is recorded for display (%s)" % game.j_G.stat.get("itibarFark"))
	fresh(6.0)
	gun_notu_kur(0.0, 0.0)
	I.f_gunSonu()
	check(I.f_deger() == 2.5 and not game.j_G.stat.has("itibarFark") and not game.j_G.stats.has("itibarEn"), "a day with no customers leaves reputation alone")
	fresh(6.0)
	game.j_G.stats.itibar = 4.9
	gun_notu_kur(12.0, 0.0)
	I.f_gunSonu()
	check(is_equal_approx(I.f_deger(), 4.92) and is_equal_approx(float(game.j_G.stats.itibarEn), 4.92), "an excellent day at 4.9 creeps toward 5 (4.92) and records the best")
	gun_notu_kur(5.0, 5.0)
	I.f_gunSonu()
	check(is_equal_approx(I.f_deger(), 4.036) and is_equal_approx(float(game.j_G.stats.itibarEn), 4.92), "a disaster day drops it (4.036) but the best stays 4.92")
	fresh(6.0)
	game.j_G.stats.itibar = 9.0
	gun_notu_kur(12.0, 0.0)
	I.f_gunSonu()
	check(I.f_deger() == 5.0 and float(game.j_G.stats.itibarEn) == 5.0, "an out-of-range stored value is read as 5 and stays 5 on an S day")
	game.j_G.stats.itibar = -2.0
	gun_notu_kur(5.0, 5.0)
	I.f_gunSonu()
	check(is_equal_approx(I.f_deger(), 0.1), "an out-of-range negative stored value is read as 0 and then moves toward the C target (0.1)")
	# ---- 3b) ussel ortalama ozellikleri (bagimsiz referansla)
	fresh(6.0)
	var onc: float = I.f_deger()
	var tek_yon := true
	var asan := false
	for i in 40:
		gun_notu_kur(9.0, 1.0)
		I.f_gunSonu()
		if I.f_deger() < onc: tek_yon = false
		if I.f_deger() > 3.5: asan = true
		onc = I.f_deger()
	check(tek_yon and not asan and absf(I.f_deger() - 3.5) < 0.001, "40 straight A days climb steadily to the A target 3.5 and never past it (%s)" % I.f_deger())
	fresh(6.0)
	var gun_say := 0
	while I.f_yildizSayi() < 5 and gun_say < 100:
		gun_notu_kur(10.0, 0.0)
		I.f_gunSonu()
		gun_say += 1
	check(gun_say == 11 and I.f_yildizSayi() == 5, "the fifth star takes 11 straight S days from a fresh shop (%d)" % gun_say)
	for x in [["A", 9.0, 1.0, 4.7, 4], ["B", 8.0, 2.0, 4.4, 4], ["C", 5.0, 5.0, 4.1, 4]]:
		fresh(6.0)
		game.j_G.stats.itibar = 5.0
		gun_notu_kur(x[1], x[2])
		I.f_gunSonu()
		check(is_equal_approx(I.f_deger(), x[3]) and I.f_yildizSayi() == x[4], "one grade-%s day at 5 stars drops it to %s and %d stars lit" % [x[0], x[3], x[4]])
	fresh(6.0)
	game.j_G.stats.itibar = 4.78
	gun_notu_kur(9.0, 1.0)
	I.f_gunSonu()
	check(I.f_yildizSayi() == 4 and is_equal_approx(I.f_deger(), 4.524), "a single non-perfect day costs the fifth star (4.78 -> 4.524)")
	for x in [["B", 8.0, 2.0, 2.0], ["C", 5.0, 5.0, 0.5], ["S", 10.0, 0.0, 5.0]]:
		fresh(6.0)
		game.j_G.stats.itibar = 5.0 if x[0] != "S" else 0.0
		for i in 100:
			gun_notu_kur(x[1], x[2])
			I.f_gunSonu()
		check(absf(I.f_deger() - x[3]) < 0.001, "100 straight grade-%s days settle at the %s target (%s)" % [x[0], x[3], I.f_deger()])
	fresh(6.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ref: float = 2.5
	var hepsi_esit := true
	var sinirda := true
	var kural := [["S", 10.0, 0.0], ["A", 9.0, 1.0], ["B", 8.0, 2.0], ["C", 5.0, 5.0], ["", 0.0, 0.0]]
	for i in 300:
		var z: float = rng.randf()
		var g: Array = kural[0] if z < 0.25 else (kural[1] if z < 0.65 else (kural[2] if z < 0.85 else (kural[3] if z < 0.95 else kural[4])))
		gun_notu_kur(g[1], g[2])
		I.f_gunSonu()
		match g[0]:
			"S": ref += (5.0 - ref) * 0.2
			"A": ref += (3.5 - ref) * 0.2
			"B": ref += (2.0 - ref) * 0.2
			"C": ref += (0.5 - ref) * 0.2
		if not is_equal_approx(I.f_deger(), ref): hepsi_esit = false
		if I.f_deger() < 0.0 or I.f_deger() > 5.0: sinirda = false
	check(hepsi_esit and sinirda, "300 random days match an independent exponential-average reference and stay within 0..5 (%s vs %s)" % [I.f_deger(), ref])
	# ---- 4) gercek f_endDay: itibar guncellenir, yazi cikar
	fresh(6.0)
	gun_notu_kur(12.0, 0.0)
	game.j_FT.clear()
	game.session_system.f_endDay()
	check(game.j_G.scene == "dayend" and is_equal_approx(I.f_deger(), 3.0), "the real day end moves reputation (3.0) and shows the day-end card")
	check(yazi_var("İTİBAR +0,5"), "and floats 'İTİBAR +0,5'")
	check(yazi_renk("İTİBAR +") == J.getv(game.j_P, "au1"), "the gain is gold")
	var f_yer: Variant = yazi_ogesi("İTİBAR +")
	# 21. tur (B-02): yazi tabelanin yazisinin (x 230-320) ve gun sonu kartinin baslik sekmesinin ustune binmez: sag ust kosede, kartin ustunde
	var f_w: float = float(game.f_textW(str(f_yer.s))) * float(f_yer.sc) if f_yer != null else 0.0
	check(f_yer != null and float(f_yer.x) - f_w * 0.5 >= 330.0 and float(f_yer.x) + f_w * 0.5 <= float(game.j_W) - 4.0 and float(f_yer.y) >= 8.0 and float(f_yer.y) <= 36.0, "the floating text sits at the top right, clear of the shop sign and the day-end card title (%s)" % [("%s,%s w%s" % [f_yer.x, f_yer.y, f_w]) if f_yer != null else "none"])
	fresh(6.0)
	gun_notu_kur(8.0, 2.0)
	game.j_FT.clear()
	game.session_system.f_endDay()
	check(is_equal_approx(I.f_deger(), 2.4) and yazi_var("İTİBAR -0,1") and yazi_renk("İTİBAR -") == "#e2483a", "a grade-B day (-0.1) shows 'İTİBAR -0,1' in red")
	fresh(6.0)
	gun_notu_kur(5.0, 5.0)
	game.j_FT.clear()
	game.session_system.f_endDay()
	check(yazi_var("İTİBAR -0,4"), "a bad day floats 'İTİBAR -0,4'")
	fresh(6.0)
	game.j_G.stats.itibar = 2.02
	gun_notu_kur(8.0, 2.0)
	game.j_FT.clear()
	game.session_system.f_endDay()
	check(is_equal_approx(I.f_deger(), 2.016) and not yazi_var("İTİBAR") and is_equal_approx(float(game.j_G.stat.get("itibarFark", 99.0)), -0.004), "a tiny settle near the target (-0.004) is recorded but not announced")
	# ---- 5) bahsis kancasi (gercek f_deliver)
	var t_n: float = bahsis_olc(2.5)
	var t_5: float = bahsis_olc(5.0)
	var t_0: float = bahsis_olc(0.0)
	check(t_n > 0.0 and t_5 == floorf(t_n * 1.125 + 0.5) and t_0 == floorf(t_n * 0.875 + 0.5), "real serve: tip %s at neutral, %s at 5 stars, %s at 0 stars" % [t_n, t_5, t_0])
	check(t_5 >= t_n and t_n >= t_0, "more reputation never means a smaller tip")
	# ---- 5b) tek seferlik ipucu: satir ilk gorundugu gunun ilk odemesinde (ogretici gunlerinde sessiz)
	fresh(2.0)
	I.f_ipucu()
	check(str(game.j_G.hint) == "" and not game.j_G.stats.has("itibarGordu"), "no reputation hint on day 2 (the row is not shown yet)")
	fresh(3.0)
	I.f_ipucu()
	check(str(game.j_G.hint).begins_with("İTİBAR: son günlerin notunu izler") and float(game.j_G.stats.get("itibarGordu", 0.0)) == 1.0 and float(game.j_G.hintT) >= 3.0, "the first call from day 3 explains the stars once (and keeps the toast up 3.6 s)")
	game.j_G.hint = ""
	I.f_ipucu()
	check(str(game.j_G.hint) == "", "and never again")
	fresh(10.0)
	var c_ip := musteri([{"kind": "wrap"}], 0.9)
	game.j_G.hand = tam()
	game.j_G.hint = ""
	game.f_deliver(c_ip)
	check(str(game.j_G.hint).begins_with("İTİBAR:") and float(game.j_G.stats.get("itibarGordu", 0.0)) == 1.0, "the first real payment of a visible-row day shows the hint")
	game.j_G.hint = ""
	var c_ip2 := musteri([{"kind": "wrap"}], 0.9)
	game.j_G.hand = tam()
	game.f_deliver(c_ip2)
	check(not str(game.j_G.hint).begins_with("İTİBAR:"), "the second payment does not repeat the reputation hint (the streak hint may appear: '%s')" % game.j_G.hint)
	for d in ["tr", "en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(d)
		var m: String = str(game.localization.f_T("İTİBAR: son günlerin notunu izler; yüksek itibar = daha çok müşteri ve bahşiş"))
		check((d == "tr" or m != "İTİBAR: son günlerin notunu izler; yüksek itibar = daha çok müşteri ve bahşiş") and float(game.f_textW(m)) + 12.0 <= float(game.j_W) - 16.0, "%s: the hint is translated and its toast fits the screen (%d px)" % [d, int(game.f_textW(m)) + 12])
	game.localization.f_setLang("tr")
	# ---- 6) musteri sikligi kancasi (gercek dongu)
	var a_n: float = ort_aralik(2.5)
	var a_5: float = ort_aralik(5.0)
	var a_0: float = ort_aralik(0.0)
	check(a_5 < a_n and a_n < a_0, "customers come faster with a good reputation (%.2f < %.2f < %.2f s)" % [a_5, a_n, a_0])
	check(absf(a_5 / a_n - 0.925) < 0.05 and absf(a_0 / a_n - 1.075) < 0.05, "and by about 7.5%% either way (%.3f / %.3f)" % [a_5 / a_n, a_0 / a_n])
	# ---- 7) kayit gidis-donus + yeni oyun
	fresh(6.0)
	game.j_G.stats.itibar = 3.7; game.j_G.stats.itibarEn = 4.4
	# 24. tur: gun ORTASINDA (oyun / mola sahnesi) kayit yazilmaz; bu test bir KAYIT NOKTASINDAN (dukkan) kaydeder
	game.j_G.scene = "shop"
	game.save_system.f_saveAll()
	var disk: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://artifacts/itibar-save.json"))
	var g2: Node = load("res://scripts/platform_game.gd").new()
	g2.storage.path = "res://artifacts/itibar-save.json"
	g2.storage.values = (disk as Dictionary).duplicate(true) if disk is Dictionary else {}
	root.add_child(g2); g2.set_process(false); g2.j_MUTED = true
	g2.save_system.f_loadAndGo()
	check(is_equal_approx(g2.itibar_system.f_deger(), 3.7) and is_equal_approx(float(g2.j_G.stats.itibarEn), 4.4), "save -> load keeps reputation and the best (%s / %s)" % [g2.itibar_system.f_deger(), g2.j_G.stats.get("itibarEn")])
	g2.session_system.f_resetProgress()
	check(g2.itibar_system.f_deger() == 2.5 and not g2.j_G.stats.has("itibarEn"), "a new game resets reputation to neutral")
	g2.queue_free()
	# ---- 8) gun giris karti satiri
	fresh(2.0)
	check(not I.f_satirGoster(), "no reputation row on day 2 (tutorial days stay plain)")
	game.j_G.day = 3.0
	check(I.f_satirGoster(), "the row appears from day %d" % I.GOSTER_GUN)
	game.j_G.day = 5.0
	game.j_G.stats.itibar = 3.5
	game.j_G.scene = "intro"; game.j_G.sceneT = 5.0
	check(I.f_etkiMetni() == "müşteri %+3  •  bahşiş %+5", "effect text (TR): '%s'" % I.f_etkiMetni())
	I.yildiz_say = 0
	game.text_draw.izle = []
	game.title_draw.f_drawIntro(game.j_G.t)
	var ciz: String = JSON.stringify(game.text_draw.izle)
	check(I.yildiz_say == 5 and ciz.contains("müşteri %+3") and ciz.contains("bahşiş %+5"), "the intro card draws 5 stars and the effect text (%d)" % I.yildiz_say)
	check(I.yildiz_dolu == 3, "3.5 reputation lights 3 of the 5 stars (the 4th needs 3.75) (%d)" % I.yildiz_dolu)
	game.j_G.day = 2.0
	I.yildiz_say = 0
	game.text_draw.izle = []
	game.title_draw.f_drawIntro(game.j_G.t)
	check(I.yildiz_say == 0 and not JSON.stringify(game.text_draw.izle).contains("müşteri %"), "day 2 intro card has no reputation row")
	game.text_draw.izle = null
	# ---- 8b) giris karti yerlesimi: 6 dil x 4 itibar x 5 durum (hava / mac / sehir kurali)
	var durumlar := [["sun", false, -1], ["rain", false, -1], ["kar", true, -1], ["sicak", true, -1], ["rain", true, 2]]
	for d in ["tr", "en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(d)
		for it in [0.0, 2.5, 3.5, 5.0]:
			for du in durumlar:
				var r: Dictionary = intro_kare(7.0, it, du[0], du[1], du[2])
				intro_denetle(d, "%s*%s%s%s" % [it, du[0], " mac" if du[1] else "", " sehir" if du[2] >= 0 else ""], r)
	game.localization.f_setLang("tr")
	var k_az: Rect2 = kart_alani(intro_kare(7.0, 3.5, "sun", false, -1))
	var k_cok: Rect2 = kart_alani(intro_kare(7.0, 3.5, "rain", true, 2))
	check(k_cok.size.y > k_az.size.y + 40.0 and k_cok.end.y <= 270.0, "(sanity) the worst-case card (rain + match + city rule) really is much taller, and still on screen: %d vs %d px, bottom %d" % [int(k_cok.size.y), int(k_az.size.y), int(k_cok.end.y)])
	var k_yok: Rect2 = kart_alani(intro_kare(2.0, 3.5, "sun", false, -1))
	check(k_az.size.y == k_yok.size.y + 12.0, "the reputation row adds exactly one row (12 px) to the card (%d vs %d)" % [int(k_az.size.y), int(k_yok.size.y)])
	# ---- 9) basarim: 5 yildiz
	fresh(6.0)
	var b: Variant = null
	for x in game.j_BASARIM:
		if x.id == "itibar_5": b = x
	check(b != null and float(b.hedef) == 5.0, "the 'Five Stars' achievement exists (target 5)")
	check(b != null and J.n(J.method(b, "oku", [game.j_G.stats, game.j_G])) == 0.0, "no progress before any reputation record")
	game.j_G.stats.itibarEn = 4.2
	check(b != null and J.n(J.method(b, "oku", [game.j_G.stats, game.j_G])) == 4.0, "progress counts the lit stars of the best reputation (4.2 -> 4)")
	game.j_G.stats.itibarEn = 4.74
	game.achievement_system.f_basarimTara(true)
	check(not game.j_G.bs.has("itibar_5") and J.n(J.method(b, "oku", [game.j_G.stats, game.j_G])) == 4.0, "4.74 is still four stars: not unlocked")
	game.j_G.stats.itibarEn = 4.75
	game.achievement_system.f_basarimTara(true)
	check(game.j_G.bs.has("itibar_5"), "reaching 4.75 (the fifth star) unlocks it")
	# ---- 10) 6 dilde ceviri
	var diller := {"en": ["REPUTATION", "customers", "tips", "Five Stars"], "de": ["RUF", "Kunden", "Trinkgeld", "Fünf Sterne"], "fr": ["RÉPUTATION", "clients", "pourboires", "Cinq étoiles"], "es": ["REPUTACIÓN", "clientes", "propinas", "Cinco estrellas"], "pt": ["REPUTAÇÃO", "clientes", "gorjetas", "Cinco estrelas"]}
	for d in diller:
		game.localization.f_setLang(d)
		var v: Array = diller[d]
		check(game.localization.f_T("İTİBAR") == v[0] and game.localization.f_T("müşteri") == v[1] and game.localization.f_T("bahşiş") == v[2] and game.localization.f_T("Beş Yıldız") == v[3], "%s: label, nouns and achievement name are translated" % d)
		check(game.localization.f_T("Dükkân itibarını 5 yıldıza çıkar.") != "Dükkân itibarını 5 yıldıza çıkar.", "%s: achievement text is translated" % d)
	game.localization.f_setLang("de")
	game.j_G.stats.itibar = 3.5
	check(I.f_etkiMetni() == "Kunden +3%  •  Trinkgeld +5%", "DE effect text: '%s'" % I.f_etkiMetni())
	game.localization.f_setLang("tr")
	print("ITIBAR ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
