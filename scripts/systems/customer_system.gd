# Customer system. See CODE_MAP.md.
extends "res://scripts/core/game_module.gd"

# BIRLESIK (18. tur, kullanici: "disarda musteri sira bekleme olayini kaldir"): camin onunde / kapida sira bekleyen musteri
# kaldirildi (9-11. turdaki SIRA_* kurallari, sokak yayasi cizimi, "kapidan donen" sayaci). Yer yoksa gelen musteri HIC gelmez:
# sessizce, kacan da sayilmaz. Gelis denemesi YER_BEKLE sn sonra tekrarlanir (core/game_loop.gd): yer bosalinca yeni musteri hemen
# gelir, yani eskiden kapida bekleyenin saglayacagi akis korunur ama kimse disarida beklemez (gorunur sira yok).
const YER_BEKLE := 1.0

func evsiz_geldi(c: Dictionary) -> void:
	c.line = game.math_utils.f_pick(game.j_LINES_HOMELESS)
	c.lineT = 3.2
	game.session_system.f_say("Aç bir misafir geldi — dürüm verirsen şansın açılır")

# bos musteri yerleri: cikmakta olan ("leave") ve kapida gozcuye yakalanan ("sorgu", Demirkent) musteri yerini birakmistir
func bos_yerler() -> Array:
	var dolu := {}
	for c in game.j_G.customers:
		if not c.get("state") in ["leave", "sorgu", "kac", "sersem"]: dolu[int(J.n(c.get("slot", -1)))] = true   # 28. tur: kosan / vurulan firari yerini birakir
	var out: Array = []
	for s in int(J.n(game.j_G.cfg.slots)):
		if not dolu.has(s): out.append(s)
	return out

# Movement is in 480x270 world units, independent of resolution and FPS.
# Integrate the acceleration ramps analytically so even a slow frame ends
# on the mark. Close seats use a shorter stride, never a faster crossing.
const WALK_SPEED := 80.0
const WALK_START := 0.16
const WALK_STOP := 0.34
const RAMP_TIME := (WALK_START + WALK_STOP) * 0.5
const MIN_WALK := 2.05
const STEP_LENGTH := 36.0

func entry_x() -> float:
	return game.j_W + 24.0

func walk_duration(target_x: float) -> float:
	return maxf(MIN_WALK, (entry_x() - target_x) / WALK_SPEED + RAMP_TIME)

func _walk_in(c: Dictionary, dt: float) -> bool:
	# Campaign entrances are timed by the shift. Other modes may still
	# have a vehicle arriving before the customer can walk in.
	if not c.has("ticketNo") and c.look and game.traffic_system.f_binekBekle(c.look.get("kalip")):
		return false
	var age := float(c.get("walkAge", 0.0)) + dt
	var duration: float = walk_duration(c.tx)
	c.walkAge = age
	if age + 0.000001 >= duration:
		c.x = c.tx
		c.walkSway = 0.0
		return true
	var speed := (entry_x() - float(c.tx)) / (duration - RAMP_TIME)
	var remaining := duration - age
	if age < WALK_START:
		c.x = entry_x() - speed * age * age / (2.0 * WALK_START)
	elif remaining < WALK_STOP:
		c.x = c.tx + speed * remaining * remaining / (2.0 * WALK_STOP)
	else:
		c.x = entry_x() - speed * (age - WALK_START * 0.5)
	# One stride phase drives both shoulder sway and head lift. Individual
	# customers plant their last foot instead of bobbing in lockstep.
	c.walkSway = sin((entry_x() - c.x) * PI / STEP_LENGTH) * minf(1.0, remaining / WALK_STOP)
	return false

# game.js:2085
func f_spawnCustomer(preferred_slot: int = -1) -> Variant:
	var v_free: Variant = null
	var v_slot: Variant = null
	var v_homeless: Variant = null
	var v_items: Variant = null
	var v_ek: Variant = null
	var v_pat: Variant = null
	var v_look: Variant = null
	var v_c: Variant = null
	v_free = bos_yerler()
	# yer yoksa gelen musteri hic gelmez (sessizce; kacan sayilmaz): false doner, spawn sayaci kisa sureye kurulur
	if v_free.is_empty(): return false
	v_slot = float(preferred_slot if preferred_slot in v_free else game.math_utils.f_pick(v_free))
	J.setv(game.j_G, "macDalga", game.weather_system.f_macDalgada())
	v_homeless = (game.f_chance((float(game.j_HOMELESS_CHANCE) / float(14.0))) if (J.ge(J.getv(game.j_G, "day"), game.j_HOMELESS_DAY) and (not J.truth(J.getv(game.j_G, "hadHomeless")))) else ((not J.truth(J.getv(game.j_G, "hadHomeless"))) if J.ge(J.getv(game.j_G, "day"), game.j_HOMELESS_DAY) else J.ge(J.getv(game.j_G, "day"), game.j_HOMELESS_DAY)))
	if game.kitchen.active and not J.truth(v_homeless) and not J.truth(game.progression_system.f_fermanDunya("karne")):
		v_items = game.kitchen.shift.order()
	else:
		v_items = [{"kind":"wrap"}] if J.truth(v_homeless) else game.recipe_system.f_makeOrder(game.j_G)
	if not game.food.is_dish(v_items[0]) and ((((not J.truth(v_homeless)) and J.truth(game.progression_system.f_fermanDunya("sokak"))) and J.lt(J.getv(v_items, "length"), 3.0)) and J.truth(game.f_chance(0.7))):
		v_ek = game.recipe_system.f_makeOrder(game.j_G)
		if (J.truth(v_ek) and J.truth(J.getv(v_ek, "length"))):
			v_items = J.method(v_items, "concat", [[J.getv(v_ek, 0.0)]])
	v_pat = (((((52.0 - min(16.0, (J.getv(game.j_G, "day") * 0.9))) * J.method(game.j_TUN, "patience", [game.j_G])) * J.add(1.0, ((J.getv(v_items, "length") - 1.0) * 0.45))) * J.method(game.j_TUN, "havaSabir", [game.j_G])) * J.method(game.j_TUN, "macSabir", [game.j_G]))
	if J.truth(v_homeless):
		v_pat = (v_pat * 2.2)
		J.setv(game.j_G, "hadHomeless", true)
	v_look = game.appearance_system.f_newCustomerLook(floor(game.math_utils.f_rnd(1.0, 9999.0)))
	if J.truth(v_homeless):
		J.setv(v_look, "shirt", 5.0)
		J.setv(v_look, "hair", 2.0)
		J.setv(v_look, "acc", "cap")
	J.method(game.j_SFX, "door", [])
	v_c = {"slot": v_slot, "homeless": v_homeless, "look": v_look, "mac": (not (not J.truth(J.getv(game.j_G, "macDalga")))), "items": v_items, "done": J.method(v_items, "map", [game.customer_system._closure_249.bind({})]), "patMax": v_pat, "patience": 1.0, "t": 0.0, "mood": "wait", "state": "walkin", "x": entry_x(), "walkSway": 0.0, "y": J.getv(J.getv(J.getv(game.j_LAY, "custSlots"), v_slot), "y"), "tx": J.getv(J.getv(J.getv(game.j_LAY, "custSlots"), v_slot), "x"), "bubble": 0.0, "line": "", "lineT": 0.0, "wrongT": 0.0, "earn": 0.0}
	if game.gold.active and game.gold.run.is_empty(): game.kitchen.shift.arrive(v_c)
	game.gold.before_spawn(v_c)
	game.acele_system.f_dene(v_c)   # 15. tur: bazen acele eden musteri (systems/customers/acele_system.gd)
	game.elestirmen_system.f_dene(v_c)   # 16. tur: bazen elestirmen (systems/customers/elestirmen_system.gd; acele ile ayni anda olmaz)
	game.firari_system.f_dene(v_c)   # 28. tur: bazen firari (odemeden kacar; systems/customers/firari_system.gd; ayri rastgele uretec)
	J.method(J.getv(game.j_G, "customers"), "push", [v_c])
	return true

# game.js:2125
func f_updateCustomers(p_dt: Variant = null) -> Variant:
	var v_i: Variant = null
	var v_c: Variant = null
	var v_kr: Variant = null
	var v_sr: Variant = null
	var v_dt: Variant = p_dt
	v_i = (J.getv(J.getv(game.j_G, "customers"), "length") - 1.0)
	while J.ge(v_i, 0.0):
		v_c = J.getv(J.getv(game.j_G, "customers"), v_i)
		J.setv(v_c, "t", J.add(J.getv(v_c, "t"), v_dt))
		if J.gt(J.getv(v_c, "lineT"), 0.0):
			J.setv(v_c, "lineT", (J.getv(v_c, "lineT") - v_dt))
		if J.gt(J.getv(v_c, "wrongT"), 0.0):
			J.setv(v_c, "wrongT", (J.getv(v_c, "wrongT") - v_dt))
		if str(v_c.get("state")) in ["kac", "sersem"]:   # 28. tur: firari kosuyor / vurulup sersemledi (systems/customers/firari_system.gd)
			if game.firari_system.f_guncelle(v_c, v_dt):
				J.method(J.getv(game.j_G, "customers"), "splice", [v_i, 1.0])
			v_i = (v_i - 1.0)
			continue
		if J.eq(J.getv(v_c, "state"), "walkin"):
			if _walk_in(v_c, v_dt):
				J.setv(v_c, "state", "wait")
				v_kr = (J.getv(game.j_KALIP_REPLIK, J.getv(J.getv(v_c, "look"), "kalip")) if J.truth(J.getv(v_c, "look")) else J.getv(v_c, "look"))
				if (J.truth(v_kr) and (not J.truth(J.getv(v_c, "homeless")))):
					J.setv(v_c, "line", v_kr)
					J.setv(v_c, "lineT", 3.4)
				else:
					if ((not J.truth(J.getv(v_c, "homeless"))) and J.eq(J.kind(J.ref(game.progression_system.f_secimReplik, 1)), "function")):
						v_sr = game.progression_system.f_secimReplik((J.getv(J.getv(v_c, "items"), 0.0) if J.truth(J.getv(v_c, "items")) else J.getv(v_c, "items")))
						if J.truth(v_sr):
							J.setv(v_c, "line", v_sr)
							J.setv(v_c, "lineT", 3.0)
				if v_c.get("homeless", false): evsiz_geldi(v_c)
				game.acele_system.f_geldi(v_c)
				game.elestirmen_system.f_geldi(v_c)
				game.tanisma_system.f_geldi(v_c)
				if game.food.request(v_c) not in ["","iskender","pilav"] and not game.j_G.stats.has("goldFood"):
					game.session_system.f_say(game.food.word("pick"))
		else:
			if J.eq(J.getv(v_c, "state"), "wait"):
				J.setv(v_c, "bubble", min(1.0, J.add(J.getv(v_c, "bubble"), (v_dt * 5.0))))
				if (not J.truth(game.gameplay_input.f_tutBusy())):
					J.setv(v_c, "patience", (J.getv(v_c, "patience") - (float(v_dt) / float(J.getv(v_c, "patMax")))))
				if (not J.truth(J.getv(v_c, "mad"))):
					J.setv(v_c, "mood", ("angry" if J.lt(J.getv(v_c, "patience"), 0.3) else "wait"))
				if ((J.truth(game.f_chance((v_dt * 0.12))) and J.le(J.getv(v_c, "lineT"), 0.0)) and J.lt(J.getv(v_c, "patience"), 0.55)):
					J.setv(v_c, "line", game.math_utils.f_pick((game.j_LINES_ANGRY if J.lt(J.getv(v_c, "patience"), 0.3) else game.j_LINES_WAIT)))
					J.setv(v_c, "lineT", 1.8)
				if J.le(J.getv(v_c, "patience"), 0.0):
					game.kitchen.shift.service_finished()
					J.setv(v_c, "state", "leave")
					J.setv(v_c, "leaveDir", 1.0)
					if J.truth(J.getv(v_c, "homeless")):
						J.setv(v_c, "mood", "wait")
						J.setv(v_c, "line", "")
						J.setv(v_c, "lineT", 0.0)
					else:
						J.setv(v_c, "mood", "angry")
						J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_ANGRY))
						J.setv(v_c, "lineT", 2.2)
						J.setv(J.getv(game.j_G, "stat"), "lost", J.add(J.getv(J.getv(game.j_G, "stat"), "lost"), 1.0))
						game.seri_system.f_boz(v_c)
						game.acele_system.f_kacti(v_c)
						game.elestirmen_system.f_kacti(v_c)
						J.method(game.j_SFX, "angry", [])
						game.effects.f_shake(2.5)
			else:
				if J.eq(J.getv(v_c, "state"), "served"):
					J.setv(v_c, "bubble", max(0.0, (J.getv(v_c, "bubble") - (v_dt * 4.0))))
					if J.gt((J.getv(v_c, "t") - J.getv(v_c, "servedAt")), 1.0):
						J.setv(v_c, "state", "leave")
						J.setv(v_c, "leaveDir", 1.0)
				else:
					if J.eq(J.getv(v_c, "state"), "sorgu"):
						J.setv(v_c, "sorguT", J.add((J.getv(v_c, "sorguT") if J.truth(J.getv(v_c, "sorguT")) else 0.0), v_dt))
						J.setv(v_c, "bubble", max(0.0, (J.getv(v_c, "bubble") - (v_dt * 5.0))))
						if J.gt(J.getv(v_c, "sorguT"), 2.6):
							J.setv(v_c, "state", "leave")
							J.setv(v_c, "mood", "angry")
					else:
						if J.eq(J.getv(v_c, "state"), "leave"):
							J.setv(v_c, "x", J.add(J.getv(v_c, "x"), (((1.0 if J.gt(J.getv(v_c, "leaveDir"), 0.0) else (-J.n(1.0))) * v_dt) * 100.0)))
							J.setv(v_c, "bubble", max(0.0, (J.getv(v_c, "bubble") - (v_dt * 5.0))))
							if (J.lt(J.getv(v_c, "x"), (-J.n(40.0))) or J.gt(J.getv(v_c, "x"), J.add(game.j_W, 40.0))):
								J.method(J.getv(game.j_G, "customers"), "splice", [v_i, 1.0])
		v_i = (v_i - 1.0)
	return null

# game.js:2200
func f_custHit(p_c: Variant = null) -> Variant:
	var v_p: Variant = null
	var v_c: Variant = p_c
	v_p = (10.0 if J.truth(game.j_TOUCH) else 0.0)
	return game.math_utils.f_inRect(J.getv(game.j_IN, "x"), J.getv(game.j_IN, "y"), ((J.getv(v_c, "x") - 20.0) - v_p), ((J.getv(v_c, "y") - 54.0) - v_p), J.add(40.0, (v_p * 2.0)), J.add(54.0, (v_p * 2.0)))
	return null

# game.js:2208
func f_surukleServis() -> Variant:
	var v_i: Variant = null
	var v_c: Variant = null
	if ((not J.truth(J.getv(game.j_G, "hand"))) or (not J.truth(J.getv(game.j_IN, "released")))):
		return false
	if game.leader_system.try_serve_at_pointer(): return true
	v_i = 0.0
	while J.lt(v_i, J.getv(J.getv(game.j_G, "customers"), "length")):
		v_c = J.getv(J.getv(game.j_G, "customers"), v_i)
		if not J.eq(J.getv(v_c, "state"), "wait"):
			v_i = J.add(v_i, 1.0)
			continue
		if (not J.truth(game.customer_system.f_custHit(v_c))):
			v_i = J.add(v_i, 1.0)
			continue
		game.f_deliver(v_c)
		return true
		v_i = J.add(v_i, 1.0)
	return false
	return null

# game.js:2220
func f_deliver(p_c: Variant = null) -> Variant:
	var v_it: Variant = null
	var v_yasakM: Variant = null
	var v_yasakU: Variant = null
	var v_idx: Variant = null
	var v_pass: Variant = null
	var v_i: Variant = null
	var v_o: Variant = null
	var v_ord: Variant = null
	var v_sauceOk: Variant = null
	var v_price: Variant = null
	var v_q: Variant = null
	var v_secimOk: Variant = null
	var v_all: Variant = null
	var v_d: Variant = null
	var v_c: Variant = p_c
	v_it = J.getv(game.j_G, "hand")
	if ((not J.truth(v_it)) or not J.eq(J.getv(v_c, "state"), "wait")):
		return null
	if ((J.eq(J.getv(v_it, "kind"), "wrap") and J.eq(J.getv(v_it, "state"), "rolled")) and (not J.truth(J.getv(v_it, "paper")))):
		J.method(game.j_SFX, "bad", [])
		game.session_system.f_say("Önce kâğıtla — kağıtsız dürüm verilmez")
		return null
	v_yasakM = game.regulation_system.f_fermanYasakMusteri(v_c)
	if J.truth(v_yasakM):
		game.regulation_system.f_fermanKacak(v_yasakM, v_c, J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0))
	v_yasakU = game.regulation_system.f_fermanYasakUrun(v_it)
	if J.truth(v_yasakU):
		game.regulation_system.f_fermanKacak(v_yasakU, v_c, J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0))
	if (J.eq(J.getv(v_it, "kind"), "wrap") and J.truth(J.getv(v_it, "burnt"))):
		J.method(game.j_SFX, "bad", [])
		game.session_system.f_say("Yanmış dürüm satılmaz — çöpe at")
		return null
	if ((J.eq(J.getv(v_it, "kind"), "wrap") and J.truth(J.method(game.j_TUN, "grillOn", [game.j_G]))) and (not J.truth(J.getv(v_it, "grilled")))):
		J.method(game.j_SFX, "bad", [])
		game.session_system.f_say("Izgarasız dürüm olmaz — önce ızgaraya at")
		return null
	v_idx = (-J.n(1.0))
	v_pass = 0.0
	# BIRLESIK (7. tur): 3. gecis eksik malzemeli durumu da kabul eder (once ayni
	# soslu kalem); ucret kaliteyle (order_system.order_quality) carpilir.
	while (J.lt(v_pass, 4.0) and J.lt(v_idx, 0.0)):
		v_i = 0.0
		while J.lt(v_i, J.getv(J.getv(v_c, "items"), "length")):
			if J.truth(J.getv(J.getv(v_c, "done"), v_i)):
				v_i = J.add(v_i, 1.0)
				continue
			v_o = J.getv(J.getv(v_c, "items"), v_i)
			if not J.eq(J.getv(v_o, "kind"), J.getv(v_it, "kind")):
				v_i = J.add(v_i, 1.0)
				continue
			if (J.eq(J.getv(v_it, "kind"), "drink") and not J.eq(J.getv(v_o, "type"), J.getv(v_it, "type"))):
				v_i = J.add(v_i, 1.0)
				continue
			if v_pass in [0.0, 2.0] and not game.order_system.sauce_matches(v_it, v_o):
				v_i = J.add(v_i, 1.0)
				continue
			if J.lt(v_pass, 2.0) and J.eq(J.getv(v_it, "kind"), "wrap") and not game.f_secimUyuyor(v_it, v_o):
				v_i = J.add(v_i, 1.0)
				continue
			# gevsek gecis: order_system'in sectigi en iyi kalem (order_loose_index)
			if J.ge(v_pass, 2.0) and v_it is Dictionary and v_it.has("_teslim_idx") and not J.eq(v_i, v_it._teslim_idx):
				v_i = J.add(v_i, 1.0)
				continue
			v_idx = v_i
			break
			v_i = J.add(v_i, 1.0)
		v_pass = J.add(v_pass, 1.0)
	if J.lt(v_idx, 0.0):
		J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_WRONG))
		J.setv(v_c, "lineT", 1.6)
		J.setv(v_c, "wrongT", 0.6)
		J.method(game.j_SFX, "bad", [])
		game.effects.f_ftext("YANLIŞ!", J.getv(v_c, "x"), (J.getv(v_c, "y") - 62.0), J.getv(game.j_P, "bad"))
		return null
	J.setv(J.getv(v_c, "done"), v_idx, true)
	v_ord = J.getv(J.getv(v_c, "items"), v_idx)
	if game.food.is_dish(v_it): game.food.record(v_it)
	v_sauceOk = game.order_system.sauce_matches(v_it, v_ord)
	v_price = (game.recipe_system.f_itemPrice({"kind": "wrap", "grilled": J.getv(v_it, "grilled"), "sauce": (J.getv(v_ord, "sauce") if J.truth(v_sauceOk) else null)}, game.j_G) if J.eq(J.getv(v_it, "kind"), "wrap") else game.recipe_system.f_itemPrice(v_it, game.j_G))
	v_q = 1.0
	# 21. tur (bagimsiz denetim A-01 / A-02): ayni teslimde dogan ceza yazilari (EKSIK / ISTEDIGI GIBI DEGIL / SOS YANLIS) ayni noktaya
	# biniyor ve eksik malzemede "istedigi gibi degil" sozu yaniltiyordu. Para / sabir kurallari AYNEN korunur; yalniz yazilar:
	#  - her yazi bir oncekinin 12 px ustune cikar (ust uste binmez)
	#  - malzeme yalnizca EKSIKSE (musteri bir seyi istemedigi halde eklenmemisse) tek yazi: "EKSIK! -%N", N = eksiklikten gelen TOPLAM kayip
	#  - "ISTEDIGI GIBI DEGIL!" yalniz musterinin istemedigi bir malzeme eklenmisse
	var v_taban: float = J.n(v_price)
	var v_yazi_sira: int = 0
	var v_secim_pre: Variant = (true if not J.eq(J.getv(v_it, "kind"), "wrap") else game.f_secimUyuyor(v_it, v_ord))
	var v_istenmeyen: bool = false
	if J.eq(J.getv(v_it, "kind"), "wrap") and v_it is Dictionary and v_ord is Dictionary:
		for v_ing in v_ord.get("yok", []):
			if float(v_it.get(game.ORDER_FIELDS[v_ing], 0)) != 0.0: v_istenmeyen = true
	if (J.eq(J.getv(v_it, "kind"), "wrap") or J.eq(J.getv(v_it, "kind"), "plate")):
		v_q = ((game.recipe_system.f_plateQuality(v_it) if J.eq(J.getv(v_it, "kind"), "plate") else game.f_wrapQuality(v_it)) if J.eq(J.getv(v_it, "quality"), null) else J.getv(v_it, "quality"))
		v_price = max(2.0, floor((v_price * v_q) + 0.5))
		if J.lt(v_q, 0.99):
			J.setv(v_c, "mad", true)
			J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_CHEAP))
			J.setv(v_c, "lineT", 1.8)
			J.setv(v_c, "patience", max(0.05, (J.getv(v_c, "patience") - ((1.0 - v_q) * 0.35))))
			var v_kayip: float = (1.0 - v_q) * 100.0
			if (not J.truth(v_secim_pre)) and not v_istenmeyen:
				# eksiklik ayrica "secim uyumsuz" carpanini (x0,6) tetikler: oyuncuya GERCEK toplam kaybi goster
				v_kayip = (1.0 - max(2.0, floor((J.n(v_price) * 0.6) + 0.5)) / maxf(1.0, v_taban)) * 100.0
			game.effects.f_ftext(J.add(J.add(game.localization.f_T("EKSİK! -%"), floor(v_kayip + 0.5)), game.math_utils.yuzde_sonu()), J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0 - 12.0 * v_yazi_sira), J.getv(game.j_P, "bad"), {"life": 1.3})
			v_yazi_sira += 1
			J.method(game.j_SFX, "bad", [])
	v_secimOk = (not J.eq(J.getv(v_it, "kind"), "wrap") if not J.eq(J.getv(v_it, "kind"), "wrap") else game.f_secimUyuyor(v_it, v_ord))
	if (not J.truth(v_secimOk)):
		v_price = max(2.0, floor((v_price * 0.6) + 0.5))
		v_q = min(v_q, 0.75)
		J.setv(v_c, "mad", true)
		J.setv(v_c, "madSebep", "secim")
		J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_SECIM))
		J.setv(v_c, "lineT", 1.9)
		J.setv(v_c, "patience", max(0.05, (J.getv(v_c, "patience") - 0.18)))
		if v_istenmeyen or not J.eq(J.getv(v_it, "kind"), "wrap") or v_yazi_sira == 0:
			game.effects.f_ftext(game.localization.f_T("İSTEDİĞİ GİBİ DEĞİL!"), J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0 - 12.0 * v_yazi_sira), J.getv(game.j_P, "bad"), {"life": 1.3})
			v_yazi_sira += 1
		J.method(game.j_SFX, "bad", [])
	if (not J.truth(v_sauceOk)):
		v_price = max(2.0, floor((v_price * 0.65) + 0.5))
		v_q = min(v_q, 0.8)
		J.setv(v_c, "mad", true)
		J.setv(v_c, "madSebep", "sos")
		J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_SAUCE))
		J.setv(v_c, "lineT", 1.9)
		J.setv(v_c, "patience", max(0.05, (J.getv(v_c, "patience") - 0.18)))
		game.effects.f_ftext("SOS YANLIŞ!", J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0 - 12.0 * v_yazi_sira), J.getv(game.j_P, "bad"), {"life": 1.3})
		v_yazi_sira += 1
		J.method(game.j_SFX, "bad", [])
	game.seri_system.note_issue(v_c, v_it, v_ord, J.n(v_q), J.truth(v_sauceOk), v_istenmeyen)
	# Baba'nin Defteri: adiyla istenen tarif dogru sos + dogru malzeme + tam kalite teslim edilirse prim, ustalik sayaci
	if J.eq(J.getv(v_it, "kind"), "wrap") and v_ord is Dictionary and v_ord.has("tarif") and J.truth(v_sauceOk) and J.truth(v_secimOk) and J.ge(v_q, 0.99) and not J.truth(J.getv(v_c, "homeless")):
		v_price = game.tarif_system.f_odul(str(v_ord.tarif), J.n(v_price), v_c)
	if J.truth(J.getv(v_c, "homeless")):
		v_price = 0.0
	# 12. tur sehir kurali (Tokyo): kusursuz teslim (tam kalite + istenen secim + dogru sos) fazla, kusurlu teslim eksik oder
	var v_tk: float = game.city_rules.f_teslimCarpani(J.ge(v_q, 0.99) and J.truth(v_secimOk) and J.truth(v_sauceOk))
	if v_tk != 1.0 and J.n(v_price) > 0.0:
		v_price = max(2.0, floor(J.n(v_price) * v_tk + 0.5))
	J.setv(v_c, "earn", J.add((J.getv(v_c, "earn") if J.truth(J.getv(v_c, "earn")) else 0.0), v_price))
	if J.eq(J.getv(v_it, "kind"), "wrap"):
		J.setv(J.getv(game.j_G, "stat"), "wraps", J.add(J.getv(J.getv(game.j_G, "stat"), "wraps"), 1.0))
	else:
		if J.eq(J.getv(v_it, "kind"), "plate"):
			J.setv(J.getv(game.j_G, "stat"), "isk", J.add(J.getv(J.getv(game.j_G, "stat"), "isk"), 1.0))
		else:
			if J.eq(J.getv(v_it, "kind"), "drink"):
				J.setv(J.getv(game.j_G, "stat"), "drinks", J.add(J.getv(J.getv(game.j_G, "stat"), "drinks"), 1.0))
			else:
				if J.eq(J.getv(v_it, "kind"), "fbox"):
					J.setv(J.getv(game.j_G, "stat"), "boxes", J.add(J.getv(J.getv(game.j_G, "stat"), "boxes"), 1.0))
				else:
					if J.eq(J.getv(v_it, "kind"), "sweet"):
						J.setv(J.getv(game.j_G, "stat"), "sweets", J.add(J.getv(J.getv(game.j_G, "stat"), "sweets"), 1.0))
	J.setv(game.j_G, "totalSold", J.add(J.getv(game.j_G, "totalSold"), 1.0))
	J.setv(game.j_G, "hand", null)
	game.effects.f_burst(J.getv(v_c, "x"), (J.getv(v_c, "y") - 26.0), (5.0 if J.lt(v_q, 0.99) else 8.0), ([J.getv(game.j_P, "warn"), "#fff"] if J.lt(v_q, 0.99) else [J.getv(game.j_P, "au0"), J.getv(game.j_P, "au1"), "#fff"]), {"spMax": 70.0, "up": 25.0, "sz": 2.0})
	if J.ge(v_q, 0.99):
		J.method(game.j_SFX, "serve", [])
	J.setv(v_c, "mood", ("angry" if J.lt(v_q, 0.99) else "happy"))
	v_all = true
	v_d = 0.0
	while J.lt(v_d, J.getv(J.getv(v_c, "done"), "length")):
		if (not J.truth(J.getv(J.getv(v_c, "done"), v_d))):
			v_all = false
		v_d = J.add(v_d, 1.0)
	if J.truth(v_all):
		game.customer_system.f_payCustomer(v_c)
	return null

# game.js:2325
func f_payCustomer(p_c: Variant = null) -> Variant:
	# This runs once per complete ticket, including multi-item and helper sales.
	game.kitchen.shift.service_finished()
	var v_val: Variant = null
	var v_tip: Variant = null
	var v_n: Variant = null
	var v_i: Variant = null
	var v_c: Variant = p_c
	if J.truth(J.getv(v_c, "homeless")):
		J.setv(v_c, "state", "served")
		J.setv(v_c, "servedAt", J.getv(v_c, "t"))
		J.setv(v_c, "mood", "happy")
		J.setv(v_c, "line", game.math_utils.f_pick(game.j_LINES_HOMELESS_OK))
		J.setv(v_c, "lineT", 2.6)
		J.setv(game.j_G, "luck", min(game.j_LUCK_MAX, J.add((J.getv(game.j_G, "luck") if J.truth(J.getv(game.j_G, "luck")) else 0.0), 1.0)))
		J.setv(J.getv(game.j_G, "stats"), "fed", J.add((J.getv(J.getv(game.j_G, "stats"), "fed") if J.truth(J.getv(J.getv(game.j_G, "stats"), "fed")) else 0.0), 1.0))
		J.method(game.j_SFX, "ding", [])
		J.method(game.j_SFX, "levelup", [])
		game.effects.f_burst(J.getv(v_c, "x"), (J.getv(v_c, "y") - 30.0), 18.0, ["#e2483a", "#ff8a7a", "#ffffff"], {"spMax": 70.0, "up": 28.0, "type": "heart", "sz": 2.0})
		if game.gold.active and int(game.j_G.stats.fed)==1:
			game.session_system.f_say(game.gold.label("promise"))
			game.j_G.hintT=4.0
		game.effects.f_ftext("ŞANS +1", J.getv(v_c, "x"), (J.getv(v_c, "y") - 60.0), J.getv(game.j_P, "ok"), {"sc": 1.0, "life": 1.8})
		game.effects.f_flash(0.1, "#ffd7d0")
		game.save_system.f_saveAll()
		return null
	if game.firari_system.f_odemeKesildi(v_c): return null   # 28. tur: firari odemez, kosar (systems/customers/firari_system.gd)
	v_val = (J.getv(v_c, "earn") if J.truth(J.getv(v_c, "earn")) else 0.0)
	# Baba'nin Defteri: menu tarifi (dürüm + yan urunler) tam teslim edilince menu bonusu
	var v_mb: float = game.tarif_system.f_menuBonusu(v_c)
	if v_mb > 0.0 and J.n(v_val) > 0.0:
		var v_bonus: float = floor(J.n(v_val) * v_mb + 0.5)
		v_val = J.n(v_val) + v_bonus
		game.effects.f_ftext(str(game.localization.f_T("MENÜ BONUSU +$")) + str(game.math_utils.f_fmtMoney(v_bonus)), J.getv(v_c, "x"), (J.getv(v_c, "y") - 74.0), J.getv(game.j_P, "ok"), {"life": 1.7})
	# 15. tur: acele musteri odulu (systems/customers/acele_system.gd): hizli servis +%100, gec +%50; bahsis bunun uzerinden
	if J.truth(J.getv(v_c, "acele")) and not J.truth(J.getv(v_c, "mad")):
		var v_ao: float = game.acele_system.f_odul(v_c, J.n(v_val))
		v_val = J.n(v_val) + v_ao
		game.acele_system.f_odulVerildi(v_c, v_ao)
	# 16. tur: elestirmen odulu (systems/customers/elestirmen_system.gd): kusursuz teslimde satis degerinin +%150'si; bahsis bunun uzerinden
	var v_eo: float = game.elestirmen_system.f_odul(v_c, J.n(v_val))
	v_val = J.n(v_val) + v_eo
	v_tip = floor(((((v_val * 0.22) * game.math_utils.f_clamp(J.getv(v_c, "patience"), 0.0, 1.0)) * J.method(game.j_TUN, "havaBahsis", [game.j_G])) * (1.55 if J.truth(J.getv(v_c, "mac")) else 1.0)) + 0.5)
	v_tip = game.elestirmen_system.f_bahsis(J.n(v_tip))   # kalan gunun yorum etkisi (+%25 / -%25)
	v_tip = game.itibar_system.f_bahsis(J.n(v_tip))   # 17. tur: dukkan itibari (+-%12,5)
	v_tip = game.gold.adjust_tip(float(v_tip), v_c)
	game.itibar_system.f_ipucu()   # 17. tur: satir ilk gorundugunde bir kez aciklama
	# 15. tur: seri primi (systems/seri_system.gd) bahsisten SONRA eklenir; temiz teslimde zincir bu musteriyle uzar
	var v_sp: float = 0.0
	if not J.truth(J.getv(v_c, "mad")):
		v_sp = game.seri_system.f_prim(J.n(v_val), game.seri_system.f_sayi() + 1)
		v_val = J.n(v_val) + v_sp
	J.setv(v_c, "state", "served")
	J.setv(v_c, "servedAt", J.getv(v_c, "t"))
	J.setv(v_c, "mood", ("angry" if J.truth(J.getv(v_c, "mad")) else "served"))
	J.setv(v_c, "line", game.math_utils.f_pick((game.j_LINES_HAPPY if (not J.truth(J.getv(v_c, "mad"))) else (game.j_LINES_SECIM if J.eq(J.getv(v_c, "madSebep"), "secim") else (game.j_LINES_SAUCE if J.eq(J.getv(v_c, "madSebep"), "sos") else game.j_LINES_CHEAP)))))
	J.setv(v_c, "lineT", 1.8)
	J.setv(J.getv(game.j_G, "stat"), "earned", J.add(J.getv(J.getv(game.j_G, "stat"), "earned"), J.add(v_val, v_tip)))
	J.setv(J.getv(game.j_G, "stat"), "tips", J.add(J.getv(J.getv(game.j_G, "stat"), "tips"), v_tip))
	game.seri_system.f_teslimSonu(v_c, not J.truth(J.getv(v_c, "mad")), v_sp)
	game.elestirmen_system.f_yorumVer(v_c, v_eo)
	if J.gt(v_tip, (J.getv(J.getv(game.j_G, "stats"), "enBahsis") if J.truth(J.getv(J.getv(game.j_G, "stats"), "enBahsis")) else 0.0)):
		J.setv(J.getv(game.j_G, "stats"), "enBahsis", v_tip)
	if (J.truth(J.getv(v_c, "items")) and J.ge(J.getv(J.getv(v_c, "items"), "length"), 4.0)):
		J.setv(J.getv(game.j_G, "stats"), "buyukSiparis", J.add((J.getv(J.getv(game.j_G, "stats"), "buyukSiparis") if J.truth(J.getv(J.getv(game.j_G, "stats"), "buyukSiparis")) else 0.0), 1.0))
	game.event_system.f_addTrash(game.j_TRASH_PER_SALE)
	v_n = game.math_utils.f_clamp(floor((float(J.add(v_val, v_tip)) / float(10.0)) + 0.5), 1.0, 6.0)
	v_i = 0.0
	while J.lt(v_i, v_n):
		J.method(J.getv(game.j_G, "coins"), "push", [{"x": J.add(J.getv(v_c, "x"), game.math_utils.f_rnd((-J.n(14.0)), 14.0)), "y": (J.getv(v_c, "y") - 30.0), "vy": game.math_utils.f_rnd((-J.n(70.0)), (-J.n(40.0))), "vx": game.math_utils.f_rnd((-J.n(18.0)), 18.0), "v": game.payment_system.coin_share(int(J.add(v_val, v_tip)), int(v_n), int(v_i)), "t": game.math_utils.f_rnd(0.0, 3.0), "landed": 0.0, "life": 0.0, "ph": game.math_utils.f_rnd(0.0, 6.0)}])
		v_i = J.add(v_i, 1.0)
	J.method(game.j_SFX, "cash", [])
	game.effects.f_ftext(J.add("+$", game.math_utils.f_fmtMoney(J.add(v_val, v_tip))), J.getv(v_c, "x"), (J.getv(v_c, "y") - 46.0), J.getv(game.j_P, "au1"))
	game.effects.f_flash(0.08, "#ffe9a0")
	return null

func _closure_249(_args: Array, _captures: Dictionary = {}) -> Variant:
	return false
	return null

