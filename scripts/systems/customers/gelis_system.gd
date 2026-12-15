# Musteri gelis ritmi (26. tur, kullanici: "musterilerin arasina biraz ara verelim; patir patir arda arda gelmesinler ki oyuncunun uzerine
# yuk binmesin. Once biri gelsin, ondan 3-4 sn sonra bir tanesi, aralarinda dogal ara olsun, bazen iki tane birden; rastgele ama basta
# cok kalabalik olmasin. Amac yine ne kadar cok musteri o kadar iyi").
# Eski model: her gelisten sonra aralik ~ U(0,75 r, 1,2 r) (r = cfg.rate; gun ilerledikce / yukseltmelerle kisalir): yogun gunlerde
# ~1,4 sn'de bir musteri, bes yer birkac saniyede dolar. Yeni model (ortalama gelis hizi erken / orta gunlerde AYNI, en yogun gunlerde
# biraz daha seyrek, ritim dogal; tools Monte Carlo: erken gunlerde varis sayisi esit, 5 sn'de uc musteri yigilmasi %92 -> %44):
#  - gun acilisi betikli: ilk musteri ILK sn, ikincisi +IKINCI, ucuncusu +UCUNCU (basta kimse yigilmaz); gun 1 ogretici ayri (spawnT 999)
#  - sonra her aralik rastgele: normal (NORMAL x ort), nefes (NEFES x ort, P_NEFES), ikili (IKILI_ARA sn: iki musteri neredeyse birlikte,
#    P_IKILI); ikiliden sonra hep nefes; ikili disi gelislerde en az ARA_MIN sn
#  - gun basi seyreltme: ilk ISINMA sn boyunca aralik ISINMA_K'ya kadar uzar, dogrusal normale iner
#  - yer yoksa (18. tur: kapida sira yok) deneme 1 sn sonra tekrarlanir ve ritim durumu ILERLEMEZ (core/game_loop.gd)
# Durum: G.gelis {n: bu gun gelen sayisi (ritim icin), ikili: sonraki aralik nefes mi}. Gun basinda f_gunBasla. Rastgelelik oyunun
# kendi dagitici sayisindan (math_utils.f_rnd). Sabitler tek yerde; tests/gelis_ritmi.gd.
extends "res://scripts/core/game_module.gd"

const ILK := [4.0, 6.0]           # gun acilisinda ilk musteri (sn; gun >= 2)
const IKINCI := [3.0, 4.5]        # ilk ile ikinci arasi
const UCUNCU := [3.5, 5.5]        # ikinci ile ucuncu arasi
const NORMAL := [0.8, 1.3]        # normal aralik: ort ile carpilir
const NEFES := [1.4, 2.0]         # nefes araligi
const IKILI_SONRASI := [1.5, 2.1] # ikiliden sonraki aralik (nefes)
const IKILI_ARA := [0.8, 1.5]     # ikili: ikinci musteri bu kadar sn sonra
const P_IKILI := 0.16
const P_NEFES := 0.20
const ARA_MIN := 2.0              # ikili disi gelislerde en kisa aralik (sn)
const OLCEK := 0.88               # karisimin uzun vadeli ortalamasini eski modelle (0,975 r) denkler
const ISINMA := 30.0              # gun basi seyreltme suresi (sn)
const ISINMA_K := 0.5             # t = 0'da araligin ek uzama orani (1 + 0,5)

func _durum() -> Dictionary:
	var g: Variant = game.j_G.get("gelis")
	if not (g is Dictionary):
		g = {"n": 0, "ikili": false}
		game.j_G["gelis"] = g
	return g

func _aralik(a: Array) -> float:
	return float(game.math_utils.f_rnd(float(a[0]), float(a[1])))

# gun basinda (session_system.f_startDay): ritim sifirlanir; donus: ilk musterinin gelecegi sure
func f_gunBasla() -> float:
	game.j_G["gelis"] = {"n": 0, "ikili": false}
	return _aralik(ILK)

# gun basi seyreltme carpani (t: gunun gecen suresi)
func f_isinma(gecen: float) -> float:
	return 1.0 + ISINMA_K * clampf(1.0 - gecen / ISINMA, 0.0, 1.0)

# bir musteri GELDIKTEN sonra sonraki gelisin suresi. ort: eski modelin ortalamasi (0,975 x cfg.rate x hava / itibar carpani),
# gecen: gunun gecen suresi (sn)
func f_aralik(ort: float, gecen: float) -> float:
	var g: Dictionary = _durum()
	var n := int(g.get("n", 0))
	g["n"] = n + 1
	if n == 0: return _aralik(IKINCI)
	if n == 1: return _aralik(UCUNCU)
	var o := ort * OLCEK
	var a: float
	if J.truth(g.get("ikili")):
		g["ikili"] = false
		a = maxf(ARA_MIN, o * _aralik(IKILI_SONRASI))
	else:
		var zar := float(game.math_utils.f_rnd(0.0, 1.0))
		if zar < P_IKILI:
			g["ikili"] = true
			return _aralik(IKILI_ARA)   # iki musteri neredeyse birlikte: seyreltme / en az aralik uygulanmaz
		elif zar < P_IKILI + P_NEFES:
			a = maxf(ARA_MIN, o * _aralik(NEFES))
		else:
			a = maxf(ARA_MIN, o * _aralik(NORMAL))
	return a * f_isinma(gecen)
