# Dukkan itibari (birlesik surum, 17. tur): isletme oyunlarinin "yildiz puani" dongusu. Itibar 0-5 araligindadir (yeni oyunda 2,5 =
# notr) ve SON GUNLERIN NOTUNU izler: her gun sonunda gun notu (S / A / B / C, seri_system.f_gunNotu) bir HEDEF itibar belirler
# ve itibar o hedefe dogru ADIM kadar yurur (ussel ortalama). Boylece 5 yildizda kalmak SUREKLI S gunu ister, kotu gun hemen asagi
# ceker, hep ayni notu alan oyuncu o notun hedefinde oturur; toplamali bir puandaki gibi "birkac haftada 5'e yapisip orada kalma"
# ya da sonsuz batis yoktur. Yuksek itibar = biraz daha cok musteri + biraz daha fazla bahsis; dusuk itibar = tersi. Etki KUCUK ve
# notr noktadan simetriktir: musteri gelis ARALIGI x (1 - MUSTERI x (itibar - 2,5)) -> 5 yildizda %7,5 daha sik (+%8 musteri),
# 0 yildizda %7,5 daha seyrek; bahsis x (1 + BAHSIS x (itibar - 2,5)) -> 5 yildizda +%12,5, 0 yildizda -%12,5.
# Ceza kurallari DEGISMEDI: itibar yalniz beceriye bagli bir carpan; sure, sabir, icra, borc, ceza degerlerine dokunmaz. Iyi
# oyuncuya daha cok musteri = daha sik gelen is; yani itibar odul oldugu kadar tempo baskisidir (gun suresi ayni).
# Durum: kalici stats.itibar (0..5; yoksa BASLA), stats.itibarEn (en yuksek), stats.itibarGordu (ipucu bir kez), gunluk stat.itibarFark
# (gun sonu degisimi).
# Cizim: gun giris karti satiri rendering/ui/title_draw.gd (f_satirGoster / f_yildizCiz), gun sonu yazisi f_gunSonu. Sabitler tek
# yerde; ayar notu: ECONOMY.md "17. tur".
extends "res://scripts/core/game_module.gd"

const BASLA := 2.5                 # yeni oyunda itibar (notr)
const NOTR := 2.5                  # etkinin sifir oldugu itibar
const TAVAN := 5.0
const MUSTERI := 0.03              # notrden her yildiz farki icin musteri gelis araligi degisimi
const BAHSIS := 0.05               # notrden her yildiz farki icin bahsis degisimi
const GOSTER_GUN := 3              # gun giris kartinda bu gunden itibaren gorunur (ogretici gunler sade kalir)
const HEDEF := {"S": 5.0, "A": 3.5, "B": 2.0, "C": 0.5}   # gun notunun cekmeye calistigi itibar
const ADIM := 0.20                 # gun sonunda itibarin hedefe dogru yuruyecegi kesir (0,2 = son ~5 gunun agirlikli ortalamasi)
const FARK_GOSTER := 0.05          # gun sonu yazisi bu kadar degisimden itibaren (hedefe oturmus itibarin kipirtisi yazilmaz)
const YILDIZ_SATIR := 45.0         # bes yildizin kapladigi genislik (5 x 9 px adim)
const YILDIZ_BOSLUK := 8.0         # yildizlar ile etki metni arasi
const YILDIZ_PAY := 0.25           # dolu yildiz = tam kisim(itibar + PAY): 5. yildiz ancak 4,75 ve ustunde dolar (surekli S gunleri)

func _S() -> Variant:
	var G: Variant = game.j_G
	return G.get("stats") if G is Dictionary else null

func _st() -> Variant:
	var G: Variant = game.j_G
	return G.get("stat") if G is Dictionary else null

# gecerli itibar (0..5); eski kayit / yeni oyun: BASLA
func f_deger() -> float:
	var S: Variant = _S()
	if not (S is Dictionary): return BASLA
	return clampf(J.n(S.get("itibar", BASLA)), 0.0, TAVAN)

# musteri gelis araligi carpani (spawn zamanlayicisi; < 1 = daha sik)
func f_aralik(deger: float = -1.0) -> float:
	var d: float = f_deger() if deger < 0.0 else clampf(deger, 0.0, TAVAN)
	return 1.0 - MUSTERI * (d - NOTR)

# bahsis carpani (> 1 = daha fazla)
func f_bahsisCarpan(deger: float = -1.0) -> float:
	var d: float = f_deger() if deger < 0.0 else clampf(deger, 0.0, TAVAN)
	return 1.0 + BAHSIS * (d - NOTR)

# musteri bahsisi (customer_system.f_payCustomer; elestirmen yorumundan sonra): tam dolar, sifir ya da eksi bahsise dokunulmaz
func f_bahsis(tip: float) -> float:
	if tip <= 0.0: return tip
	return floorf(tip * f_bahsisCarpan() + 0.5)

# gun notunun itibari cekmeye calistigi deger (""/bilinmeyen not = -1: itibar degismez)
func f_hedef(not_: String) -> float:
	return float(HEDEF.get(not_, -1.0))

# o gun notu bu itibardan (verilmezse gecerli itibardan) baslayan bir gunde itibari ne kadar oynatir
func f_degisim(not_: String, deger: float = -1.0) -> float:
	var h: float = f_hedef(not_)
	if h < 0.0: return 0.0
	var d: float = f_deger() if deger < 0.0 else clampf(deger, 0.0, TAVAN)
	return (h - d) * ADIM

# gun sonu (session_system.f_endDay): gunun notu itibari hedefine dogru yuruter. Musteri gelmediyse ("" notu) degismez.
func f_gunSonu() -> void:
	var st: Variant = _st()
	var S: Variant = _S()
	if not (st is Dictionary) or not (S is Dictionary): return
	var not_: String = game.seri_system.f_gunNotu(st)
	if f_hedef(not_) < 0.0: return
	var onceki: float = f_deger()
	var yeni: float = clampf(onceki + f_degisim(not_), 0.0, TAVAN)
	S["itibar"] = yeni
	if yeni > J.n(S.get("itibarEn", 0.0)): S["itibarEn"] = yeni
	var fark: float = yeni - onceki
	st["itibarFark"] = fark
	if absf(fark) >= FARK_GOSTER:
		var yaz: String = str(game.localization.f_T("İTİBAR")) + (" +" if fark > 0.0 else " -") + game.math_utils.f_fmtOndalik(absf(fark), 1)
		# 21. tur (bagimsiz denetim B-02): yazi ortada y=22'de tabelanin yazisinin ustune biniyordu (kirmizi ustune kirmizi). Tabelanin altina
		# inmek gun sonu kartinin baslik sekmesine (y 45) biner; bu yuzden yazi SAGA, gun notu damgasinin ustune alinir (ikisi birbirine bagli).
		var sc: float = 1.5
		var w: float = float(game.f_textW(yaz)) * sc
		game.effects.f_ftext(yaz, float(game.j_W) - 8.0 - w * 0.5, 22.0, J.getv(game.j_P, "au1") if fark > 0.0 else "#e2483a", {"life": 2.2, "sc": sc})

# satir ilk gorundugu gunun ilk odemesinde bir kez ne oldugunu soyler (customer_system.f_payCustomer); ogretici gunlerinde sessiz
func f_ipucu() -> void:
	var S: Variant = _S()
	if not (S is Dictionary) or J.truth(S.get("itibarGordu")) or not f_satirGoster(): return
	S["itibarGordu"] = 1.0
	game.session_system.f_say("İTİBAR: son günlerin notunu izler; yüksek itibar = daha çok müşteri ve bahşiş")
	J.setv(game.j_G, "hintT", 3.6)

# gun giris kartinda satir gorunsun mu
func f_satirGoster() -> bool:
	var G: Variant = game.j_G
	return G is Dictionary and J.n(G.get("day", 1.0)) >= float(GOSTER_GUN)

# etki ozeti yuzdeleri (gosterge metni): musteri +/- %, bahsis +/- %
func f_musteriYuzde() -> int:
	return int(roundf((1.0 / f_aralik() - 1.0) * 100.0))

func f_bahsisYuzde() -> int:
	return int(roundf((f_bahsisCarpan() - 1.0) * 100.0))

# dolu yildiz sayisi (0..5): (itibar + YILDIZ_PAY)'nin tam kismi; basarim da ayni olcuyu kullanir
func f_yildizSayi(deger: float = -1.0) -> int:
	var d: float = f_deger() if deger < 0.0 else clampf(deger, 0.0, TAVAN)
	return clampi(int(floorf(d + YILDIZ_PAY)), 0, 5)

var yildiz_say: int = 0            # YALNIZ TESTLER: cizilen yildiz sayaci
var yildiz_dolu: int = 0           # YALNIZ TESTLER: dolu (altin) cizilen yildiz sayaci
var yildiz_alan := Rect2()         # YALNIZ TESTLER: son cizilen yildiz satirinin gercekte kapladigi alan (golge dahil)

# 5 yildizlik satir; (x, y) = sol ust, her yildiz 7 px + 2 px aralik
func f_yildizCiz(x: float, y: float) -> void:
	var dolu: int = f_yildizSayi()
	yildiz_alan = Rect2(x, y, 0.0, 0.0)
	for i in 5:
		var xi: float = x + float(i) * 9.0
		var altin: bool = i < dolu
		yildiz_say += 1
		if altin: yildiz_dolu += 1
		yildiz_alan = yildiz_alan.expand(Vector2(xi + 8.0, y + 8.0))
		game.tarif_draw.f_yildiz(xi, y, game.tarif_draw.ALTIN if altin else game.tarif_draw.ALTIN_BOS)

# gosterge: "+3" / "0" / "-2" (yuzde isareti f_yuzde ile dile gore eklenir)
func _isaret(n: int) -> String:
	return ("+" if n > 0 else "") + str(n)

# gun giris karti satirinin toplam genisligi: yildizlar + bosluk + etki metni (title_draw.f_drawIntro karti buna gore genisletir ve ortalar)
func f_satirGenislik() -> float:
	return YILDIZ_SATIR + YILDIZ_BOSLUK + float(game.f_textW(f_etkiMetni()))

# gun giris karti etki ozeti: "musteri %+3  •  bahsis %+6"
func f_etkiMetni() -> String:
	return str(game.localization.f_T("müşteri")) + " " + game.math_utils.f_yuzde(_isaret(f_musteriYuzde())) + "  •  " + str(game.localization.f_T("bahşiş")) + " " + game.math_utils.f_yuzde(_isaret(f_bahsisYuzde()))
