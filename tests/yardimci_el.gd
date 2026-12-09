# YARDIMCI EL (26. tur, kullanici: "yardimci el diye bir yukseltme: malzemeler bittiginde cekmeceyi actigimizda, hicbir malzemeye
# tiklamaya gerek kalmadan, eksik olan butun malzemeler teker teker kendisi dolsun").
# Gercek kare dongusuyle (game.advance) ve gercek fare olaylariyla:
#  1) yukseltme yoksa depo acilinca kendiliginden dolmaz
#  2) seviye 1: depo acilinca 0,30 sn bekler, sonra eksik malzemeleri SIRAYLA (turşu, yogurt, ...) her adimda bir tik miktari (refillPer)
#     0,30 sn arayla doldurur; hicbir malzeme sinirini asmaz; hepsi dolunca depo kendiliginden kapanir; para harcanmaz
#  3) seviye 2: adim araligi 0,14 sn
#  4) depo yarida kapatilirsa dolum durur; tekrar acinca kalan eksikten devam eder
#  5) ayran / tatli / domates / biber de siraya girer; eksik yoksa depo acik kalir (kendiliginden kapanmaz)
#  6) elle tiklamak calismaya devam eder, ustune dolum tasmaz; duraklatilinca dolmaz
#  7) gercek fare: depo istasyonuna dokunmak acar ve el doldurur; satin alma fiyati / onizleme / kayit / 6 dil cevirisi
#  8) gorsel: dolan satir altin cerceveyle yanar (CPU tuvali piksel sayimi), el calismazken cerceve yok
#   godot --headless --path . --script tests/yardimci_el.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var failures: Array[String] = []
var kontrol := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	kontrol += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func fresh(up := {}) -> void:
	game.session_system.f_resetProgress()
	game.j_G.up = up.duplicate()
	game.j_G.day = 6.0
	game.f_startDay()
	game.j_G.tut = 99; game.j_G.shutT = 0; game.j_G.spawnT = 100000; game.j_G.timeLeft = 100000; game.j_G.hintT = 0
	game.j_G.customers = []
	game.controls.set_mode("mouse")

func depo_ac() -> void:
	game.stock_system.f_crateClick(0.0, 0.0)   # kapaliyken herhangi bir tik depoyu acar
	check(game.j_G.crate.open, "depo acildi")

# n kare ilerle; her stok degisimini [kare_no, anahtar, fark] olarak sirayla dondurur
func izle(n: int, baslangic := 0) -> Array:
	var olay: Array = []
	for i in n:
		var once: Dictionary = game.j_G.stock.duplicate()
		step(1)
		for k in game.j_G.stock:
			var fark := float(game.j_G.stock[k]) - float(once[k])
			if fark > 0.0001: olay.append([baslangic + i + 1, k, fark])
	return olay

func tum_dolu() -> bool:
	for oge in game.stock_system.f_crateItems():
		if float(game.j_G.stock[oge[0]]) < float(game.stock_system.f_crateMax(oge[0])) - 0.0001: return false
	return true

func merkez(anahtar: String) -> Vector2:
	var s: Dictionary = game.j_ST[anahtar]
	return Vector2(s.x + s.w / 2, s.y + s.h / 2)

func fare(p: Vector2, asagi: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p; e.pressed = asagi; e.button_index = MOUSE_BUTTON_LEFT
	game._input(e); step(2)

func altin_piksel() -> int:
	var r: Array = game.stock_system.f_cratePanelRect()
	var img: Image = game.screen_canvas.image
	var say := 0
	var alt := Color("#ffd75e")
	for y in range(int(r[1]) - 2, int(r[1] + r[3]) + 3):
		for x in range(int(r[0]) - 2, int(r[0] + r[2]) + 3):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			if img.get_pixel(x, y).is_equal_approx(alt): say += 1
	return say

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/yardimci-el-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var refill := 0.0

	# 1) yukseltme yok: depo acilinca dolmaz
	fresh()
	depo_ac()
	step(240)
	check(float(game.j_G.stock.pickle) == 0.0 and float(game.j_G.stock.yogurt) == 0.0 and game.j_G.crate.open, "yukseltme yokken depo kendiliginden dolmaz, acik kalir")
	check(not game.J.truth(game.J.method(game.j_TUN, "handOn", [game.j_G])), "handOn kapali (yukseltme yok)")

	# 2) seviye 1: bekle + siraylayla + 0,30 sn arayla + kendiliginden kapanma
	fresh({"hand": 1})
	refill = float(game.J.method(game.j_TUN, "refillPer", [game.j_G]))
	var tavan := float(game.stock_system.f_crateMax("pickle"))
	check(refill == 6.0 and tavan == 24.0, "tek dolum 6, tavan 24 (depo seviyesi 0): %s / %s" % [refill, tavan])
	var para := float(game.j_G.money)
	depo_ac()
	var olay := izle(14)
	check(olay.is_empty(), "acilistan sonra ilk 14 karede (0,23 sn) henuz dolum yok (bekleme)")
	olay.append_array(izle(30, 14))
	check(olay.size() >= 1 and olay[0][1] == "pickle" and float(olay[0][2]) == refill, "ilk dolum turşu, tek adimda refillPer: %s" % [olay])
	olay.append_array(izle(240, 44))
	var seri: Array = []
	for o in olay: seri.append(o[1])
	var beklenen: Array = []
	for i in int(tavan / refill): beklenen.append("pickle")
	for i in int(tavan / refill): beklenen.append("yogurt")
	check(seri == beklenen, "siralama: once turşu 4 adim, sonra yogurt 4 adim: %s" % [seri])
	var aralik_ok := true
	for i in range(1, olay.size()):
		var kare_fark: int = int(olay[i][0]) - int(olay[i - 1][0])
		if kare_fark < 17 or kare_fark > 20: aralik_ok = false
	check(aralik_ok, "adimlar 0,30 sn (17-20 kare) arayla: %s" % [olay.map(func(o): return o[0])])
	check(float(game.j_G.stock.pickle) == tavan and float(game.j_G.stock.yogurt) == tavan, "hepsi dolu: %s / %s" % [game.j_G.stock.pickle, game.j_G.stock.yogurt])
	step(60)
	check(not game.j_G.crate.open, "her sey dolunca el calistigi icin depo kendiliginden kapandi")
	check(float(game.j_G.money) == para, "yardimci el para harcamaz")

	# 3) seviye 2: 0,14 sn
	fresh({"hand": 2})
	depo_ac()
	olay = izle(200)
	var hizli_ok := olay.size() == 8
	for i in range(1, olay.size()):
		var kf: int = int(olay[i][0]) - int(olay[i - 1][0])
		if kf < 7 or kf > 10: hizli_ok = false
	check(hizli_ok, "seviye 2: 8 adim, 0,14 sn (7-10 kare) arayla: %s" % [olay.map(func(o): return o[0])])
	check(float(game.J.method(game.j_TUN, "handStep", [game.j_G])) == 0.14, "handStep seviye 2 = 0,14")

	# 4) yarida kapat -> durur; tekrar ac -> kalandan devam
	fresh({"hand": 1})
	depo_ac()
	izle(70)   # bekle (18) + 2-3 adim
	var yari := float(game.j_G.stock.pickle)
	check(yari >= 12.0 and yari < tavan, "yarida: turşu %s" % yari)
	game.j_G.crate.open = false
	var sonra := izle(120)
	check(sonra.is_empty() and float(game.j_G.stock.pickle) == yari, "depo kapaliyken dolum durur")
	depo_ac()
	izle(300)
	check(tum_dolu(), "tekrar acinca kalan eksikten devam eder ve tamamlar")

	# 5) tum kalemler: ayran, tatli, domates, biber; sira; tavanlar
	fresh({"hand": 1, "ayran": 1, "sweet": 1, "iskender": 1, "garnish": 1})
	var kalemler: Array = []
	for oge in game.stock_system.f_crateItems(): kalemler.append(oge[0])
	check(kalemler == ["pickle", "yogurt", "ayran", "sweet", "tomato", "pepper"], "depo kalemleri: %s" % [kalemler])
	depo_ac()
	olay = izle(1500)
	var ilk_gorulen: Array = []
	for o in olay: if not o[1] in ilk_gorulen: ilk_gorulen.append(o[1])
	check(ilk_gorulen == kalemler, "dolum sirasi depo sirasi: %s" % [ilk_gorulen])
	var tasma := false
	for k in kalemler:
		if float(game.j_G.stock[k]) > float(game.stock_system.f_crateMax(k)) + 0.0001: tasma = true
	check(tum_dolu() and not tasma, "alti kalem de dolu ve hicbiri tavani asmadi")
	check(not game.j_G.crate.open, "hepsi dolunca kapandi")
	# eksik yoksa depo acik kalir
	depo_ac()
	step(300)
	check(game.j_G.crate.open, "eksik yoksa depo kendiliginden kapanmaz (el bir sey doldurmadi)")
	game.j_G.crate.open = false
	# kismi eksik: yalniz yogurt eksik
	fresh({"hand": 1})
	game.j_G.stock.pickle = 24.0; game.j_G.stock.yogurt = 10.0
	depo_ac()
	olay = izle(300)
	var yalniz_yogurt := true
	for o in olay: if o[1] != "yogurt": yalniz_yogurt = false
	check(yalniz_yogurt and olay.size() == 3 and float(game.j_G.stock.yogurt) == 24.0 and float(game.j_G.stock.pickle) == 24.0, "yalniz eksik olan doldurulur: %s" % [olay])

	# 6) elle tiklamak calismaya devam eder; duraklatma
	fresh({"hand": 1})
	depo_ac()
	izle(30)   # bekleme bitti, ilk adim atildi
	game.stock_system.f_crateClick(game.stock_system.f_crateSlotRect(1)[0] + 5.0, game.stock_system.f_crateSlotRect(1)[1] + 5.0)   # yogurda elle tikla
	check(float(game.j_G.stock.yogurt) == refill, "elle tiklamak da dolduruyor (yogurt %s)" % game.j_G.stock.yogurt)
	izle(400)
	check(tum_dolu() and float(game.j_G.stock.yogurt) == 24.0, "el + elle tik birlikte: tasma yok, hepsi dolu")
	fresh({"hand": 1})
	depo_ac()
	game.j_G.scene = "pause"
	var duraksa := izle(200)
	game.j_G.scene = "play"
	check(duraksa.is_empty(), "duraklatilinca el dolmaz")
	izle(300)
	check(tum_dolu(), "devam edince dolar")

	# 7) gercek fare: depo istasyonuna dokun
	fresh({"hand": 1})
	var p := merkez("crate")
	fare(p, true); fare(p, false)
	check(game.j_G.crate.open, "depo istasyonuna dokunmak depoyu acar")
	izle(300)
	check(tum_dolu(), "gercek fareyle acilan depoyu da el doldurur")
	# fiyat / seviye / onizleme / kayit
	fresh({})
	game.j_G.scene = "shop"
	var el: Dictionary = game.equipment_system.f_upgById("hand")
	check(el is Dictionary and not el.has("gerek") and el.lv.size() == 2, "yukseltme var, baska yukseltme istemez, iki seviye")
	check(int(game.upgrade_system.price(el)) == 450, "seviye 1 fiyati 450")
	check(str(game.upgrade_system.preview(el)) == str(game.localization.f_T(el.desc)), "ilk seviye onizlemesi aciklama: %s" % game.upgrade_system.preview(el))
	game.j_G.money = 449.0
	check(not game.upgrade_system.buy("hand") and not game.j_G.up.has("hand"), "para yetmezse alinmaz")
	game.j_G.money = 450.0
	check(game.upgrade_system.buy("hand") and game.j_G.money == 0.0 and int(game.j_G.up.hand) == 1, "450'ye alinir")
	check(int(game.upgrade_system.price(el)) == 1500, "seviye 2 fiyati 1500")
	check(str(game.upgrade_system.preview(el)) == "0.3sn > 0.14sn", "ikinci seviye onizlemesi hiz: %s" % game.upgrade_system.preview(el))
	game.j_G.money = 1500.0
	check(game.upgrade_system.buy("hand") and int(game.j_G.up.hand) == 2, "1500'e ikinci seviye")
	game.j_G.money = 99999.0
	check(not game.upgrade_system.buy("hand") and game.upgrade_system.price(el) == null, "ucuncu seviye yok")
	check(int(game.f_loadGame().up.hand) == 2, "kayitta yukseltme seviyesi korunur")
	for dil in ["en", "de", "fr", "es", "pt"]:
		var d: Dictionary = game.j_SOZLUK[dil]
		for anahtar in ["Yardımcı El", "Depo açılınca eksikleri kendisi doldurur", "Kendi dolar", "Hızlı el", "Yardımcı el dolduruyor", "yardımcı el çalışıyor"]:
			check(d.has(anahtar) and str(d[anahtar]) != "" and str(d[anahtar]) != anahtar, "%s cevirisi var: %s" % [dil, anahtar])

	# 8) gorsel: dolan satir altin cerceveyle yanar
	fresh({"hand": 1})
	depo_ac()
	var gorulen := 0
	for i in 60:
		step(1)
		if game.stock_system.f_elCalisiyor() and str(game.j_G.crate.elK) == "pickle": gorulen = max(gorulen, altin_piksel())
	check(gorulen >= 20, "el calisirken dolan satir altin cerceveli cizilir (altin piksel %d)" % gorulen)
	game.j_G.crate.elK = ""
	game.j_G.crate.elDurum = "dolu"
	step(2)
	check(altin_piksel() == 0, "el calismazken altin cerceve yok (%d)" % altin_piksel())

	print("YARDIMCI EL ", JSON.stringify({"kontrol": kontrol, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
