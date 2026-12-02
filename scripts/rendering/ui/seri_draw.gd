# Seri gostergesi (birlesik surum, 15. tur): para plakasinin altinda, sag kenara hizali kucuk plaka (alev + "SERI xN" + prim %
# + siradaki esige ilerleme cubugu). Mantik ve sabitler: systems/seri_system.gd. Yalnizca oyun / mola sahnesinde cizilir;
# zincir 2'den kucukken gorunmez; zincir >= 3 iken koparsa kisa sure sonmus gri alev + "SERI BOZULDU" gosterilir.
extends "res://scripts/core/game_module.gd"

const TOP := 22.0     # para plakasi y 4..20; bunun hemen alti
const YUK := 15.0
# kademeye gore: [cerceve, sayi rengi, alev dis, alev orta, alev ic]
const KADEME: Array = [
	["rgba(255,170,80,.55)", "#ffc46a", "#e8651c", "#ff9a2a", "#ffe27a"],
	["#ff9a3a", "#ffd36a", "#ff5a1f", "#ffa02e", "#fff0a0"],
	["#ff6a2a", "#ffe27a", "#ff4a1a", "#ffb02e", "#ffffff"],
	["#ff4a3a", "#fff0a0", "#e8301a", "#ffc23a", "#ffffff"],
	["#ffd36a", "#ffffff", "#ff7a1a", "#ffd23a", "#ffffff"],
]

# 5x7 piksel alev; ucu t ile titrer. sondu: gri (zincir koptu)
func _alev(x: float, y: float, t: float, renk: Array, sondu: bool) -> void:
	var o: String = "#5c5c63" if sondu else renk[2]
	var m: String = "#7c7c84" if sondu else renk[3]
	var i: String = "#a4a4ac" if sondu else renk[4]
	var sal: float = 0.0 if sondu else float(int(floor(t * 9.0)) % 3)   # ucun titremesi (0..2)
	game.f_fr(x + 1.0, y + 1.0, 3.0, 2.0, o)
	game.f_fr(x, y + 3.0, 5.0, 3.0, o)
	game.f_fr(x + 1.0, y + 6.0, 3.0, 1.0, o)
	game.f_fr(x + 1.0, y + 3.0, 3.0, 3.0, m)
	game.f_fr(x + 2.0, y + 4.0, 1.0, 2.0, i)
	game.f_fr(x + 1.0 + sal, y, 1.0, 1.0, o if sondu else m)             # titreyen uc

func f_ciz(p_t: Variant, p_sag: Variant) -> void:
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (str(G.get("scene", "")) in ["play", "pause"]): return
	var S: Variant = game.seri_system
	var t: float = J.n(p_t)
	var sag: float = J.n(p_sag)
	var seri: int = S.f_sayi()
	var kirik: Dictionary = S.f_kirik()
	var sondu := false
	if seri < S.GOSTER:
		if kirik.is_empty(): return
		sondu = true
	var kad: int = clampi(S.f_kademe(seri), 0, KADEME.size() - 1)
	var renk: Array = KADEME[kad]
	var etiket: String = str(game.localization.f_T("SERİ BOZULDU" if sondu else "SERİ"))
	var sayi: String = "" if sondu else "x" + str(seri)
	var oran: float = 0.0 if sondu else S.f_oran(seri)
	var yuzde: String = ("+" + str(int(floorf(oran * 100.0 + 0.5))) + "%") if oran > 0.0 else ""
	var lw: float = J.n(game.f_textW(etiket))
	var nw: float = J.n(game.f_textW(sayi, 1.0, true)) if sayi != "" else 0.0
	var yw: float = J.n(game.f_textW(yuzde, 1.0, true)) if yuzde != "" else 0.0
	var w: float = 4.0 + 5.0 + 3.0 + lw + 4.0
	if sayi != "": w += 3.0 + nw
	if yuzde != "": w += 3.0 + yw
	var x: float = sag - w
	var y: float = TOP
	var a: float = 1.0
	if sondu:
		var k: float = J.n(kirik["k"])
		x += floorf(sin(k * 40.0) * 2.0 * (1.0 - k))      # sarsinti
		a = 1.0 - k * k
	var pop: float = 0.0 if sondu else S.f_pop()
	J.setv(game.j_ctx, "globalAlpha", a)
	if pop > 0.0:
		J.setv(game.j_ctx, "globalAlpha", a * pop * 0.6)
		game.f_rrect(x - 2.0, y - 2.0, w + 4.0, YUK + 4.0, 5.0, renk[0])
		J.setv(game.j_ctx, "globalAlpha", a)
	game.f_rrect(x, y, w, YUK, 4.0, "rgba(30,20,16,.82)")
	game.f_rrectOut(x, y, w, YUK, 4.0, "#8a3a30" if sondu else renk[0])
	_alev(x + 4.0, y + 2.0 - floorf(pop * 1.0), t, renk, sondu)
	var tx: float = x + 4.0 + 5.0 + 3.0
	game.text_draw.f_txt(etiket, tx, y + 3.0, "#ff6a56" if sondu else "#d9c7a8")
	tx += lw + 3.0
	if sayi != "":
		game.text_draw.f_txt(sayi, tx, y + 3.0 - floorf(pop * 1.0), renk[1], {"mono": true})
		tx += nw + 3.0
	if yuzde != "":
		game.text_draw.f_txt(yuzde, tx, y + 3.0, J.getv(game.j_P, "ok"), {"mono": true})
	if not sondu:
		game.f_fr(x + 3.0, y + YUK - 3.0, w - 6.0, 1.0, "rgba(255,255,255,.14)")
		var dolu: float = floorf((w - 6.0) * S.f_ilerleme(seri))
		if dolu > 0.0: game.f_fr(x + 3.0, y + YUK - 3.0, dolu, 1.0, renk[1])
	J.setv(game.j_ctx, "globalAlpha", 1.0)

# ---- gun sonu karti: gun notu damgasi (S/A/B/C; mantik: seri_system.f_gunNotu) ----
const NOT_RENK := {"S": "#ffd36a", "A": "#7ddc6a", "B": "#6ab6ff", "C": "#e2605a"}
const NOT_T := 1.0    # kartta damga bu saniyede iner
const NOT_BOY := 22.0

# (x, y) = damganin sol ust kosesi (panelin sag ust kosesinde, ust kenara tasar); sceneT: gun sonu karti suresi
func f_gunNotu(p_x: Variant, p_y: Variant, p_t: Variant, p_sceneT: Variant) -> void:
	var nota: String = game.seri_system.f_gunNotu()
	if nota == "": return
	var k: float = clampf((J.n(p_sceneT) - NOT_T) / 0.3, 0.0, 1.0)
	if k <= 0.0: return
	var st: Variant = game.j_G.get("stat")
	if st is Dictionary and not st.has("notDamga"):
		st["notDamga"] = 1.0
		if nota == "S": J.method(game.j_SFX, "levelup", [])
		elif nota == "A": J.method(game.j_SFX, "ding", [])
	var renk: String = NOT_RENK[nota]
	var e: float = J.n(game.math_utils.f_easeOutBack(k))
	var boy: float = floorf(NOT_BOY * (1.8 - 0.8 * e) + 0.5)
	var x: float = J.n(p_x) + (NOT_BOY - boy) * 0.5
	var y: float = J.n(p_y) + (NOT_BOY - boy) * 0.5
	J.setv(game.j_ctx, "globalAlpha", k)
	game.f_rrect(x - 1.0, y - 1.0, boy + 2.0, boy + 2.0, 5.0, renk)
	game.f_rrect(x, y, boy, boy, 4.0, "#241a14")
	game.f_rrectOut(x + 1.0, y + 1.0, boy - 2.0, boy - 2.0, 3.0, renk)
	game.text_draw.f_txt(nota, x + boy * 0.5, y + (boy - 14.0) * 0.5 + 1.0, renk, {"align": "c", "sc": 2.0})
	if nota == "S" and k >= 1.0:
		# altin parilti: ust kenarda gezen kucuk haca
		var f: float = fmod(J.n(p_t) * 0.9, 1.0)
		var px: float = floorf(x + 2.0 + (boy - 5.0) * f)
		game.f_fr(px, y - 3.0, 1.0, 5.0, "#ffffff")
		game.f_fr(px - 2.0, y - 1.0, 5.0, 1.0, "#ffffff")
	J.setv(game.j_ctx, "globalAlpha", 1.0)

