# Seri (birlesik surum, 15. tur): "kesintisiz servis" zinciri.
# Hizli arcade yemek oyunlarinin ortak geri bildirim dongusu (Diner Dash kalpleri, kombo sayaclari, Papa's puan tavanlari):
# ust uste kusursuz servis edilen musteri sayisi GORUNUR, zincir uzadikca kucuk bir prim getirir, kilometre taslarinda sevinc
# verir, bozulunca belirgin bir kayip olur. Sayac eskiden de vardi (stat.seri, stats.enSeri, 3 basarim); yeni olan gosterge,
# prim ve efektler. Kural DEGISMEDI: temiz teslim (mad degil) +1; sabri biten musteri ya da kusurlu teslim = 0; gun basinda 0.
# Ekonomi: prim = satis degeri x min(TAVAN, ADIM x (zincir - ESIK)), BAHSISTEN SONRA eklenir (bahsise binmez). Kucuk siparislerde
# yuvarlama sifira duser (erken oyun korunur), gec oyunda siparisle birlikte buyur. Sabitler tek yerde; ayar notu: ECONOMY.md.
# Cizim: rendering/ui/seri_draw.gd. Gun notu (S/A/B/C) gun sonu kartinda: f_gunNotu.
extends "res://scripts/core/game_module.gd"

const ESIK := 2                              # prim, zincir bu degeri gecince baslar (3. temiz musteri: %1)
const ADIM := 0.01                           # zincir basamagi basina satis degerinin orani
const TAVAN := 0.10                          # prim tavani (12. musteriden itibaren %10)
const ASAMA: Array[int] = [5, 10, 20, 35]    # kilometre taslari (kutlama + gosterge kademesi)
const ASAMA_AD: Array[String] = ["ISINIYOR!", "ALEV ALDI!", "DURDURULAMAZ!", "EFSANE!"]
const GOSTER := 2                            # gosterge bu zincirden itibaren gorunur
const BOZ_GOSTER := 3                        # bozulma bildirimi icin en az zincir
const KIRIK_SURE := 1.4                      # bozulma gostergesinin ekranda kalma suresi (sn)
const POP_SURE := 0.3                        # her artista plakanin atma suresi (sn)

# gun notu esikleri (kayip / (servis + kayip)); S kayipsiz + cezasiz + en az S_MIN musteri
const S_MIN := 10
const A_ORAN := 0.10
const B_ORAN := 0.25

func _st() -> Variant:
	var G: Variant = game.j_G
	return G.get("stat") if G is Dictionary else null

# oyun saati (G.t); gosterge zaman damgalari gunluk stat'ta durur: gun degisince kendiliginden silinir, kayit sonrasi saat
# sifirlansa bile gecen sure negatif cikip "bitmis" sayilir
func _simdi() -> float:
	var G: Variant = game.j_G
	return J.n(G.get("t", 0.0)) if G is Dictionary else 0.0

# sahnedeki zincir (stat.seri)
func f_sayi() -> int:
	var st: Variant = _st()
	return int(J.n(st.get("seri", 0.0))) if st is Dictionary else 0

# zincir bu degere ulasinca verilecek prim orani (0 .. TAVAN)
func f_oran(seri: int) -> float:
	return clampf(ADIM * float(maxi(0, seri - ESIK)), 0.0, TAVAN)

# satis degerine eklenecek prim (tam dolar; kucukse 0)
func f_prim(deger: float, seri: int) -> float:
	if deger <= 0.0: return 0.0
	return floorf(deger * f_oran(seri) + 0.5)

# bu zincir bir kilometre tasi mi (0 = degil; 1.. = ASAMA sirasi)
func f_asama(seri: int) -> int:
	var i := ASAMA.find(seri)
	return i + 1 if i >= 0 else 0

# zincirin kademesi: kac esigi gecti (0 .. ASAMA.size())
func f_kademe(seri: int) -> int:
	var k := 0
	for e in ASAMA:
		if seri >= e: k += 1
	return k

# siradaki esige ilerleme 0..1 (son kademede 1)
func f_ilerleme(seri: int) -> float:
	var k := f_kademe(seri)
	if k >= ASAMA.size(): return 1.0
	var alt: int = ASAMA[k - 1] if k > 0 else 0
	return clampf(float(seri - alt) / float(ASAMA[k] - alt), 0.0, 1.0)

# bozulma gostergesi: {"n": kopan zincir, "k": 0..1 gecen sure orani}; yoksa bos
func f_kirik() -> Dictionary:
	var st: Variant = _st()
	if not (st is Dictionary) or not st.has("seriKirikT"): return {}
	var gecen: float = _simdi() - J.n(st["seriKirikT"])
	if gecen < 0.0 or gecen >= KIRIK_SURE: return {}
	return {"n": int(J.n(st.get("seriKirikN", 0.0))), "k": gecen / KIRIK_SURE}

# artis atmasi 1..0 (plakayi kisa sure buyutur)
func f_pop() -> float:
	var st: Variant = _st()
	if not (st is Dictionary) or not st.has("seriPopT"): return 0.0
	var gecen: float = _simdi() - J.n(st["seriPopT"])
	if gecen < 0.0 or gecen >= POP_SURE: return 0.0
	return 1.0 - gecen / POP_SURE

# Bir sipariste birden cok kalem olabilir. Ilk kusuru sakla, ancak odemede bir kez say.
func note_issue(c: Dictionary, item: Dictionary, expected: Dictionary, quality: float, sauce_ok: bool, unwanted: bool) -> void:
	if quality >= 0.99 or c.has("_qualityCause"): return
	var reason := "portion"
	if not sauce_ok: reason = "sauce"
	elif unwanted: reason = "extra"
	elif item.kind == "wrap":
		for ingredient in game.ORDER_FIELDS:
			if ingredient in expected.get("yok", []): continue
			var needed := int(game.j_MEAT_NEED) if ingredient == "meat" else 4
			if int(item.get(game.ORDER_FIELDS[ingredient], 0)) < needed:
				reason = ingredient
				break
	c["_qualityCause"] = reason
	if game.gold.active:
		var words: Array = game.day_end_draw.QUALITY.get(game.j_LANG,game.day_end_draw.QUALITY.en)
		game.session_system.f_say(words[game.day_end_draw.ISSUE_LABEL.get(reason,3)])

func perfect_count(st: Variant = null) -> int:
	var d: Variant = _st() if st == null else st
	if not d is Dictionary: return 0
	return maxi(0, int(d.get("musteri", 0)) - int(d.get("kusurlu", 0)))

func main_issue(st: Dictionary) -> String:
	var counts: Dictionary = st.get("hatalar", {})
	var top := ""
	for issue in counts:
		if counts[issue] > counts.get(top, 0): top = issue
	return top

# bir musteri bitti (customer_system.f_payCustomer; prim deger + bahsise zaten eklendi). temiz: kusursuz teslim.
func f_teslimSonu(c: Variant, temiz: bool, prim: float) -> void:
	var st: Variant = _st()
	if not (st is Dictionary): return
	st["musteri"] = J.n(st.get("musteri", 0.0)) + 1.0
	if not temiz:
		st["kusurlu"] = int(st.get("kusurlu", 0)) + 1
		var counts: Dictionary = st.get("hatalar", {})
		var reason: String = c.get("_qualityCause", "portion") if c is Dictionary else "portion"
		counts[reason] = int(counts.get(reason, 0)) + 1
		st["hatalar"] = counts
		f_boz(c)
		return
	var seri: float = J.n(st.get("seri", 0.0)) + 1.0
	st["seri"] = seri
	var S: Variant = game.j_G.get("stats")
	if S is Dictionary and seri > J.n(S.get("enSeri", 0.0)): S["enSeri"] = seri
	if seri > J.n(st.get("seriEn", 0.0)): st["seriEn"] = seri
	st["seriPopT"] = _simdi()
	if seri == float(GOSTER) and S is Dictionary and not J.truth(S.get("seriGordu")) and J.n(game.j_G.get("day", 1.0)) >= 2.0:
		S["seriGordu"] = 1.0   # plaka ilk kez gorunuyor: bir kez ne oldugunu soyle (ogretici gunu degil)
		game.session_system.f_say("Üst üste kusursuz servis = SERİ: prim kazandırır, bozulursa sıfırlanır")
		J.setv(game.j_G, "hintT", 3.4)
	if prim > 0.0:
		st["seriPrim"] = J.n(st.get("seriPrim", 0.0)) + prim
		game.effects.f_ftext(str(game.localization.f_T("SERİ")) + " x" + str(int(seri)) + " +$" + str(game.math_utils.f_fmtMoney(prim)), J.getv(c, "x"), J.n(J.getv(c, "y")) - 60.0, J.getv(game.j_P, "au1"), {"life": 1.5})
	var a := f_asama(int(seri))
	if a > 0: _kutla(c, a)

# zincir koptu (sabri biten musteri ya da kusurlu teslim)
func f_boz(_c: Variant = null) -> void:
	var st: Variant = _st()
	if not (st is Dictionary): return
	var onceki := int(J.n(st.get("seri", 0.0)))
	st["seri"] = 0.0
	if onceki >= BOZ_GOSTER:
		st["seriKirikT"] = _simdi()
		st["seriKirikN"] = float(onceki)

# kilometre tasi kutlamasi: buyuk yazi, yildiz patlamasi, hafif parilti, ses
func _kutla(c: Variant, a: int) -> void:
	var P: Variant = game.j_P
	var cx: float = clampf(J.n(J.getv(c, "x")), 70.0, float(game.j_W) - 70.0)
	var cy: float = J.n(J.getv(c, "y"))
	game.effects.f_ftext(ASAMA_AD[a - 1], cx, cy - 84.0, J.getv(P, "au0"), {"life": 1.9, "sc": 2.0})
	game.effects.f_burst(cx, cy - 40.0, 10.0 + 4.0 * float(a), [J.getv(P, "au0"), J.getv(P, "au1"), "#fff"], {"spMax": 95.0, "up": 35.0, "type": "star", "sz": 2.0})
	game.effects.f_flash(0.06 + 0.02 * float(a), "#ffe2a0")
	J.method(game.j_SFX, "fanfare" if a >= ASAMA.size() else "levelup", [])

# Gun notu hem kayip oranina hem de tamamlanan siparislerin kalitesine bagli.
func f_gunNotu(st: Variant = null) -> String:
	var d: Variant = _st() if st == null else st
	if not (d is Dictionary): return ""
	var servis: float = J.n(d.get("musteri", 0.0))
	var kayip: float = J.n(d.get("lost", 0.0))
	if servis + kayip <= 0.0: return ""
	var kalite := float(perfect_count(d)) / maxf(1.0, servis)
	if kalite >= 0.90 and kayip == 0.0 and J.n(d.get("fine", 0.0)) <= 0.0 and servis >= float(S_MIN): return "S"
	var oran: float = kayip / (servis + kayip)
	if kalite >= 0.80 and oran <= A_ORAN: return "A"
	if kalite >= 0.50 and oran <= B_ORAN: return "B"
	return "C"
