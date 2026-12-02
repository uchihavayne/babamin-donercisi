# Acele musteri (birlesik surum, 15. tur, kullanici karari: "acele musteriyi ekle"): hizli arcade yemek oyunlarinin "ozel / VIP musteri"si.
# Bazen gelen bir musteri ACELE eder: sabri normalin %55'i, en cok 2 urun ister, siparis balonu turuncu cerceve + "!" rozetiyle
# isaretlenir, sabir cubugunda yarim isareti vardir. Odul: sabrinin YARISI DOLMADAN servis edersen satis degerinin +%100'u (iki kat),
# gec kalirsan +%50'si (bahsis bunun uzerinden); kusurlu teslimde (mad) odul yok. Kacirirsan yeni bir ceza YOK: mevcut kural
# (kacan musteri + seri kopar). Ceza kurallari yumusatilmadi; acele, beceriye acik ek risk / odul.
# Uretim (f_dene, customer_system.f_spawnCustomer'dan): gun >= ILK_GUN; sirada beklemeyen, evsiz olmayan, iskendersiz, tarifsiz
# siparis; ferman sehri / kesinti / lider / kapanis yakini / ogretici degil; ayni anda tek, iki acele arasi en az ARA musteri,
# gunluk tavan GUN_MAX. Durum: gunluk stat (aceleVar, aceleOk, aceleKacan, aceleKazanc, aceleBekle); kalici stats.acele.
# Cizim: rendering/ui/acele_draw.gd (balon cercevesi, rozet, yarim isareti, gun sonu etiketi). Sabitler tek yerde.
extends "res://scripts/core/game_module.gd"

const ILK_GUN := 4              # bu gunden once cikmaz (ogrenme gunleri ve ilk icra oncesi korunur)
const ORAN := 0.10              # uygun her yeni musteri icin olasilik (aralik dolunca)
const ARA := 4                  # iki acele arasinda en az bu kadar musteri
const GUN_MAX := 4              # gunluk tavan
const SON_SN := 25.0            # gun bitimine bu kadar saniye kala yeni acele gelmez
const SABIR := 0.55             # sabir (patMax) carpani
const URUN_MAX := 2             # en cok urun (fazlasi kisaltilir)
const HIZLI_ESIK := 0.5         # servis aninda kalan sabir bu orana esit ya da fazlaysa HIZLI odul
const ODUL := 0.5               # gec servis: satis degerinin %50'si eklenir
const ODUL_HIZLI := 1.0         # hizli servis: %100 (iki kat)
const ILK_BEKLE := 2            # gun basinda ilk acele icin en az bu kadar musteri

var zar_test: float = -1.0      # YALNIZ TESTLER: >= 0 ise f_dene'nin zari (0 = hep tutar, 1 = hic); -1 = oyunun rastgele zari

func _st() -> Variant:
	var G: Variant = game.j_G
	return G.get("stat") if G is Dictionary else null

# ayni anda canli (henuz servis edilmemis, gitmemis) acele musteri var mi
func f_aktif() -> bool:
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (G.get("customers") is Array): return false
	for c in G.customers:
		if J.truth(c.get("acele")) and not (str(c.get("state")) in ["leave", "served"]): return true
	return false

# bu musteri acele musteriye cevrilebilir mi (aralik / olasilik disindaki tum kosullar)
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
	if J.n(st.get("aceleVar", 0.0)) >= float(GUN_MAX): return false
	if f_aktif() or game.elestirmen_system.f_aktif(): return false
	var items: Variant = c.get("items")
	if not (items is Array) or items.is_empty(): return false
	# rush sadece durum / icecek / patates / tatli: iskender ve adiyla istenen tarif siparisi acele edilmez
	for i in mini(items.size(), URUN_MAX):
		if str(items[i].get("kind")) == "plate" or items[i].get("tarif") != null: return false
	return true

# gelen her yeni (sirasiz, evsiz olmayan) musteri icin bir kez: aralik sayaci azalir, kosullar + zar uygunsa musteri acele olur.
# zar < 0: oyunun rastgele zari; testte 0.0 (her zaman) / 1.0 (hic) verilir. Cevrildiyse true.
func f_dene(c: Variant, kapida: bool, zar: float = -1.0) -> bool:
	var st: Variant = _st()
	if not (st is Dictionary) or not (c is Dictionary): return false
	if kapida or J.truth(c.get("homeless")): return false
	var bekle: float = maxf(0.0, J.n(st.get("aceleBekle", float(ILK_BEKLE))) - 1.0)
	st["aceleBekle"] = bekle
	if bekle > 0.0 or not f_uygun(c): return false
	var z: float = zar if zar >= 0.0 else zar_test
	var tuttu: bool = (z < ORAN) if z >= 0.0 else J.truth(game.f_chance(ORAN))
	if not tuttu: return false
	f_yap(c)
	return true

# musteriyi acele musteri yap (sabir, urun sayisi, isaret, sayaclar)
func f_yap(c: Dictionary) -> void:
	var items: Array = c.items
	var n_eski: int = items.size()
	if n_eski > URUN_MAX:
		c.items = items.slice(0, URUN_MAX)
		c.done = (c.done as Array).slice(0, URUN_MAX)
	var n: int = (c.items as Array).size()
	# patMax, urun sayisina gore (1 + 0.45 x (n - 1)) olcekliydi: kisaltilan siparise gore yeniden olceklenir, sonra acele sabri
	c.patMax = J.n(c.patMax) / (1.0 + float(n_eski - 1) * 0.45) * (1.0 + float(n - 1) * 0.45) * SABIR
	c.acele = true
	var st: Variant = _st()
	if st is Dictionary:
		st["aceleVar"] = J.n(st.get("aceleVar", 0.0)) + 1.0
		st["aceleBekle"] = float(ARA)

# acele musteri tezgaha ulasti (customer_system.f_updateCustomers, walkin -> wait): ses + yazi + ilk-sefer ipucu (musteri replikleri
# su an cizilmiyor: yalniz legacy_order_draw'ta vardi; bu yuzden acele icin ayri replik yok)
func f_geldi(c: Variant) -> void:
	if not J.truth(J.getv(c, "acele")): return
	J.method(game.j_SFX, "bell", [])
	game.effects.f_ftext("ACELE!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 104.0, "#ff8a3a", {"life": 1.6, "sc": 1.5})   # siparis balonunun ustunde (balonu ortmesin)
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary and not J.truth(S.get("aceleGordu")):
		S["aceleGordu"] = 1.0
		game.session_system.f_say("Acele müşteri! Yarı süre dolmadan servis et: çift ödeme")
		J.setv(game.j_G, "hintT", 3.4)

# odul: servis aninda kalan sabra gore satis degerine eklenecek tutar (kusurlu teslimde / acele degilse 0)
func f_odul(c: Variant, deger: float) -> float:
	if not J.truth(J.getv(c, "acele")) or J.truth(J.getv(c, "mad")) or deger <= 0.0: return 0.0
	var oran: float = ODUL_HIZLI if J.n(J.getv(c, "patience")) >= HIZLI_ESIK else ODUL
	return floorf(deger * oran + 0.5)

# odul verildi (customer_system.f_payCustomer): sayaclar + "ACELE x2 +$N" yazisi
func f_odulVerildi(c: Variant, bonus: float) -> void:
	var hizli: bool = J.n(J.getv(c, "patience")) >= HIZLI_ESIK
	var st: Variant = _st()
	if st is Dictionary:
		st["aceleOk"] = J.n(st.get("aceleOk", 0.0)) + 1.0
		st["aceleKazanc"] = J.n(st.get("aceleKazanc", 0.0)) + bonus
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary: S["acele"] = J.n(S.get("acele", 0.0)) + 1.0
	if bonus > 0.0:
		game.effects.f_ftext(str(game.localization.f_T("ACELE")) + (" x2 +$" if hizli else " x1.5 +$") + str(game.math_utils.f_fmtMoney(bonus)), J.getv(c, "x"), J.n(J.getv(c, "y")) - 88.0, "#ffb060", {"life": 1.7})

# acele musteri sabri bitip gitti (customer_system.f_updateCustomers): sayac + yazi
func f_kacti(c: Variant) -> void:
	if not J.truth(J.getv(c, "acele")): return
	var st: Variant = _st()
	if st is Dictionary: st["aceleKacan"] = J.n(st.get("aceleKacan", 0.0)) + 1.0
	game.effects.f_ftext("ACELE KAÇTI!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 70.0, J.getv(game.j_P, "bad"), {"life": 1.6})
