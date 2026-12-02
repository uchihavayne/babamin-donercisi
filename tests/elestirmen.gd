# ELESTIRMEN MUSTERI (birlesik surum, 16. tur): kusursuzluk sinayan ikinci ozel musteri (systems/customers/elestirmen_system.gd).
# Gercek uretim / varis / odeme / kacis akisi uzerinden: kosullar, acele ile ayni anda olmama, kisaltma, iyi yorum (+%150 odul, kalan gun
# bahsis +%25), kotu yorum (hata ya da kacis: kalan gun bahsis -%25), yorumun yalniz SONRAKI musterileri etkilemesi, gun sonunda
# sifirlanma, cizim, basarim, 6 dilde ceviri.
#   godot --headless --path . --script tests/elestirmen.gd --quit-after 3000 -- --test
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
	game.j_FT.clear()
	game.j_G.hint = ""
	game.acele_system.zar_test = 1.0
	game.elestirmen_system.zar_test = 1.0

# elle kurulan musteri: spawn'in acele / elestirmen aralik sayaclarina dokunmadan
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
	c.erase("acele"); c.erase("elestirmen")
	for i in items: c.done.append(false)
	return c

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func eksik() -> Dictionary:
	var w := tam(); w.yogurtN = 0
	return w

func yazi_var(metin: String) -> bool:
	for f in game.j_FT:
		if str(f.s) == metin: return true
	return false

func yazi_baslayan(onek: String) -> String:
	for f in game.j_FT:
		if str(f.s).begins_with(onek): return str(f.s)
	return ""

# elestirmen (kusursuz ya da kusurlu) ya da siradan musteri servis eder
func servis(elestirmen: bool, kusursuz := true, pat := 0.9) -> Dictionary:
	var st: Dictionary = game.j_G.stat
	var c := musteri([{"kind": "wrap"}], pat)
	if elestirmen: game.elestirmen_system.f_yap(c)
	c.patience = pat
	game.j_G.hand = tam() if kusursuz else eksik()
	var e0: float = float(st.earned); var t0: float = float(st.tips); var p0: float = float(st.get("seriPrim", 0.0))
	game.j_FT.clear()
	game.f_deliver(c)
	return {"earn": float(c.earn), "tip": float(st.tips) - t0, "prim": float(st.get("seriPrim", 0.0)) - p0, "fark": float(st.earned) - e0, "c": c}

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/elestirmen-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var E: Variant = game.elestirmen_system
	# ---- 0) tasarim sabitleri kilitli
	check(E.ILK_GUN == 8 and E.ORAN == 0.07 and E.ARA == 6 and E.ILK_BEKLE == 4 and E.GUN_MAX == 1 and E.SON_SN == 30.0 and E.URUN_MAX == 3 and E.ODUL == 1.5 and E.YORUM == 0.25, "the critic design constants are the agreed ones")
	# ---- 1) odul + bahsis carpani (saf)
	check(E.f_odul({"elestirmen": true}, 100.0) == 150.0 and E.f_odul({"elestirmen": true}, 5.0) == 8.0, "a flawless critic serve pays +150%% ($100 -> +$150, $5 -> +$8)")
	check(E.f_odul({"elestirmen": true, "mad": true}, 100.0) == 0.0 and E.f_odul({}, 100.0) == 0.0 and E.f_odul({"elestirmen": true}, 0.0) == 0.0, "no bonus for a flawed serve, a normal customer or zero value")
	fresh()
	game.j_G.stat.yorum = 0.25
	check(E.f_bahsis(20.0) == 25.0 and E.f_bahsis(3.0) == 4.0 and E.f_bahsis(0.0) == 0.0, "good review: remaining tips +25%% (20 -> 25, 3 -> 4)")
	game.j_G.stat.yorum = -0.25
	check(E.f_bahsis(20.0) == 15.0 and E.f_bahsis(3.0) == 2.0, "bad review: remaining tips -25%% (20 -> 15, 3 -> 2)")
	game.j_G.stat.yorum = 0.0
	check(E.f_bahsis(20.0) == 20.0, "no review: tips unchanged")
	# ---- 2) kosullar
	fresh(10.0)
	var c := musteri()
	check(E.f_uygun(c), "a plain customer on day 10 is eligible")
	game.j_G.day = 7.0
	check(not E.f_uygun(c), "no critic before day %d" % E.ILK_GUN)
	game.j_G.day = 8.0
	check(E.f_uygun(c), "critics start on day %d" % E.ILK_GUN)
	game.j_G.day = 10.0
	c.homeless = true
	check(not E.f_uygun(c), "a homeless guest is never a critic")
	c.homeless = false; c.state = "sira"
	check(not E.f_uygun(c), "a queued customer is never a critic")
	c.state = "wait"; c.acele = true
	check(not E.f_uygun(c), "a rush customer is never also a critic")
	c.erase("acele")
	check(E.f_uygun(musteri([{"kind": "plate"}])), "an iskender order can be judged (a critic tries the signature dish)")
	check(not E.f_uygun(musteri([{"kind": "wrap", "tarif": "acili"}])), "a named-recipe order is never judged")
	game.j_G.city = 8.0
	check(not E.f_uygun(c), "no critic in the decree city")
	game.j_G.city = -1.0
	game.j_G.kesinti = {"t": 0.0}
	check(not E.f_uygun(c), "no critic during a power cut")
	game.j_G.kesinti = null
	game.j_G.lider = {"state": "bekliyor"}
	check(not E.f_uygun(c), "no critic while a leader waits")
	game.j_G.lider = null
	game.j_G.timeLeft = E.SON_SN - 1.0
	check(not E.f_uygun(c), "no new critic in the last %d seconds" % int(E.SON_SN))
	game.j_G.timeLeft = 120.0
	game.j_G.stat.elestirmenVar = float(E.GUN_MAX)
	check(not E.f_uygun(c), "daily cap of %d critic" % E.GUN_MAX)
	game.j_G.stat.elestirmenVar = 0.0
	# ayni anda tek ozel musteri
	var aktif_acele := musteri(); game.acele_system.f_yap(aktif_acele)
	check(not E.f_uygun(c), "no critic while a rush customer is alive")
	check(game.acele_system.f_aktif(), "(sanity) the rush customer is alive")
	aktif_acele.state = "served"
	check(E.f_uygun(c), "eligible again once the rush customer is done")
	var aktif_el := musteri(); E.f_yap(aktif_el)
	check(not game.acele_system.f_uygun(c), "no rush customer while a critic is alive")
	check(not E.f_uygun(c), "only one critic at a time")
	aktif_el.state = "leave"
	# ---- 3) f_yap: kisaltma (3 urun) + sayaclar
	fresh(10.0)
	var dort := musteri([{"kind": "wrap"}, {"kind": "drink", "type": "cola"}, {"kind": "fbox"}, {"kind": "sweet"}])
	dort.patMax = 40.0 * (1.0 + 3.0 * 0.45)
	E.f_yap(dort)
	check(dort.elestirmen and dort.items.size() == E.URUN_MAX and dort.done.size() == E.URUN_MAX, "a 4-item order is cut to %d items" % E.URUN_MAX)
	check(absf(float(dort.patMax) - 40.0 * (1.0 + 2.0 * 0.45)) < 1e-6, "patience is rescaled to the shortened order, otherwise normal (%s)" % dort.patMax)
	var uc := musteri([{"kind": "wrap"}, {"kind": "drink", "type": "cola"}])
	uc.patMax = 40.0 * 1.45
	E.f_yap(uc)
	check(uc.items.size() == 2 and absf(float(uc.patMax) - 40.0 * 1.45) < 1e-6, "a short order and its patience stay as they are")
	check(float(game.j_G.stat.elestirmenVar) == 2.0 and float(game.j_G.stat.elestirmenBekle) == float(E.ARA), "counters: critics today, cooldown reset to %d" % E.ARA)
	# ---- 4) f_dene: ilk aralik, zar, aralik; sira / evsiz sayilmaz
	fresh(10.0)
	var gc: Array = []
	for i in E.ILK_BEKLE: gc.append(musteri())
	for i in E.ILK_BEKLE - 1: check(not E.f_dene(gc[i], false, 0.0), "customer %d of the day is never a critic (initial gap %d)" % [i + 1, E.ILK_BEKLE])
	check(E.f_dene(gc[E.ILK_BEKLE - 1], false, 0.0) and gc[E.ILK_BEKLE - 1].get("elestirmen", false), "customer %d can be a critic when the dice allow" % E.ILK_BEKLE)
	gc[E.ILK_BEKLE - 1].state = "served"
	for i in E.ARA - 1: check(not E.f_dene(musteri(), false, 0.0), "gap customer %d after a critic is not one" % (i + 1))
	var yeni := musteri()
	game.j_G.stat.elestirmenVar = 0.0
	check(E.f_dene(yeni, false, 0.0), "after %d customers another critic can come (once the daily cap allows)" % E.ARA)
	check(not E.f_dene(musteri(), false, 1.0), "a bad dice roll never makes a critic")
	var bek: float = float(game.j_G.stat.elestirmenBekle)
	check(not E.f_dene(musteri(), true, 0.0) and float(game.j_G.stat.elestirmenBekle) == bek, "a queued customer neither converts nor eats the gap")
	var ev := musteri(); ev.homeless = true
	check(not E.f_dene(ev, false, 0.0) and float(game.j_G.stat.elestirmenBekle) == bek, "a homeless guest neither converts nor eats the gap")
	# ---- 5) gercek uretim akisi (sabit zar) + siradan giris
	fresh(10.0)
	game.j_G.stat.elestirmenBekle = 0.0
	E.zar_test = 0.0
	game.customer_system.f_spawnCustomer()
	var ilk: Dictionary = game.j_G.customers.back()
	check(ilk.get("elestirmen", false) and ilk.state == "walkin" and not ilk.get("acele", false), "spawn with a sure dice makes a critic walking in")
	game.j_G.stat.elestirmenBekle = 0.0
	game.customer_system.f_spawnCustomer()
	check(not game.j_G.customers.back().get("elestirmen", false), "a second critic cannot spawn while the first is alive")
	E.zar_test = 1.0
	fresh(10.0)
	game.j_G.stat.elestirmenBekle = 0.0
	var sirali := musteri()
	sirali.state = "sira_gir"; sirali.slot = 0.0
	E.zar_test = 0.0
	game.customer_system.kapidan_gir(sirali)
	check(sirali.get("elestirmen", false) and sirali.state == "walkin", "a customer entering from the queue can be a critic")
	E.zar_test = 1.0
	# ---- 6) varis: yazi + ilk-sefer ipucu (bir kez)
	fresh(10.0)
	game.j_G.stats.erase("elestirmenGordu")
	var v := musteri([{"kind": "wrap"}], 1.0)
	v.state = "walkin"; v.x = v.tx + 40.0
	E.f_yap(v)
	game.j_FT.clear()
	var n := 0
	while v.state != "wait" and n < 600:
		step(1); n += 1
	check(v.state == "wait" and yazi_var("ELEŞTİRMEN!"), "arrival shows the CRITIC! text")
	check(str(game.j_G.hint).begins_with("Eleştirmen!") and float(game.j_G.stats.get("elestirmenGordu", 0.0)) == 1.0, "the first critic ever shows the how-it-works hint")
	game.j_G.hint = ""
	var v2 := musteri([{"kind": "wrap"}], 1.0)
	v2.state = "walkin"; v2.x = v2.tx + 40.0
	E.f_yap(v2)
	n = 0
	while v2.state != "wait" and n < 600:
		step(1); n += 1
	check(str(game.j_G.hint) == "", "the hint is shown only once")
	# ---- 7) iyi yorum: +%150 odul, SONRAKI musterilerin bahsisi +%25
	fresh(10.0)
	var havaB: float = float(J.method(game.j_TUN, "havaBahsis", [game.j_G]))
	var r1 := servis(true, true, 0.9)
	var bonus1: float = floorf(r1.earn * 1.5 + 0.5)
	var tip_kendi: float = floorf((r1.earn + bonus1) * 0.22 * 0.9 * havaB + 0.5)
	check(is_equal_approx(r1.tip, tip_kendi), "the critic's own tip ignores his review (it starts afterwards): %s vs %s" % [r1.tip, tip_kendi])
	check(is_equal_approx(r1.fark, r1.earn + bonus1 + r1.tip + r1.prim), "booking = sale + critic bonus + tip + streak premium (%s)" % r1.fark)
	check(float(game.j_G.stat.yorum) == 0.25 and float(game.j_G.stats.elestirmenIyi) == 1.0, "good review recorded: today +25%%, lifetime good 1")
	check(yazi_baslayan("İYİ YORUM! +$") != "", "the good review pops 'GOOD REVIEW! +$N'")
	var r2 := servis(false, true, 0.9)
	var tip_normal: float = floorf(r2.earn * 0.22 * 0.9 * havaB + 0.5)
	check(is_equal_approx(r2.tip, floorf(tip_normal * 1.25 + 0.5)), "the next customer's tip is +25%% (%s vs %s x1.25)" % [r2.tip, tip_normal])
	check(float(game.j_G.stat.seri) == 2.0, "a flawless critic extends the streak like any clean serve")
	# ---- 8) kotu yorum (hata): odul yok, SONRAKI bahsis -%25
	fresh(10.0)
	var r3 := servis(true, false, 0.9)
	check(float(game.j_G.stat.yorum) == -0.25 and float(game.j_G.stats.elestirmenKotu) == 1.0 and yazi_var("KÖTÜ YORUM!"), "a flawed serve is a bad review: today -25%%, announced")
	check(is_equal_approx(r3.fark, r3.earn + r3.tip), "no critic bonus on a flawed serve")
	var r4 := servis(false, true, 0.9)
	var tip_n2: float = floorf(r4.earn * 0.22 * 0.9 * havaB + 0.5)
	check(is_equal_approx(r4.tip, floorf(tip_n2 * 0.75 + 0.5)), "the next customer's tip is -25%% (%s vs %s x0.75)" % [r4.tip, tip_n2])
	# ---- 9) kacis: kotu yorum + mevcut kayip kurali
	fresh(10.0)
	for i in 2: servis(false, true, 0.9)
	var kayip0: float = float(game.j_G.stat.lost)
	var kc := musteri([{"kind": "wrap"}], 0.002)
	E.f_yap(kc)
	kc.patience = 0.002
	game.j_FT.clear()
	step(40)
	check(float(game.j_G.stat.lost) == kayip0 + 1.0 and float(game.j_G.stat.seri) == 0.0, "a critic who runs out of patience is one lost customer and breaks the streak (existing rule)")
	check(float(game.j_G.stat.yorum) == -0.25 and yazi_var("KÖTÜ YORUM!") and float(game.j_G.stats.elestirmenKotu) == 1.0, "and writes a bad review")
	# ---- 10) yorum gunluk: yeni gun sifirlar
	game.j_G.day = 11.0
	game.f_startDay()
	check(float(game.j_G.stat.get("yorum", 0.0)) == 0.0, "the review effect ends with the day")
	# ---- 11) cizim: balon (yildiz rozeti, '!' yok) + HUD plakasi
	fresh(10.0)
	var d := musteri([{"kind": "wrap"}], 0.8)
	d.bubble = 1.0
	E.f_yap(d)
	var cizim0: int = game.elestirmen_draw.balon_say
	game.text_draw.izle = []
	game.order_draw.f_drawOrderBubble(d, 1.0)
	check(game.elestirmen_draw.balon_say == cizim0 + 1, "the critic bubble is decorated (star badge)")
	check(not JSON.stringify(game.text_draw.izle).contains("\"s\":\"!\""), "...with the star badge, not the rush '!' badge")
	var duz := musteri([{"kind": "wrap"}], 0.8)
	duz.bubble = 1.0
	game.order_draw.f_drawOrderBubble(duz, 1.0)
	check(game.elestirmen_draw.balon_say == cizim0 + 1, "a normal bubble is not decorated")
	game.j_G.scene = "play"
	game.j_G.stat.yorum = 0.25
	game.text_draw.izle = []
	game.elestirmen_draw.f_hud(1.0, 476.0)
	check(JSON.stringify(game.text_draw.izle).contains("YORUM +25%"), "the HUD shows 'REVIEW +25%' after a good review")
	game.j_G.stat.yorum = -0.25
	game.text_draw.izle = []
	game.elestirmen_draw.f_hud(1.0, 476.0)
	check(JSON.stringify(game.text_draw.izle).contains("YORUM -25%"), "the HUD shows 'REVIEW -25%' after a bad review")
	game.j_G.stat.yorum = 0.0
	game.text_draw.izle = []
	game.elestirmen_draw.f_hud(1.0, 476.0)
	check(game.text_draw.izle.is_empty(), "no review plate without a review")
	game.j_G.stat.yorum = 0.25
	game.j_G.scene = "shop"
	game.text_draw.izle = []
	game.elestirmen_draw.f_hud(1.0, 476.0)
	check(game.text_draw.izle.is_empty(), "the review plate is hidden outside the play scene")
	game.text_draw.izle = null
	# ---- 12) basarim
	fresh(10.0)
	game.j_G.bs = {}
	game.j_G.stats.elestirmenIyi = 4.0
	game.achievement_system.f_basarimTara(true)
	check(not game.achievement_system.f_basarimAcik("elestirmen_5"), "4 good reviews: 'Five Stars' stays locked")
	game.j_G.stats.elestirmenIyi = 5.0
	game.achievement_system.f_basarimTara(true)
	check(game.achievement_system.f_basarimAcik("elestirmen_5"), "5 good reviews unlock 'Five Stars'")
	# ---- 13) 6 dil
	var anahtarlar: Array = ["ELEŞTİRMEN!", "İYİ YORUM!", "KÖTÜ YORUM!", "YORUM", "Eleştirmen! Kusursuz servis: iyi yorum, bahşiş +%25", "Yıldızlı Yorum", "Eleştirmenlerden 5 iyi yorum al."]
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for k in anahtarlar:
			var ceviri := str(game.localization.f_T(k))
			check(ceviri != k and ceviri != "", "%s: '%s' has a translation (got '%s')" % [dil, k, ceviri])
	game.localization.f_setLang("tr")
	print("ELESTIRMEN ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
