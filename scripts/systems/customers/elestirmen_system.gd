# Elestirmen musteri (birlesik surum, 16. tur): ikinci ozel musteri; acele HIZI sinar, elestirmen KUSURSUZLUGU. Bazen gelen yemek
# elestirmeni normal sabirla gelir, ama hata kabul etmez: tum siparisi kusursuz (mad olmayan) teslim edersen IYI YORUM
# (satis degerinin +%150'si + kalan gun bahsisler +%25); hata yaparsan ya da sabri biterse KOTU YORUM (kalan gun bahsisler -%25).
# Yorum etkisi gunluk stat.yorum'dadir (gun degisince sifirlanir) ve yalnizca SONRAKI musterilerin bahsisini etkiler.
# Uretim (f_dene; acele_system ile ayni yerlerden): gun >= ILK_GUN; sirada bekleyen / evsiz / tarifli / ferman / kesinti / lider /
# kapanis yakini degil; ayni anda tek ozel musteri (acele dahil), iki elestirmen arasi >= ARA musteri, gunluk tavan, olasilik ORAN.
# Cizim: rendering/ui/elestirmen_draw.gd. Sabitler tek yerde; ayar notu: ECONOMY.md "16. tur".
extends "res://scripts/core/game_module.gd"

const ILK_GUN := 8
const ORAN := 0.07              # uygun her yeni musteri icin olasilik (aralik dolunca)
const ARA := 6                  # iki elestirmen arasinda en az bu kadar musteri
const ILK_BEKLE := 4            # gun basinda ilk elestirmen icin en az bu kadar musteri
const GUN_MAX := 1              # gunluk tavan
const SON_SN := 30.0            # gun bitimine bu kadar saniye kala yeni elestirmen gelmez
const URUN_MAX := 3             # en cok urun (fazlasi kisaltilir)
const ODUL := 1.5               # iyi yorum: satis degerinin %150'si eklenir
const YORUM := 0.25             # kalan gun bahsis degisimi: iyi +%25, kotu -%25

var zar_test: float = -1.0      # YALNIZ TESTLER: >= 0 ise f_dene'nin zari (0 = hep tutar, 1 = hic); -1 = oyunun rastgele zari

func _st() -> Variant:
	var G: Variant = game.j_G
	return G.get("stat") if G is Dictionary else null

# canli (henuz servis edilmemis, gitmemis) elestirmen var mi
func f_aktif() -> bool:
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (G.get("customers") is Array): return false
	for c in G.customers:
		if J.truth(c.get("elestirmen")) and not (str(c.get("state")) in ["leave", "served"]): return true
	return false

func f_uygun(c: Variant) -> bool:
	var G: Variant = game.j_G
	var st: Variant = _st()
	if not (G is Dictionary) or not (st is Dictionary) or not (c is Dictionary): return false
	if J.n(G.get("day", 0.0)) < float(ILK_GUN): return false
	if J.truth(c.get("homeless")) or J.truth(c.get("acele")) or J.truth(c.get("elestirmen")): return false
	if str(c.get("state")) == "sira": return false
	if J.truth(game.progression_system.f_fermanSehri(G)): return false
	if J.truth(G.get("kesinti")) or J.truth(game.leader_system.f_liderBekliyor()): return false
	if J.n(G.get("timeLeft", 0.0)) < SON_SN: return false
	if J.n(st.get("elestirmenVar", 0.0)) >= float(GUN_MAX): return false
	if f_aktif() or game.acele_system.f_aktif(): return false
	var items: Variant = c.get("items")
	if not (items is Array) or items.is_empty(): return false
	for it in items:
		if it.get("tarif") != null: return false   # adiyla istenen tarif siparisi (ozel sos kurali) elestirilmez
	return true

# gelen her yeni (sirasiz, evsiz olmayan) musteri icin bir kez (acele_system.f_dene ile ayni yerden): aralik azalir, kosullar + zar uygunsa elestirmen olur
func f_dene(c: Variant, kapida: bool, zar: float = -1.0) -> bool:
	var st: Variant = _st()
	if not (st is Dictionary) or not (c is Dictionary): return false
	if kapida or J.truth(c.get("homeless")): return false
	var bekle: float = maxf(0.0, J.n(st.get("elestirmenBekle", float(ILK_BEKLE))) - 1.0)
	st["elestirmenBekle"] = bekle
	if bekle > 0.0 or not f_uygun(c): return false
	var z: float = zar if zar >= 0.0 else zar_test
	var tuttu: bool = (z < ORAN) if z >= 0.0 else J.truth(game.f_chance(ORAN))
	if not tuttu: return false
	f_yap(c)
	return true

func f_yap(c: Dictionary) -> void:
	var items: Array = c.items
	var n_eski: int = items.size()
	if n_eski > URUN_MAX:
		c.items = items.slice(0, URUN_MAX)
		c.done = (c.done as Array).slice(0, URUN_MAX)
		var n: int = (c.items as Array).size()
		c.patMax = J.n(c.patMax) / (1.0 + float(n_eski - 1) * 0.45) * (1.0 + float(n - 1) * 0.45)
	c.elestirmen = true
	var st: Variant = _st()
	if st is Dictionary:
		st["elestirmenVar"] = J.n(st.get("elestirmenVar", 0.0)) + 1.0
		st["elestirmenBekle"] = float(ARA)

# tezgaha ulasti (customer_system.f_updateCustomers): zil + yazi + ilk-sefer ipucu
func f_geldi(c: Variant) -> void:
	if not J.truth(J.getv(c, "elestirmen")): return
	J.method(game.j_SFX, "bell", [])
	game.effects.f_ftext("ELEŞTİRMEN!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 104.0, "#c79bff", {"life": 1.6, "sc": 1.5})
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary and not J.truth(S.get("elestirmenGordu")):
		S["elestirmenGordu"] = 1.0
		game.session_system.f_say("Eleştirmen! Kusursuz servis: iyi yorum, bahşiş +%25")
		J.setv(game.j_G, "hintT", 3.4)

# odeme: kusursuz teslimde satis degerine eklenecek tutar (elestirmen degilse / kusurlu teslimde 0)
func f_odul(c: Variant, deger: float) -> float:
	if not J.truth(J.getv(c, "elestirmen")) or J.truth(J.getv(c, "mad")) or deger <= 0.0: return 0.0
	return floorf(deger * ODUL + 0.5)

# kalan gunun bahsis carpani (gunluk stat.yorum: +0.25 / 0 / -0.25) bahsise uygulanir
func f_bahsis(tip: float) -> float:
	var st: Variant = _st()
	var y: float = J.n(st.get("yorum", 0.0)) if st is Dictionary else 0.0
	return floorf(tip * (1.0 + y) + 0.5) if y != 0.0 else tip

# musteri servis edildi (customer_system.f_payCustomer, bahsis hesaplandiktan SONRA): elestirmense yorum yazilir
func f_yorumVer(c: Variant, bonus: float) -> void:
	if not J.truth(J.getv(c, "elestirmen")): return
	var iyi: bool = not J.truth(J.getv(c, "mad"))
	_yorum(c, iyi)
	if iyi and bonus > 0.0:
		game.effects.f_ftext(str(game.localization.f_T("İYİ YORUM!")) + " +$" + str(game.math_utils.f_fmtMoney(bonus)), J.getv(c, "x"), J.n(J.getv(c, "y")) - 88.0, "#ffe27a", {"life": 1.9, "sc": 1.5})
	elif not iyi:
		game.effects.f_ftext("KÖTÜ YORUM!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 88.0, J.getv(game.j_P, "bad"), {"life": 1.9, "sc": 1.5})

# sabri bitip gitti: kotu yorum
func f_kacti(c: Variant) -> void:
	if not J.truth(J.getv(c, "elestirmen")): return
	_yorum(c, false)
	game.effects.f_ftext("KÖTÜ YORUM!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 88.0, J.getv(game.j_P, "bad"), {"life": 1.9, "sc": 1.5})

func _yorum(c: Variant, iyi: bool) -> void:
	var st: Variant = _st()
	if st is Dictionary: st["yorum"] = YORUM if iyi else -YORUM
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary:
		var k := "elestirmenIyi" if iyi else "elestirmenKotu"
		S[k] = J.n(S.get(k, 0.0)) + 1.0
	J.method(game.j_SFX, "levelup" if iyi else "bad", [])
