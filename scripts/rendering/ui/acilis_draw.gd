# Acilis (AION GAME STUDIO) + ana menu sahnesi (29. tur). See CODE_MAP.md.
#
# Gorsel: assets/remake/acilis/ (art/acilis_taslak/sahne_ciz.py KODLA cizer; hazir gorsel / yapay zeka yok):
#   arka.png          960x540 baslik sahnesi (Bogaz'da gece: dukkan, vapur, cami, Galata, hilal); 480x270 cizilip 2 kat buyutulmus, sagdaki su kolonu dugmelere bos
#   dugme.png         kirmizi / koyu cerceve kaplamalari (sus + sade), 9 dilimli cizilir
#   aion.png          acilis ekrani logosu (saydam), aion_hale.png altin hale, aion_parilti.png parlatilmis kopya (suprinti)
# Yalniz HD + GPU tuvalinde cizilir (f_hazir). HD olmayan cizimde (headless testler, dokular yok) f_baslikCiz false doner ve
# title_draw.f_drawTitle eski baslik ekranini AYNEN cizer.
#
# Acilis: siyah -> AION logosu belirir (hale + parilti suprintisi + kisa jingle) -> solar -> baslik sahnesi siyahtan acilir,
# dugmeler sagdan kayar. Herhangi bir dokunma / tus acilisi atlatir. Yalniz uygulama basina BIR kez (bitti); --test, --acilissiz,
# ACILIS=0 ve tarayicida ?acilis=0 iken hic oynamaz (QA betikleri BASLA'ya dogrudan tiklayabilsin).
extends "res://scripts/core/game_module.gd"

const WebOrtam = preload("res://scripts/web_ortam.gd")
const KOK := "res://assets/remake/acilis/"

# ---- acilis zaman cizelgesi (sn, acilisin basindan)
const S_KARA := 0.5            # siyah bekleme
const S_LOGO := 1.4            # logonun belirme suresi (S_KARA'dan sonra)
const S_PARILTI := 2.1         # parilti suprintisi baslar
const S_PARILTI_SURE := 1.4
const S_SOLMA := 3.9           # logo solmaya baslar
const S_BITIS := 4.6           # acilis biter
const S_GIRDI_BEKLE := 0.3     # acilisin ilk 0,3 sn'sinde girdi atlatmaz (yanlis dokunus / cift tik)
const S_UI := 0.5              # bir dugme satirinin kayma suresi
const S_UI_ARA := 0.08         # satirlar arasi gecikme

# ---- menu kolonu (sagdaki su alani, mantik px)
const KOL_CX := 413.0
const KOL_W := 124.0
const KOL_SAG := 476.0         # kolonun en sag kenari (ekran 480)

# 9 dilimli kaplamalar (HD px): *_sade kaplamalarda kisa yan kapak; dikey kose yuksekligi her yerde
const SADE_KAPAK := 15
const KOSE_Y := 15

var kaplama := ""              # bos degil: interface_draw.f_button dugmeyi bu kaplamayla cizer
var kaplama_ikon := ""         # bos degil: etiket yerine bu simge
var kaplama_hafif := false     # soluk ton (secili olmayan secenek)
var bitti := false             # bu oturumda acilis oynadi / atlandi
var zorla := false             # testler / ekran araci: ortam ve test kipi ne olursa olsun acilis oynasin
var _t0 := -1.0                # acilisin basladigi an (-1: calismiyor)
var _t_son := -1.0
var _sahne_t0 := 0.0
var _sahne_sure := 0.0         # sahnenin siyahtan acilma suresi (0: aninda)
var _ui_gec := 0.0
var _ui_sure := 0.0
var _durum := 0                # 0 bilinmiyor, 1 hazir, 2 dokular yok
var _tex: Dictionary = {}
var _meta: Dictionary = {}
var _t := 0.0
var _jingle := false

# ------------------------------------------------------------------ yukleme / kapi
func f_hazir() -> bool:
	if not game.hd_gpu(): return false   # HD cizim acik + GPU tuvali (remake_gorsel.gd)
	if _durum == 0: _yukle()
	return _durum == 1

func _yukle() -> void:
	_durum = 2
	var yol := KOK + "acilis.json"
	if not FileAccess.file_exists(yol): return
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol))
	if not (v is Dictionary): return
	for ad in ["arka", "dugme", "aion", "aion_hale", "aion_parilti"]:
		var p: String = KOK + ad + ".png"
		if not ResourceLoader.exists(p): return
		var tex: Variant = load(p)
		if not (tex is Texture2D): return
		_tex[ad] = tex
	_meta = v
	_durum = 1

func _acilis_istenir() -> bool:
	if bitti: return false
	if zorla: return true
	if game.test_mode: return false
	return not WebOrtam.acilis_kapali()

# acilis suruyor mu (menu henuz yok)
func f_aktif() -> bool:
	return _t0 >= 0.0 and not bitti

# testler / ekran araci: acilisi bastan oynat (bir sonraki f_baslikCiz'da baslar)
func f_sifirla() -> void:
	bitti = false
	_t0 = -1.0
	_t_son = -1.0
	_jingle = false

func f_atla() -> void:
	if bitti: return
	bitti = true
	_t0 = -1.0
	_sahne_t0 = _t
	_sahne_sure = 0.45
	_ui_gec = 0.1
	_ui_sure = S_UI

# acilisin gecen suresi (sn); calismiyorsa -1
func f_gecen() -> float:
	return _t - _t0 if f_aktif() else -1.0

# ------------------------------------------------------------------ ana giris (title_draw.f_drawTitle)
# true: baslik ekrani (acilis / sahne / paneller / menu) cizildi; false: eski cizime dus
func f_baslikCiz(t: float) -> bool:
	if not f_hazir(): return false
	_t = t
	if _t_son < 0.0 or t - _t_son > 0.5:
		# baslik ekranina (yeniden) girildi
		var ilk: bool = not bitti
		_sahne_t0 = t
		if ilk and _acilis_istenir():
			_t0 = t
			_jingle = false
		elif ilk:
			bitti = true      # acilis kapali: sahne aninda, dugmeler aninda
			_sahne_sure = 0.0
			_ui_gec = 0.0
			_ui_sure = 0.0
		else:
			_sahne_sure = 0.4   # oyundan donus: kisa gecis
			_ui_gec = 0.0
			_ui_sure = 0.35
	_t_son = t
	if f_aktif():
		var e: float = t - _t0
		var girdi: bool = J.truth(J.getv(game.j_IN, "pressed")) or not game.j_IN.kp.is_empty() or Input.is_anything_pressed()
		if girdi and e >= S_GIRDI_BEKLE:
			J.setv(game.j_IN, "pressed", false)    # atlatan basis altindaki dugmeye ayrica basilmis sayilmaz
			game.j_IN.kp.clear()
			f_atla()
		elif e >= S_BITIS:
			bitti = true
			_t0 = -1.0
			_sahne_t0 = t
			_sahne_sure = 1.2
			_ui_gec = 0.7
			_ui_sure = S_UI
		else:
			f_logoEkrani(e)
			return true
	f_sahne(t)
	if J.truth(J.getv(game.j_BSP, "open")):
		game.achievement_draw.f_drawBasarimPanel(t)
	elif J.truth(J.getv(game.j_STATS, "open")):
		game.achievement_draw.f_drawStatsPanel(t)
	elif J.truth(J.getv(game.j_SESP, "open")):
		game.settings_draw.f_drawSesPanel(t)
	else:
		game.effects.f_psDraw()
		game.title_draw.f_drawTitleMenuYeni(t)
	if _sahne_sure > 0.0:
		var k: float = 1.0 - clampf((t - _sahne_t0) / _sahne_sure, 0.0, 1.0)
		if k > 0.0:
			var c: Variant = game.draw_context
			c.globalAlpha = k * k
			game.f_fr(0.0, 0.0, game.j_W, game.j_H, "#000")
			c.globalAlpha = 1.0
	return true

# ------------------------------------------------------------------ sahne
var shop_window
func f_sahne(t: float) -> void:
	game.draw_context.texture_hd(_tex["arka"], Rect2(0, 0, 960, 540), 0.0, 0.0)
	f_canli(t)
	if game.gold.active:
		if shop_window == null: shop_window = preload("res://scripts/gold/storefront.gd").new(game)
		shop_window.draw(t)

# deterministik sozde rastgele sayi [0,1): i. oge, k. ozellik (rastgele durumu kullanmaz: ayni zamanda ayni kare)
static func _h(i: int, k: int) -> float:
	return absf(fmod(sin(float(i) * 12.9898 + float(k) * 78.233) * 43758.5453, 1.0))

# canli sahne (hepsi HD, arka planin ustune; konumlar sahne_ciz.py'nin acilis.json "canli" listesinden): yildizlar parildar, karsi kiyi pencere isiklari
# nabiz atar / bir kismi sonup yanar, tentenin ip isiklari isil isil, ayin hale nefesi, suda isiltilar, arada bir kayan yildiz. Durumsuz (t'nin fonksiyonu).
func f_canli(t: float) -> void:
	var cl: Variant = _meta.get("canli")
	if not (cl is Dictionary): return
	var c: Variant = game.draw_context
	var a0: float = clampf(float(c.globalAlpha), 0.0, 1.0)
	# --- yildizlar: arada parlayip carpi seklinde isildar
	var yil: Array = cl.yildiz
	for i in yil.size():
		var p: float = pow(maxf(0.0, sin(t * (0.8 + _h(i, 2) * 1.5) + _h(i, 1) * TAU)), 3.0)
		if p < 0.15: continue
		var x: float = float(yil[i][0])
		var y: float = float(yil[i][1])
		var uz: float = 2.0 + floorf(p * 3.0)
		c.globalAlpha = a0 * p
		c.rect_hd(x - uz, y, uz * 2.0 + 1.0, 1.0, Color(1.0, 0.97, 0.85))
		c.rect_hd(x, y - uz, 1.0, uz * 2.0 + 1.0, Color(1.0, 0.97, 0.85))
		c.globalAlpha = a0 * p * 0.5
		c.rect_hd(x - 1.0, y - 1.0, 3.0, 3.0, Color(1.0, 0.95, 0.8))
	# --- karsi kiyi / siluet pencere isiklari: nabiz; "kapanir" olanlar ~14 sn'de bir kisa sure sonup tekrar yanar
	var isik: Array = cl.isik
	for i in isik.size():
		var s: Array = isik[i]
		var x: float = float(s[0])
		var y: float = float(s[1])
		var w: float = float(s[2])
		var h: float = float(s[3])
		if int(s[4]) == 1 and fmod(t * 0.07 + _h(i, 5), 1.0) < 0.16:
			var cc: int = int(s[5])
			c.globalAlpha = a0 * 0.9
			c.rect_hd(x, y, w, h, Color8((cc >> 16) & 255, (cc >> 8) & 255, cc & 255))
			continue
		var p2: float = 0.5 + 0.5 * sin(t * (0.5 + _h(i, 3) * 1.3) + _h(i, 4) * TAU)
		c.globalAlpha = a0 * (0.08 + 0.34 * p2)
		c.rect_hd(x, y, w, h, Color(1.0, 0.95, 0.72))
	# --- tentenin alti ip isiklari: yumusak sicak hale (mantik px)
	var amp: Array = cl.ampul
	for i in amp.size():
		var p3: float = 0.82 + 0.18 * sin(t * 1.9 + float(i) * 1.3)
		for k in 3:
			c.globalAlpha = a0 * p3 * (0.05 + 0.025 * float(k))
			game.f_disc(float(amp[i][0]) / 2.0, float(amp[i][1]) / 2.0, 9.0 - 3.0 * float(k), "#ffcf6a")
	# --- ay: yavas nefes alan hale
	var ay: float = 0.75 + 0.25 * sin(t * 1.05)
	var ay_yer: Array = cl.get("ay", [318, 34])          # mantik px
	for k in 3:
		c.globalAlpha = a0 * ay * (0.022 + 0.012 * float(k))
		game.f_disc(float(ay_yer[0]), float(ay_yer[1]), 24.0 - 5.5 * float(k), "#ffe9a0")
	# --- su: kisa isiltilar (acilis.json "su": gorunen su dikdortgenleri, HD px [x0, y0, x1, y1])
	var su: Array = cl.get("su", [[440, 214, 676, 440]])
	for i in 44:
		var u: float = fmod(t / (1.7 + _h(i, 6) * 2.6) + _h(i, 7), 1.0)
		var p4: float = sin(u * PI)
		p4 = p4 * p4 * p4
		if p4 < 0.12: continue
		var sr: Array = su[int(_h(i, 8) * float(su.size())) % su.size()]
		var y2: float = float(sr[1]) + _h(i, 9) * (float(sr[3]) - float(sr[1]))
		var x2: float = float(sr[0]) + _h(i, 10) * (float(sr[2]) - float(sr[0]))
		c.globalAlpha = a0 * p4 * 0.85
		c.rect_hd(x2, y2, 2.0 + floorf(_h(i, 11) * 3.0), 1.0, Color(0.85, 0.92, 1.0))
	# --- kayan yildiz: 13 sn'de bir, gokyuzunun bos bolgesinde (acilis.json "kayan": [x0, x1, y0, y1] HD px)
	var kk: int = int(floor(t / 13.0))
	var uk: float = (t - float(kk) * 13.0 - 5.0) / 0.85
	if uk >= 0.0 and uk <= 1.0:
		var ky: Array = cl.get("kayan", [440, 700, 12, 60])
		var hx: float = float(ky[0]) + _h(kk, 20) * (float(ky[1]) - float(ky[0])) - 110.0 * uk
		var hy: float = float(ky[2]) + _h(kk, 21) * (float(ky[3]) - float(ky[2])) + 48.0 * uk
		var sol: float = sin(uk * PI)
		for j in 14:
			c.globalAlpha = a0 * sol * pow(1.0 - float(j) / 14.0, 1.5)
			c.rect_hd(hx + 2.3 * float(j), hy - 1.0 * float(j), 2.0, 1.0, Color(1.0, 0.97, 0.85))
	c.globalAlpha = a0

# ------------------------------------------------------------------ AION acilis ekrani
func f_logoEkrani(e: float) -> void:
	var c: Variant = game.draw_context
	game.f_fr(0.0, 0.0, game.j_W, game.j_H, "#07050c")
	var a_logo: float = clampf((e - S_KARA) / S_LOGO, 0.0, 1.0)
	a_logo = a_logo * a_logo * (3.0 - 2.0 * a_logo)
	var sol: float = 1.0 - clampf((e - S_SOLMA) / (S_BITIS - S_SOLMA), 0.0, 1.0)
	var a: float = a_logo * sol
	if a <= 0.0: return
	var gw: int = _tex["aion"].get_width()
	var gh: int = _tex["aion"].get_height()
	var lw: float = float(gw) / 2.0
	var lh: float = float(gh) / 2.0
	var pay: float = float(_meta.aion.pay) / 2.0
	var lx: float = (float(game.j_W) - lw) / 2.0
	var ly: float = (float(game.j_H) - lh) / 2.0 - 4.0
	f_toz(e, a)
	# hale: yavasca nabiz atar
	var nabiz: float = 0.62 + 0.18 * sin(e * 2.6)
	c.texture_hd(_tex["aion_hale"], Rect2(0, 0, _tex["aion_hale"].get_width(), _tex["aion_hale"].get_height()), lx - pay, ly - pay, a * nabiz)
	c.texture_hd(_tex["aion"], Rect2(0, 0, gw, gh), lx, ly, a)
	# parilti suprintisi: parlatilmis kopya, dikey dilimlerle yumusak bir bantta soldan saga
	var p: float = (e - S_PARILTI) / S_PARILTI_SURE
	if p > -0.1 and p < 1.15:
		var merkez: float = lerpf(-90.0, float(gw) + 90.0, clampf(p, 0.0, 1.0))
		var yar := 84.0
		var x := maxf(0.0, merkez - yar)
		var son := minf(float(gw), merkez + yar)
		var d := 6.0
		while x < son:
			var u: float = (x + d * 0.5 - merkez) / yar
			var w: float = cos(clampf(u, -1.0, 1.0) * PI * 0.5)
			var wa: float = a * 0.9 * w * w
			if wa > 0.01:
				c.texture_hd(_tex["aion_parilti"], Rect2(x, 0, minf(d, float(gw) - x), gh), lx + x / 2.0, ly, wa)
			x += d
	if not _jingle and e >= S_KARA + 0.35:
		_jingle = true
		if game.j_SFX.has("aion"): J.method(game.j_SFX, "aion", [])
	f_isiltilar(e, lx, ly, lw, lh, a)

# yukari suzulen kucuk altin tozlari (sabit desen; rastgele yok)
func f_toz(e: float, a: float) -> void:
	var c: Variant = game.draw_context
	for i in 26:
		var h1: float = fmod(float(i) * 0.6180339 + 0.13, 1.0)
		var h2: float = fmod(float(i) * 0.7548777 + 0.41, 1.0)
		var h3: float = fmod(float(i) * 0.5698403 + 0.77, 1.0)
		var hiz: float = 7.0 + 9.0 * h2
		var y: float = float(game.j_H) + 4.0 - fmod(e * hiz + h3 * 300.0, float(game.j_H) + 8.0)
		var x: float = floorf(h1 * float(game.j_W) + sin(e * 0.8 + float(i)) * 3.0)
		var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(e * (1.5 + h2 * 2.0) + float(i) * 1.7))
		c.globalAlpha = clampf(a * tw * 0.55, 0.0, 1.0)
		game.f_fr(x, floorf(y), 1.0, 1.0, "#ffd88a")
	c.globalAlpha = 1.0

# logonun altin kenarlarinda dort yonlu kucuk isiltilar
const ISILTI := [[0.46, 0.06, 0.0], [0.07, 0.62, 0.9], [0.93, 0.63, 1.7], [0.30, 0.52, 2.4], [0.70, 0.52, 3.1], [0.50, 0.90, 3.9], [0.18, 0.88, 4.6], [0.82, 0.90, 5.3]]
func f_isiltilar(e: float, lx: float, ly: float, lw: float, lh: float, a: float) -> void:
	var c: Variant = game.draw_context
	var liste: Array = _meta.aion.get("isilti", ISILTI)     # acilis.json: logonun altin kenarlarindaki yerler (logo kutusuna oranli)
	for s in liste:
		var ph: float = e * 1.7 + float(s[2]) * 1.9
		var k: float = pow(maxf(0.0, sin(ph)), 6.0) * a
		if k < 0.08: continue
		var px: float = floorf(lx + float(s[0]) * lw)
		var py: float = floorf(ly + float(s[1]) * lh)
		var r: float = 1.0 + floorf(k * 3.0)
		c.globalAlpha = clampf(k, 0.0, 1.0)
		game.f_fr(px - r, py, r * 2.0 + 1.0, 1.0, "#fff3c4")
		game.f_fr(px, py - r, 1.0, r * 2.0 + 1.0, "#fff3c4")
		c.globalAlpha = clampf(k * 0.5, 0.0, 1.0)
		game.f_fr(px - r - 1.0, py, 1.0, 1.0, "#ffd36a")
		game.f_fr(px + r + 1.0, py, 1.0, 1.0, "#ffd36a")
		c.globalAlpha = 1.0

# ------------------------------------------------------------------ dugme kaplamasi
# ad: kirmizi / kirmizi_sade / koyu / koyu_sade. Yatay: sol kapak + gerilen orta sutun + sag kapak; yukseklik dogal degilse
# ayrica ust / alt kose bantlari (9 dilim). HD piksel izgarasina tam oturur.
func f_dilim(ad: String, x: float, y: float, w: float, h: float, renk: Color = Color.WHITE, alpha: float = 1.0) -> void:
	var c: Variant = game.draw_context
	var d: Array = _meta.dugme[ad]
	var tex: Texture2D = _tex["dugme"]
	var sx: int = int(d[0])
	var sy: int = int(d[1])
	var sw: int = int(d[2])
	var sh: int = int(d[3])
	var kap: int = SADE_KAPAK if ad.ends_with("_sade") else int(d[4])
	var kw: float = float(kap) / 2.0
	var orta: int = sx + sw / 2
	if absf(h * 2.0 - float(sh)) < 0.5:
		# dogal yukseklik: yalniz yatay uzatma
		if absf(w * 2.0 - float(sw)) < 0.5:
			c.texture_hd(tex, Rect2(sx, sy, sw, sh), x, y, alpha, false, renk)
			return
		c.texture_hd(tex, Rect2(sx, sy, kap, sh), x, y, alpha, false, renk)
		c.texture_hd(tex, Rect2(sx + sw - kap, sy, kap, sh), x + w - kw, y, alpha, false, renk)
		if w - 2.0 * kw > 0.0:
			c.texture_hd_rect(tex, Rect2(orta, sy, 1, sh), x + kw, y, w - 2.0 * kw, h, alpha, renk)
		return
	var kv: int = KOSE_Y
	var kh: float = float(kv) / 2.0
	c.texture_hd(tex, Rect2(sx, sy, kap, kv), x, y, alpha, false, renk)
	c.texture_hd(tex, Rect2(sx + sw - kap, sy, kap, kv), x + w - kw, y, alpha, false, renk)
	c.texture_hd(tex, Rect2(sx, sy + sh - kv, kap, kv), x, y + h - kh, alpha, false, renk)
	c.texture_hd(tex, Rect2(sx + sw - kap, sy + sh - kv, kap, kv), x + w - kw, y + h - kh, alpha, false, renk)
	var ic: float = w - 2.0 * kw
	var ih: float = h - 2.0 * kh
	if ic > 0.0:
		c.texture_hd_rect(tex, Rect2(orta, sy, 1, kv), x + kw, y, ic, kh, alpha, renk)
		c.texture_hd_rect(tex, Rect2(orta, sy + sh - kv, 1, kv), x + kw, y + h - kh, ic, kh, alpha, renk)
	if ih > 0.0:
		c.texture_hd_rect(tex, Rect2(sx, sy + kv, kap, sh - 2 * kv), x, y + kh, kw, ih, alpha, renk)
		c.texture_hd_rect(tex, Rect2(sx + sw - kap, sy + kv, kap, sh - 2 * kv), x + w - kw, y + kh, kw, ih, alpha, renk)
		if ic > 0.0:
			c.texture_hd_rect(tex, Rect2(orta, sy + kv, 1, sh - 2 * kv), x + kw, y + kh, ic, ih, alpha, renk)

func f_dogalGenislik(ad: String) -> float:
	return float(_meta.dugme[ad][2]) / 2.0

func f_dogalYukseklik(ad: String) -> float:
	return float(_meta.dugme[ad][3]) / 2.0

# interface_draw.f_button kancasi: dugmeyi kaplamayla cizer (true: cizildi)
func kaplama_ciz(x: float, y: float, w: float, h: float, label: Variant, over: bool, off: float, hot: bool) -> bool:
	if kaplama == "" or _durum != 1: return false
	var par := 1.0
	if over: par = 1.2 if off == 0.0 else 1.06
	elif hot: par = 1.0 + 0.07 * (0.5 + 0.5 * sin(_t * 6.0))
	if kaplama_hafif: par *= 0.8
	f_dilim(kaplama, x, y + off, w, h, Color(par, par, par))
	if kaplama_ikon != "":
		f_ikon(kaplama_ikon, x + w / 2.0, y + off + h / 2.0, over)
		var izle: Variant = game.text_draw.izle
		if izle != null and not izle.is_empty(): izle[izle.size() - 1]["ikon"] = true   # yazi tasmasi testi: simge dugmesinin etiketi cizilmez
	else:
		var s: String = str(game.localization.f_T(label))
		var ic: float = w - float(SADE_KAPAK) + 2.0
		var sc := 1.0
		if h >= 30.0 and float(game.f_textW(s)) * 2.0 <= ic: sc = 2.0
		var ty: float = y + off + floorf((h - 8.0 * sc) / 2.0)
		var col := "#fbe9b8" if not kaplama_hafif else "#c9b894"
		game.text_draw.f_txt(s, x + w / 2.0, ty, col, {"align": "c", "outline": "#2a1006", "sc": sc, "maxw": ic})
	return true

# dugme cizdirir (kaplamali) ve basildi mi dondurur. dogrudan: platform_game.f_button (kumanda hedefi kaydi) atlanir, cagiran kaydeder
func f_dugme(x: float, y: float, w: float, h: float, label: String, tur: String, hot: bool = false, ikon: String = "", hafif: bool = false, dogrudan: bool = false) -> bool:
	kaplama = tur
	kaplama_ikon = ikon
	kaplama_hafif = hafif
	var r: bool
	if dogrudan: r = J.truth(game.interface_draw.f_button(x, y, w, h, label, "#b02820", hot))
	else: r = J.truth(game.f_button(x, y, w, h, label, "#b02820", hot))
	kaplama = ""
	kaplama_ikon = ""
	kaplama_hafif = false
	return r

# ---- simgeler (mantik piksel, '#' dolu): etiketsiz dugmeler icin
const IKONLAR := {
	"ses": ["...#.......", "..##...#...", "####....#..", "####..#..#.", "####..#..#.", "####..#..#.", "####....#..", "..##...#...", "...#......."],
	"rekor": ["#########", "#.#####.#", "#.#####.#", ".#######.", "..#####..", "...###...", "....#....", "....#....", "..#####.."],
	"basarim": ["....#....", "....#....", "...###...", "#########", ".#######.", "..#####..", "..#####..", ".##...##.", ".#.....#."],
	"tam": ["###...###", "#.......#", "#.......#", ".........", ".........", ".........", "#.......#", "#.......#", "###...###"],
	"pencere": [".........", "..##.##..", "..#...#..", ".........", ".........", ".........", "..#...#..", "..##.##..", "........."],
}
func f_ikon(ad: String, cx: float, cy: float, over: bool) -> void:
	var ic: Array = IKONLAR.get(ad, [])
	if ic.is_empty(): return
	var c: Variant = game.draw_context
	var w: int = String(ic[0]).length()
	var h: int = ic.size()
	var x0: float = floorf(cx - float(w) / 2.0)
	var y0: float = floorf(cy - float(h) / 2.0)
	var col := "#fff1c6" if over else "#f2d98f"
	var a0: float = clampf(float(c.globalAlpha), 0.0, 1.0)
	for gecis in 2:
		c.globalAlpha = a0 * (0.7 if gecis == 0 else 1.0)
		for r in h:
			var s: String = ic[r]
			var bas := -1
			for k in range(w + 1):
				var acik: bool = k < w and s[k] == "#"
				if acik and bas < 0: bas = k
				elif not acik and bas >= 0:
					if gecis == 0: game.f_fr(x0 + bas, y0 + r + 1.0, float(k - bas), 1.0, "#140802")
					else: game.f_fr(x0 + bas, y0 + r, float(k - bas), 1.0, col)
					bas = -1
	c.globalAlpha = a0

# kilitli SERBEST dugmesinin yuzu: asma kilit + etiket, birlikte ortalanir (kaplama f_dugme ile ayri cizilir)
func f_kilitYuz(x: float, y: float, w: float, h: float) -> void:
	var s: String = str(game.localization.f_T("SERBEST"))
	var tw: float = float(game.f_textW(s))
	var gx: float = x + floorf((w - (7.0 + 4.0 + tw)) / 2.0)   # grup: kilit (7) + bosluk (4) + etiket
	var py: float = y + floorf((h - 9.0) / 2.0)
	game.f_fr(gx + 2.0, py, 3.0, 1.0, "#d6cdbd")           # kulp: ust
	game.f_fr(gx + 1.0, py + 1.0, 1.0, 3.0, "#d6cdbd")     # kulp: sol
	game.f_fr(gx + 5.0, py + 1.0, 1.0, 3.0, "#d6cdbd")     # kulp: sag
	game.f_fr(gx, py + 4.0, 7.0, 5.0, "#e0b341")           # govde
	game.f_fr(gx, py + 8.0, 7.0, 1.0, "#a67d1e")           # govde: alt golge
	game.f_fr(gx + 3.0, py + 5.0, 1.0, 2.0, "#4a3510")     # anahtar deligi
	game.text_draw.f_txt(s, gx + 11.0 + floorf(tw / 2.0), y + floorf((h - 8.0) / 2.0), "#a89a86", {"align": "c", "outline": "#1a0c06"})

# ------------------------------------------------------------------ yardimcilar
# menu girisi: dugme satirlari sagdan kayar (satir 0 = en ust). Dondurur [x_kayma, alfa]
func f_giris(satir: int) -> Array:
	if _ui_sure <= 0.0: return [0.0, 1.0]
	var k: float = clampf((_t - _sahne_t0 - _ui_gec - float(satir) * S_UI_ARA) / _ui_sure, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - k, 3.0)
	return [(1.0 - e) * 64.0, e]

# metni en cok iki satira boler (dar kolonda uyari / ipucu icin); tek satira sigarsa tek satir
func f_satirla(s: String, maxw: float) -> Array:
	if float(game.f_textW(s)) <= maxw or not (" " in s): return [s]
	var kel: PackedStringArray = s.split(" ")
	var en_iyi: Array = [s]
	var en_iyi_w := INF
	for i in range(1, kel.size()):
		var a: String = " ".join(kel.slice(0, i))
		var b: String = " ".join(kel.slice(i))
		var m: float = maxf(float(game.f_textW(a)), float(game.f_textW(b)))
		if m < en_iyi_w:
			en_iyi_w = m
			en_iyi = [a, b]
	return en_iyi
