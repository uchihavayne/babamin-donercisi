# Yukseltme karti yerlesimi (dukkan, 27. tur). Kullanici: "kart hep altta cikiyor, alttaki artilari ortuyor; hangi artiya tikladiysam onun YANINDA
# acilsin, diger artilari kapatmasin".
#
# Kural: kart secili / uzerine gelinen rozetin YANINDA (rozet merkezinden 10-15 px) acilir; baska HICBIR rozetin gorunen kutusunu (+3 px pay) ortmez;
# ust / alt serit disina ve ekran disina tasmaz. Rozet duzeni (game_setup.gd j_ROZET_YER) her rozetin yaninda 240x56'luk bir yer kalacak sekilde
# kuruldu (tests/yukseltme_karti_yeri.gd 25 rozetin hepsi icin kanitlar). Yine de yer bulunamazsa (olagandisi ekran, ileride eklenen rozet) en az
# rozet ortan aday secilir ve o rozetler kartin USTUNDE yeniden cizilir: hicbir rozet gizlenmez.
extends "res://scripts/core/game_module.gd"

const KH := 56.0
const KW_EN_AZ := 150.0
const KW_EN_COK := 240.0
const ROZET_YARIM := 5.5      # gorunen rozet 11x11
const PAY := 3.0              # baska rozet ile kart arasi en az bosluk
const KENAR := 3.0
const GAPLAR: Array[float] = [10.0, 12.0, 15.0]   # rozet merkezi ile kartin yakin kenari arasi
const SAG := 0
const SOL := 1
const ALT := 2
const UST := 3

var _onbellek: Dictionary = {}

# kartin girebilecegi bant: ust / alt serit disinda (serit ust tarafta, VIEW.top > 0 ise altta: shop_draw / interface_draw ile ayni kural)
func f_alan() -> Rect2:
	var top: float = J.n(game.j_VIEW.top)
	var bot: float = J.n(game.j_VIEW.bot)
	var sag: float = J.n(game.j_VIEW.right)
	var bar_alt: bool = top > 0.0
	var ub: float = (J.n(game.j_H) - bot - 25.0) if bar_alt else top
	var ust: float = (top + 4.0) if bar_alt else (ub + 25.0 + 3.0)
	var alt: float = (ub - 4.0) if bar_alt else (J.n(game.j_H) - bot - 4.0)
	return Rect2(KENAR, ust, J.n(game.j_W) - sag - 2.0 * KENAR, maxf(1.0, alt - ust))

# gorunen rozet kutusu + pay (baska rozetler icin "dokunulmaz" bolge)
static func f_engel(p: Vector2) -> Rect2:
	var y: float = ROZET_YARIM + PAY
	return Rect2(p.x - y, p.y - y, 2.0 * y, 2.0 * y)

# icerige gore kart genisligi: en uzun satir + kenar bosluklari; 150..240
func f_genislik(ad_w: float, onizleme_w: float, seviye_w: float, kilit_w: float, fiyat_w: float, nokta_sayisi: int, dugme_w: float = 66.0) -> float:
	var ihtiyac: float = 10.0 + ad_w + 12.0 + float(nokta_sayisi) * 7.0 + 10.0
	ihtiyac = maxf(ihtiyac, 10.0 + onizleme_w + 10.0)
	ihtiyac = maxf(ihtiyac, 10.0 + seviye_w + 10.0)
	ihtiyac = maxf(ihtiyac, 10.0 + kilit_w + 10.0)
	ihtiyac = maxf(ihtiyac, 10.0 + fiyat_w + 8.0 + dugme_w + 8.0)
	return clampf(ceilf(ihtiyac), KW_EN_AZ, KW_EN_COK)

# rozet: karti acan rozetin merkezi; digerleri: baska rozetlerin merkezleri (Array[Vector2]); sonuc: {rect, yon, gap, temiz, ortulen: Array[int]}
func f_yer(rozet: Vector2, kw: float, kh: float, digerleri: Array, alan: Rect2) -> Dictionary:
	var anahtar: String = "%d,%d|%d,%d|%d,%d,%d,%d|%d" % [int(rozet.x), int(rozet.y), int(kw), int(kh), int(alan.position.x), int(alan.position.y), int(alan.size.x), int(alan.size.y), hash(PackedVector2Array(digerleri))]
	var hazir: Variant = _onbellek.get(anahtar)
	if hazir != null: return hazir
	var engeller: Array[Rect2] = []
	for d in digerleri: engeller.append(f_engel(d))
	var kendi: Rect2 = Rect2(rozet.x - ROZET_YARIM - 1.0, rozet.y - ROZET_YARIM - 1.0, 2.0 * ROZET_YARIM + 2.0, 2.0 * ROZET_YARIM + 2.0)
	var en_temiz: Dictionary = {}
	var en_az: Dictionary = {}
	for gap in GAPLAR:
		for yon in [SAG, SOL]:
			var x0: float = rozet.x + gap if yon == SAG else rozet.x - gap - kw
			var ky: float = -kh + 10.0
			while ky <= -10.0 + 0.01:
				f_dene(Rect2(x0, rozet.y + ky, kw, kh), yon, gap, absf(ky + kh / 2.0), alan, engeller, kendi, en_temiz, en_az)
				ky += 4.0
		for yon in [ALT, UST]:
			var y0: float = rozet.y + gap if yon == ALT else rozet.y - gap - kh
			var kx: float = -kw + 12.0
			while kx <= -12.0 + 0.01:
				f_dene(Rect2(rozet.x + kx, y0, kw, kh), yon, gap, absf(kx + kw / 2.0), alan, engeller, kendi, en_temiz, en_az)
				kx += 8.0
	var sonuc: Dictionary
	if not en_temiz.is_empty():
		sonuc = en_temiz
		sonuc["temiz"] = true
		sonuc["ortulen"] = []
	elif not en_az.is_empty():
		sonuc = en_az
		sonuc["temiz"] = false
		var o: Array[int] = []
		for i in engeller.size():
			if engeller[i].intersects(sonuc.rect): o.append(i)
		sonuc["ortulen"] = o
	else:
		# alan kartin kendisinden kucuk / hicbir aday sigmadi: rozetin ustune ortalayip alana sigdir
		var r: Rect2 = Rect2(clampf(rozet.x - kw / 2.0, alan.position.x, maxf(alan.position.x, alan.end.x - kw)), clampf(rozet.y + 12.0, alan.position.y, maxf(alan.position.y, alan.end.y - kh)), kw, kh)
		var o2: Array[int] = []
		for i in engeller.size():
			if engeller[i].intersects(r): o2.append(i)
		sonuc = {"rect": r, "yon": ALT, "gap": 12.0, "skor": 9999.0, "temiz": false, "ortulen": o2}
	if _onbellek.size() > 256: _onbellek.clear()
	_onbellek[anahtar] = sonuc
	return sonuc

func f_dene(r: Rect2, yon: int, gap: float, sapma: float, alan: Rect2, engeller: Array[Rect2], kendi: Rect2, en_temiz: Dictionary, en_az: Dictionary) -> void:
	if r.position.x < alan.position.x or r.end.x > alan.end.x or r.position.y < alan.position.y or r.end.y > alan.end.y: return
	if r.intersects(kendi): return
	var skor: float = [0.0, 6.0, 12.0, 18.0][yon] + (gap - 10.0) * 1.2 + sapma * 0.15
	var n: int = 0
	for e in engeller:
		if r.intersects(e): n += 1
	if n == 0:
		if en_temiz.is_empty() or skor < float(en_temiz.skor):
			en_temiz.clear()
			en_temiz.merge({"rect": r, "yon": yon, "gap": gap, "skor": skor})
	else:
		var puan: float = float(n) * 1000.0 + skor
		if en_az.is_empty() or puan < float(en_az.puan):
			en_az.clear()
			en_az.merge({"rect": r, "yon": yon, "gap": gap, "skor": skor, "puan": puan})

# karttan rozete uzanan kucuk ucgen (konusma baloncugu kuyrugu): hangi rozete ait oldugu bir bakista belli olsun. Mantiksal piksellerle cizilir.
func f_isaret(r: Rect2, yon: int, rozet: Vector2, gap: float, kenar: Variant, dolgu: Variant) -> void:
	var uzun: int = int(clampf(gap - 7.0, 3.0, 7.0))
	var yari: int = mini(uzun, 5)
	var mx: float = clampf(rozet.x, r.position.x + yari + 4.0, r.end.x - yari - 4.0)
	var my: float = clampf(rozet.y, r.position.y + yari + 4.0, r.end.y - yari - 4.0)
	for a in range(-1, uzun + 1):
		var w: int = yari - maxi(a, 0)
		if a >= 0 and w < 0: continue
		for p in range(-w, w + 1):
			var kenar_pikseli: bool = a >= 0 and (absi(p) == w or a == uzun)
			var renk: Variant = kenar if kenar_pikseli else dolgu
			if a == -1 and absi(p) == w: continue   # kartin kendi kenari ile birlesen taban: kenar rengi kalsin
			var x: float
			var y: float
			match yon:
				SAG:
					x = r.position.x - 1.0 - float(a); y = my + float(p)
				SOL:
					x = r.end.x + float(a); y = my + float(p)
				ALT:
					x = mx + float(p); y = r.position.y - 1.0 - float(a)
				_:
					x = mx + float(p); y = r.end.y + float(a)
			game.f_fr(x, y, 1.0, 1.0, renk)

# kartin ait oldugu cihazin etrafinda yumusak altin cerceve: rozetler istasyonlarin icine dagitildigi icin "bu arti hangi cihaza ait" bir bakista belli olsun.
# Rozetlerden ONCE cizilir (rozetler ustte kalir). Duvar yukseltmelerinin (boya / tabela / genisletme) istasyonu yok: cerceve cizilmez.
func f_istasyonVurgu(u: Variant, t: Variant) -> void:
	var st: Variant = game.j_ST.get(str(J.getv(u, "st")))
	if not (st is Dictionary): return
	var pz: float = 0.5 + 0.5 * sin(J.n(t) * 5.0)
	J.setv(game.j_ctx, "globalAlpha", 0.26 + 0.2 * pz)
	game.f_rrectOut(J.n(st.x) - 1.0, J.n(st.y) - 1.0, J.n(st.w) + 2.0, J.n(st.h) + 2.0, 3.0, "#ffe9a0")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
