# YUKSELTME KARTI YERI (27. tur). Kullanici: "upgradelerde hepsi altta ayni yerde cikiyor; hangi upgrade'e tikladiysak o artinin YANINDA acilsin;
# alttaki deponun artisina basamiyorsun, diger artilari kapatmayacak sekilde yap".
# Kural (rendering/shop_card.gd + game_setup.gd j_ROZET_YER): kart secili / uzerine gelinen rozetin yaninda acilir; baska HICBIR rozetin gorunen
# kutusunu (+3 px) ortmez; ekran / ust-alt serit disina tasmaz; icerige gore 150..240 px genisliktedir; SATIN AL dugmesi hicbir yaziyi ortmez.
#  1) rozet duzeni: 25 rozet sinirlar icinde, birbirine binmez, kendi istasyonunun yakininda
#  2) HER yukseltme x 6 dil x (ilk / son seviye) icin: kart yanda, hicbir diger rozeti ortmez, rozetin kendisini ortmez, ekran icinde, yazilar kartin icinde,
#     SATIN AL dugmesi yazilarla kesismez
#  3) fare: rozetin uzerine gelmek karti acar; rozetten karta (bosluktan) gecerken kart kapanmaz; disari cikinca kapanir; baska rozete gecince degisir;
#     acik kartin yanindaki DIGER rozetlere tiklanabilir (secim degisir); SATIN AL gercek fare tiklamasiyla alir
#  4) dokunmatik: kartin icine (komsu rozete en yakin noktasina) dokunmak rozete YAPISMAZ; kart hedef listesine girmez
#  5) bildirim karti: acik yukseltme kartini hicbir zaman ortmez
#  6) serit altta (VIEW.top > 0) ve yer bulunamayan durumlar: kart yine ekran icinde, ortulen rozetler ustte yeniden cizilir
#   godot --headless --path . --script tests/yukseltme_karti_yeri.gd --quit-after 6000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(n := 1) -> void:
	for i in n: game.advance(1.0 / 60)

func tikla(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p; e.pressed = down; e.button_index = MOUSE_BUTTON_LEFT
		game._input(e); step(2)

func dokun(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0; e.position = p; e.pressed = down
	game._input(e); step(2)

func tap(p: Vector2) -> void:
	dokun(p, true); dokun(p, false)

func fare(p: Vector2, kare := 2) -> void:
	game.pointer(p); step(kare)

const BOS := Vector2(240.0, 108.0)   # pencerenin ortasi: hicbir rozetin / kartin tipik yeri degil

func dukkan(para := 900000.0) -> void:
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	G.day = 6.0
	G.money = para
	G.prologueSeen = true
	G.dersGorulmus = true
	G.ders = null
	G.scene = "shop"
	for k in ["CUSTOM", "BSP", "TARIFP", "STATS", "SESP", "BRP", "PAYP"]: game.get("j_" + k).open = false
	game.j_VIEW.top = 0.0; game.j_VIEW.bot = 0.0; game.j_VIEW.right = 0.0
	game.j_SHOP.sec = null
	for k in ["hoverId", "hoverT", "hoverSec", "kartId", "kartKutu", "kartAcik", "kartYon"]: game.j_SHOP.erase(k)
	game.j_BSQ.kuyruk = []
	game.j_BSQ.erase("kutu")
	game.controls.set_mode("mouse")
	game.pointer(BOS)
	step(3)

func idler() -> Array:
	var a: Array = []
	for u in game.j_UPG: a.append(str(u.id))
	return a

func rozet(id: String) -> Vector2:
	for u in game.j_UPG:
		if u.id == id:
			var y: Variant = game.interface_draw.f_upgRozetYeri(u)
			return Vector2(float(y[0]), float(y[1]))
	return Vector2(-100, -100)

func kutu(p: Vector2, yari: float) -> Rect2:
	return Rect2(p.x - yari, p.y - yari, 2.0 * yari, 2.0 * yari)

# kart kb'nin kurallari ihlal edip etmedigi: "" = temiz
func ihlal(id: String, kb: Rect2) -> String:
	var alan: Rect2 = game.shop_card.f_alan()
	if not alan.encloses(kb): return "ekran / serit disina tasiyor %s alan %s" % [str(kb), str(alan)]
	# f_alan'a bakmadan, sabit sayilarla: ust serit 0..25 px (VIEW.top == 0) ya da alt serit H-25..H (VIEW.top > 0); kart seridin icine girmez
	if float(game.j_VIEW.top) > 0.0:
		if kb.end.y > 270.0 - 25.0 or kb.position.y < float(game.j_VIEW.top): return "alt seridin icine tasiyor %s" % str(kb)
	elif kb.position.y < 25.0 or kb.end.y > 270.0: return "ust seridin icine tasiyor %s" % str(kb)
	var b: Vector2 = rozet(id)
	if kb.intersects(kutu(b, 5.5)): return "kendi rozetini ortuyor"
	if not kb.grow(16.0).has_point(b): return "rozetten uzak (kart %s rozet %s)" % [str(kb), str(b)]
	for o in idler():
		if o == id: continue
		if kb.intersects(kutu(rozet(o), 8.5)): return "%s rozetini ortuyor (kart %s rozet %s)" % [o, str(kb), str(rozet(o))]
	return ""

func dugme_kutusu(kb: Rect2) -> Rect2:
	return Rect2(kb.end.x - 74.0, kb.end.y - 19.0, 66.0, 15.0)

# karttaki yazilar kartin icinde ve SATIN AL dugmesiyle kesismiyor mu (izle kaydindan)
func yazi_kontrol(kb: Rect2) -> String:
	var izle: Array = game.text_draw.izle
	var d := dugme_kutusu(kb)
	for t in izle:
		if not t.has("s") or t.has("panel") or t.has("dugme"): continue
		var tr := Rect2(float(t.x), float(t.y), float(t.w), 7.0)
		if not kb.has_point(tr.position + Vector2(1.0, 1.0)): continue          # kartin disindaki baska yazilar
		if d.encloses(tr): continue                                              # dugmenin kendi etiketi
		if tr.end.x > kb.end.x - 3.0: return "yazi kartin disina tasiyor: '%s' %s kart %s" % [str(t.s), str(tr), str(kb)]
		if tr.intersects(d): return "yazi SATIN AL dugmesini ortuyor: '%s' %s dugme %s" % [str(t.s), str(tr), str(d)]
	return ""

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/yukseltme-karti-yeri-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	var tum: Array = idler()
	check(tum.size() == 25, "25 upgrade lines (%d)" % tum.size())
	# ---- 1) rozet duzeni
	dukkan()
	var yer: Dictionary = game.j_ROZET_YER
	check(yer.size() == tum.size(), "every upgrade has an explicit badge position (%d of %d)" % [yer.size(), tum.size()])
	var sinir_ihlal := ""
	var ust_uste := ""
	var uzak := ""
	for id in tum:
		var p: Vector2 = rozet(id)
		if p.x < 9.0 or p.x > 471.0 or p.y < 34.0 or p.y > 261.0: sinir_ihlal += " %s%s" % [id, str(p)]
		for o in tum:
			if o <= id: continue
			var q: Vector2 = rozet(o)
			if maxf(absf(p.x - q.x), absf(p.y - q.y)) < 12.0: ust_uste += " %s~%s" % [id, o]
		var u: Dictionary = game.equipment_system.f_upgById(id)
		var st: Variant = game.j_ST.get(str(u.st))
		if st is Dictionary and not Rect2(float(st.x), float(st.y), float(st.w), float(st.h)).grow(24.0).has_point(p): uzak += " %s" % id
	check(sinir_ihlal == "", "badges stay inside the safe bounds:%s" % sinir_ihlal)
	check(ust_uste == "", "no two badges overlap (centers at least 12 px apart):%s" % ust_uste)
	check(uzak == "", "every badge stays within 24 px of its own station:%s" % uzak)
	# ---- 2) her yukseltme x 6 dil x ilk / son seviye
	var sorunlar := ""
	var en_dar := 999.0
	var en_genis := 0.0
	var toplam := 0
	for dil in ["tr", "en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		for id in tum:
			var u: Dictionary = game.equipment_system.f_upgById(id)
			for seviye in [0, u.lv.size()]:
				dukkan()
				game.j_G.up = {}
				if u.has("gerek"): game.j_G.up[u.gerek] = 1.0
				game.j_G.up[id] = float(seviye)
				game.text_draw.izle = []
				game.j_SHOP.sec = id
				step(3)
				game.text_draw.izle = []
				step(1)
				var kb: Rect2 = game.j_SHOP.get("kartKutu", Rect2())
				toplam += 1
				if not (game.j_SHOP.get("kartAcik") == true and game.j_SHOP.get("kartId") == id): sorunlar += "\n  %s/%s/L%d: kart acilmadi" % [dil, id, seviye]; continue
				en_dar = minf(en_dar, kb.size.x); en_genis = maxf(en_genis, kb.size.x)
				var s1 := ihlal(id, kb)
				if s1 != "": sorunlar += "\n  %s/%s/L%d: %s" % [dil, id, seviye, s1]
				var s2 := yazi_kontrol(kb)
				if s2 != "": sorunlar += "\n  %s/%s/L%d: %s" % [dil, id, seviye, s2]
				if kb.size.x < 150.0 or kb.size.x > 240.0 or not is_equal_approx(kb.size.y, game.shop_card.KH): sorunlar += "\n  %s/%s/L%d: kart boyutu %s" % [dil, id, seviye, str(kb.size)]
	game.text_draw.izle = null
	game.localization.f_setLang("tr")
	check(sorunlar == "", "%d cards (25 upgrades x 6 languages x first/last level): next to the badge, no other badge covered, texts inside, BUY button clear of text%s" % [toplam, sorunlar])
	print("KART ISTATISTIK kart=%d en_dar=%.0f en_genis=%.0f" % [toplam, en_dar, en_genis])
	check(en_dar < 200.0 and en_genis > en_dar + 20.0, "the card width follows its content (%.0f .. %.0f px), not one fixed size" % [en_dar, en_genis])
	# kilitli kart (garnish: iskender gerekli) ve ayni yer hesabi deterministik
	dukkan()
	game.j_G.up = {}
	game.j_SHOP.sec = "garnish"; step(3)
	var k1: Rect2 = game.j_SHOP.kartKutu
	step(5)
	check(game.j_SHOP.kartKutu == k1, "the card does not jump between frames (%s vs %s)" % [str(k1), str(game.j_SHOP.kartKutu)])
	# ---- 3) fare
	dukkan()
	var A := "fryer"
	var B := "grill"
	fare(rozet(A), 3)
	check(game.j_SHOP.get("kartId") == A and game.j_SHOP.sec == null, "hovering a badge opens its card without selecting it (%s)" % str(game.j_SHOP.get("kartId")))
	var kb2: Rect2 = game.j_SHOP.kartKutu
	# rozetten karta bosluktan gecis: kart kapanmasin
	var hedef_nokta := kb2.get_center()
	var yol_ok := true
	for i in 12:
		var t := float(i + 1) / 12.0
		fare(rozet(A).lerp(hedef_nokta, t), 1)
		if game.j_SHOP.get("kartId") != A: yol_ok = false
	check(yol_ok, "moving from the badge into the card (through the gap) keeps the card open")
	step(30)
	check(game.j_SHOP.get("kartId") == A, "the pointer resting inside the card keeps it open")
	fare(BOS, 3)
	step(20)
	check(game.j_SHOP.get("kartAcik") == false, "leaving the card closes a hover-only card after a short grace (%s)" % str(game.j_SHOP.get("kartId")))
	fare(rozet(A), 3)
	fare(rozet(B), 3)
	check(game.j_SHOP.get("kartId") == B, "moving onto another badge switches the card immediately (%s)" % str(game.j_SHOP.get("kartId")))
	# olu bolge: rozetin tiklama alani (+-9 px) ile kartin 3 px'lik yapiskan payi arasinda bosluk kalan kartlarda fare bosluktan gecerken
	# (rozet alanindan cikti, karta henuz girmedi) kart 0,25 sn kapanmaz
	var olu_var := 0
	var olu_kapanan := ""
	for id in tum:
		dukkan()
		game.j_SHOP.sec = id; step(3)
		var kk: Rect2 = game.j_SHOP.kartKutu
		game.j_SHOP.sec = null; step(1)
		var pr: Vector2 = rozet(id)
		var yon: Vector2 = (kk.get_center() - pr).normalized()
		# rozetten karta en yakin nokta
		var en_yakin_nokta := Vector2(clampf(pr.x, kk.position.x, kk.end.x), clampf(pr.y, kk.position.y, kk.end.y))
		var mesafe := pr.distance_to(en_yakin_nokta)
		if mesafe < 13.5: continue
		olu_var += 1
		dukkan()
		fare(pr, 3)
		var kart_a: String = str(game.j_SHOP.get("kartId"))
		# rozet kutusunun hemen disi (10 px), karta dogru: karta 3 px paydan uzak
		var gecis := pr + (en_yakin_nokta - pr).normalized() * 10.0
		fare(gecis, 3)
		if str(game.j_SHOP.get("kartId")) != id or kart_a != id: olu_kapanan += " %s(mesafe %.1f)" % [id, mesafe]
	check(olu_var >= 3, "enough cards leave a dead zone between the badge and the card to exercise the grace period (%d)" % olu_var)
	check(olu_kapanan == "", "crossing the dead zone between badge and card does not close the card:%s" % olu_kapanan)
	# secim: tikla -> secili kalir (imlec uzaklasinca da)
	dukkan()
	tikla(rozet("fryer"))
	check(game.j_SHOP.sec == "fryer", "a click on the badge selects it")
	fare(BOS, 3); step(30)
	check(game.j_SHOP.get("kartId") == "fryer" and game.j_SHOP.get("kartAcik") == true, "a selected card stays open when the pointer leaves")
	# secili rozet varken baska rozetin uzerine gelinirse O rozetin karti gorunur (secim bozulmaz); ayrilinca secilinin karti geri gelir
	fare(rozet("grill"), 3)
	check(game.j_SHOP.get("kartId") == "grill" and game.j_SHOP.sec == "fryer", "hovering another badge shows ITS card while the selection stays (%s / %s)" % [str(game.j_SHOP.get("kartId")), str(game.j_SHOP.sec)])
	fare(BOS, 3); step(30)
	check(game.j_SHOP.get("kartId") == "fryer", "after leaving, the selected upgrade's card comes back (%s)" % str(game.j_SHOP.get("kartId")))
	# DIGER rozetlere tiklanabilir: kartin hemen yanindaki en yakin uc rozet her yukseltme icin
	var tiklanamayan := ""
	for id in tum:
		dukkan()
		game.j_SHOP.sec = id; step(3)
		var kc: Rect2 = game.j_SHOP.kartKutu
		var yakin: Array = []
		for o in tum:
			if o == id: continue
			var p: Vector2 = rozet(o)
			var d := Vector2(maxf(kc.position.x - p.x, maxf(0.0, p.x - kc.end.x)), maxf(kc.position.y - p.y, maxf(0.0, p.y - kc.end.y))).length()
			yakin.append([d, o])
		yakin.sort_custom(func(a, b): return a[0] < b[0])
		for i in 3:
			var o: String = yakin[i][1]
			dukkan()
			game.j_SHOP.sec = id; step(3)
			tikla(rozet(o))
			if game.j_SHOP.sec != o: tiklanamayan += " %s->%s" % [id, o]
	check(tiklanamayan == "", "badges right next to an open card are still clickable:%s" % tiklanamayan)
	# SATIN AL gercek fare tiklamasiyla alir (kart yanda, dugme kartin sag altinda)
	dukkan()
	game.j_G.up = {}
	game.j_SHOP.sec = "tongs"; step(3)
	var kb3: Rect2 = game.j_SHOP.kartKutu
	var para0: float = float(game.j_G.money)
	var fiyat: float = float(game.upgrade_system.price(game.equipment_system.f_upgById("tongs")))
	fare(dugme_kutusu(kb3).get_center(), 2)
	tikla(dugme_kutusu(kb3).get_center())
	check(float(game.j_G.up.get("tongs", 0.0)) == 1.0 and is_equal_approx(float(game.j_G.money), para0 - fiyat), "BUY at the card's new place buys exactly one level (up %s money %s)" % [str(game.j_G.up.get("tongs")), str(game.j_G.money)])
	check(game.j_SHOP.get("kartId") == "tongs", "the card stays open after buying (shows the next level)")
	# hover-only kartta da SATIN AL calisir (once secmek gerekmez)
	dukkan()
	game.j_G.up = {}
	fare(rozet("fryer"), 3)
	var kb4: Rect2 = game.j_SHOP.kartKutu
	for i in 8: fare(rozet("fryer").lerp(dugme_kutusu(kb4).get_center(), float(i + 1) / 8.0), 1)
	tikla(dugme_kutusu(kb4).get_center())
	check(float(game.j_G.up.get("fryer", 0.0)) == 1.0, "BUY works on a hover-opened card too (up %s)" % str(game.j_G.up.get("fryer")))
	# secim degisince eski hover karti birakilir
	dukkan()
	fare(rozet("fryer"), 3)
	var kb5: Rect2 = game.j_SHOP.kartKutu
	fare(kb5.get_center(), 3)
	game.j_SHOP.sec = "tongs"; step(3)
	check(game.j_SHOP.get("kartId") == "tongs", "selecting another upgrade replaces a card the pointer was resting on (%s)" % str(game.j_SHOP.get("kartId")))
	# ---- 4) dokunmatik
	var yapisan := ""
	for id in tum:
		dukkan()
		game.controls.set_mode("touch")
		game.j_SHOP.sec = id; step(3)
		var kd: Rect2 = game.j_SHOP.kartKutu
		var en_yakin := ""
		var en_d := 1e9
		for o in tum:
			if o == id: continue
			var p: Vector2 = rozet(o)
			var d := Vector2(maxf(kd.position.x - p.x, maxf(0.0, p.x - kd.end.x)), maxf(kd.position.y - p.y, maxf(0.0, p.y - kd.end.y))).length()
			if d < en_d: en_d = d; en_yakin = o
		var ic := kd.grow(-1.5)
		var pp: Vector2 = rozet(en_yakin)
		var nokta := Vector2(clampf(pp.x, ic.position.x, ic.end.x), clampf(pp.y, ic.position.y, ic.end.y))
		if dugme_kutusu(kd).has_point(nokta): nokta = Vector2(kd.position.x + 6.0, kd.position.y + 2.0) if not kutu(pp, 17.0).has_point(Vector2(kd.position.x + 6.0, kd.position.y + 2.0)) else nokta
		tap(nokta)
		if game.j_SHOP.sec != id and not dugme_kutusu(kd).has_point(nokta): yapisan += " %s->%s" % [id, str(game.j_SHOP.sec)]
	check(yapisan == "", "a touch inside the open card never snaps to a neighbouring badge:%s" % yapisan)
	dukkan()
	game.controls.set_mode("touch")
	game.j_SHOP.sec = "paint"; step(3)
	var kadi_hedef := false
	for t in game.controls.targets:
		if Rect2(t.rect).is_equal_approx(game.j_SHOP.kartKutu): kadi_hedef = true
	check(not kadi_hedef, "the card itself is not a navigation target (only a touch blocker)")
	# dokunmatikte SATIN AL'a dokunmak karti kapatmaz: secim ayni yukseltmede kalir (bir sonraki kademe icin tekrar secmek gerekmez)
	dukkan()
	game.controls.set_mode("touch")
	game.j_G.up = {}
	game.j_SHOP.sec = "tongs"; step(3)
	var kt0: Rect2 = game.j_SHOP.kartKutu
	var para_t: float = float(game.j_G.money)
	tap(dugme_kutusu(kt0).get_center())
	check(float(game.j_G.up.get("tongs", 0.0)) == 1.0 and float(game.j_G.money) < para_t, "touch: tapping BUY buys one level (up %s)" % str(game.j_G.up.get("tongs")))
	check(game.j_SHOP.sec == "tongs" and game.j_SHOP.get("kartId") == "tongs", "touch: the selection and its card stay after buying (sec %s, card %s)" % [str(game.j_SHOP.sec), str(game.j_SHOP.get("kartId"))])
	var buy_hedef := false
	for t in game.controls.targets:
		if str(t.label) in ["SATIN AL", "GELİŞTİR"] and game.j_SHOP.kartKutu.encloses(Rect2(t.rect)): buy_hedef = true
	check(buy_hedef, "the BUY button is a navigation target inside the card (keyboard / controller can reach it)")
	check(game.controls.blockers.size() == 1 and game.controls.blockers[0].is_equal_approx(game.j_SHOP.kartKutu), "the open card is registered as exactly one touch blocker (%s)" % str(game.controls.blockers))
	# ---- 5) bildirim karti
	var ortusen := ""
	var ustte_var := false
	var altta_var := false
	for id in tum:
		dukkan()
		game.j_SHOP.sec = id; step(3)
		game.j_BSQ.kuyruk = [{"b": game.j_BASARIM[0], "t": 1.0}]
		step(2)
		var kt: Rect2 = game.j_SHOP.kartKutu
		var tk: Rect2 = game.j_BSQ.kutu
		if kt.intersects(tk): ortusen += " %s" % id
		if not Rect2(0, 0, 480, 270).encloses(tk): ortusen += " %s(ekran disi)" % id
		if tk.position.y < 100.0: ustte_var = true
		else: altta_var = true
	check(ortusen == "", "the achievement toast never covers an open upgrade card:%s" % ortusen)
	check(ustte_var and altta_var, "the toast stays at the bottom unless the card is there (top for some cards, bottom for others)")
	# ---- 6) serit altta + yer bulunamayan durum
	var serit := ""
	for id in tum:
		dukkan()
		game.j_VIEW.top = 14.0
		game.j_SHOP.sec = id; step(3)
		var ks: Rect2 = game.j_SHOP.kartKutu
		if not game.shop_card.f_alan().encloses(ks) or not Rect2(0, 0, 480, 270).encloses(ks) or ks.end.y > 270.0 - 25.0 or ks.position.y < 14.0: serit += " %s%s" % [id, str(ks)]
	game.j_VIEW.top = 0.0
	check(serit == "", "with the bar at the bottom (VIEW.top > 0) every card still stays inside the usable band:%s" % serit)
	dukkan()
	var kalabalik: Array = []
	for x in range(20, 470, 22):
		for y in range(40, 262, 22): kalabalik.append(Vector2(float(x), float(y)))
	var sonuc: Dictionary = game.shop_card.f_yer(Vector2(240.0, 140.0), 240.0, game.shop_card.KH, kalabalik, game.shop_card.f_alan())
	check(sonuc.temiz == false and sonuc.ortulen.size() >= 1 and game.shop_card.f_alan().encloses(sonuc.rect), "when no clean place exists the card still fits on screen and reports the badges it covers (%d)" % int(sonuc.ortulen.size()))
	var sonuc2: Dictionary = game.shop_card.f_yer(Vector2(240.0, 140.0), 240.0, game.shop_card.KH, [], game.shop_card.f_alan())
	check(sonuc2.temiz == true and sonuc2.ortulen.is_empty(), "an empty screen always gives a clean place")
	print("YUKSELTME KARTI YERI ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
