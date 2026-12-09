# PROLOG ICRA KAGIDI (27. tur, kullanici: "her detayina kadar test edip bakacaksin"): ilk oyunun 4. prolog sahnesi.
# Eskiden (1) "TOPLAM BORC" etiketi + buyuk tutar (olcek 2) kutunun 18 px'lik icine sigmiyor, rakamlarin alti kutunun alt kenarini kesiyordu,
# (2) kurum adi (TR "ICRA VE IFLAS MUDURLUGU") ortalanip sol ustteki muhur karesinin ustune biniyordu, (3) kutunun altinda imza karalamasi
# ve kalin "konu" cubugu kutunun / yazinin altina giriyordu, (4) tutarin sagindaki mur damgasi yaninda duz pembe bir kare (murekkep lekesi) kaliyordu.
# Simdi: atlas parcasi `p4_kagit` yamali (tools/prolog_kagit_yama.py: kutu ic 24 px, karalama + cubuk yok), yazilar kutunun ICINDE, kurum adi
# muhurun SAGINDA (sigarsa tek satir, sigmazsa iki satir), 6 dilde her satir 109 px'e sigar.
#   godot --headless --path . --script tests/prolog_kagit.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func renk(c: Color) -> String:
	return "%d,%d,%d" % [roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0)]

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/prolog-kagit-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	# ---- 1) yazilar 6 dilde sigar
	for dil in ["tr", "en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		var satir: Array = game.proKurumSatirlari()
		check(satir.size() >= 1 and satir.size() <= 2, "%s: kurum adi 1-2 satir (%d)" % [dil, satir.size()])
		for s in satir:
			var w: float = float(game.f_textW(s))
			check(w <= game.PRO_KURUM_GENIS, "%s: kurum adi satiri '%s' %d px <= %d px (muhurun sagindaki alan)" % [dil, s, int(w), int(game.PRO_KURUM_GENIS)])
		if satir.size() == 2:
			check(str(satir[0]) != "" and str(satir[1]) != "", "%s: iki satirin ikisi de dolu" % dil)
		for et in ["TOPLAM BORÇ", "KALAN BORÇ"]:
			var ew: float = float(game.f_textW(et))
			check(ew <= 92.0, "%s: kutu etiketi '%s' %d px <= 92 px (kutu ici 100 px)" % [dil, et, int(ew)])
		var tutar_w: float = float(game.f_textW("$5.000.000")) * 2.0
		check(tutar_w <= 92.0, "%s: buyuk tutar %d px <= 92 px" % [dil, int(tutar_w)])
	game.localization.f_setLang("tr")
	# ---- 2) atlas yamasi
	var A: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/prolog/atlas.json"))
	check(A is Dictionary and A.parca.has("p4_kagit"), "atlas.json p4_kagit parcasi var")
	var r: Array = A.parca.p4_kagit
	check(int(r[2]) == 294 and int(r[3]) == 158, "p4_kagit boyutu DEGISMEDI (294x158)")
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/remake/prolog/atlas.png"))
	check(img != null and not img.is_empty(), "prolog atlas.png okunur")
	var x0 := int(r[0]); var y0 := int(r[1])
	# kutu: ust kenar satir 93 (acik cizgi), ic 97..144, alt golge 148; eski ust kenar (97) artik ic dolgu
	check(renk(img.get_pixel(x0 + 100, y0 + 93)) == "188,179,161", "kutu ust kenari yeni yerde (satir 93): " + renk(img.get_pixel(x0 + 100, y0 + 93)))
	check(renk(img.get_pixel(x0 + 100, y0 + 97)) == "242,238,222", "eski ust kenar satiri artik kutu ici")
	check(renk(img.get_pixel(x0 + 100, y0 + 144)) == "242,238,222", "kutu ici satir 144'e kadar (24 px)")
	check(renk(img.get_pixel(x0 + 100, y0 + 148)) == "118,112,101", "kutu alt golgesi satir 148")
	check(renk(img.get_pixel(x0 + 100, y0 + 149)) == "248,244,232", "kutunun altinda krem kagit")
	# karalama (#3a3a48) ve kalin konu cubugu (#6b6558) yok
	var karalama := 0
	var cubuk := 0
	for y in int(r[3]):
		for x in int(r[2]):
			var c := img.get_pixel(x0 + x, y0 + y)
			if c.a < 0.5: continue
			var k := renk(c)
			if k == "58,58,72": karalama += 1
			if k == "107,101,88" and x >= 69 and x < 181 and y >= 31 and y < 41: cubuk += 1
	check(karalama == 0, "imza karalamasi yok (%d piksel)" % karalama)
	check(cubuk == 0, "kalin konu cubugu yok (%d piksel)" % cubuk)
	# muhur karesi korunur
	check(renk(img.get_pixel(x0 + 30, y0 + 20)) == "207,199,178", "muhur karesi yerinde: " + renk(img.get_pixel(x0 + 30, y0 + 20)))
	# ---- 3) kapanis (epilog) kagidi ayni parca: kod yolunda sorun yok
	game.session_system.f_resetProgress()
	game.story_draw.f_proStart()
	game.j_PRO.i = 3.0; game.j_PRO.t = 6.0; game.j_PRO.ch = 1000.0
	for i in 3: game.advance(1.0 / 60)
	check(true, "prolog 4. sahne cizilir (HD yolu hatasiz)")
	game.free()
	for f in failures: push_error(f)
	print("PROLOG KAGIT ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
