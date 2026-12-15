# Street draw. See CODE_MAP.md.
extends "res://scripts/core/game_module.gd"

# Yakin kaldirimdaki cop kutusunun camin sol ucuna gore yeri. BIRLESIK (10.
# tur): 236'daydi; kapidaki sira son iki musteri yerinin arasina (Dukkani
# Buyut son seviyesinde de gorunen tek bosluk) dizildigi icin orta bolmeye
# alindi. HD cizim (remake_gorsel.f_hdYakinEsya) ayni sabiti kullanir.
const COP_X := 170.0

# art.js:1094
func f_drawStreetProps(p_t: Variant = null, p_lampOn: Variant = null) -> Variant:
	var v_M: Variant = null
	var v_gx: Variant = null
	var v_lx: Variant = null
	var v_ly: Variant = null
	var v_gI: Variant = null
	var v_bsx: Variant = null
	var v_bsy: Variant = null
	var v_pkx: Variant = null
	var v_pky: Variant = null
	var v_trx: Variant = null
	var v_try0: Variant = null
	var v_st: Variant = null
	var v_kirmizi: Variant = null
	var v_sari: Variant = null
	var v_yesil: Variant = null
	var v_hy: Variant = null
	var v_hc: Variant = null
	var v_pwx: Variant = null
	var v_t: Variant = p_t
	var v_lampOn: Variant = p_lampOn
	# REMAKE kancasi
	if game.f_hdSokakEsya(p_t, p_lampOn): return null
	v_M = game.street_background.f_stM()
	v_gx = J.getv(v_M, "gx")
	game.street_background.f_drawSokakAgaci(J.add(v_gx, 118.0), J.add(J.getv(v_M, "base"), 7.0), J.getv((game.city_system.f_sehirTema() if J.truth(game.city_system.f_sehirTema()) else {}), "agac"))
	v_lx = J.add(v_gx, 46.0)
	v_ly = J.add(J.getv(v_M, "base"), 8.0)
	game.f_fr((v_lx - 1.0), (v_ly - 34.0), 3.0, 34.0, "#4d545b")
	game.f_vl((v_lx - 1.0), (v_ly - 34.0), 34.0, "#6f777f")
	game.f_fr((v_lx - 3.0), (v_ly - 1.0), 7.0, 2.0, "#3d434a")
	game.f_ln(J.add(v_lx, 1.0), (v_ly - 34.0), J.add(v_lx, 7.0), (v_ly - 36.0), "#4d545b")
	game.f_fr(J.add(v_lx, 6.0), (v_ly - 37.0), 8.0, 3.0, "#5b636b")
	game.f_fr(J.add(v_lx, 7.0), (v_ly - 34.0), 6.0, 2.0, ("#ffe9a0" if J.truth(v_lampOn) else "#8f979f"))
	if J.truth(v_lampOn):
		J.setv(game.j_ctx, "globalAlpha", 0.22)
		v_gI = 0.0
		while J.lt(v_gI, 12.0):
			game.f_fr(((J.add(v_lx, 10.0) - 2.0) - v_gI), J.add((v_ly - 32.0), v_gI), J.add(4.0, (v_gI * 2.0)), 1.0, "#ffe9a0")
			v_gI = J.add(v_gI, 1.0)
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	v_bsx = J.add(v_gx, 150.0)
	v_bsy = J.add(J.getv(v_M, "base"), 8.0)
	game.f_fr(v_bsx, (v_bsy - 22.0), 2.0, 22.0, "#5a636b")
	game.f_fr(J.add(v_bsx, 30.0), (v_bsy - 22.0), 2.0, 22.0, "#5a636b")
	game.f_fr((v_bsx - 2.0), (v_bsy - 25.0), 36.0, 3.0, "#3f6fbd")
	game.f_hl((v_bsx - 2.0), (v_bsy - 25.0), 36.0, "#6f9ede")
	J.setv(game.j_ctx, "globalAlpha", 0.3)
	game.f_fr(J.add(v_bsx, 2.0), (v_bsy - 22.0), 28.0, 14.0, "#cfe4f2")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_fr(J.add(v_bsx, 8.0), (v_bsy - 20.0), 14.0, 8.0, "#2f4f6a")
	game.f_fr(J.add(v_bsx, 9.0), (v_bsy - 19.0), 12.0, 6.0, "#e8ecef")
	game.f_hl(J.add(v_bsx, 10.0), (v_bsy - 17.0), 10.0, "#3f6fbd")
	game.f_hl(J.add(v_bsx, 10.0), (v_bsy - 15.0), 7.0, "#8a9aa8")
	game.f_fr(J.add(v_bsx, 4.0), (v_bsy - 7.0), 24.0, 2.0, "#7a5a3a")
	game.f_hl(J.add(v_bsx, 4.0), (v_bsy - 7.0), 24.0, "#9a7a52")
	game.f_vl(J.add(v_bsx, 6.0), (v_bsy - 5.0), 5.0, "#5a4a32")
	game.f_vl(J.add(v_bsx, 25.0), (v_bsy - 5.0), 5.0, "#5a4a32")
	v_pkx = J.add(v_gx, 78.0)
	v_pky = J.add(J.getv(v_M, "base"), 8.0)
	game.street_background.f_drawSehirIkonu(v_pkx, v_pky, J.getv((game.city_system.f_sehirTema() if J.truth(game.city_system.f_sehirTema()) else {}), "ikon"), v_t)
	v_trx = J.add(v_gx, 224.0)
	v_try0 = J.add(J.getv(v_M, "base"), 8.0)
	game.f_fr((v_trx - 1.0), (v_try0 - 26.0), 3.0, 26.0, "#4d545b")
	game.f_fr((v_trx - 4.0), (v_try0 - 38.0), 9.0, 13.0, "#33383e")
	game.f_fr((v_trx - 3.0), (v_try0 - 37.0), 7.0, 11.0, "#454b52")
	v_st = J.getv(game.j_TLIGHT, "state")
	v_kirmizi = J.eq(v_st, "red")
	v_sari = J.eq(v_st, "yellow")
	v_yesil = J.eq(v_st, "green")
	game.f_disc(v_trx, (v_try0 - 34.0), 2.0, ("#e2483a" if J.truth(v_kirmizi) else "#5a2a26"))
	game.f_disc(v_trx, (v_try0 - 30.0), 2.0, ("#e0c23a" if J.truth(v_sari) else "#5a512a"))
	game.f_disc(v_trx, (v_try0 - 27.0), 2.0, ("#3fbf5a" if J.truth(v_yesil) else "#2a5a34"))
	v_hy = ((v_try0 - 34.0) if J.truth(v_kirmizi) else ((v_try0 - 30.0) if J.truth(v_sari) else (v_try0 - 27.0)))
	v_hc = ("#e2483a" if J.truth(v_kirmizi) else ("#e0c23a" if J.truth(v_sari) else "#3fbf5a"))
	J.setv(game.j_ctx, "globalAlpha", J.add(0.22, (0.1 * sin((v_t * 4.0)))))
	game.f_disc(v_trx, v_hy, 4.0, v_hc)
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	v_pwx = (v_trx - 30.0)
	game.f_fr((v_pwx - 1.0), (v_try0 - 16.0), 3.0, 16.0, "#4d545b")
	game.f_fr((v_pwx - 3.0), (v_try0 - 24.0), 7.0, 9.0, "#33383e")
	game.f_fr((v_pwx - 2.0), (v_try0 - 23.0), 5.0, 7.0, "#454b52")
	game.f_disc(v_pwx, (v_try0 - 21.0), 1.0, ("#3fbf5a" if J.truth(v_kirmizi) else "#2a5a34"))
	game.f_disc(v_pwx, (v_try0 - 18.0), 1.0, ("#5a2a26" if J.truth(v_kirmizi) else "#e2483a"))
	return null

# art.js:1158
func f_drawNearProps(p_t: Variant = null) -> Variant:
	var v_M: Variant = null
	var v_gx: Variant = null
	var v_pby: Variant = null
	var v_pbx: Variant = null
	var v_kx: Variant = null
	var v_kk: Variant = null
	var v_t: Variant = p_t
	# REMAKE kancasi
	if game.f_hdYakinEsya(): return null
	v_M = game.street_background.f_stM()
	v_gx = J.getv(v_M, "gx")
	v_pby = (J.add(J.getv(J.getv(game.j_LAY, "glass"), "y"), J.getv(J.getv(game.j_LAY, "glass"), "h")) - 1.0)
	v_pbx = J.add(v_gx, 90.0)
	J.setv(game.j_ctx, "globalAlpha", 0.28)
	game.f_ell(J.add(v_pbx, 7.0), v_pby, 11.0, 2.0, "#000")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_ring(v_pbx, (v_pby - 5.0), 4.0, "#2b3037")
	game.f_ring(J.add(v_pbx, 14.0), (v_pby - 5.0), 4.0, "#2b3037")
	game.f_px(v_pbx, (v_pby - 5.0), "#8f979f")
	game.f_px(J.add(v_pbx, 14.0), (v_pby - 5.0), "#8f979f")
	game.f_ln(v_pbx, (v_pby - 5.0), J.add(v_pbx, 6.0), (v_pby - 12.0), "#3f8a4a")
	game.f_ln(J.add(v_pbx, 6.0), (v_pby - 12.0), J.add(v_pbx, 14.0), (v_pby - 5.0), "#3f8a4a")
	game.f_ln(J.add(v_pbx, 6.0), (v_pby - 12.0), J.add(v_pbx, 2.0), (v_pby - 5.0), "#357a40")
	game.f_ln(J.add(v_pbx, 14.0), (v_pby - 5.0), J.add(v_pbx, 9.0), (v_pby - 5.0), "#357a40")
	game.f_fr(J.add(v_pbx, 4.0), (v_pby - 14.0), 4.0, 2.0, "#2b2018")
	game.f_ln(J.add(v_pbx, 12.0), (v_pby - 13.0), J.add(v_pbx, 17.0), (v_pby - 13.0), "#5a636b")
	game.f_vl(J.add(v_pbx, 14.0), (v_pby - 13.0), 8.0, "#5a636b")
	v_kx = J.add(v_gx, COP_X)
	J.setv(game.j_ctx, "globalAlpha", 0.28)
	game.f_ell(J.add(v_kx, 5.0), v_pby, 8.0, 2.0, "#000")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_fr(v_kx, (v_pby - 13.0), 11.0, 13.0, "#4f5a52")
	game.f_fr(J.add(v_kx, 1.0), (v_pby - 13.0), 9.0, 12.0, "#63705f")
	v_kk = 0.0
	while J.lt(v_kk, 3.0):
		game.f_vl(J.add(J.add(v_kx, 3.0), (v_kk * 3.0)), (v_pby - 11.0), 9.0, "#4f5a52")
		v_kk = J.add(v_kk, 1.0)
	game.f_fr((v_kx - 1.0), (v_pby - 15.0), 13.0, 3.0, "#3f4a44")
	game.f_hl((v_kx - 1.0), (v_pby - 15.0), 13.0, "#7c8a78")
	return null

# The street, branch windows and harbour use the same shift clock and glass.
func dusk() -> float:
	var state: Dictionary = game.j_G
	if state.scene not in ["play", "pause"] or not state.get("cfg"): return 0.0
	var duration := float(state.cfg.get("len", 0.0))
	if duration <= 0.0: return 0.0
	return clampf((0.55 - float(state.timeLeft) / duration) / 0.55, 0.0, 1.0)

func window_light(m: Dictionary, evening: float, rain: bool) -> void:
	if evening > 0.001:
		game.j_ctx.globalAlpha = evening * 0.4
		game.f_fr(m.gx, m.gy, m.gw, m.gh, "#ff8a3a")
		game.j_ctx.globalAlpha = evening * 0.2
		game.f_fr(m.gx, m.gy, m.gw, m.gh, "#3a2a5a")
	if rain:
		game.j_ctx.globalAlpha = 0.24
		game.f_fr(m.gx, m.gy, m.gw, m.gh, "#2a4a7a")
	elif game.weather_system.f_isKar():
		game.j_ctx.globalAlpha = 0.2
		game.f_fr(m.gx, m.gy, m.gw, m.gh, "#b8cde4")
	elif game.weather_system.f_isSicak():
		game.j_ctx.globalAlpha = 0.16
		game.f_fr(m.gx, m.gy, m.gw, m.gh, "#ffb64a")
	game.j_ctx.globalAlpha = 1.0

func precipitation(m: Dictionary, t: float, rain: bool) -> void:
	if rain:
		# Deterministic streaks and ripples share the same phase on every pane.
		for i in 40:
			var speed: float = 150.0 + game.f_hash1(i * 1.7) * 190.0
			var x: float = m.gx + fmod(game.f_hash1(i * 3.3) * m.gw + t * 26.0, m.gw)
			var y: float = m.gy + fmod(game.f_hash1(i * 7.9) * m.gh + t * speed, m.gh)
			var depth: float = game.f_hash1(i * 5.1)
			game.j_ctx.globalAlpha = 0.16 + depth * 0.26
			for j in range(4 + i % 5):
				game.f_px(roundf(x - j * 0.32), roundf(y + j), "#eaf6ff" if depth > 0.6 else "#bcd8e8")
		for i in 14:
			var phase := fmod(t * 1.9 + game.f_hash1(i * 2.3) * 5.0, 1.0)
			var x := roundf(m.gx + game.f_hash1(i * 4.7) * m.gw)
			var y := roundf(m.roadY + game.f_hash1(i * 8.1) * (m.curb2 - m.roadY))
			game.j_ctx.globalAlpha = (1.0 - phase) * 0.34
			game.f_ring(x, y, roundf(1.0 + phase * 3.0), "#cfe4f2")
			if phase < 0.35: game.f_px(x, y - 1.0, "#ffffff")
		game.j_ctx.globalAlpha = 0.12
		for i in 8:
			var x := roundf(m.gx + game.f_hash1(i * 6.1) * (m.gw - 14.0))
			var y := roundf(m.roadY + 4.0 + game.f_hash1(i * 3.9) * (m.roadH - 8.0))
			var w := 6.0 + roundf(sin(t * 3.0 + i) * 2.0) + (i % 4) * 3.0
			game.f_hl(x, y, w, "#8fb8d0")
		game.j_ctx.globalAlpha = 1.0
		game.weather_draw.f_drawCamDamla(t)
	game.weather_draw.f_drawKar(t)

# art.js:1874
func f_drawStreet(p_t: Variant = null, p_dayK: Variant = null, p_rainOn: Variant = null, p_courier: Variant = null, window_overlay := true) -> Variant:
	var _cells: Dictionary = {"M": [null], "actors": [null], "laneY": [null], "t": [p_t], "gx": [null], "gw": [null], "rainOn": [p_rainOn], "courier": [p_courier]}
	var v_gy: Variant = null
	var v_gh: Variant = null
	var v_hs: Variant = null
	var v_hy: Variant = null
	var v_kay: Variant = null
	var v_bi2: Variant = null
	var v_bsp: Variant = null
	var v_bu: Variant = null
	var v_bx2: Variant = null
	var v_by2: Variant = null
	var v_kanat: Variant = null
	var v_span: Variant = null
	var v_devriye: Variant = null
	var v_wi: Variant = null
	var v_wk: Variant = null
	var v_uw: Variant = null
	var v_wx: Variant = null
	var v_i: Variant = null
	var v_PK: Variant = null
	var v_ci2: Variant = null
	var v_aI: Variant = null
	var v_eskiKip: Variant = null
	var v_dayK: Variant = p_dayK
	_cells["M"][0] = game.street_background.f_stM()
	_cells["gx"][0] = J.getv(_cells["M"][0], "gx")
	v_gy = J.getv(_cells["M"][0], "gy")
	_cells["gw"][0] = J.getv(_cells["M"][0], "gw")
	v_gh = J.getv(_cells["M"][0], "gh")
	J.method(game.j_ctx, "save", [])
	J.method(game.j_ctx, "beginPath", [])
	J.method(game.j_ctx, "rect", [_cells["gx"][0], v_gy, _cells["gw"][0], v_gh])
	J.method(game.j_ctx, "clip", [])
	window_light(_cells["M"][0], v_dayK, p_rainOn)
	# 22. tur (kullanici: "arkaplandaki insanlar esyalarin ustunden yuruyormus gibi"): yayalar kaldirimin kenarinda (walkY 89) yuruyor,
	# sokak esyalari (direk, durak, agac govdesi, posta kutusu, isik) bir piksel onde (taban y 90) duruyor; yayalar ONCE cizilmeli ki
	# esyalar onlari ORTSUN (eskiden yayalar en son cizilip esyalarin UZERINDEN geciyordu). Salt cizim sirasi: oyun durumu / rastgele sayi ayni.
	v_span = J.add(_cells["gw"][0], 110.0)
	v_devriye = (game.progression_system.f_fermanSehri(game.j_G) if (not J.eq(J.kind(game.j_G), "undefined") and J.truth(J.getv(game.j_G, "ferman"))) else (J.getv(game.j_G, "ferman") if not J.eq(J.kind(game.j_G), "undefined") else not J.eq(J.kind(game.j_G), "undefined")))
	v_wi = 0.0
	while J.lt(v_wi, J.getv(game.j_WALKERS, "length")):
		v_wk = J.getv(game.j_WALKERS, v_wi)
		v_uw = fmod(J.n(J.add((float((_cells["t"][0] * J.getv(v_wk, "sp"))) / float(v_span)), J.getv(v_wk, "off"))), J.n(1.0))
		v_wx = (J.add((_cells["gx"][0] - 24.0), (v_uw * v_span)) if J.gt(J.getv(v_wk, "dir"), 0.0) else (J.add(J.add(_cells["gx"][0], _cells["gw"][0]), 24.0) - (v_uw * v_span)))
		if (J.truth(v_devriye) and (J.eq(v_wi, 1.0) or J.eq(v_wi, 3.0))):
			game.pedestrian_draw.f_drawAsker(v_wx, J.getv(_cells["M"][0], "walkY"), _cells["t"][0], J.getv(v_wk, "dir"), 0.0)
			game.pedestrian_draw.f_drawAsker((v_wx - (J.getv(v_wk, "dir") * 7.0)), J.getv(_cells["M"][0], "walkY"), _cells["t"][0], J.getv(v_wk, "dir"), 0.0)
		else:
			game.pedestrian_draw.f_drawPed(v_wx, J.getv(_cells["M"][0], "walkY"), J.getv(v_wk, "k"), J.getv(v_wk, "dir"), _cells["t"][0], 1.0, ((J.n(game.f_hash1(J.n(J.getv(v_wk, "k")) * 1.37)) < 0.8) if J.truth(_cells["rainOn"][0]) else _cells["rainOn"][0]))
		v_wi = J.add(v_wi, 1.0)
	game.street_draw.f_drawStreetProps(_cells["t"][0], (J.gt(v_dayK, 0.35) if J.gt(v_dayK, 0.35) else _cells["rainOn"][0]))
	if (J.eq(J.kind(J.ref(game.weather_system.f_isSicak, 0)), "function") and J.truth(game.weather_system.f_isSicak())):
		J.setv(game.j_ctx, "globalAlpha", 0.13)
		v_hs = 0.0
		while J.lt(v_hs, 7.0):
			v_hy = J.add(J.add(J.getv(_cells["M"][0], "roadY"), 3.0), (v_hs * max(2.0, (float((J.getv(_cells["M"][0], "roadH") - 6.0)) / float(7.0)))))
			v_kay = (sin(J.add((_cells["t"][0] * 1.7), (v_hs * 1.3))) * 7.0)
			game.f_hl(floor(J.add(J.add(_cells["gx"][0], 10.0), v_kay) + 0.5), floor(v_hy + 0.5), (_cells["gw"][0] - 26.0), "#fff0c0")
			v_hs = J.add(v_hs, 1.0)
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	if (not J.truth(_cells["rainOn"][0])):
		v_bi2 = 0.0
		while J.lt(v_bi2, 5.0):
			v_bsp = J.add(11.0, (fmod(J.n(v_bi2), J.n(3.0)) * 4.0))
			v_bu = fmod(J.n(J.add((float((_cells["t"][0] * v_bsp)) / float(J.add(_cells["gw"][0], 60.0))), (v_bi2 * 0.23))), J.n(1.0))
			v_bx2 = J.add((_cells["gx"][0] - 20.0), (v_bu * J.add(_cells["gw"][0], 40.0)))
			v_by2 = J.add(J.add(J.add(v_gy, 6.0), (sin(J.add((_cells["t"][0] * 1.4), (v_bi2 * 2.1))) * 3.0)), (fmod(J.n(v_bi2), J.n(3.0)) * 5.0))
			v_kanat = (1.0 if J.gt(sin(J.add((_cells["t"][0] * 9.0), (v_bi2 * 1.7))), 0.0) else (-J.n(1.0)))
			J.setv(game.j_ctx, "globalAlpha", 0.55)
			game.f_px(v_bx2, v_by2, "#4a5560")
			game.f_px((v_bx2 - 1.0), (v_by2 - v_kanat), "#4a5560")
			game.f_px(J.add(v_bx2, 1.0), (v_by2 - v_kanat), "#4a5560")
			J.setv(game.j_ctx, "globalAlpha", 1.0)
			v_bi2 = J.add(v_bi2, 1.0)
	_cells["laneY"][0] = [J.getv(_cells["M"][0], "farY"), J.getv(_cells["M"][0], "nearY")]
	_cells["actors"][0] = []
	game.traffic_system.f_trafGerek()
	v_i = 0.0
	while J.lt(v_i, J.getv(game.j_TRAF, "length")):
		J.invoke(game.street_actors._closure_57.bind({"218:M": _cells["M"], "218:actors": _cells["actors"], "218:laneY": _cells["laneY"], "218:t": _cells["t"]}), [J.getv(game.j_TRAF, v_i)])
		v_i = J.add(v_i, 1.0)
	v_PK = game.vehicle_draw.f_parkedKalip()
	game.traffic_system.f_updateBinek(_cells["t"][0], v_PK)
	if not J.eq(J.getv(game.j_KAR, "faz"), "yok"):
		J.invoke(game.street_actors._closure_59.bind({"218:M": _cells["M"], "218:gx": _cells["gx"], "218:gw": _cells["gw"], "218:actors": _cells["actors"], "218:t": _cells["t"]}), [])
	if not J.eq(J.getv(game.j_EJD, "faz"), "yok"):
		J.invoke(game.street_actors._closure_61.bind({"218:gx": _cells["gx"], "218:gw": _cells["gw"], "218:M": _cells["M"], "218:actors": _cells["actors"], "218:t": _cells["t"]}), [])
	if not J.eq(J.getv(game.j_SUP, "faz"), "yok"):
		J.invoke(game.street_actors._closure_63.bind({"218:gx": _cells["gx"], "218:gw": _cells["gw"], "218:M": _cells["M"], "218:actors": _cells["actors"], "218:t": _cells["t"]}), [])
	v_ci2 = 0.0
	while J.lt(v_ci2, J.getv(game.j_CROSSERS, "length")):
		J.invoke(game.street_actors._closure_65.bind({"218:M": _cells["M"], "218:gx": _cells["gx"], "218:actors": _cells["actors"], "218:t": _cells["t"], "218:rainOn": _cells["rainOn"]}), [J.getv(game.j_CROSSERS, v_ci2)])
		v_ci2 = J.add(v_ci2, 1.0)
	if (J.truth(_cells["courier"][0]) and J.gt(J.getv(_cells["courier"][0], "out"), 0.0)):
		J.invoke(game.street_actors._closure_67.bind({"218:courier": _cells["courier"], "218:M": _cells["M"], "218:gx": _cells["gx"], "218:gw": _cells["gw"], "218:actors": _cells["actors"], "218:t": _cells["t"]}), [])
	if ((not J.eq(J.kind(game.j_G), "undefined") and J.truth(J.getv(game.j_G, "kedi"))) and not J.eq(J.getv(J.getv(game.j_G, "kedi"), "faz"), "yok")):
		J.method(_cells["actors"][0], "push", [{"y": J.add(J.getv(_cells["M"][0], "curb2"), 2.0), "f": game.street_actors._closure_69.bind({"218:t": _cells["t"]})}])
	if (((not J.eq(J.kind(game.j_G), "undefined") and J.truth(J.getv(game.j_G, "gozcu"))) and J.truth(J.getv(game.j_G, "ferman"))) and (not J.truth(J.getv(J.getv(game.j_G, "ferman"), "kapandi")))):
		J.invoke(game.street_actors._closure_70.bind({"218:actors": _cells["actors"], "218:M": _cells["M"], "218:t": _cells["t"]}), [J.getv(game.j_G, "gozcu")])
	J.method(_cells["actors"][0], "sort", [game.street_actors._closure_72.bind({})])
	v_aI = 0.0
	while J.lt(v_aI, J.getv(_cells["actors"][0], "length")):
		J.method(J.getv(_cells["actors"][0], v_aI), "f", [])
		v_aI = J.add(v_aI, 1.0)
	game.street_draw.f_drawNearProps(_cells["t"][0])
	if J.truth(game.traffic_system.f_betonSehir()):
		v_eskiKip = J.getv(game.j_ctx, "globalCompositeOperation")
		J.setv(game.j_ctx, "globalCompositeOperation", "saturation")
		J.setv(game.j_ctx, "globalAlpha", 0.72)
		game.f_fr(_cells["gx"][0], v_gy, _cells["gw"][0], v_gh, "#808080")
		J.setv(game.j_ctx, "globalAlpha", 1.0)
		J.setv(game.j_ctx, "globalCompositeOperation", v_eskiKip)
		J.setv(game.j_ctx, "globalAlpha", 0.1)
		game.f_fr(_cells["gx"][0], v_gy, _cells["gw"][0], v_gh, "#9aa0a8")
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	precipitation(_cells["M"][0], p_t, p_rainOn)
	J.method(game.j_ctx, "restore", [])
	if not window_overlay: return null  # The rice counter has its own wooden window frame.
	if (not J.truth(game.j_WINOVER)):
		game.window_draw.f_bakeWinOver()
	J.method(game.j_ctx, "drawImage", [J.getv(game.j_WINOVER, "c"), (J.getv(J.getv(game.j_LAY, "win"), "x") - J.getv(game.j_WINOVER, "ox")), (J.getv(J.getv(game.j_LAY, "win"), "y") - J.getv(game.j_WINOVER, "oy"))])
	return null
