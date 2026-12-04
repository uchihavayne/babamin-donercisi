# BAGIMSIZ DENETIM DUZELTMELERI (21. tur): denetcilerin buldugu ve baska testi olmayan duzeltmeleri kilitler.
#  A-03 YENI OYUN onayi (VAZGEC / SIL; kayit yalniz SIL ile silinir)   A-05 DEPO basligi de/fr/es/pt'de "dukkan" demez
#  A-06 ogretici 4. adim stoku tam doldurtur                           A-08 Turkce arayuzde "upgrade" yok
#  A-09 subeler alt satiri "dukkani gelistir" demeyi yalniz gercekten seviye engeli varsa soyler
#   godot --headless --path . --script tests/denetim_duzeltme.gd --quit-after 3000 -- --test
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

func hedef(etiket: String) -> Rect2:
	for t in game.controls.targets:
		if str(t.label) == etiket: return t.rect
	return Rect2()

func baslik_ekrani() -> void:
	var G: Dictionary = game.j_G
	G.scene = "title"; G.sceneT = 5.0
	for k in ["CUSTOM", "PAYP", "BRP", "SESP", "STATS", "BSP", "TARIFP"]: game.get("j_" + k).open = false
	step(4)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/denetim-duzeltme-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	game.controls.set_mode("mouse")
	# ---- A-03: YENI OYUN onayi
	game.session_system.f_resetProgress()
	var kayit := {"day": 5.0, "money": 120.0, "best": 5.0, "sema": game.j_SAVE_SEMA, "prologueSeen": true, "debt": 4000000.0}
	game.storage.setItem(game.j_SAVEKEY, JSON.stringify(kayit))
	baslik_ekrani()
	var yeni: Rect2 = hedef("YENİ OYUN")
	check(yeni.size.x > 0.0 and hedef("DEVAM ET").size.x > 0.0, "kayit varken baslikta DEVAM ET ve YENI OYUN var")
	tikla(yeni.get_center())
	check(str(game.j_G.scene) == "title" and game.title_draw.yeni_onay, "YENI OYUN tek tikla onay ister (sahne %s)" % game.j_G.scene)
	check(game.storage.getItem(game.j_SAVEKEY) != null, "onay beklerken kayit SILINMEZ")
	check(hedef("VAZGEÇ").size.x > 0.0 and hedef("SİL").size.x > 0.0 and hedef("DEVAM ET").size.x == 0.0, "onay ekraninda VAZGEC / SIL var, DEVAM ET yok")
	tikla(hedef("VAZGEÇ").get_center())
	check(not game.title_draw.yeni_onay and game.storage.getItem(game.j_SAVEKEY) != null and str(game.j_G.scene) == "title", "VAZGEC: onay kapanir, kayit durur")
	check(hedef("DEVAM ET").size.x > 0.0, "VAZGEC'ten sonra DEVAM ET geri gelir")
	tikla(hedef("YENİ OYUN").get_center())
	check(game.title_draw.yeni_onay, "ikinci kez YENI OYUN yine onay ister")
	tikla(hedef("SİL").get_center())
	check(game.storage.getItem(game.j_SAVEKEY) == null and str(game.j_G.scene) != "title", "SIL: kayit silinir ve yeni oyun baslar (sahne %s)" % game.j_G.scene)
	check(not game.title_draw.yeni_onay, "SIL'den sonra onay durumu sifirlanir")
	# ---- A-05: DEPO (malzeme kutusu paneli) 'dukkan' diye cevrilmemis
	var depo := {"en": "STORAGE", "de": "LAGER", "fr": "RÉSERVE", "es": "ALMACÉN", "pt": "ESTOQUE"}
	var dukkan := ["STORE", "LADEN", "BOUTIQUE", "TIENDA", "LOJA"]
	for dil in depo:
		game.localization.f_setLang(dil)
		var t: String = str(game.localization.f_T("DEPO"))
		check(t == depo[dil] and not (t in dukkan), "%s: DEPO -> %s (dukkan degil; bulunan '%s')" % [dil, depo[dil], t])
	game.localization.f_setLang("tr")
	# ---- A-06: ogretici 4. adim ("Kutuyu ac, tursu ve yogurt doldur") stoku TAM doldurtur
	game.session_system.f_resetProgress()
	game.f_startDay()
	var adim: Dictionary = game.j_TUT[3]
	check(str(adim.st) == "crate", "ogretici 4. adim kutu adimi")
	var S: Dictionary = game.j_G.stock
	var tp: float = float(game.j_PICKLE_NEED) * 2.0
	var ty: float = float(game.j_YOGURT_NEED) * 2.0
	S.pickle = tp - 1.0; S.yogurt = ty
	check(not bool(adim.ok.call([])), "tursu eksikse (%s < %s) adim bitmez" % [S.pickle, tp])
	S.pickle = tp; S.yogurt = ty - 1.0
	check(not bool(adim.ok.call([])), "yogurt eksikse (%s < %s) adim bitmez" % [S.yogurt, ty])
	S.pickle = tp; S.yogurt = ty
	check(bool(adim.ok.call([])), "ikisi de tam dolunca (>= 2 x ihtiyac) adim biter")
	# ---- A-08: Turkce arayuzde "upgrade" yok; yerine "gelistirme"
	var tips_ok := true
	for t in game.j_TIPS_LOAD:
		if "upgrade" in str(t).to_lower(): tips_ok = false
	check(tips_ok, "yukleme ipuclarinda 'upgrade' yok")
	check("Geliştirme aldıkça işler otomatikleşir." in game.j_TIPS_LOAD, "ipucu 'Gelistirme aldikca...' olarak duruyor")
	for dil in ["en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		check(str(game.localization.f_T("Dayı için geliştirme al!")) != "Dayı için geliştirme al!", "%s: 'Dayi icin gelistirme al!' cevrili" % dil)
		check(str(game.localization.f_T("Geliştirme aldıkça işler otomatikleşir.")) != "Geliştirme aldıkça işler otomatikleşir.", "%s: 'Gelistirme aldikca...' cevrili" % dil)
	game.localization.f_setLang("tr")
	# ---- A-09: subeler alt satiri
	game.session_system.f_resetProgress()
	var G: Dictionary = game.j_G
	var n: int = int(game.j_BRANCH.size())
	check(game.branch_draw._alt_ipucu(0, n) == "Yeni şube açmak için önce dükkânı geliştir.", "dukkan seviyesi dusukken: 'once dukkani gelistir'")
	for u in game.j_UPG: G.up[u.id] = 99.0
	check(game.branch_draw._alt_ipucu(0, n) == "Şubeler sırayla açılır: sıradakinin ücretini öde.", "seviye yeterliyken 'dukkani gelistir' DENMEZ, sira / para soylenir")
	check(game.branch_draw._alt_ipucu(n, n) == "", "hepsi aciksa alt satir bos")
	print("DENETIM DUZELTME ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	game.free(); quit(0 if failures.is_empty() else 1)
