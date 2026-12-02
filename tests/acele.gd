# ACELE MUSTERI (birlesik surum, 15. tur, kullanici karari): bazen gelen, sabri kisa, odulu yuksek musteri (systems/customers/acele_system.gd).
# Gercek uretim / varis / odeme / kacis akisi uzerinden: kosullar (gun, evsiz, sira, iskender, tarif, ferman, kesinti, lider, kapanis,
# gunluk tavan, ayni anda tek, aralik), sabir ve urun kisaltma, hizli (+%100) / gec (+%50) odul, kusurlu teslimde odul yok, bahsis bonus
# dahil degerden, seri ile birlikte calisma, kacirinca mevcut kural (kayip + seri kopar), cizim, gun sonu etiketi, 6 dilde ceviri.
#   godot --headless --path . --script tests/acele.gd --quit-after 3000 -- --test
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

func fresh(gun := 6.0) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = {}
	game.j_G.day = gun
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 1000
	game.j_G.customers = []
	game.j_FT.clear()
	game.acele_system.zar_test = 1.0   # test boyunca uretim akisi kendiliginden acele yapmasin (kural testleri zari kendisi verir)

# elle kurulan musteri: f_spawnCustomer'in aralik / acele sayaclarina dokunmadan (spawn kendi f_dene'sini cagirir) wait durumunda, tezgahta
func musteri(items: Array = [{"kind": "wrap"}], pat := 0.9) -> Dictionary:
	var st: Dictionary = game.j_G.stat
	var bekle: Variant = st.get("aceleBekle"); var var_: Variant = st.get("aceleVar")
	game.customer_system.f_spawnCustomer()
	if bekle == null: st.erase("aceleBekle")
	else: st["aceleBekle"] = bekle
	if var_ == null: st.erase("aceleVar")
	else: st["aceleVar"] = var_
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = items.duplicate(true); c.done = []; c.earn = 0; c.patience = pat; c.homeless = false; c.erase("acele")
	for i in items: c.done.append(false)
	return c

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func yazi_var(metin: String) -> bool:
	for f in game.j_FT:
		if str(f.s) == metin: return true
	return false

func yazi_baslayan(onek: String) -> String:
	for f in game.j_FT:
		if str(f.s).begins_with(onek): return str(f.s)
	return ""

# acele bir musteriyi servis eder; {earn, tip, bonus, prim, fark, c}
func servis(pat: float, kusursuz := true, items: Array = [{"kind": "wrap"}]) -> Dictionary:
	var st: Dictionary = game.j_G.stat
	var c := musteri(items, pat)
	game.acele_system.f_yap(c)
	c.patience = pat
	game.j_G.hand = tam() if kusursuz else {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 0, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}
	var e0: float = float(st.earned); var t0: float = float(st.tips); var p0: float = float(st.get("seriPrim", 0.0))
	game.j_FT.clear()
	game.f_deliver(c)
	return {"earn": float(c.earn), "tip": float(st.tips) - t0, "prim": float(st.get("seriPrim", 0.0)) - p0, "fark": float(st.earned) - e0, "c": c}

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/acele-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var A: Variant = game.acele_system
	# ---- 0) tasarim sabitleri kilitli (kullanici onayi: sabirli %55, iki kat / +%50 odul, gun >= 4, aralik 4, gunluk tavan 4, olasilik %10);
	# bilerek ayarlanirsa (acele_system.gd + ECONOMY.md) bu satir da guncellenir
	check(A.ILK_GUN == 4 and A.ARA == 4 and A.GUN_MAX == 4 and A.ILK_BEKLE == 2 and A.URUN_MAX == 2 and A.SON_SN == 25.0 and A.SABIR == 0.55 and A.ORAN == 0.10 and A.HIZLI_ESIK == 0.5 and A.ODUL == 0.5 and A.ODUL_HIZLI == 1.0, "the rush design constants are the agreed ones")
	# ---- 1) odul kurali (saf)
	var hizli := {"acele": true, "patience": 0.8}
	var yavas := {"acele": true, "patience": 0.4}
	check(A.f_odul(hizli, 100.0) == 100.0, "fast serve (patience 0.8): +100%% of the sale value")
	check(A.f_odul(yavas, 100.0) == 50.0, "slow serve (patience 0.4): +50%% of the sale value")
	check(A.f_odul({"acele": true, "patience": 0.5}, 80.0) == 80.0, "exactly half the patience left still counts as fast")
	check(A.f_odul({"acele": true, "patience": 0.499}, 80.0) == 40.0, "just under half is slow")
	check(A.f_odul({"patience": 0.9}, 100.0) == 0.0, "a normal customer gets no rush bonus")
	check(A.f_odul({"acele": true, "patience": 0.9, "mad": true}, 100.0) == 0.0, "an imperfect serve earns no rush bonus")
	check(A.f_odul(hizli, 0.0) == 0.0 and A.f_odul(hizli, -4.0) == 0.0, "no bonus on zero or negative value")
	check(A.f_odul({"acele": true, "patience": 0.1}, 5.0) == 3.0, "bonus rounds to the nearest dollar ($5 slow -> $3)")
	check(absf(A.f_odul(hizli, 24.0) - 24.0) < 1e-9 and A.ODUL_HIZLI == 1.0 and A.ODUL == 0.5, "fast bonus doubles the sale ($24 -> +$24)")
	# ---- 2) kosullar: f_uygun
	fresh(6.0)
	var c := musteri()
	check(A.f_uygun(c), "a plain wrap customer on day 6 is eligible")
	game.j_G.day = 3.0
	check(not A.f_uygun(c), "no rush before day %d" % A.ILK_GUN)
	game.j_G.day = float(A.ILK_GUN)
	check(A.f_uygun(c), "rush starts on day %d" % A.ILK_GUN)
	game.j_G.day = 6.0
	c.homeless = true
	check(not A.f_uygun(c), "a homeless guest is never rush")
	c.homeless = false
	c.state = "sira"
	check(not A.f_uygun(c), "a customer waiting in the queue is never rush")
	c.state = "wait"
	var cp := musteri([{"kind": "plate"}])
	check(not A.f_uygun(cp), "an iskender order is never rush")
	var ct := musteri([{"kind": "wrap", "tarif": "acili"}])
	check(not A.f_uygun(ct), "a named-recipe order is never rush")
	var c2 := musteri([{"kind": "wrap"}, {"kind": "drink", "type": "cola"}, {"kind": "fbox"}])
	check(A.f_uygun(c2), "a long order is eligible (it will be shortened)")
	game.j_G.city = 8.0
	check(game.progression_system.f_fermanSehri(game.j_G) and not A.f_uygun(c), "no rush in the decree city (Demirkent)")
	game.j_G.city = -1.0
	game.j_G.kesinti = {"t": 0.0}
	check(not A.f_uygun(c), "no rush during a power cut")
	game.j_G.kesinti = null
	game.j_G.lider = {"state": "bekliyor"}
	check(not A.f_uygun(c), "no rush while a leader waits to be served first")
	game.j_G.lider = null
	game.j_G.timeLeft = A.SON_SN - 1.0
	check(not A.f_uygun(c), "no new rush in the last %d seconds" % int(A.SON_SN))
	game.j_G.timeLeft = 120.0
	check(A.f_uygun(c), "eligible again with time on the clock")
	game.j_G.stat.aceleVar = float(A.GUN_MAX)
	check(not A.f_uygun(c), "daily cap of %d rush customers" % A.GUN_MAX)
	game.j_G.stat.aceleVar = float(A.GUN_MAX - 1)
	check(A.f_uygun(c), "one below the cap is still eligible")
	game.j_G.stat.aceleVar = 0.0
	# ---- 3) f_yap: sabir ve urun kisaltma
	fresh(6.0)
	var tek := musteri([{"kind": "wrap"}])
	tek.patMax = 40.0
	A.f_yap(tek)
	check(tek.get("acele", false) and absf(float(tek.patMax) - 40.0 * A.SABIR) < 1e-6, "a 1-item rush has %d%% of the patience (%s)" % [int(A.SABIR * 100.0), tek.patMax])
	var uc := musteri([{"kind": "wrap"}, {"kind": "drink", "type": "cola"}, {"kind": "fbox"}])
	uc.patMax = 40.0 * (1.0 + 2.0 * 0.45)
	A.f_yap(uc)
	check(uc.items.size() == A.URUN_MAX and uc.done.size() == A.URUN_MAX, "a 3-item order is cut to %d items (items %d, done %d)" % [A.URUN_MAX, uc.items.size(), uc.done.size()])
	check(absf(float(uc.patMax) - 40.0 * (1.0 + 0.45) * A.SABIR) < 1e-6, "patience is rescaled to the shortened order (%s)" % uc.patMax)
	check(uc.items[0].kind == "wrap" and uc.items[1].kind == "drink", "the first items (wrap, drink) are the ones kept")
	check(float(game.j_G.stat.aceleVar) == 2.0 and float(game.j_G.stat.aceleBekle) == float(A.ARA), "counters: 2 rush today, cooldown reset to %d" % A.ARA)
	# ---- 4) f_dene: ilk aralik, zar, aralik, tek-aktif, kuyruk / evsiz sayilmaz
	fresh(6.0)
	var a1 := musteri(); var a2 := musteri(); var a3 := musteri()
	check(not A.f_dene(a1, false, 0.0), "first customer of the day is never rush (initial gap %d)" % A.ILK_BEKLE)
	check(A.f_dene(a2, false, 0.0) and a2.get("acele", false), "second customer can be rush when the dice allow")
	check(not A.f_dene(a3, false, 0.0), "the next customer is not rush (a rush is alive / gap %d)" % A.ARA)
	check(A.f_aktif(), "an active rush is detected")
	a2.state = "served"
	for i in A.ARA - 2: check(not A.f_dene(musteri(), false, 0.0), "gap customer %d is not rush" % (i + 2))
	var b1 := musteri()
	check(A.f_dene(b1, false, 0.0) and b1.get("acele", false), "after %d customers the next can be rush again (the first one is done)" % A.ARA)
	check(not A.f_dene(musteri(), false, 1.0), "a bad dice roll (1.0) never makes a rush")
	var bek: float = float(game.j_G.stat.aceleBekle)
	check(not A.f_dene(musteri(), true, 0.0) and float(game.j_G.stat.aceleBekle) == bek, "a queued customer neither converts nor eats the gap")
	var evsiz := musteri(); evsiz.homeless = true
	check(not A.f_dene(evsiz, false, 0.0) and float(game.j_G.stat.aceleBekle) == bek, "a homeless guest neither converts nor eats the gap")
	# ---- 5) gercek uretim akisi: sabit zar ile f_spawnCustomer rush uretir (yalniz bir tane, sira / evsiz degil)
	fresh(6.0)
	game.j_G.stat.aceleBekle = 0.0
	A.zar_test = 0.0
	game.customer_system.f_spawnCustomer()
	var ilk: Dictionary = game.j_G.customers.back()
	check(ilk.get("acele", false) and ilk.state == "walkin" and ilk.items.size() <= A.URUN_MAX, "spawn with a sure dice makes a rush customer walking in (items %d)" % ilk.items.size())
	game.j_G.stat.aceleBekle = 0.0
	game.customer_system.f_spawnCustomer()
	var ikinci: Dictionary = game.j_G.customers.back()
	check(not ikinci.get("acele", false), "a second rush cannot spawn while the first is alive")
	A.zar_test = 1.0
	# ---- 5b) siradan giren musteri de acele olabilir (kalabalik anlarda da acele gelsin)
	fresh(6.0)
	game.j_G.stat.aceleBekle = 0.0
	var sirali := musteri([{"kind": "wrap"}])
	sirali.state = "sira_gir"; sirali.slot = 0.0
	A.zar_test = 0.0
	game.customer_system.kapidan_gir(sirali)
	check(sirali.get("acele", false) and sirali.state == "walkin", "a customer entering from the queue can become a rush customer")
	A.zar_test = 1.0
	var sirali2 := musteri([{"kind": "wrap"}])
	sirali2.state = "sira_gir"; sirali2.slot = 1.0
	game.j_G.stat.aceleBekle = 0.0
	game.customer_system.kapidan_gir(sirali2)
	check(not sirali2.get("acele", false), "a bad dice roll makes no rush at the door either")
	# ---- 6) varis: tezgaha ulasinca ses + yazi + acele replik + ilk-sefer ipucu (bir kez)
	fresh(6.0)
	game.j_G.stats.erase("aceleGordu")
	game.j_G.hint = ""
	var v := musteri([{"kind": "wrap"}], 1.0)
	v.state = "walkin"; v.x = v.tx + 40.0
	A.f_yap(v)
	game.j_FT.clear()
	step(80)
	check(v.state == "wait", "the rush customer reaches the counter")
	check(yazi_var("ACELE!"), "arrival shows the RUSH! text")
	check(str(game.j_G.hint).begins_with("Acele müşteri!") and float(game.j_G.stats.get("aceleGordu", 0.0)) == 1.0, "the first rush ever shows the how-it-works hint")
	game.j_G.hint = ""
	var v2 := musteri([{"kind": "wrap"}], 1.0)
	v2.state = "walkin"; v2.x = v2.tx + 40.0
	A.f_yap(v2)
	step(80)
	check(str(game.j_G.hint) == "", "the hint is shown only once")
	# ---- 7) odeme: hizli +%100, gec +%50, bahsis bonus dahil degerden, kayitlar
	fresh(6.0)
	game.j_G.stats.erase("acele")
	var havaB: float = float(J.method(game.j_TUN, "havaBahsis", [game.j_G]))
	var r1 := servis(0.9)
	var bonus1: float = floorf(r1.earn * 1.0 + 0.5)
	check(r1.earn > 0.0 and is_equal_approx(float(game.j_G.stat.aceleKazanc), bonus1), "fast serve pays +100%% (bonus $%s on $%s)" % [game.j_G.stat.aceleKazanc, r1.earn])
	var tip1: float = floorf((r1.earn + bonus1) * 0.22 * 0.9 * havaB + 0.5)
	check(is_equal_approx(r1.tip, tip1), "the tip is taken from the sale value INCLUDING the rush bonus (%s vs %s)" % [r1.tip, tip1])
	check(is_equal_approx(r1.fark, r1.earn + bonus1 + r1.tip + r1.prim), "booking = sale + rush bonus + tip + streak premium (%s)" % r1.fark)
	check(yazi_baslayan("ACELE x2 +$") != "", "fast serve pops 'RUSH x2 +$N'")
	check(float(game.j_G.stat.aceleOk) == 1.0 and float(game.j_G.stats.acele) == 1.0, "counters: 1 rush served today and lifetime")
	var r2 := servis(0.4)
	var bonus2: float = floorf(r2.earn * 0.5 + 0.5)
	check(is_equal_approx(float(game.j_G.stat.aceleKazanc), bonus1 + bonus2), "slow serve pays +50%% (bonus $%s)" % bonus2)
	check(yazi_baslayan("ACELE x1.5 +$") != "", "slow serve pops 'RUSH x1.5 +$N'")
	# seri ile birlikte: premium (zincir 3) satis + acele bonusu uzerinden
	var r3 := servis(0.9)
	var bonus3: float = floorf(r3.earn * 1.0 + 0.5)
	check(is_equal_approx(r3.prim, game.seri_system.f_prim(r3.earn + bonus3, 3)), "the streak premium works on the value with the rush bonus (chain 3: %s)" % r3.prim)
	check(float(game.j_G.stat.seri) == 3.0, "rush serves extend the streak like any clean serve")
	# kusurlu teslim: odul yok, seri kopar
	var kz0: float = float(game.j_G.stat.aceleKazanc); var ok0: float = float(game.j_G.stat.aceleOk)
	var r4 := servis(0.9, false)
	check(float(game.j_G.stat.aceleKazanc) == kz0 and float(game.j_G.stat.aceleOk) == ok0, "an incomplete serve earns no rush bonus and is not counted as served")
	check(float(game.j_G.stat.seri) == 0.0, "an incomplete serve breaks the streak")
	# ---- 8) kacirinca: yeni ceza yok; mevcut kural (kayip + seri kopar) + yazi + sayac
	fresh(6.0)
	for i in 3: servis(0.9)
	var kayip0: float = float(game.j_G.stat.lost)
	var kc := musteri([{"kind": "wrap"}], 0.002)
	A.f_yap(kc)
	kc.patience = 0.002
	game.j_FT.clear()
	step(40)
	check(float(game.j_G.stat.lost) == kayip0 + 1.0, "a missed rush counts as exactly one lost customer (no extra penalty)")
	check(float(game.j_G.stat.aceleKacan) == 1.0 and yazi_var("ACELE KAÇTI!"), "a missed rush is counted and announced")
	check(float(game.j_G.stat.seri) == 0.0, "a missed rush breaks the streak")
	# ---- 9) cizim: acele balonu rozeti + cubuk rengi / isareti
	check(game.acele_draw.f_cubukRenk(0.8) == game.acele_draw.ALTIN and game.acele_draw.f_cubukRenk(0.4) == game.acele_draw.TURUNCU and game.acele_draw.f_cubukRenk(0.2) == "#b33028", "patience bar: gold in the fast zone, orange later, red when almost gone")
	fresh(6.0)
	var d := musteri([{"kind": "wrap"}], 0.8)
	d.bubble = 1.0
	game.text_draw.izle = []
	game.order_draw.f_drawOrderBubble(d, 1.0)
	var normal := JSON.stringify(game.text_draw.izle)
	A.f_yap(d)
	game.text_draw.izle = []
	game.order_draw.f_drawOrderBubble(d, 1.0)
	var acele_ciz := JSON.stringify(game.text_draw.izle)
	check(acele_ciz.contains("\"s\":\"!\"") and not normal.contains("\"s\":\"!\""), "the rush bubble carries the '!' badge, a normal bubble does not")
	game.text_draw.izle = null
	# ---- 10) gun sonu etiketi: ACELE n/m (sol ust), acele yoksa yok; 6 dilde
	fresh(6.0)
	game.j_G.stat.aceleVar = 3.0; game.j_G.stat.aceleOk = 2.0
	game.j_G.stat.musteri = 12.0
	game.session_system.f_endDay()
	game.hikaye_system.f_durum().sira = []
	game.tarif_system.f_durum().yeni = []
	game.j_G.sceneT = 5.0
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	check(JSON.stringify(game.text_draw.izle).contains("ACELE 2/3"), "the day-end card shows 'RUSH 2/3' (served / came)")
	game.localization.f_setLang("de")
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	check(JSON.stringify(game.text_draw.izle).contains("EILIG 2/3"), "the day-end tag is translated (DE)")
	game.localization.f_setLang("tr")
	fresh(6.0)
	game.session_system.f_endDay()
	game.hikaye_system.f_durum().sira = []
	game.tarif_system.f_durum().yeni = []
	game.j_G.sceneT = 5.0
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	check(not JSON.stringify(game.text_draw.izle).contains("ACELE"), "no rush tag on a day without rush customers")
	game.text_draw.izle = null
	# ---- 11) basarimlar: acele_5 / acele_30 kalici sayac stats.acele'ya bagli
	fresh(6.0)
	var ids: Array = []
	for b in game.j_BASARIM: ids.append(str(b.id))
	check(ids.count("acele_5") == 1 and ids.count("acele_30") == 1, "both rush achievements exist exactly once")
	check(game.achievement_system.f_basarimById("acele_5").grup == "usta" and game.achievement_system.f_basarimById("acele_30").hedef == 30.0, "they live in the mastery group (targets 5 and 30)")
	game.j_G.bs = {}
	game.j_G.stats.acele = 4.0
	game.achievement_system.f_basarimTara(true)
	check(not game.achievement_system.f_basarimAcik("acele_5"), "4 rush serves: 'Just in Time' stays locked")
	game.j_G.stats.acele = 5.0
	game.achievement_system.f_basarimTara(true)
	check(game.achievement_system.f_basarimAcik("acele_5") and not game.achievement_system.f_basarimAcik("acele_30"), "5 rush serves unlock 'Just in Time' only")
	game.j_G.stats.acele = 30.0
	game.achievement_system.f_basarimTara(true)
	check(game.achievement_system.f_basarimAcik("acele_30"), "30 rush serves unlock 'Speed Demon'")
	check(game.achievement_system.f_bsSteamId(game.achievement_system.f_basarimById("acele_5")) == "ACH_ACELE_5", "the platform id follows the ACH_<ID> convention")
	# ---- 12) 6 dil: yeni metinler her dilde cevrilmis
	var anahtarlar: Array = ["ACELE", "ACELE!", "ACELE KAÇTI!", "Acele müşteri! Yarı süre dolmadan servis et: çift ödeme", "Yetiştirdim", "5 acele müşteriyi servis et.", "Sürat Ustası", "30 acele müşteriyi servis et."]
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for k in anahtarlar:
			var ceviri := str(game.localization.f_T(k))
			check(ceviri != k and ceviri != "", "%s: '%s' has a translation (got '%s')" % [dil, k, ceviri])
	game.localization.f_setLang("tr")
	print("ACELE ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
