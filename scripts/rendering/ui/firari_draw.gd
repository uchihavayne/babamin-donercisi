# Firari musteri + sopa cizimi (28. tur; mantik: systems/customers/firari_system.gd).
# - duvardaki sopa (j_ST.sopa: sag ust duvar, iki kancada; firari varken altin nabiz + ok), eldeki sopa (imlecin yaninda; tiklayinca
#   sallanir, vurus izi + carpma yildizi), kosan firarinin hiz cizgileri + "!" + toz, bekleyen firarinin ter damlasi (ipucu),
#   vurulan firarinin donen yildizlari.
# - HD acikken de ayni mantik pikselleriyle cizilir (donme poligon dolgusu); yeni atlas parcasi YOK.
extends "res://scripts/core/game_module.gd"

const KONTUR := "#241608"
const KANCA := "#3a3f48"
const KANCA_A := "#7c8592"
const TAHTA := "#b57a3c"
const TAHTA_A := "#dca25a"
const TAHTA_K := "#7d4c22"
const SAP := "#a87238"
const BANT_K := "#c0281c"
const BANT_D := "#8e1c14"
const METAL := "#7f8590"
const METAL_A := "#cfd4de"

# ------------------------------------------------------------------ sopa govdesi (yerel koordinat: orijin = tutus noktasi, +y asagi, bas yukari)
func _sopa(ox: float, oy: float, aci: float, alfa: float = 1.0) -> void:
	var c: Variant = game.j_ctx
	J.method(c, "save", [])
	J.method(c, "translate", [ox, oy])
	J.method(c, "rotate", [aci])
	J.setv(c, "globalAlpha", alfa)
	# koyu kontur (her zeminde okunsun: beyaz tugla / kahverengi saclar)
	game.f_fr(-6.0, -39.0, 12.0, 19.0, KONTUR)
	game.f_fr(-4.0, -21.0, 8.0, 20.0, KONTUR)
	game.f_fr(-4.0, -3.0, 8.0, 18.0, KONTUR)
	# bas (varil)
	game.f_fr(-5.0, -38.0, 10.0, 17.0, TAHTA)
	game.f_fr(-5.0, -37.0, 2.0, 15.0, TAHTA_A)
	game.f_fr(-3.0, -37.0, 1.0, 15.0, "#cf9650")
	game.f_fr(3.0, -37.0, 2.0, 15.0, TAHTA_K)
	game.f_fr(-4.0, -39.0, 8.0, 1.0, "#c78c48")
	game.f_fr(-4.0, -21.0, 8.0, 1.0, TAHTA_K)
	game.f_px(0.0, -34.0, TAHTA_K)
	game.f_px(-1.0, -27.0, TAHTA_K)
	game.f_px(1.0, -30.0, TAHTA_A)
	game.f_px(1.0, -25.0, TAHTA_K)
	# metal bant + civiler
	game.f_fr(-5.0, -31.0, 10.0, 2.0, METAL)
	game.f_fr(-5.0, -31.0, 10.0, 1.0, METAL_A)
	game.f_px(-3.0, -30.0, "#3a3f48")
	game.f_px(2.0, -30.0, "#3a3f48")
	# daralma + sap
	game.f_fr(-3.0, -21.0, 6.0, 4.0, SAP)
	game.f_fr(-3.0, -21.0, 1.0, 4.0, TAHTA_A)
	game.f_fr(-3.0, -17.0, 5.0, 15.0, SAP)
	game.f_fr(-3.0, -17.0, 1.0, 15.0, TAHTA_A)
	game.f_fr(1.0, -17.0, 1.0, 15.0, TAHTA_K)
	# tutus bandi (kirmizi seritler)
	for i in 5:
		game.f_fr(-3.0, -2.0 + float(i) * 2.0, 5.0, 2.0, BANT_K if i % 2 == 0 else BANT_D)
	# kabza
	game.f_fr(-4.0, 8.0, 7.0, 4.0, TAHTA_K)
	game.f_fr(-4.0, 8.0, 7.0, 1.0, TAHTA)
	game.f_fr(-3.0, 12.0, 5.0, 1.0, "#5a3416")
	J.setv(c, "globalAlpha", 1.0)
	J.method(c, "restore", [])

# ------------------------------------------------------------------ duvardaki sopa
func _kanca_xy() -> Array:
	var s: Dictionary = game.j_ST.sopa
	return [float(s.x) + float(s.w) * 0.5, float(s.y)]

func f_sopaDuvar(t: Variant) -> void:
	if not game.firari_system.f_gorunur(): return
	var tt: float = J.n(t)
	var faz: String = str(game.firari_system.f_sopa().get("faz"))
	var k: Array = _kanca_xy()
	var cx: float = k[0]
	var y0: float = k[1]
	var aktif: bool = game.firari_system.f_aktif()
	var kacan: bool = not game.firari_system.f_kacanlar().is_empty()
	# duvar golgesi + iki demir kanca (sopa olmasa da kancalar durur)
	for ky in [y0 + 17.0, y0 + 40.0]:
		game.f_fr(cx - 5.0, ky, 10.0, 3.0, KANCA)
		game.f_hl(cx - 5.0, ky, 10.0, KANCA_A)
		game.f_px(cx - 4.0, ky + 1.0, "#cfd4de")
		game.f_px(cx + 3.0, ky + 1.0, "#cfd4de")
	if faz == "duvarda" or faz == "bekle":
		J.setv(game.j_ctx, "globalAlpha", 0.3)
		game.f_fr(cx - 3.0, y0 + 6.0, 9.0, 46.0, "#000000")   # duvara dusen golge (sagda / asagida)
		J.setv(game.j_ctx, "globalAlpha", 1.0)
		# hafif salinim (firari varken sopa kipirdar: "al beni")
		var sal: float = sin(tt * (11.0 if kacan else 3.0)) * (0.07 if kacan else 0.012) if aktif else 0.0
		_sopa(cx, y0 + 39.0 + 3.0, sal)
	else:
		# sopa elde: yerinde sönük iz
		J.setv(game.j_ctx, "globalAlpha", 0.22)
		game.f_fr(cx - 3.0, y0 + 6.0, 6.0, 46.0, "#000000")
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	# firari varken: altin nabiz + zıplayan ok
	if aktif and (faz == "duvarda" or faz == "bekle"):
		var s: Dictionary = game.j_ST.sopa
		var n: float = 0.5 + 0.5 * sin(tt * (9.0 if kacan else 3.2))
		J.setv(game.j_ctx, "globalAlpha", (0.35 + 0.5 * n) if kacan else (0.12 + 0.2 * n))
		game.f_rrectOut(float(s.x) - 1.0, float(s.y) - 1.0, float(s.w) + 2.0, float(s.h) + 2.0, 3.0, "#ffd257")
		J.setv(game.j_ctx, "globalAlpha", 1.0)
		if kacan:
			var by: float = y0 - 8.0 + absf(sin(tt * 7.0)) * 4.0
			game.f_fr(cx - 3.0, by, 7.0, 2.0, "#ffd257")
			game.f_fr(cx - 2.0, by + 2.0, 5.0, 2.0, "#ffd257")
			game.f_fr(cx - 1.0, by + 4.0, 3.0, 2.0, "#ffd257")
			game.f_px(cx, by + 6.0, "#ffd257")

# ------------------------------------------------------------------ eldeki sopa + vurus
# imlec konumu = BAS merkezi (vurus aninda). Tutus imlecin sag-altinda: pivot = imlec + (20, 22).
const PIV_DX := 20.0
const PIV_DY := 22.0
const ACI_VURUS := -0.73
const ACI_HAZIR := 0.12

func f_sopaEl(t: Variant) -> void:
	var sp: Dictionary = game.firari_system.f_sopa()
	var faz: String = str(sp.get("faz"))
	if faz != "elde" and faz != "vurus": return
	var tt: float = J.n(t)
	if faz == "elde":
		var px: float = J.n(game.j_IN.x)
		var py: float = J.n(game.j_IN.y)
		var bob: float = sin(tt * 6.0) * 0.07
		_sopa(px + PIV_DX, py + PIV_DY, ACI_HAZIR + bob)
		return
	# vurus: [0,0.3] iner (hizli), [0.3,0.65] carpma (titrer), [0.65,1] geri cekilip sonuyor
	var p: float = game.firari_system.f_vurusIlerleme()
	var px2: float = J.n(sp.get("x", 0.0))
	var py2: float = J.n(sp.get("y", 0.0))
	var aci: float
	var alfa := 1.0
	if p < 0.3:
		var u: float = p / 0.3
		aci = lerpf(ACI_HAZIR, ACI_VURUS, u * u)
		# hareket izi: bas yolunun arkasinda soluk yaylar
		for i in 4:
			var ui: float = maxf(0.0, u - 0.12 * float(i + 1))
			var ai: float = lerpf(ACI_HAZIR, ACI_VURUS, ui * ui)
			var hx: float = px2 + PIV_DX + sin(ai) * 30.0
			var hy: float = py2 + PIV_DY - cos(ai) * 30.0
			J.setv(game.j_ctx, "globalAlpha", 0.45 - 0.1 * float(i))
			game.f_disc(hx, hy, 3.0 - 0.5 * float(i), "#ffffff")
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	elif p < 0.65:
		aci = ACI_VURUS + sin((p - 0.3) * 60.0) * 0.05
	else:
		var u2: float = (p - 0.65) / 0.35
		aci = lerpf(ACI_VURUS, 0.5, u2 * u2)
		alfa = 1.0 - u2
	_sopa(px2 + PIV_DX, py2 + PIV_DY, aci, alfa)
	# carpma etkisi: sonuca gore
	if p >= 0.28 and p < 0.75:
		var q: float = (p - 0.28) / 0.47
		var sonuc: String = str(sp.get("sonuc"))
		if sonuc == "bos":
			# toz bulutu
			J.setv(game.j_ctx, "globalAlpha", 0.5 * (1.0 - q))
			game.f_disc(px2 - 4.0 - q * 6.0, py2 + 2.0, 2.0 + q * 3.0, "#e8dcc0")
			game.f_disc(px2 + 5.0 + q * 6.0, py2 + 3.0, 2.0 + q * 3.0, "#e8dcc0")
			J.setv(game.j_ctx, "globalAlpha", 1.0)
		else:
			_carpma(px2, py2, q, "#ffe27a" if sonuc == "yakala" else "#ff7a6a")

# carpma yildizi: 8 isinsal cizgi + merkez parlamasi
func _carpma(x: float, y: float, q: float, renk: String) -> void:
	var r0: float = 4.0 + q * 5.0
	var r1: float = 9.0 + q * 11.0
	J.setv(game.j_ctx, "globalAlpha", 1.0 - q)
	for i in 8:
		var a: float = float(i) * PI * 0.25 + 0.2
		var cx0: float = cos(a)
		var sy0: float = sin(a)
		for s in [0.0, 0.34, 0.68, 1.0]:
			var rr: float = lerpf(r0, r1, s)
			game.f_fr(floorf(x + cx0 * rr), floorf(y + sy0 * rr), 2.0 if s < 0.5 else 1.0, 2.0 if s < 0.5 else 1.0, renk if s < 0.7 else "#ffffff")
	game.f_disc(x, y, 5.0 * (1.0 - q) + 1.0, "#ffffff")
	game.f_disc(x, y, 3.0 * (1.0 - q) + 1.0, renk)
	J.setv(game.j_ctx, "globalAlpha", 1.0)

# ------------------------------------------------------------------ firari musteri ustu
func f_musteriUstu(t: Variant) -> void:
	var tt: float = J.n(t)
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (G.get("customers") is Array): return
	for c in G.customers:
		var durum: String = str(c.get("state"))
		if durum == "wait" and J.truth(c.get("firari")):
			_ter(c, tt)
		elif durum == "kac":
			_kosu(c, tt)
		elif durum == "sersem":
			_yildiz(c, tt)

# bekleyen firarinin ipucu: sicak damlasi (yan kasindan akar) - ince ama gorulebilir
func _ter(c: Dictionary, tt: float) -> void:
	var x: float = J.n(c.get("x", 0.0)) + 12.0
	var y: float = J.n(c.get("y", 0.0)) - 52.0
	var ph: float = fmod(tt * 0.9 + J.n(c.get("slot", 0.0)) * 0.37, 1.0)
	J.setv(game.j_ctx, "globalAlpha", clampf(1.5 - ph * 1.3, 0.0, 1.0))
	var yy: float = y + ph * 11.0
	game.f_fr(x - 1.0, yy + 1.0, 4.0, 4.0, "#1a3a5a")
	game.f_fr(x, yy, 2.0, 5.0, "#bfe6ff")
	game.f_fr(x - 1.0, yy + 2.0, 4.0, 2.0, "#bfe6ff")
	game.f_px(x, yy + 1.0, "#ffffff")
	game.f_fr(x, yy + 4.0, 2.0, 1.0, "#6aa8d6")
	J.setv(game.j_ctx, "globalAlpha", 1.0)

# kosan firari: ! rozeti, hiz cizgileri, toz, ter
func _kosu(c: Dictionary, tt: float) -> void:
	var x: float = J.n(c.get("x", 0.0))
	var y: float = J.n(c.get("y", 0.0))
	var yon: float = J.n(c.get("frDir", 1.0))
	var hiz: float = minf(1.0, J.n(c.get("frT", 0.0)) / game.firari_system.IVME_SN)
	# hiz cizgileri (arkada)
	for i in 4:
		var ph: float = fmod(tt * 5.0 + float(i) * 0.27, 1.0)
		var ly: float = y - 26.0 - float(i) * 9.0
		var len: float = 12.0 + ph * 14.0
		var lx: float = x - yon * (16.0 + ph * 14.0) - (len if yon > 0.0 else 0.0)
		J.setv(game.j_ctx, "globalAlpha", (1.0 - ph) * 0.85 * hiz)
		game.f_fr(floorf(lx), floorf(ly) + 2.0, floorf(len), 1.0, "#3a2a1c")
		game.f_fr(floorf(lx), floorf(ly), floorf(len), 2.0, "#fff6dc")
	# toz (ayak hizasinda, tezgah ustunde)
	for i in 4:
		var ag: float = fmod(tt * 4.0 + float(i) * 0.25, 1.0)
		J.setv(game.j_ctx, "globalAlpha", (1.0 - ag) * 0.5 * hiz)
		game.f_disc(x - yon * (10.0 + ag * 22.0), y - 12.0 - ag * 6.0, 1.0 + ag * 3.0, "#d8cdb2")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	# "!" rozeti: bastan yukarida, yanip soner
	if int(tt * 6.0) % 2 == 0:
		var rx: float = x - 4.0
		var ry: float = y - 82.0
		game.f_rrect(rx - 1.0, ry - 1.0, 10.0, 14.0, 2.0, "#5a0f0a")
		game.f_rrect(rx, ry, 8.0, 12.0, 2.0, "#e2332a")
		game.f_fr(rx + 3.0, ry + 2.0, 2.0, 5.0, "#ffffff")
		game.f_fr(rx + 3.0, ry + 8.0, 2.0, 2.0, "#ffffff")
	# ter damlalari (savrulan)
	var ph2: float = fmod(tt * 3.0, 1.0)
	J.setv(game.j_ctx, "globalAlpha", 1.0 - ph2)
	game.f_fr(x - yon * (10.0 + ph2 * 8.0), y - 50.0 - ph2 * 5.0, 2.0, 2.0, "#bfe6ff")
	J.setv(game.j_ctx, "globalAlpha", 1.0)

# vurulan: bas ustunde donen yildizlar
func _yildiz(c: Dictionary, tt: float) -> void:
	var x: float = J.n(c.get("x", 0.0))
	var y: float = J.n(c.get("y", 0.0)) - 56.0
	for i in 3:
		var a: float = tt * 8.0 + float(i) * 2.094
		var sx: float = x + cos(a) * 11.0
		var sy: float = y + sin(a) * 3.5
		if sin(a) < 0.0 and false: continue
		game.f_fr(sx - 1.0, sy, 3.0, 1.0, "#ffe27a")
		game.f_fr(sx, sy - 1.0, 1.0, 3.0, "#ffe27a")
		game.f_px(sx, sy, "#ffffff")
