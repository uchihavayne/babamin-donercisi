# Firari musteri + duvardaki sopa (28. tur, kullanici: "arada musteriler para vermeden kacmaya calissin, duvarda bir sopa olsun, onu
# alip musteriye vurdugumuzda paralar dussun, tezgahta toplayalim; daha kaos, daha hizli, daha farkli").
#
# KURAL
# - Bazen (gun >= ILK_GUN) gelen bir musteri FIRARI'dir: siparisi normal verir ve bekler; sabri biter bitmez ayni bekleme /
#   teslim akisi calisir. Teslim tamamlaninca ODEMEZ: yemegi alip kapidan kosmaya baslar (durum "kac", HIZ px/sn, uzak kenara).
#   Sopa duvarda asili durur (j_ST.sopa): tikla -> elinde; kosana (ya da yanina) tikla -> vurus. Vurulan firari yere duser
#   (durum "sersem"), satis degerinin AYNISI bozuk paralar olarak SACILIR (YAKALA_PRIM = 0: bonus yok; patlayarak dagilir, tezgaha duser);
#   paralar normal paralar gibi tiklanip toplanir (10 sn sonra kendiliginden). Kacirsan: para gider, seri kopar, "KACTI" yazisi.
# - Masum musteriye (bekleyen / yeni gelen) vurmak CEZALIDIR: musteri kizip gider (kacan sayilir, seri kopar). Bos vurus:
#   sopa yine duvara doner (BEKLE_SN sonra yeniden alinir) - vurmak tek atimlik hamle, ya tutar ya ucar.
# - Para tutarligi: tahsil edilen = fis = gun sonu geliri (yakalandiginda stat.earned artar, paralar o toplam kadardir).
# - Rastgele: oyunun rastgelesine DOKUNMAZ (ayri uretec, gun basinda tohumlanir): onceki tohumlu testler / referanslar kaymaz.
# - Ayni anda tek firari; iki firari arasi en az ARA musteri; gunluk tavan GUN_MAX; evsiz / acele / elestirmen / tarifli
#   siparis / ferman sehri / kesinti / lider / kapanis yakini / ogretici degil.
# Durum: gunluk stat (firariVar, firariBekle, firariYakalan, firariKacan, firariKazanc, firariKayip, firariYanlis); kalici
# stats.firari (yakalanan), stats.firariKacan. Sopa durumu G.sopa (kaydedilmez; gun basinda sifirlanir).
# Cizim: rendering/ui/firari_draw.gd. Girdi: fare = gameplay_input.f_handleInput; dokunmatik / kumanda = station_actions.
extends "res://scripts/core/game_module.gd"

const ILK_GUN := 3              # bu gunden once cikmaz (ogretici + ilk gunler korunur)
const ORAN := 0.09              # uygun her yeni musteri icin olasilik (aralik dolunca)
const ARA := 3                  # iki firari arasinda en az bu kadar musteri
const GUN_MAX := 3              # gunluk tavan
const SON_SN := 20.0            # gun bitimine bu kadar saniye kala yeni firari gelmez
const ILK_BEKLE := 3            # gun basinda ilk firari icin: ilk iki musteri normal, ucuncusu firari olabilir
const HIZ := 128.0              # kacis hizi (px/sn); normal cikis 100
const IVME_SN := 0.22           # sifirdan tam hiza cikis suresi (aniden firlar)
const ILK_HIZ := 0.75           # oyuncunun GORDUGU ILK firari bu carpanla (sopayi ilk kez ogrenirken biraz daha yavas kosar)
const VURUS_X := 34.0           # yatay vurus payi (px); dokunmatikte +DOKUNMA
const VURUS_UST := 66.0         # musterinin ayagindan yukari (govde + bas)
const VURUS_ALT := 8.0
const DOKUNMA := 12.0
const YAKALA_PRIM := 0.0        # yakalaninca satis degerinin USTUNE eklenen oran (kullanici: "satis degerinin aynisi dussun" -> 0 = bonus yok; ayar kolu)
const SERSEM_SN := 0.9          # vurulan kisinin sersem bekleme suresi
const VURUS_SN := 0.34          # vurus animasyonu
const BEKLE_SN := 0.35          # vurustan sonra sopa duvara doner, bu sure sonra yeniden alinabilir
const PARA_MIN := 3
const PARA_MAX := 8

var zar_test: float = -1.0      # YALNIZ TESTLER: >= 0 ise f_dene'nin zari (0 = hep tutar, 1 = hic); -1 = firari uretecinin zari (oyunun varsayilani; --test altinda 1.0 ile baslar)
var _rng := RandomNumberGenerator.new()

func _init(owner_game: Node) -> void:
	super._init(owner_game)
	_rng.seed = 7919   # f_sifirla (gun basi) gunun numarasindan yeniden tohumlar; o ana kadar sabit
	# Testler (--test): uretim KAPALI baslar (zar hep "hic"); eski tohumlu testler / referanslar firari yuzunden kaymaz. Firariyi deneyen testler ve botlar
	# zar_test = -1.0 ile acar (ayri uretec). Gercek oyunda (--test yok) uretim her zaman aciktir.
	if "--test" in OS.get_cmdline_user_args(): zar_test = 1.0

func _G() -> Variant: return game.j_G

func _st() -> Variant:
	var G: Variant = game.j_G
	return G.get("stat") if G is Dictionary else null

# sopa durumu: faz = "duvarda" | "elde" | "vurus" | "bekle"
func f_sopa() -> Dictionary:
	var G: Variant = game.j_G
	if not (G is Dictionary): return {"faz": "duvarda", "t": 0.0, "x": 0.0, "y": 0.0, "sonuc": ""}
	if not (G.get("sopa") is Dictionary):
		G["sopa"] = {"faz": "duvarda", "t": 0.0, "x": 0.0, "y": 0.0, "sonuc": ""}
	return G["sopa"]

func f_elde() -> bool:
	return str(f_sopa().get("faz")) == "elde"

# gun basi: sopa duvarda, uretec tohumu (gunun numarasindan: ayni gunde ayni dizi)
func f_sifirla() -> void:
	var G: Variant = game.j_G
	if not (G is Dictionary): return
	G["sopa"] = {"faz": "duvarda", "t": 0.0, "x": 0.0, "y": 0.0, "sonuc": ""}
	_rng.seed = int(J.n(G.get("day", 1.0))) * 7919 + 13

# firari musteri (henuz sonuclanmamis: kacmakta / sersem ya da kacacak) var mi
func f_aktif() -> bool:
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (G.get("customers") is Array): return false
	for c in G.customers:
		if J.truth(c.get("firari")) and not (str(c.get("state")) in ["leave", "sersem"]): return true
	return false

# kacmakta olan firariler (state == "kac")
func f_kacanlar() -> Array:
	var out: Array = []
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (G.get("customers") is Array): return out
	for c in G.customers:
		if str(c.get("state")) == "kac": out.append(c)
	return out

# sopa duvarda gorunsun mu (cizim + tiklama): oyun sahnesi, ogretici disinda, firarinin cikabilecegi gunden itibaren
func f_gorunur() -> bool:
	var G: Variant = game.j_G
	if not (G is Dictionary) or str(G.get("scene")) != "play": return false
	if J.truth(game.gameplay_input.f_tutBusy()): return false
	return J.n(G.get("day", 0.0)) >= float(ILK_GUN) or f_aktif()

# sopa su an tiklanip alinabilir mi
func f_alinabilir() -> bool:
	return f_gorunur() and str(f_sopa().get("faz")) == "duvarda"

# bu musteri firariye cevrilebilir mi (aralik / olasilik disindaki tum kosullar)
func f_uygun(c: Variant) -> bool:
	var G: Variant = game.j_G
	var st: Variant = _st()
	if not (G is Dictionary) or not (st is Dictionary) or not (c is Dictionary): return false
	if J.n(G.get("day", 0.0)) < float(ILK_GUN): return false
	if J.truth(game.gameplay_input.f_tutBusy()): return false
	if J.truth(c.get("homeless")) or J.truth(c.get("acele")) or J.truth(c.get("elestirmen")) or J.truth(c.get("firari")): return false
	if J.truth(game.progression_system.f_fermanSehri(G)): return false
	if J.truth(G.get("kesinti")) or J.truth(game.leader_system.f_liderBekliyor()): return false
	if J.n(G.get("timeLeft", 0.0)) < SON_SN: return false
	if J.n(st.get("firariVar", 0.0)) >= float(GUN_MAX): return false
	if f_aktif(): return false
	var items: Variant = c.get("items")
	if not (items is Array) or items.is_empty(): return false
	for it in items:
		if it.get("tarif") != null: return false   # adiyla istenen tarif siparisi (ozel sos kurali) firari olmaz
	return true

# gelen her yeni (evsiz olmayan) musteri icin bir kez (acele_system.f_dene ile ayni yerden): aralik sayaci azalir,
# kosullar + zar uygunsa musteri firari olur. zar < 0: firari uretecinin zari; testte 0.0 (her zaman) / 1.0 (hic) verilir.
func f_dene(c: Variant, zar: float = -1.0) -> bool:
	var st: Variant = _st()
	if not (st is Dictionary) or not (c is Dictionary): return false
	if J.truth(c.get("homeless")): return false
	var bekle: float = maxf(0.0, J.n(st.get("firariBekle", float(ILK_BEKLE))) - 1.0)
	st["firariBekle"] = bekle
	if bekle > 0.0 or not f_uygun(c): return false
	var z: float = zar if zar >= 0.0 else zar_test
	if z < 0.0: z = _rng.randf()
	if z >= ORAN: return false
	f_yap(c)
	return true

# musteriyi firari yap (isaret + sayaclar; siparis / sabir aynen kalir)
func f_yap(c: Dictionary) -> void:
	c["firari"] = true
	var st: Variant = _st()
	if st is Dictionary:
		st["firariVar"] = J.n(st.get("firariVar", 0.0)) + 1.0
		st["firariBekle"] = float(ARA)

# firari tezgaha ulasti (customer_system.f_updateCustomers, walkin -> wait): hicbir sey gostermez (surpriz); ipucu teslim aninda
func f_geldi(_c: Variant) -> void:
	pass

# customer_system.f_payCustomer'in basinda: firari ODEMEZ, kosmaya baslar. true = odeme yapilmadi (cagiran cikar).
func f_odemeKesildi(c: Variant) -> bool:
	if not (c is Dictionary) or not J.truth(c.get("firari")) or str(c.get("state")) != "wait": return false
	var deger: float = maxf(1.0, floorf(J.n(c.get("earn", 0.0))))
	c["state"] = "kac"
	c["frT"] = 0.0
	c["frDir"] = 1.0 if J.n(c.get("x", 0.0)) < float(game.j_W) * 0.5 else -1.0   # UZAK kenara: sopayi alip vurmaya zaman kalsin
	c["frPara"] = deger
	var S0: Variant = game.j_G.get("stats")
	c["frHiz"] = HIZ * (1.0 if (S0 is Dictionary and J.truth(S0.get("firariGordu"))) else ILK_HIZ)   # ilk firari yavas: ogrenme firsati
	c["bubble"] = 0.0
	c["mood"] = "kac"
	c["line"] = ""
	c["lineT"] = 0.0
	game.event_system.f_addTrash(game.j_TRASH_PER_SALE)   # yemek servis edildi: ambalaj cope ayni sekilde karisir
	J.method(game.j_SFX, "firari", [])
	game.effects.f_shake(2.0)
	game.effects.f_ftext("KAÇIYOR!", J.getv(c, "x"), J.n(J.getv(c, "y")) - 70.0, J.getv(game.j_P, "bad"), {"life": 1.6, "sc": 1.6})
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary and not J.truth(S.get("firariGordu")):
		S["firariGordu"] = 1.0
		game.session_system.f_say("Parayı vermeden kaçıyor! Duvardaki sopayı kap, vur — paralar düşer")
		J.setv(game.j_G, "hintT", 3.6)
	return true

# her kare, customer_system.f_updateCustomers'tan: "kac" / "sersem" musterisinin hareketi. true = musteri kaldirilsin
func f_guncelle(c: Dictionary, dt: float) -> bool:
	var s := str(c.get("state"))
	if s == "kac":
		c["frT"] = J.n(c.get("frT", 0.0)) + dt
		var v: float = J.n(c.get("frHiz", HIZ)) * minf(1.0, J.n(c.frT) / IVME_SN)
		c["x"] = J.n(c.get("x", 0.0)) + J.n(c.get("frDir", 1.0)) * v * dt
		c["bubble"] = 0.0
		if J.n(c.x) < -40.0 or J.n(c.x) > float(game.j_W) + 40.0:
			f_kactiGitti(c)
			return true
	elif s == "sersem":
		c["sersemT"] = J.n(c.get("sersemT", 0.0)) + dt
		if J.n(c.sersemT) >= SERSEM_SN:
			c["state"] = "leave"
			c["leaveDir"] = J.n(c.get("frDir", 1.0))
	return false

# kosan firari ekrandan cikti: para gitti
func f_kactiGitti(c: Dictionary) -> void:
	var st: Variant = _st()
	var para: float = J.n(c.get("frPara", 0.0))
	if st is Dictionary:
		st["firariKacan"] = J.n(st.get("firariKacan", 0.0)) + 1.0
		st["firariKayip"] = J.n(st.get("firariKayip", 0.0)) + para
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary: S["firariKacan"] = J.n(S.get("firariKacan", 0.0)) + 1.0
	game.seri_system.f_boz(c)
	J.method(game.j_SFX, "angry", [])
	game.effects.f_shake(2.5)
	var ex: float = clampf(J.n(c.get("x", 0.0)), 40.0, float(game.j_W) - 40.0)
	game.effects.f_ftext(str(game.localization.f_T("KAÇTI!")) + " -$" + str(game.math_utils.f_fmtMoney(para)), ex, J.n(c.get("y", 152.0)) - 60.0, J.getv(game.j_P, "bad"), {"life": 2.0, "sc": 1.4})

# ------------------------------------------------------------------ sopa
# duvardan sopayi al. Elde urun varsa (fare yolunda diger tiklamalar gibi) once yerine konur. true = sopa elde
func f_sopaAl() -> bool:
	if not f_alinabilir(): return false
	var G: Dictionary = game.j_G
	if J.truth(G.get("hand")):
		if not J.truth(game.drag_system.f_returnItem(G.get("hand"))):
			J.method(game.j_SFX, "bad", [])
			game.session_system.f_say("Koyacak yer yok — tezgâhta yer aç")
			return false
		G["hand"] = null
	var sp: Dictionary = f_sopa()
	sp["faz"] = "elde"
	sp["t"] = 0.0
	J.method(game.j_SFX, "pick", [])
	return true

# sopayi duvara geri as (bos tiklama / geri tusu)
func f_sopaBirak() -> bool:
	var sp: Dictionary = f_sopa()
	if str(sp.get("faz")) != "elde": return false
	sp["faz"] = "duvarda"
	sp["t"] = 0.0
	J.method(game.j_SFX, "drop", [])
	return true

# fare yolu (gameplay_input.f_handleInput): true = tiklama sopaya aitti (tuketildi)
func f_tik(px: float, py: float) -> bool:
	var sp: Dictionary = f_sopa()
	var faz := str(sp.get("faz"))
	if faz == "elde":
		if f_kancadaMi(px, py):
			f_sopaBirak()
			return true
		f_vur(px, py)
		return true
	if faz == "duvarda" and f_kancadaMi(px, py) and f_alinabilir():
		f_sopaAl()   # elde urun varsa yerine konur; yer yoksa uyari verilir. Tiklama her halde sopaya aittir
		return true
	return false

func f_kancadaMi(px: float, py: float) -> bool:
	if not f_gorunur(): return false
	var s: Dictionary = game.j_ST.get("sopa", {})
	if s.is_empty(): return false
	return J.truth(game.math_utils.f_inRect(px, py, J.n(s.x), J.n(s.y), J.n(s.w), J.n(s.h)))

# kosan firarinin vurus kutusu (ayaktan yukari); dokunmatikte genis
func f_vurulur(c: Dictionary, px: float, py: float) -> bool:
	if str(c.get("state")) != "kac": return false
	var pad: float = DOKUNMA if J.truth(game.j_TOUCH) else 0.0
	return absf(px - J.n(c.get("x", 0.0))) <= VURUS_X + pad and py >= J.n(c.get("y", 0.0)) - VURUS_UST - pad and py <= J.n(c.get("y", 0.0)) + VURUS_ALT + pad

# (px, py) noktasina vur: sonuc "yakala" | "yanlis" | "bos". Sopa her durumda animasyona girer, sonra duvara doner.
func f_vur(px: float, py: float) -> String:
	var sp: Dictionary = f_sopa()
	if str(sp.get("faz")) != "elde": return ""
	var G: Dictionary = game.j_G
	var hedef: Variant = null
	var en_yakin: float = INF
	for c in G.customers:
		if f_vurulur(c, px, py) and absf(px - J.n(c.x)) < en_yakin:
			en_yakin = absf(px - J.n(c.x))
			hedef = c
	var sonuc := "bos"
	if hedef != null:
		f_yakala(hedef)
		sonuc = "yakala"
	else:
		var masum: Variant = f_masumuBul(px, py)
		if masum != null:
			f_yanlis(masum)
			sonuc = "yanlis"
		else:
			J.method(game.j_SFX, "swoosh", [])
	sp["faz"] = "vurus"
	sp["t"] = 0.0
	sp["x"] = px
	sp["y"] = py
	sp["sonuc"] = sonuc
	return sonuc

# vurus noktasindaki firari olmayan musteri (bekleyen / yeni gelen / giden)
func f_masumuBul(px: float, py: float) -> Variant:
	var G: Dictionary = game.j_G
	var pad: float = DOKUNMA if J.truth(game.j_TOUCH) else 0.0
	for c in G.customers:
		if str(c.get("state")) in ["kac", "sersem"]: continue
		if absf(px - J.n(c.get("x", 0.0))) <= 20.0 + pad and py >= J.n(c.get("y", 0.0)) - 54.0 - pad and py <= J.n(c.get("y", 0.0)) + pad:
			return c
	return null

# firari yakalandi: durur (sersem), para sacilir, kayitlar
func f_yakala(c: Dictionary) -> void:
	var para: float = J.n(c.get("frPara", 0.0))
	var prim: float = floorf(para * YAKALA_PRIM + 0.5)
	var toplam: float = para + prim
	c["state"] = "sersem"
	c["sersemT"] = 0.0
	c["mood"] = "kac"
	var st: Variant = _st()
	if st is Dictionary:
		st["firariYakalan"] = J.n(st.get("firariYakalan", 0.0)) + 1.0
		st["firariKazanc"] = J.n(st.get("firariKazanc", 0.0)) + toplam
		st["earned"] = J.n(st.get("earned", 0.0)) + toplam   # tahsilat = fis = gun sonu geliri
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary: S["firari"] = J.n(S.get("firari", 0.0)) + 1.0
	game.seri_system.f_teslimSonu(c, true, 0.0)
	f_paralariSac(c, int(toplam))
	J.method(game.j_SFX, "bonk", [])
	J.method(game.j_SFX, "cash", [])
	game.effects.f_shake(3.2)
	game.effects.f_flash(0.1, "#fff0b8")
	var cx: float = J.n(c.get("x", 0.0)); var cy: float = J.n(c.get("y", 0.0))
	game.effects.f_burst(cx, cy - 36.0, 14.0, ["#ffe27a", "#ffffff", "#ffb84a"], {"spMax": 90.0, "up": 20.0, "type": "star", "sz": 2.0})
	game.effects.f_ftext("BONK!", cx, cy - 78.0, "#ffffff", {"life": 1.1, "sc": 1.7})
	game.effects.f_ftext(str(game.localization.f_T("YAKALADIN!")) + " +$" + str(game.math_utils.f_fmtMoney(toplam)), cx, cy - 92.0, J.getv(game.j_P, "au1"), {"life": 1.9})

# paralari sac: toplam tam sayi, n bozuk para (coin_share ile bolunur: toplam = fis)
func f_paralariSac(c: Dictionary, toplam: int) -> void:
	var n: int = clampi(int(floorf(float(toplam) / 10.0 + 0.5)), PARA_MIN, PARA_MAX)
	n = mini(n, maxi(1, toplam))   # her bozuk para en az 1
	for i in n:
		game.j_G["coins"].push_back({"x": J.n(c.get("x", 0.0)) + game.math_utils.f_rnd(-12.0, 12.0), "y": J.n(c.get("y", 0.0)) - 34.0,
			"vy": game.math_utils.f_rnd(-190.0, -100.0), "vx": game.math_utils.f_rnd(-80.0, 80.0),
			"v": game.payment_system.coin_share(toplam, n, i), "t": game.math_utils.f_rnd(0.0, 3.0), "landed": 0.0, "life": 0.0, "ph": game.math_utils.f_rnd(0.0, 6.0)})

# masum musteriye vuruldu: kizip gider (sabri bitmis gibi), seri kopar
func f_yanlis(c: Dictionary) -> void:
	var st: Variant = _st()
	var bekliyordu: bool = str(c.get("state")) in ["wait", "walkin"]
	if st is Dictionary:
		st["firariYanlis"] = J.n(st.get("firariYanlis", 0.0)) + 1.0
		if bekliyordu: st["lost"] = J.n(st.get("lost", 0.0)) + 1.0
	if bekliyordu:
		c["state"] = "leave"
		c["leaveDir"] = 1.0 if J.n(c.get("x", 0.0)) >= float(game.j_W) * 0.5 else -1.0
		c["mood"] = "angry"
		c["bubble"] = 0.0
		game.seri_system.f_boz(c)
	else:
		c["mood"] = "angry"
	J.method(game.j_SFX, "bonk", [])
	J.method(game.j_SFX, "angry", [])
	game.effects.f_shake(2.4)
	var cx: float = J.n(c.get("x", 0.0)); var cy: float = J.n(c.get("y", 0.0))
	game.effects.f_ftext("OLMADI!", cx, cy - 70.0, J.getv(game.j_P, "bad"), {"life": 1.5, "sc": 1.4})
	game.ret_fx.f_ret()   # imlecin yaninda kirmizi X (reddedilen islem geri bildirimi)

# her kare (game_loop): sopanin vurus / bekleme zamanlayicilari
func f_tick(dt: float) -> void:
	var sp: Dictionary = f_sopa()
	var faz := str(sp.get("faz"))
	if faz == "vurus":
		sp["t"] = J.n(sp.get("t", 0.0)) + dt
		if J.n(sp.t) >= VURUS_SN:
			sp["faz"] = "bekle"
			sp["t"] = 0.0
	elif faz == "bekle":
		sp["t"] = J.n(sp.get("t", 0.0)) + dt
		if J.n(sp.t) >= BEKLE_SN:
			sp["faz"] = "duvarda"
			sp["t"] = 0.0
	elif faz == "elde":
		# sopa elde iken sahne oyun degilse (mola / gun sonu) ya da oyun ogretici olduysa duvara doner
		var G: Variant = game.j_G
		if G is Dictionary and str(G.get("scene")) != "play": sp["faz"] = "duvarda"

# vurus animasyonu ilerlemesi 0..1 (cizim)
func f_vurusIlerleme() -> float:
	var sp: Dictionary = f_sopa()
	if str(sp.get("faz")) != "vurus": return -1.0
	return clampf(J.n(sp.get("t", 0.0)) / VURUS_SN, 0.0, 1.0)
