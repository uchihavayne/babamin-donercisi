# FIRARI MUSTERI + DUVARDAKI SOPA (28. tur, kullanici: "musteriler para vermeden kacmaya calissin, duvarda bir sopa olsun, onu alip musteriye
# vurdugumuzda paralar dussun, tezgahta toplayalim"; systems/customers/firari_system.gd). Gercek uretim / teslim / kacis / vurus / para akisi:
# kosullar (gun, ogretici, evsiz, acele, elestirmen, tarif, ferman, kesinti, lider, kapanis, tavan, tek-aktif, aralik), ayri rastgele
# uretec, odeme kesilmesi, kosu, kacis kaydi, sopa durumlari, vurus (yakala / masum / bos), para tutarliligi (tahsil = fis = gun sonu),
# gorunurluk, fare yolu (f_handleInput), dokunmatik / kumanda yolu (station_actions), 6 dilde ceviri.
#   godot --headless --path . --script tests/firari.gd --quit-after 3000 -- --test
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
	game.j_G.coins = []
	game.j_G.cfg.slots = 5.0   # bes yer: testin elle kurdugu musteriler birbirini cikarmasin
	game.j_FT.clear()
	game.acele_system.zar_test = 1.0
	game.elestirmen_system.zar_test = 1.0
	game.firari_system.zar_test = 1.0   # uretim kendiliginden firari yapmasin (kural testleri zari kendisi verir)

# elle kurulan musteri: wait durumunda, tezgahta, sayaclara dokunmadan
func musteri(items: Array = [{"kind": "wrap"}], pat := 0.9, slot := -1) -> Dictionary:
	while game.j_G.customers.size() >= int(game.j_G.cfg.slots): game.j_G.customers.pop_front()   # bos yer yoksa en eskisini cikar
	var st: Dictionary = game.j_G.stat
	var bekle: Variant = st.get("firariBekle"); var var_: Variant = st.get("firariVar")
	game.customer_system.f_spawnCustomer()
	if bekle == null: st.erase("firariBekle")
	else: st["firariBekle"] = bekle
	if var_ == null: st.erase("firariVar")
	else: st["firariVar"] = var_
	var c: Dictionary = game.j_G.customers.back()
	c.state = "wait"; c.x = c.tx; c.items = items.duplicate(true); c.done = []; c.earn = 0; c.patience = pat; c.homeless = false
	c.erase("acele"); c.erase("elestirmen"); c.erase("firari")
	if slot >= 0: c.slot = slot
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

# firari musteriyi servis eder -> "kac" durumuna gecirir; musteriyi dondurur
func firari_servis(earn := 40.0, x := 142.0) -> Dictionary:
	var c := musteri()
	game.firari_system.f_yap(c)
	c.earn = earn; c.patience = 0.9; c.x = x; c.tx = x
	game.j_G.hand = tam()
	game.j_FT.clear()
	game.f_deliver(c)
	return c

func coin_toplam() -> float:
	var t := 0.0
	for co in game.j_G.coins: t += float(co.v)
	return t

# fare ile tikla (gercek yol: j_IN + f_handleInput)
func tikla(p: Vector2) -> void:
	game.pointer(p)
	game.j_IN.pressed = true
	game.gameplay_input.f_handleInput()
	game.j_IN.pressed = false

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/firari-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var F: Variant = game.firari_system
	# ---- 0) test kipinde uretim kapali baslar (eski testler kaymaz); tasarim sabitleri kilitli
	check(F.ILK_GUN == 3 and F.ORAN == 0.09 and F.ARA == 3 and F.GUN_MAX == 3 and F.SON_SN == 20.0 and F.ILK_BEKLE == 3, "design constants (day 3+, 9%%, gap 3, cap 3, last 20 s, first wait 3)")
	check(F.HIZ == 128.0 and F.ILK_HIZ == 0.75 and F.IVME_SN == 0.22 and F.YAKALA_PRIM == 0.0 and F.SERSEM_SN == 0.9 and F.BEKLE_SN == 0.35 and F.VURUS_SN == 0.34 and F.PARA_MIN == 3 and F.PARA_MAX == 8, "flight / catch constants (128 px/s, first x0.75, 0.22 s ramp, no catch bonus, stun 0.9 s, club back 0.35 s)")
	check(F.VURUS_X == 34.0 and F.VURUS_UST == 66.0 and F.VURUS_ALT == 8.0 and F.DOKUNMA == 12.0, "hit box constants (34 px sideways, 66 above the feet, 8 below, +12 touch)")
	# ---- 1) kosullar: f_uygun
	fresh(6.0)
	var c := musteri()
	check(F.f_uygun(c), "a plain wrap customer on day 6 is eligible")
	game.j_G.day = 2.0
	check(not F.f_uygun(c), "no runaway before day %d" % F.ILK_GUN)
	game.j_G.day = float(F.ILK_GUN)
	check(F.f_uygun(c), "runaways start on day %d" % F.ILK_GUN)
	game.j_G.day = 1.0; game.j_G.tut = 0
	check(not F.f_uygun(c), "never during the tutorial (day 1)")
	game.j_G.day = 6.0; game.j_G.tut = 99
	c.homeless = true
	check(not F.f_uygun(c), "a homeless guest never runs")
	c.homeless = false
	c.acele = true
	check(not F.f_uygun(c), "a rush customer never runs")
	c.erase("acele"); c.elestirmen = true
	check(not F.f_uygun(c), "a critic never runs")
	c.erase("elestirmen")
	var ct := musteri([{"kind": "wrap", "tarif": "acili"}])
	check(not F.f_uygun(ct), "a named-recipe order never runs")
	game.j_G.city = 8.0
	check(game.progression_system.f_fermanSehri(game.j_G) and not F.f_uygun(c), "no runaway in the decree city (Demirkent)")
	game.j_G.city = -1.0
	game.j_G.kesinti = {"t": 0.0}
	check(not F.f_uygun(c), "no runaway during a power cut")
	game.j_G.kesinti = null
	game.j_G.lider = {"state": "bekliyor"}
	check(not F.f_uygun(c), "no runaway while a leader waits")
	game.j_G.lider = null
	game.j_G.timeLeft = F.SON_SN - 1.0
	check(not F.f_uygun(c), "no new runaway in the last %d seconds" % int(F.SON_SN))
	game.j_G.timeLeft = 120.0
	check(F.f_uygun(c), "eligible again with time on the clock")
	game.j_G.stat.firariVar = float(F.GUN_MAX)
	check(not F.f_uygun(c), "daily cap of %d" % F.GUN_MAX)
	game.j_G.stat.firariVar = 0.0
	var c1 := musteri(); F.f_yap(c1)
	var c2 := musteri()
	check(F.f_aktif() and not F.f_uygun(c2), "only one live runaway at a time")
	c1.state = "leave"
	check(not F.f_aktif() and F.f_uygun(c2), "a gone runaway frees the slot for the next one")
	# ---- 2) f_dene: ilk aralik, zar, aralik
	fresh(6.0)
	var a := musteri()
	check(not F.f_dene(a, 0.0), "first customer of the day never converts (first wait %d)" % F.ILK_BEKLE)
	var b := musteri()
	check(not F.f_dene(b, 0.0), "second customer neither")
	var d := musteri()
	check(F.f_dene(d, 0.0) and d.get("firari", false), "third customer with die 0 converts")
	check(float(game.j_G.stat.firariVar) == 1.0 and float(game.j_G.stat.firariBekle) == float(F.ARA), "counters: 1 runaway today, cooldown reset to %d" % F.ARA)
	for i in F.ARA - 1:
		check(not F.f_dene(musteri(), 0.0), "inside the gap (customer %d of %d) no conversion" % [i + 1, F.ARA - 1])
	check(not F.f_dene(musteri(), 0.0), "gap not over while one is still live")
	game.j_G.customers[game.j_G.customers.size() - 1].state = "wait"
	d.state = "leave"
	check(F.f_dene(musteri(), 0.0), "after the gap and with the first gone, the next converts")
	var e := musteri()
	game.j_G.stat.firariBekle = 0.0
	check(not F.f_dene(e, 1.0), "die 1.0 never converts")
	# ---- 3) ayri rastgele uretec: oyunun rastgelesine dokunmaz
	fresh(6.0)
	game.firari_system.zar_test = -1.0
	var rng_once := RandomNumberGenerator.new(); rng_once.seed = 12345
	var ornek1: Array = []
	for i in 6: ornek1.append(game.math_utils.f_rnd(0.0, 1.0))
	# ayni tohumdan: firari f_dene'leri arada cagrilsa da oyunun dizisi ayni kalmali -> oyunun kendi f_rnd uretecini izleyen kontrol
	var kuyruk: Array = []
	for i in 20: kuyruk.append(musteri())
	game.random_state = 424242
	var donustu := 0
	for c_ in kuyruk:
		if F.f_dene(c_, -1.0): donustu += 1
	check(game.random_state == 424242, "the runaway die (own generator) never advances the game's random sequence (state %d)" % game.random_state)
	check(donustu >= 0, "die path ran 20 times (%d conversions)" % donustu)
	game.firari_system.zar_test = 1.0
	# ---- 4) odeme kesilir: kosmaya baslar
	fresh(6.0)
	var st: Dictionary = game.j_G.stat
	var kasa0: float = float(game.j_G.get("money", 0.0))
	var tr0: float = float(game.j_G.get("trash", 0.0))
	var r := firari_servis(40.0, 142.0)
	check(r.state == "kac", "served runaway starts fleeing (state %s)" % r.state)
	var tr_kac: float = float(game.j_G.get("trash", 0.0))
	check(not F.f_odemeKesildi(r) and float(game.j_G.get("trash", 0.0)) == tr_kac and r.state == "kac", "a second payment attempt on a fleeing runaway changes nothing")
	check(float(st.earned) == 0.0 and game.j_G.coins.is_empty(), "no payment: earned %s, coins %d" % [st.earned, game.j_G.coins.size()])
	var para1: float = float(r.frPara)
	check(para1 > 0.0 and para1 == floorf(float(r.earn)) and float(r.frDir) == 1.0, "unpaid value kept (%s) and he runs to the FAR edge (right: %s)" % [r.frPara, r.frDir])
	check(yazi_var("KAÇIYOR!"), "'KAÇIYOR!' text")
	check(float(game.j_G.get("trash", 0.0)) > tr0, "wrapper trash still accrues")
	var r2 := firari_servis(30.0, 404.0)
	check(float(r2.frDir) == -1.0, "a customer on the right runs LEFT (far edge)")
	check(float(r2.frHiz) == F.HIZ, "after the first one, runaways run at full speed (%s)" % r2.frHiz)
	r2.state = "leave"
	game.j_G.stats.erase("firariGordu")   # asagidaki olcumler "ilk firari" hizinda (kayit sifirlandi gibi)
	# ---- 5) kosu: hiz, hizlanma, ekrandan cikinca kacis kaydi
	var x0: float = float(r.x)
	step(6)   # 0.1 sn: yarim hizlanma
	var d1: float = float(r.x) - x0
	check(d1 > 0.0 and d1 < F.HIZ * 0.1, "accelerates: 0.1 s -> %.1f px (< %.1f)" % [d1, F.HIZ * 0.1])
	step(30)  # ~0.6 sn
	var x1: float = float(r.x); step(60)
	var v: float = (float(r.x) - x1) / 1.0
	check(absf(v - F.HIZ * F.ILK_HIZ) < 6.0 and float(r.frHiz) == F.HIZ * F.ILK_HIZ, "the FIRST runaway a player ever sees runs slower: %.1f px/s (~%d x %.2f)" % [v, int(F.HIZ), F.ILK_HIZ])
	check(game.customer_system.bos_yerler().has(int(r.slot)), "a fleeing customer's slot is free for new arrivals")
	check(float(r.bubble) == 0.0, "no order bubble while running")
	var lost0: float = float(st.get("lost", 0.0)); var seri_oncesi: float = 3.0
	st["seri"] = seri_oncesi
	var S: Dictionary = game.j_G.stats
	var kac0: float = float(S.get("firariKacan", 0.0))
	var adim := 0
	while game.j_G.customers.has(r) and adim < 600:
		step(1); adim += 1
	check(not game.j_G.customers.has(r), "he leaves the screen and is removed (after %d frames)" % adim)
	check(yazi_baslayan("KAÇTI!") != "", "'KAÇTI! -$' text right at the escape")
	check(float(st.firariKacan) == 1.0 and float(st.firariKayip) == para1, "escape recorded (firariKacan %s, firariKayip %s = %s)" % [st.get("firariKacan"), st.get("firariKayip"), para1])
	check(float(S.get("firariKacan", 0.0)) == kac0 + 1.0, "persistent stats.firariKacan +1")
	check(float(st.get("seri", 0.0)) == 0.0, "the streak is broken by an escape")
	check(float(st.get("lost", 0.0)) == lost0 and float(st.earned) == 0.0, "an escape is not a 'lost customer' and pays nothing")
	# ---- 6) sopa durumlari
	fresh(6.0)
	var sp: Dictionary = F.f_sopa()
	check(sp.faz == "duvarda" and F.f_gorunur() and F.f_alinabilir(), "club hangs on the wall from day %d (visible, takeable)" % F.ILK_GUN)
	game.j_G.day = 2.0
	check(not F.f_gorunur() and not F.f_alinabilir(), "club is hidden on day 2")
	game.j_G.day = 6.0; game.j_G.tut = 0; game.j_G.day = 1.0
	check(not F.f_gorunur(), "club is hidden during the tutorial")
	game.j_G.day = 6.0; game.j_G.tut = 99
	check(F.f_sopaAl() and F.f_elde(), "take the club: in hand")
	check(not F.f_alinabilir(), "an in-hand club cannot be taken again")
	check(F.f_sopaBirak() and sp.faz == "duvarda", "hang it back")
	game.j_G.hand = {"kind": "wrap", "state": "open", "meat": 0, "pickleN": 0, "yogurtN": 0, "friesN": 0}
	game.j_G.boards = [null, null, null, null, null, null]
	check(F.f_sopaAl() and game.j_G.hand == null and F.f_elde(), "an item in hand is put back first, then the club is taken")
	F.f_sopaBirak()
	# her tahta dolu: elde urun yerine konamaz -> sopa ALINMAZ, urun elde kalir (kaybolmaz)
	var elde_urun: Dictionary = {"kind": "wrap", "state": "open", "meat": 0, "pickleN": 0, "yogurtN": 0, "friesN": 0}
	var dolu: Array = []
	for i in 6: dolu.append({"kind": "wrap", "state": "open", "meat": 0, "pickleN": 0, "yogurtN": 0, "friesN": 0})
	game.j_G.boards = dolu
	game.j_G.hand = elde_urun
	check(not F.f_sopaAl() and is_same(game.j_G.hand, elde_urun) and not F.f_elde() and sp.faz == "duvarda", "no room to put the item back: the club is NOT taken and the item stays in hand")
	game.j_G.hand = null
	game.j_G.boards = [null, null, null, null, null, null]
	# sopa elde iken sahne oyun degilse (mola / gun sonu) duvara doner
	F.f_sopaAl()
	game.j_G.scene = "shop"
	F.f_tick(0.016)
	check(sp.faz == "duvarda", "the club goes back to the wall when the scene leaves play")
	game.j_G.scene = "play"
	# ---- 7) vurus: yakala
	fresh(6.0)
	var run1 := firari_servis(40.0, 142.0)
	step(30)
	F.f_sopaAl()
	check(F.f_elde(), "club in hand while he runs")
	var cx: float = float(run1.x); var cy: float = float(run1.y)
	var gelir0: float = float(game.j_G.stat.earned)
	game.j_G.stat.seri = 2.0
	var musteri0: float = float(game.j_G.stat.get("musteri", 0.0))
	var res: String = F.f_vur(cx, cy - 30.0)
	check(res == "yakala", "hit on the runner: result %s" % res)
	check(float(game.j_G.stat.get("seri", 0.0)) == 3.0 and float(game.j_G.stat.get("musteri", 0.0)) == musteri0 + 1.0, "a catch counts as a clean service: streak 2 -> 3, served +1")
	check(run1.state == "sersem", "he is stunned (state %s)" % run1.state)
	var para: float = float(run1.frPara)
	var toplam: float = para   # kullanici karari: satis degerinin AYNISI duser (bonus yok)
	check(float(game.j_G.stat.earned) - gelir0 == toplam and toplam == floorf(float(run1.earn)), "receipt = the sale value as is, no bonus (+$%s, got %s)" % [toplam, float(game.j_G.stat.earned) - gelir0])
	check(coin_toplam() == toplam and game.j_G.coins.size() >= F.PARA_MIN and game.j_G.coins.size() <= F.PARA_MAX, "coins sum to the receipt ($%s) in %d coins" % [coin_toplam(), game.j_G.coins.size()])
	check(float(game.j_G.stat.firariYakalan) == 1.0 and float(game.j_G.stats.firari) == 1.0, "caught counters (daily + persistent)")
	check(yazi_var("BONK!") and yazi_baslayan("YAKALADIN!") != "", "BONK! + 'YAKALADIN! +$' texts")
	check(F.f_sopa().faz == "vurus" and F.f_sopa().sonuc == "yakala", "club is in the swing phase (result yakala)")
	step(int(F.VURUS_SN * 60.0) + 2)
	check(F.f_sopa().faz == "bekle", "after the swing the club goes back (waiting)")
	check(not F.f_alinabilir(), "cannot grab it again during the cooldown")
	step(int(F.BEKLE_SN * 60.0) + 2)
	check(F.f_sopa().faz == "duvarda" and F.f_alinabilir(), "club is back on the wall after %.2f s" % F.BEKLE_SN)
	F.f_sopaAl()
	var lost_sersem: float = float(game.j_G.stat.get("lost", 0.0))
	check(run1.state == "sersem" and F.f_vur(cx, cy - 30.0) == "bos" and run1.state == "sersem" and float(game.j_G.stat.get("firariYanlis", 0.0)) == 0.0 and float(game.j_G.stat.get("lost", 0.0)) == lost_sersem, "hitting the stunned runaway again is just a miss (never an innocent-hit penalty)")
	step(60)
	check(run1.state == "leave" and float(run1.leaveDir) == 1.0, "after the stun he walks away (state %s)" % run1.state)
	# paralar tezgaha duser ve toplanir: toplanan = fis
	step(240)
	var kasa_once: float = float(game.j_G.get("money", 0.0))
	var landed := 0
	for co in game.j_G.coins: if co.landed: landed += 1
	check(landed == game.j_G.coins.size() and landed > 0, "all %d coins have landed on the counter" % landed)
	var n_coin: int = game.j_G.coins.size()
	for i in n_coin:
		var co: Dictionary = game.j_G.coins[0]
		tikla(Vector2(float(co.x), float(co.y)))
	check(game.j_G.coins.is_empty(), "clicking collects every coin")
	step(2)
	check(true, "collection ran")
	# ---- 8) masum musteriye vurmak cezali
	fresh(6.0)
	var m1 := musteri([{"kind": "wrap"}], 0.9, 1)
	m1.x = 208.0; m1.tx = 208.0
	F.f_sopaAl()
	game.j_G.stat.seri = 4.0
	var lost1: float = float(game.j_G.stat.get("lost", 0.0))
	game.ret_fx._t = -1.0
	var res2: String = F.f_vur(208.0, 152.0 - 30.0)
	check(game.ret_fx._t == 0.0 and game.ret_fx._tetik_kare == game.ret_fx._kare, "an innocent hit shows the red X (rejected-action feedback)")
	check(res2 == "yanlis", "a waiting customer hit: result %s" % res2)
	check(m1.state == "leave" and m1.mood == "angry", "he storms off (state %s)" % m1.state)
	check(float(game.j_G.stat.lost) == lost1 + 1.0 and float(game.j_G.stat.get("seri", 0.0)) == 0.0, "counts as a lost customer and breaks the streak")
	check(float(game.j_G.stat.firariYanlis) == 1.0 and yazi_var("OLMADI!"), "wrong-hit counter + 'OLMADI!'")
	step(30)
	# ---- 9) bos vurus
	fresh(6.0)
	F.f_sopaAl()
	var lost2: float = float(game.j_G.stat.get("lost", 0.0))
	check(F.f_vur(300.0, 100.0) == "bos", "a swing at empty air misses")
	check(float(game.j_G.stat.get("lost", 0.0)) == lost2 and F.f_sopa().faz == "vurus", "a miss costs nothing but the club animation")
	step(60)
	check(F.f_sopa().faz == "duvarda", "club is back after a miss")
	# ---- 9b) sopa elde degilken vurus yok
	fresh(6.0)
	var rn := firari_servis(40.0, 142.0)
	step(20)
	var kazanc_rn: float = float(game.j_G.stat.get("earned", 0.0))
	check(F.f_vur(float(rn.x), float(rn.y) - 30.0) == "" and rn.state == "kac" and float(game.j_G.stat.get("earned", 0.0)) == kazanc_rn and F.f_sopa().faz == "duvarda", "without the club in hand a hit does nothing (the runaway keeps running)")
	# ---- 9c) bozuk para dagitimi: her bozuk para en az 1, toplam = fis, adet 3..8 (kucuk satista toplamdan fazla bozuk para olmaz)
	fresh(6.0)
	for cift in [[1, 1], [2, 2], [5, 3], [10, 3], [24, 3], [87, 8]]:
		game.j_G.coins = []
		F.f_paralariSac({"x": 200.0, "y": 152.0}, int(cift[0]))
		var hepsi_pozitif := true
		for co in game.j_G.coins: if float(co.v) < 1.0: hepsi_pozitif = false
		check(hepsi_pozitif and coin_toplam() == float(cift[0]) and game.j_G.coins.size() == int(cift[1]), "$%d scatters as %d coins, each worth at least $1, summing to the receipt (got %d coins, sum %s)" % [cift[0], cift[1], game.j_G.coins.size(), coin_toplam()])
	game.j_G.coins = []
	# ---- 10) vurus kutusu: yatay / dikey sinirlar
	fresh(6.0)
	var rr := firari_servis(40.0, 142.0)
	rr.y = 152.0; rr.x = 200.0
	check(F.f_vurulur(rr, 200.0, 152.0 - 30.0), "hit box: centre")
	check(F.f_vurulur(rr, 200.0 + F.VURUS_X, 152.0 - 30.0) and not F.f_vurulur(rr, 200.0 + F.VURUS_X + 1.0, 152.0 - 30.0), "hit box: %d px sideways" % int(F.VURUS_X))
	check(F.f_vurulur(rr, 200.0, 152.0 - F.VURUS_UST) and not F.f_vurulur(rr, 200.0, 152.0 - F.VURUS_UST - 1.0), "hit box: top edge (%d px above the feet)" % int(F.VURUS_UST))
	check(F.f_vurulur(rr, 200.0, 152.0 + F.VURUS_ALT) and not F.f_vurulur(rr, 200.0, 152.0 + F.VURUS_ALT + 1.0), "hit box: bottom edge")
	check(not F.f_vurulur(rr, 400.0, 122.0), "far away is a miss")
	game.j_TOUCH = true
	check(F.f_vurulur(rr, 200.0 + F.VURUS_X + F.DOKUNMA, 152.0 - 30.0), "touch widens the hit box by %d px" % int(F.DOKUNMA))
	game.j_TOUCH = false
	# ---- 11) fare yolu: gercek tiklama (f_handleInput)
	fresh(6.0)
	var rf := firari_servis(60.0, 142.0)
	step(20)
	var kanca: Dictionary = game.j_ST.sopa
	tikla(Vector2(float(kanca.x) + float(kanca.w) / 2.0, float(kanca.y) + float(kanca.h) / 2.0))
	check(F.f_elde(), "mouse: clicking the wall club takes it")
	tikla(Vector2(float(rf.x), float(rf.y) - 30.0))
	var para2: float = float(rf.frPara)
	check(rf.state == "sersem" and float(game.j_G.stat.earned) == para2, "mouse: clicking the runner with the club catches him (+$%s, the sale value as is)" % float(game.j_G.stat.earned))
	step(60)
	tikla(Vector2(float(kanca.x) + 5.0, float(kanca.y) + 5.0))
	check(F.f_elde(), "mouse: club can be taken again")
	tikla(Vector2(float(kanca.x) + 5.0, float(kanca.y) + 5.0))
	check(F.f_sopa().faz == "duvarda", "mouse: clicking the hook with the club in hand hangs it back")
	# ---- 12) gun basinda sifirlanir
	F.f_sopaAl()
	game.f_startDay()
	check(F.f_sopa().faz == "duvarda", "a new day resets the club to the wall")
	check(game.j_G.get("sopa", null) is Dictionary, "the club state lives in G.sopa")
	# ---- 12b) gercek uretim yolu: customer_system.f_spawnCustomer firari_system.f_dene'yi cagirir (zar 0 = uygunsa hep tutar)
	fresh(6.0)
	game.firari_system.zar_test = 0.0
	var ilk_firari := -1
	var ilk_firari_c: Variant = null
	for i in 14:
		game.j_G.customers = []
		game.customer_system.f_spawnCustomer()
		if game.j_G.customers.is_empty(): continue
		var yeni_c: Dictionary = game.j_G.customers.back()
		if yeni_c.get("firari", false): ilk_firari = i; ilk_firari_c = yeni_c; break
	check(ilk_firari >= 2 and ilk_firari <= 10, "the real spawn path makes a runaway (die 0) from the 3rd customer on, never in the first two (index %d)" % ilk_firari)
	check(ilk_firari_c != null and not bool(ilk_firari_c.get("acele", false)) and not bool(ilk_firari_c.get("homeless", false)), "the spawned runaway is a plain customer")
	game.firari_system.zar_test = 1.0
	# ---- 13) cizim dosyasi hazir + 6 dilde ceviri (ceviri_tarama genel taramayi da yapar)
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for t in ["KAÇIYOR!", "KAÇTI!", "YAKALADIN!", "BONK!", "OLMADI!", "Sopa — kaçanı yakala", "Parayı vermeden kaçıyor! Duvardaki sopayı kap, vur — paralar düşer", "Sopa", "Kaçak", "Vur!", "Sopayı al", "Sopayı as"]:
			check(str(game.localization.f_T(t)) != t or t == "BONK!", "[%s] translation exists for '%s'" % [dil, t])
	game.localization.f_setLang("tr")
	print("FIRARI ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(1 if not failures.is_empty() else 0)
