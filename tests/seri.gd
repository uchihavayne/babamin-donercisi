# SERI (birlesik surum, 15. tur): ust uste kusursuz servis zinciri (systems/seri_system.gd) - gosterge, prim, kilometre taslari,
# bozulma, gun notu. Gercek teslim / sabir akisi uzerinden: zincir f_deliver -> f_payCustomer ile uzar, kusurlu teslim ya da
# sabri biten musteri ile kopar; prim satis degerinden hesaplanir, bahsise binmez, kuruslar kaybolmaz.
#   godot --headless --path . --script tests/seri.gd --quit-after 3000 -- --test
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

func fresh(up := {}) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = up.duplicate()
	game.j_G.day = 6.0
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 1000
	game.j_G.customers = []
	game.j_FT.clear()
	game.j_G.stats.itibarGordu = 1.0   # 17. tur: itibar ipucu da ilk odemede cikar; bu test yalniz SERI ipucunu olcer
	game.acele_system.zar_test = 1.0; game.elestirmen_system.zar_test = 1.0   # 18. tur: acele / elestirmen zari kapali (odul / prim hesabi yalniz seriyi olcsun)

func musteri(items: Array = [{"kind": "wrap"}]) -> Dictionary:
	# servis edilmis / giden musteriler gercek oyunda yurur gider ve yerini birakir (yer yoksa gelen musteri gelmez)
	game.j_G.customers = game.j_G.customers.filter(func(x): return not (str(x.state) in ["served", "leave"]))
	game.customer_system.f_spawnCustomer()
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = items; c.done = []; c.earn = 0; c.patience = 0.9; c.homeless = false
	for i in items: c.done.append(false)
	return c

func tam() -> Dictionary:
	return {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": false, "burnt": false}

func eksik() -> Dictionary:
	var w := tam(); w.yogurtN = 0
	return w

# bir musteriyi kusursuz (ya da eksik) servis et; {earn, tip, prim, earned_fark, seri} dondurur
func servis(kusursuz := true) -> Dictionary:
	var st: Dictionary = game.j_G.stat
	var c := musteri()
	game.j_G.hand = tam() if kusursuz else eksik()
	var e0: float = float(st.earned); var t0: float = float(st.tips); var p0: float = float(st.get("seriPrim", 0.0))
	game.f_deliver(c)
	var sonuc := {"earn": float(c.earn), "tip": float(st.tips) - t0, "prim": float(st.get("seriPrim", 0.0)) - p0,
		"earned_fark": float(st.earned) - e0, "seri": int(float(st.get("seri", 0.0))), "c": c}
	return sonuc

func yazi_var(metin: String) -> bool:
	for f in game.j_FT:
		if str(f.s) == metin: return true
	return false

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/seri-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var S: Variant = game.seri_system
	# ---- 1) saf fonksiyonlar: prim orani, yuvarlama, esikler
	check(S.f_oran(0) == 0.0 and S.f_oran(1) == 0.0 and S.f_oran(2) == 0.0, "no premium up to a chain of 2")
	check(absf(S.f_oran(3) - 0.01) < 1e-9 and absf(S.f_oran(7) - 0.05) < 1e-9, "premium grows 1%% per link past 2 (3 -> 1%%, 7 -> 5%%)")
	check(absf(S.f_oran(12) - S.TAVAN) < 1e-9 and absf(S.f_oran(500) - S.TAVAN) < 1e-9, "premium is capped (12+ -> %.0f%%)" % (S.TAVAN * 100.0))
	check(S.f_prim(20.0, 3) == 0.0 and S.f_prim(20.0, 5) == 1.0, "small orders round to nothing early ($20 at 3 -> $0, at 5 -> $1)")
	check(S.f_prim(1000.0, 7) == 50.0 and S.f_prim(1000.0, 99) == 100.0, "late-game orders earn real premium ($1000 at 7 -> $50, cap $100)")
	check(S.f_prim(0.0, 9) == 0.0 and S.f_prim(-5.0, 9) == 0.0, "no premium on zero or negative value")
	check(S.f_asama(5) == 1 and S.f_asama(10) == 2 and S.f_asama(20) == 3 and S.f_asama(35) == 4 and S.f_asama(6) == 0 and S.f_asama(0) == 0, "milestones 5/10/20/35")
	check(S.f_kademe(2) == 0 and S.f_kademe(5) == 1 and S.f_kademe(19) == 2 and S.f_kademe(20) == 3 and S.f_kademe(35) == 4 and S.f_kademe(900) == 4, "tier follows the thresholds passed")
	check(absf(S.f_ilerleme(0) - 0.0) < 1e-9 and absf(S.f_ilerleme(5) - 0.0) < 1e-9 and absf(S.f_ilerleme(7) - 0.4) < 1e-9 and S.f_ilerleme(35) == 1.0 and S.f_ilerleme(400) == 1.0, "progress toward the next threshold (5->10: 7 is 40%%; top tier is full)")
	# ---- 2) gercek teslim akisi: zincir uzar, prim bahsise binmez, kuruslar tutulur
	fresh()
	var st: Dictionary = game.j_G.stat
	check(float(st.get("seri", 0.0)) == 0.0 and float(st.musteri) == 0.0 and float(st.seriPrim) == 0.0 and float(st.seriEn) == 0.0, "a new day starts with an empty chain")
	var toplam_prim := 0.0
	var bahsis_ok := true
	var havaB: float = float(J.method(game.j_TUN, "havaBahsis", [game.j_G]))
	for i in range(1, 13):
		var r := servis(true)
		check(r.seri == i, "clean serve #%d makes the chain %d (got %d)" % [i, i, r.seri])
		var beklenen_prim: float = S.f_prim(r.earn, i)
		check(is_equal_approx(r.prim, beklenen_prim), "premium at chain %d is %s of $%s (got %s)" % [i, beklenen_prim, r.earn, r.prim])
		toplam_prim += r.prim
		# bahsis yalnizca satis degerinden (prim bahsise binmez): floor(earn*0.22*patience*hava + .5)
		var beklenen_bahsis: float = floorf(r.earn * 0.22 * clampf(float(r.c.patience), 0.0, 1.0) * havaB * (1.55 if r.c.get("mac", false) else 1.0) + 0.5)
		if not is_equal_approx(r.tip, beklenen_bahsis): bahsis_ok = false
		check(is_equal_approx(r.earned_fark, r.earn + r.tip + r.prim), "serve #%d books earn + tip + premium (%s vs %s)" % [i, r.earned_fark, r.earn + r.tip + r.prim])
	check(bahsis_ok, "the tip is computed from the sale value only (premium does not feed the tip)")
	check(float(st.seri) == 12.0 and float(st.musteri) == 12.0 and float(st.seriEn) == 12.0, "chain 12, 12 customers, best 12 (%s/%s/%s)" % [st.seri, st.musteri, st.seriEn])
	check(is_equal_approx(float(st.seriPrim), toplam_prim), "seriPrim totals the premiums paid (%s vs %s)" % [st.seriPrim, toplam_prim])
	check(float(game.j_G.stats.enSeri) >= 12.0, "lifetime best chain follows")
	# ---- 2b) ilk seri ipucu: plaka ilk gorundugunde (zincir 2) bir kez; ogretici gununde yok
	fresh()
	game.j_G.stats.erase("seriGordu"); game.j_G.hint = ""
	servis(true)
	check(str(game.j_G.hint) == "", "no streak hint after the first serve")
	servis(true)
	check(str(game.j_G.hint).begins_with("Üst üste kusursuz servis = SERİ") and float(game.j_G.stats.seriGordu) == 1.0, "the plate's first appearance (chain 2) explains the streak once")
	game.j_G.hint = ""
	servis(true)
	check(str(game.j_G.hint) == "", "the streak hint is not repeated")
	servis(false)   # zincir kopar, sonra yine 2'ye ulasinca ipucu tekrarlanmaz
	game.j_G.hint = ""
	servis(true); servis(true)
	check(float(game.j_G.stat.seri) == 2.0 and str(game.j_G.hint) == "", "reaching chain 2 again after a break does not repeat the hint")
	fresh()
	game.j_G.day = 1.0
	game.j_G.stats.erase("seriGordu"); game.j_G.hint = ""
	servis(true); servis(true)
	check(str(game.j_G.hint) == "" and not game.j_G.stats.has("seriGordu"), "no streak hint on the tutorial day")
	# ---- 3) kilometre taslari: 5 / 10 yazisi + yildiz patlamasi
	fresh()
	var ps0: int = game.j_PS.size()
	for i in 4: servis(true)
	check(not yazi_var("ISINIYOR!"), "no milestone text before chain 5")
	servis(true)
	check(yazi_var("ISINIYOR!"), "chain 5 shows the HEATING UP text")
	check(game.j_PS.size() > ps0, "chain 5 throws a particle burst")
	for i in 4: servis(true)
	check(not yazi_var("ALEV ALDI!"), "no ON FIRE text at chain 9")
	servis(true)
	check(yazi_var("ALEV ALDI!"), "chain 10 shows the ON FIRE text")
	# ---- 4) kusurlu teslim zinciri koparir; kopan zincir en iyiye yazilir; prim verilmez; bozulma gostergesi
	var once := int(float(game.j_G.stat.seri))
	var enS: float = float(game.j_G.stats.enSeri)
	var kayip0: float = float(game.j_G.stat.lost)
	var r2 := servis(false)
	check(r2.seri == 0, "an incomplete serve breaks the chain (%d -> %d)" % [once, r2.seri])
	check(r2.prim == 0.0 and is_equal_approx(r2.earned_fark, r2.earn + r2.tip), "a broken serve pays no premium")
	check(float(game.j_G.stats.enSeri) == enS, "the lifetime best is not lowered by a break")
	check(float(game.j_G.stat.seriEn) >= 10.0, "the day's best chain stays recorded")
	check(game.seri_system.f_kirik().get("n", 0) == once, "the break display remembers the lost chain (%s)" % str(game.seri_system.f_kirik()))
	check(float(game.j_G.stat.lost) == kayip0, "a mad (not lost) customer is not counted as lost")
	# bozulma gostergesi suresi dolunca kaybolur
	game.j_G.t = float(game.j_G.t) + S.KIRIK_SURE + 0.1
	check(game.seri_system.f_kirik().is_empty(), "the break display expires")
	servis(true)
	check(float(game.j_G.stats.enSeri) == enS and float(game.j_G.stat.seriEn) >= 10.0, "a fresh short chain after a break lowers neither best (lifetime %s vs %s, today %s)" % [game.j_G.stats.enSeri, enS, game.j_G.stat.seriEn])
	# ---- 5) sabri biten musteri zinciri koparir ve kacan sayisini artirir
	fresh()
	for i in 4: servis(true)
	var kayip1: float = float(game.j_G.stat.lost)
	var c := musteri()
	c.patience = 0.001
	step(40)
	check(float(game.j_G.stat.lost) == kayip1 + 1.0, "the impatient customer is counted as lost")
	check(float(game.j_G.stat.seri) == 0.0, "an angry leave breaks the chain")
	check(game.seri_system.f_kirik().get("n", 0) == 4, "the break display shows the lost chain of 4 (%s)" % str(game.seri_system.f_kirik()))
	# kisa zincir (2) kopunca bildirim yok
	fresh()
	for i in 2: servis(true)
	servis(false)
	check(game.seri_system.f_kirik().is_empty(), "no break display for a chain shorter than %d" % S.BOZ_GOSTER)
	# ---- 6) evsiz musteri zinciri etkilemez (ucretsiz ikram)
	fresh()
	for i in 3: servis(true)
	var h := musteri()
	h.homeless = true
	game.j_G.hand = tam()
	var m0: float = float(game.j_G.stat.musteri)
	game.f_deliver(h)
	check(float(game.j_G.stat.seri) == 3.0 and float(game.j_G.stat.musteri) == m0, "a homeless guest neither extends nor breaks the chain")
	# ---- 7) gun notu
	check(S.f_gunNotu({}) == "", "no customers: no grade")
	check(S.f_gunNotu({"musteri": 12.0, "lost": 0.0, "fine": 0.0}) == "S", "S: flawless day, 12 customers")
	check(S.f_gunNotu({"musteri": 9.0, "lost": 0.0, "fine": 0.0}) == "A", "A: flawless but only 9 customers (S needs %d)" % S.S_MIN)
	check(S.f_gunNotu({"musteri": 30.0, "lost": 0.0, "fine": 120.0}) == "A", "A: no lost customers but a fine (S is clean)")
	check(S.f_gunNotu({"musteri": 10.0, "lost": 1.0, "fine": 0.0}) == "A", "A: 1 of 11 lost (9%)")
	check(S.f_gunNotu({"musteri": 9.0, "lost": 1.0, "fine": 0.0}) == "A", "A: exactly 10% lost")
	check(S.f_gunNotu({"musteri": 8.0, "lost": 2.0, "fine": 0.0}) == "B", "B: 20% lost")
	check(S.f_gunNotu({"musteri": 6.0, "lost": 2.0, "fine": 0.0}) == "B", "B: exactly 25% lost")
	check(S.f_gunNotu({"musteri": 5.0, "lost": 5.0, "fine": 0.0}) == "C", "C: half lost")
	check(S.f_gunNotu({"musteri": 0.0, "lost": 3.0, "fine": 0.0}) == "C", "C: everyone lost")
	fresh()
	for i in 10: servis(true)
	check(S.f_gunNotu() == "S", "a real flawless 10-customer day grades S")
	servis(false)  # kusurlu teslim musteriyi 'kayip' saymaz ama zinciri koparir; not hala S (kayip yok)
	check(S.f_gunNotu() == "S", "an imperfect serve alone does not cost the S grade")
	# ---- 8) 6 dil: yeni metinlerin hepsi her dilde cevrilmis
	var anahtarlar: Array = ["SERİ", "SERİ BOZULDU"] + Array(S.ASAMA_AD)
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for k in anahtarlar:
			var ceviri := str(game.localization.f_T(k))
			check(ceviri != k and ceviri != "", "%s: '%s' has a translation (got '%s')" % [dil, k, ceviri])
	game.localization.f_setLang("tr")
	# ---- 9) HUD: zincir >= 2 iken plaka cizilir, oyun disi sahnede cizilmez, cizim hatasiz
	fresh()
	for i in 7: servis(true)
	game.j_G.scene = "play"
	game.text_draw.izle = []
	game.seri_draw.f_ciz(game.j_G.t, 452.0)
	var cizilen := JSON.stringify(game.text_draw.izle)
	check(cizilen.contains("x7"), "the HUD plate shows the chain count (x7)")
	check(cizilen.contains("+5%"), "the HUD plate shows the 5%% premium at chain 7")
	game.text_draw.izle = []
	game.j_G.scene = "shop"
	game.seri_draw.f_ciz(game.j_G.t, 452.0)
	check(JSON.stringify(game.text_draw.izle).find("x7") < 0, "the plate is hidden outside the play scene")
	game.j_G.scene = "play"
	game.j_G.stat.seri = 1.0
	game.text_draw.izle = []
	game.seri_draw.f_ciz(game.j_G.t, 452.0)
	check(game.text_draw.izle.is_empty(), "no plate for a chain of 1")
	# ---- 10) gun sonu karti: en uzun seri yazisi + gun notu damgasi (S: 10 kusursuz musteri, kayip yok)
	fresh()
	for i in 10: servis(true)
	game.j_G.stat.seri = 10.0
	game.session_system.f_endDay()
	game.hikaye_system.f_durum().sira = []
	game.tarif_system.f_durum().yeni = []
	game.j_G.sceneT = 5.0
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	var kart := JSON.stringify(game.text_draw.izle)
	check(kart.contains("en uzun seri 10"), "the day-end card shows the day's best chain")
	check(kart.contains("\"s\":\"S\""), "the day-end card stamps an S for a flawless day")
	check(game.j_G.stat.has("notDamga"), "the stamp lands once (flag set)")
	game.localization.f_setLang("de")
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	check(JSON.stringify(game.text_draw.izle).contains("beste Serie 10"), "the best-chain text is translated (DE)")
	game.localization.f_setLang("tr")
	# kisa gun (zincir 2): yazi yok; hic musteri yok: damga yok
	fresh()
	for i in 2: servis(true)
	game.session_system.f_endDay()
	game.hikaye_system.f_durum().sira = []
	game.tarif_system.f_durum().yeni = []
	game.j_G.sceneT = 5.0
	game.text_draw.izle = []
	game.day_end_draw.f_drawDayEnd(game.j_G.t)
	check(not JSON.stringify(game.text_draw.izle).contains("en uzun seri"), "no best-chain text under a chain of 3")
	game.text_draw.izle = null
	print("SERI ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
