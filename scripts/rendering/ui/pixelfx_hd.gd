# PIXELFX ODUL EFEKTLERI (25. tur, kullanici: "pixelfx var ayrica", https://github.com/patch-gg/pixelfx).
# pixelfx kodla uretilen piksel sanat efektleri kutuphanesidir (MIT). Oyun Node / JavaScript CALISTIRMAZ: efektler oyunun sicak paletiyle onceden
# PISIRILMIS kare dizisi olarak assets/remake/pixelfx atlasindadir (tools/pixelfx_pisir.py; lisans: THIRD_PARTY_NOTICES.txt).
# Kullanildigi yerler (az ve ODUL anlari; sik olaylarda gorsel gurultu olmasin):
#   "altin"   yukseltme alininca rozetin uzerinde altin toplama patlamasi (rendering/shop_draw.gd)
#   "altin_k" basarim bildirimi acilinca madalyanin uzerinde, yari boy (rendering/ui/achievement_draw.gd)
#   "konfeti" "BORC BITTI" kutlama karti acilinca iki patlak (rendering/ui/title_draw.gd f_drawDebtFree)
# SALT GORSEL: oyun durumu (G), rastgele sayi akisi, girdi, ses ve KAYIT degismez; butun durum bu modulun alanlarindadir (kaydedilmez). Zaman
# oyun karesiyle (f_tick'e gelen dt) ilerler, gercek saatle degil: ayni betik ayni kareleri uretir. Yalniz HD (GPU) tuvalinde cizilir; CPU tuvalinde
# (testler, HD kapali) hicbir sey cizilmez, boylece piksel referanslari ve botlar etkilenmez.
# Kanca adi "pixelfx": HD_KAPALI=pixelfx (ya da kapali_zorla) cizimi kapatir (sayaclar calismaya devam eder).
extends "res://scripts/core/game_module.gd"

const ATLAS := "pixelfx"
const KANCA := "pixelfx"
const MAKS := 6          # ayni anda en cok efekt (fazlasinda en eskisi atilir; mobilde sinirsiz yigilma olmasin)
const TEKRAR := 0.25     # ayni efekt ayni yerde bu kadar sn icinde bir daha baslatilmaz (cift tetik / bas-birak titremesi)

var kapali_zorla := false

var _liste: Array = []   # [{ad, x, y, t}]
var _sahne := ""
var _baslatilan := 0     # toplam baslatilan efekt (izleme / test)

func _atlas() -> Dictionary:
	return game.atlas(ATLAS)

# efekt tablosu girdisi {kare, fps, sure, dongu}; bilinmeyen efekt / atlas yoksa bos
func f_bilgi(ad: String) -> Dictionary:
	var A: Dictionary = _atlas()
	if A.is_empty(): return {}
	var e: Variant = A.get("efekt", {}).get(ad)
	return e if e is Dictionary else {}

# efekti (x, y) mantik koordinatina baslatir (efektin capasi: altin = patlamanin merkezi, konfeti = iki patlagin ortasi, zeminde)
func f_oyna(ad: String, x: float, y: float) -> void:
	var b: Dictionary = f_bilgi(ad)
	if b.is_empty(): return
	for o in _liste:
		if o.ad == ad and o.t < TEKRAR and absf(o.x - x) < 4.0 and absf(o.y - y) < 4.0: return
	if _liste.size() >= MAKS: _liste.pop_front()
	_liste.append({"ad": ad, "x": x, "y": y, "t": 0.0})
	_baslatilan += 1

# kare basi (core/game_loop.gd f_frame): efektler yaslanir, biten ve sahne degisince kalan efektler atilir
func f_tick(dt: float) -> void:
	var s := str(game.j_G.scene) if game.j_G != null else ""
	if s != _sahne:
		_sahne = s
		_liste.clear()
		return
	var kalan: Array = []
	for o in _liste:
		o.t += dt
		var b: Dictionary = f_bilgi(o.ad)
		if not b.is_empty() and o.t < float(b.sure): kalan.append(o)
	_liste = kalan

func f_sayi() -> int:
	return _liste.size()

func f_baslatilan() -> int:
	return _baslatilan

func f_temizle() -> void:
	_liste.clear()

# efektin o andaki kare numarasi (testler de kullanir)
func f_kare(ad: String, t: float) -> int:
	var b: Dictionary = f_bilgi(ad)
	if b.is_empty(): return -1
	return clampi(int(t * float(b.fps)), 0, int(b.kare) - 1)

# frame sonunda (core/game_loop.gd): sahnenin ve bildirimlerin ustunde, imlecin altinda
func f_ciz() -> void:
	if _liste.is_empty() or kapali_zorla or not game.hd(KANCA): return
	var A: Dictionary = _atlas()
	if A.is_empty(): return
	for o in _liste:
		game.hd_ciz(A, "%s_%d" % [o.ad, f_kare(o.ad, o.t)], o.x, o.y)
