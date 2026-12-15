# Save system. See CODE_MAP.md.
extends "res://scripts/core/game_module.gd"

# core.js:649
func f_volYukle() -> Variant:
	var v_v: Variant = null
	var v_e: Variant = null
	var ayrac := JSON.new()   # 21. tur: bozuk ses ayari motor konsoluna hata yazmasin (JSON.parse_string yazar)
	var ham: String = J.s((J.method(game.j_localStorage, "getItem", [game.j_VOLKEY]) if J.truth(J.method(game.j_localStorage, "getItem", [game.j_VOLKEY])) else "null"))
	v_v = ayrac.data if ayrac.parse(ham) == OK else null
	if J.truth(v_v):
		if J.eq(J.kind(J.getv(v_v, "mus")), "number"):
			J.setv(game.j_VOL, "mus", game.math_utils.f_clamp(floor(J.getv(v_v, "mus") + 0.5), 0.0, 100.0))
		if J.eq(J.kind(J.getv(v_v, "sfx")), "number"):
			J.setv(game.j_VOL, "sfx", game.math_utils.f_clamp(floor(J.getv(v_v, "sfx") + 0.5), 0.0, 100.0))
		if J.eq(J.kind(J.getv(v_v, "muted")), "boolean"):
			game.j_MUTED = J.getv(v_v, "muted")
	return null

# core.js:659
func f_volKaydet() -> Variant:
	var v_e: Variant = null
	J.method(game.j_localStorage, "setItem", [game.j_VOLKEY, JSON.stringify({"mus": J.getv(game.j_VOL, "mus"), "sfx": J.getv(game.j_VOL, "sfx"), "muted": game.j_MUTED})])
	return null

# core.js:974
func f_saveUyar() -> Variant:
	if ((J.truth(game.j_SAVE_UYARILDI) or J.eq(game.j_SAVE_DURUM, "ok")) or J.eq(game.j_SAVE_DURUM, "yok")):
		return null
	game.j_SAVE_UYARILDI = true
	if not J.eq(J.kind(J.ref(game.session_system.f_say, 1)), "function"):
		return null
	game.session_system.f_say(("Depolama dolu — ilerleme kaydedilemiyor!" if J.eq(game.j_SAVE_DURUM, "dolu") else ("Kayıt bozuk — yeni oyun başlatıldı" if J.eq(game.j_SAVE_DURUM, "bozuk") else "Kayıt kapalı — ilerleme saklanmıyor!")))
	return null

# game.js:233
func f_saveAll() -> Variant:
	if game.gold.run != "": return null
	# 23. tur: hikaye (ana oyun) bitti = borc 0 -> SERBEST MOD kilidi KALICI olarak acilir (borc odemesi, gun sonu taksidi, gelistirici "SIFIR" hep buradan gecer).
	# Kaydedilen icerikten bagimsiz oldugu icin gun ortasi korumasindan ONCE calisir
	if game.session_system.f_hikayeBittiMi():
		game.session_system.f_serbestAc()
	# 24. tur: gunun ORTASINDA (oyun / mola sahnesi) ilerleme yazilmaz: o gun sayilmaz (gun ici kayit yok, bkz. "GUN ORTASI KAYIT YOK")
	if game.session_system.f_gunIcinde(): return null
	game.f_saveGame({"day": J.getv(game.j_G, "day"), "money": J.getv(game.j_G, "money"), "up": J.getv(game.j_G, "up"), "best": J.getv(game.j_G, "best"), "totalSold": J.getv(game.j_G, "totalSold"), "debt": J.getv(game.j_G, "debt"), "stats": J.getv(game.j_G, "stats"), "custom": J.getv(game.j_G, "custom"), "moto": J.getv(game.j_G, "moto"), "prologueSeen": J.getv(game.j_G, "prologueSeen"), "luck": J.getv(game.j_G, "luck"), "branch": J.getv(game.j_G, "branch"), "city": J.getv(game.j_G, "city"), "dersGorulmus": J.getv(game.j_G, "dersGorulmus"), "fpara": J.getv(game.j_G, "fpara"), "fgun": J.getv(game.j_G, "fgun"), "hane": J.getv(game.j_G, "hane"), "fbatik": J.getv(game.j_G, "fbatik"), "ev": J.getv(game.j_G, "ev"), "bs": J.getv(game.j_G, "bs"), "ozelHedef": J.getv(game.j_G, "ozelHedef"), "ozelGecmis": J.getv(game.j_G, "ozelGecmis"), "bahisGecmis": J.getv(game.j_G, "bahisGecmis"), "tarif": J.getv(game.j_G, "tarif"), "rakipHedef": J.getv(game.j_G, "rakipHedef"), "rakipKapandi": J.getv(game.j_G, "rakipKapandi"), "rakipSeri": J.getv(game.j_G, "rakipSeri"), "macHedef": J.getv(game.j_G, "macHedef"), "icra": game.icra_system.f_kayit(), "hikaye": game.hikaye_system.f_kayit(), "serbest": J.truth(J.getv(game.j_G, "serbest")), "gunBitti": J.truth(J.getv(game.j_G, "gunBitti"))})
	if J.eq(J.kind(J.ref(game.save_system.f_saveUyar, 0)), "function"):
		game.save_system.f_saveUyar()
	return null

# ui.js:623
func f_loadAndGo() -> Variant:
	var v_s: Variant = null
	# 24. tur: Devam Et HER ZAMAN kayittan kurar: ayni oturumda Mola > ANA MENU ile cikilan yarim gunun bellekteki kalintilari (sans, motor, istatistik ...)
	# kalmaz; soguk acilistaki gibi (kayit = gunun basi / gun sonu)
	game.session_system.f_bellegiKayittanKur()
	v_s = game.f_loadGame()
	if J.truth(v_s):
		J.setv(game.j_G, "day", (J.getv(v_s, "day") if J.truth(J.getv(v_s, "day")) else 1.0))
		J.setv(game.j_G, "money", (J.getv(v_s, "money") if J.truth(J.getv(v_s, "money")) else 0.0))
		J.setv(game.j_G, "up", (J.getv(v_s, "up") if J.truth(J.getv(v_s, "up")) else {}))
		J.setv(game.j_G, "best", (J.getv(v_s, "best") if J.truth(J.getv(v_s, "best")) else 1.0))
		J.setv(game.j_G, "totalSold", (J.getv(v_s, "totalSold") if J.truth(J.getv(v_s, "totalSold")) else 0.0))
		J.setv(game.j_G, "debt", (game.j_DEBT_START if J.eq(J.getv(v_s, "debt"), null) else J.getv(v_s, "debt")))
		J.setv(game.j_G, "serbest", J.truth(J.getv(v_s, "serbest")))   # 22. tur: serbest mod kaydi (borc yok)
		if J.truth(J.getv(game.j_G, "serbest")):
			J.setv(game.j_G, "debt", 0.0)
		if J.truth(J.getv(v_s, "stats")):
			J.setv(game.j_G, "stats", J.getv(v_s, "stats"))
		if J.truth(J.getv(v_s, "custom")):
			J.setv(game.j_G, "custom", J.getv(v_s, "custom"))
		J.setv(game.j_G, "dersGorulmus", (not (not J.truth(J.getv(v_s, "dersGorulmus")))))
		J.setv(game.j_G, "fpara", (game.j_FP_BASLANGIC if J.eq(J.getv(v_s, "fpara"), null) else J.getv(v_s, "fpara")))
		J.setv(game.j_G, "fgun", (J.getv(v_s, "fgun") if J.truth(J.getv(v_s, "fgun")) else 0.0))
		J.setv(game.j_G, "hane", (J.getv(v_s, "hane") if J.truth(J.getv(v_s, "hane")) else null))
		J.setv(game.j_G, "fbatik", (J.getv(v_s, "fbatik") if J.truth(J.getv(v_s, "fbatik")) else 0.0))
		J.setv(game.j_G, "ev", (J.getv(v_s, "ev") if J.truth(J.getv(v_s, "ev")) else 0.0))
		J.setv(game.j_G, "branch", (J.getv(v_s, "branch") if J.truth(J.getv(v_s, "branch")) else 0.0))
		J.setv(game.j_G, "city", ((-J.n(1.0)) if J.eq(J.getv(v_s, "city"), null) else J.getv(v_s, "city")))
		J.setv(game.j_G, "rakipHedef", (J.getv(v_s, "rakipHedef") if J.truth(J.getv(v_s, "rakipHedef")) else 0.0))
		J.setv(game.j_G, "rakipKapandi", (not (not J.truth(J.getv(v_s, "rakipKapandi")))))
		J.setv(game.j_G, "rakipSeri", (J.getv(v_s, "rakipSeri") if J.truth(J.getv(v_s, "rakipSeri")) else 0.0))
		J.setv(game.j_G, "macHedef", (J.getv(v_s, "macHedef") if J.truth(J.getv(v_s, "macHedef")) else 0.0))
		game.hikaye_system.f_yukle(J.getv(v_s, "hikaye"))   # gorulen hikaye kartlari (eski kayitta su an saglanan kosullar goruldu sayilir)
		game.icra_system.f_yukle(J.getv(v_s, "icra"), J.n(J.getv(game.j_G, "day")))   # taksit birikimi / ihtar / muhur (eski kayitta taze, ilk ziyaret en erken 1 hafta sonra)
		J.setv(game.j_G, "ozelGecmis", (J.getv(v_s, "ozelGecmis") if J.truth(J.getv(v_s, "ozelGecmis")) else {}))
		var v_bg: Variant = J.getv(v_s, "bahisGecmis")
		J.setv(game.j_G, "bahisGecmis", (v_bg if v_bg is Array else []))
		game.tarif_system.f_yukle(J.getv(v_s, "tarif"))   # Baba'nin Defteri (eski / bozuk kayitta bos defter)
		J.setv(game.j_G, "ozelHedef", (J.getv(v_s, "ozelHedef") if J.truth(J.getv(v_s, "ozelHedef")) else J.add(J.add((J.getv(v_s, "day") if J.truth(J.getv(v_s, "day")) else 1.0), game.j_OZEL_ILK_MIN), floor((game.random_unit() * J.add((game.j_OZEL_ILK_MAK - game.j_OZEL_ILK_MIN), 1.0))))))
		J.setv(game.j_G, "bs", (J.getv(v_s, "bs") if J.truth(J.getv(v_s, "bs")) else null))
	if J.eq(J.kind(J.ref(game.achievement_system.f_basarimBaslat, 1)), "function"):
		game.achievement_system.f_basarimBaslat(true)
	game.save_system.gunici_sil()   # eski surumun gun ici goruntusu varsa at (24. tur: artik hic kullanilmaz)
	if J.truth(v_s) and J.truth(J.getv(v_s, "gunBitti")):
		game.session_system.f_dukkaninaDon()   # gun bitmisti (gun sonu ekraninda / dukkanda cikildi): dukkandan devam, biten gun tekrar oynanmaz
		return null
	game.session_system.f_goIntro()   # gun yarim kalmissa (kayit gunun basindan): gun BASTAN baslar
	return null

# ---------------------------------------------------------------------------
# GUN ORTASI KAYIT YOK (24. tur, kullanici karari: "oyundan cikinca o gun gitsin, kaldigimiz yerden (musteriler vb.) devam etmeyelim; gun bittikten
# sonra save alinir, gun bitmeden kapatirsak gunu bastan baslatalim"). 11. turdaki gun ici anlik goruntu (<anahtar>_gunici) KALDIRILDI
# (git gecmisinde: 18c88f0 ve oncesi). Kural:
#  - ilerleme yalniz KAYIT NOKTALARINDA yazilir: gun sonu (f_endDay), dukkan islemleri (gelistirme ...), yeni gunun baslangici (f_gunBaslat), prolog sonu
#  - gunun ortasinda (oyun / mola sahnesi) f_saveAll() HICBIR sey yazmaz (uygulama arka plana gitse / pencere kapansa da): o gun sayilmaz,
#    kazanc / istatistik / musteri hepsi gider; Devam Et gunu BASTAN baslatir (gunun giris karti)
#  - gun bitmisse (G.gunBitti: gun sonu ekraninda / dukkanda cikildi) Devam Et dukkandan devam eder (biten gun tekrar oynanmaz, kazanci iki kez saymaz)
# Eski surumun yazdigi "<anahtar>_gunici" anahtari artik hicbir yerde okunmaz; gunici_sil() onu temizler (Devam Et, Yeni Oyun, sifirlama).
func gunici_anahtar() -> String: return str(game.j_SAVEKEY) + "_gunici"

func gunici_sil() -> void:
	if game.storage.getItem(gunici_anahtar()) != null: game.storage.removeItem(gunici_anahtar())

# Never rebuild a failed snapshot from a later scene. A retry writes exactly
# the original day and slot, even if the next scene has already started.
var pending_slot := ""
var pending_data := ""
var pending_notice := ""
var recovered_day := 0

func f_saveGame(value: Variant = null) -> Variant:
	if game.gold.run != "": return false
	value.sema = game.j_SAVE_SEMA
	pending_slot = str(game.j_SAVEKEY)
	pending_data = JSON.stringify(value)
	return retry_progress()

func retry_progress() -> bool:
	if pending_slot.is_empty() or pending_data.is_empty(): return false
	game.storage.setItem(pending_slot, pending_data)
	if game.storage.last_error != OK:
		game.j_SAVE_DURUM = "engelli"
		pending_notice = "failed"
		return false
	pending_data = ""
	pending_slot = ""
	pending_notice = ""
	game.j_SAVE_DURUM = "ok"
	game.j_SAVE_UYARILDI = false
	return true

func check_recovery() -> void:
	if not game.storage.kurtarildi: return
	game.storage.kurtarildi = false
	var restored: Variant = f_loadGame()
	if restored is Dictionary:
		recovered_day = maxi(1, int(restored.get("day", 1)))
		pending_notice = "restored"


func f_loadGame() -> Variant:
	var raw: Variant = game.storage.getItem(game.j_SAVEKEY)
	if raw == null:
		game.j_SAVE_DURUM = "yok"
		return null
	var parser := JSON.new()
	var error := parser.parse(str(raw))
	var data: Variant = parser.data if error == OK else null
	if not data is Dictionary or J.n(data.get("sema", 1)) > game.j_SAVE_SEMA:
		game.j_SAVE_DURUM = "bozuk"
		return null
	if not data.has("sema"): data.sema = 1.0
	data = kayit_temizle(data)
	game.j_SAVE_DURUM = "engelli" if pending_slot == str(game.j_SAVEKEY) else "ok"
	return data

# ---------------------------------------------------------------------------
# KAYIT DOGRULAMA (21. tur, bagimsiz denetim C-05): ilerleme kaydi JSON olarak gecerli ama alan turleri bozuk olabilir (elle duzenleme,
# arac, bozuk disk; ornek money:"5000"). Eskiden alanlar yalniz "dogruluk" ile alinirdi: tur bozuk deger her karede betik hatasi uretir
# ve ayni turle yeniden yazilirdi (kendiliginden duzelmez). Artik yuklerken her alanin turu / araligi dogrulanir; gecersiz olan
# atilir (oyun varsayilani uygular), aralik disi olan siniri alir. tarif / hikaye / icra kendi modullerinde dogrulanir.
# Sinirlar KURAL degil, koruma sinirlaridir (gercek oyunun ulasamayacagi buyuklukler).
const KAYIT_SAYI := {"day": [1.0, 9999.0], "best": [0.0, 9999.0], "money": [-1.0e12, 1.0e12], "totalSold": [0.0, 1.0e12], "debt": [0.0, 1.0e13],
	"luck": [-1.0e6, 1.0e6], "fpara": [0.0, 1.0e13], "fgun": [0.0, 9999.0], "fbatik": [0.0, 1.0e13], "ev": [0.0, 1.0e13],
	"ozelHedef": [0.0, 1.0e6], "rakipHedef": [0.0, 1.0e6], "rakipSeri": [0.0, 1.0e6], "macHedef": [0.0, 1.0e6]}
const KAYIT_TAMSAYI := {"branch": [0.0, 20.0], "city": [-1.0, 20.0]}
const KAYIT_MANTIK := ["prologueSeen", "dersGorulmus", "rakipKapandi", "serbest", "gunBitti"]
const KAYIT_SOZLUK := ["stats", "custom", "moto", "ozelGecmis"]
var kayit_onarilan := 0   # son yuklemede atilan / sinirlanan alan sayisi (test ve tanilama icin)

func _sayi_mi(v: Variant) -> bool:
	return (typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) and is_finite(float(v))

func _tur_ayni(v: Variant, ornek: Variant) -> bool:
	if typeof(ornek) == TYPE_INT or typeof(ornek) == TYPE_FLOAT: return _sayi_mi(v)
	if ornek == null: return true
	return typeof(v) == typeof(ornek)

func kayit_temizle(data: Dictionary) -> Dictionary:
	kayit_onarilan = 0
	for k in KAYIT_SAYI:
		if not data.has(k): continue
		var r: Array = KAYIT_SAYI[k]
		if _sayi_mi(data[k]):
			var c := clampf(float(data[k]), float(r[0]), float(r[1]))
			if c != float(data[k]): kayit_onarilan += 1
			data[k] = c
		else:
			data.erase(k)
			kayit_onarilan += 1
	for k in KAYIT_TAMSAYI:
		if not data.has(k): continue
		var r: Array = KAYIT_TAMSAYI[k]
		if _sayi_mi(data[k]):
			var c := clampf(floorf(float(data[k]) + 0.5), float(r[0]), float(r[1]))
			if c != float(data[k]): kayit_onarilan += 1
			data[k] = c
		else:
			data.erase(k)
			kayit_onarilan += 1
	for k in KAYIT_MANTIK:
		if data.has(k) and typeof(data[k]) != TYPE_BOOL:
			if _sayi_mi(data[k]): data[k] = float(data[k]) != 0.0
			else: data.erase(k)
			kayit_onarilan += 1
	if data.has("up"):
		if data.up is Dictionary:
			var up: Dictionary = {}
			for id in data.up:
				if _sayi_mi(data.up[id]): up[id] = clampf(floorf(float(data.up[id]) + 0.5), 0.0, 99.0)
				else: kayit_onarilan += 1
			data.up = up
		else:
			data.erase("up")
			kayit_onarilan += 1
	# Older Gold saves included rice plates in the İskender counter. Only split
	# sales identified by the product journal, keeping legacy plate sales intact.
	if data.get("stats") is Dictionary and not data.stats.has("pilav"):
		var stats: Dictionary = data.stats
		var book: Variant = stats.get("goldFood")
		stats.pilav = 0.0
		if book is Dictionary and book.get("served") is Dictionary and _sayi_mi(book.served.get("pilav")) and _sayi_mi(stats.get("isk")):
			stats.pilav = clampf(book.served.pilav, 0.0, maxf(0.0, stats.isk))
			stats.isk -= stats.pilav
	for k in KAYIT_SOZLUK:
		if not data.has(k): continue
		if not data[k] is Dictionary:
			data.erase(k)
			kayit_onarilan += 1
			continue
		var ornek: Variant = game.j_G.get(k) if game.j_G is Dictionary else null
		if ornek is Dictionary:
			for id in ornek:
				var varsayilan: Variant = ornek[id].duplicate(true) if (ornek[id] is Dictionary or ornek[id] is Array) else ornek[id]
				if not data[k].has(id):
					data[k][id] = varsayilan   # eski surumde olmayan alan: varsayilan (hata sayilmaz)
				elif not _tur_ayni(data[k][id], ornek[id]):
					data[k][id] = varsayilan
					kayit_onarilan += 1
	if data.has("bs") and data.bs != null and not data.bs is Dictionary:
		data.erase("bs")
		kayit_onarilan += 1
	return data


func f_clearSave() -> Variant:
	if game.storage.getItem(game.j_SAVEKEY) != null:
		game.storage.removeItem(game.j_SAVEKEY)
		if game.storage.last_error != OK:
			pending_notice = "delete"
			return false
	if pending_slot == str(game.j_SAVEKEY):
		pending_slot = ""
		pending_data = ""
		pending_notice = ""
	game.save_system.gunici_sil()
	return true
