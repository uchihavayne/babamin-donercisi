# YUZER YAZI CAKISMASI (birlesik surum, 21. tur, bagimsiz denetim B-07 / A-02): ayni yerde ayni anda dogan yazilar (birden cok
# "PIDE HAZIR", ceza yazilari) ust uste binip okunmaz oluyordu. effects.f_ftext artik yaklasik ayni noktadaki TAZE bir yazinin ustune kaydirir:
#  1) uc ayni yazi ayni noktada: her biri bir oncekinden en az 9 px yukarida
#  2) yatayda uzak (200 px) yazi kaymaz
#  3) eski (>= 0,7 sn) yazi cakisma sayilmaz
#  4) buyuk olcekli (sc 1.5) yazi daha buyuk adimla kayar
#  5) 40 yazi siniri bozulmaz (en eskisi atilir)
#   godot --headless --path . --script tests/yuzer_yazi.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/yuzer-yazi-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	game.localization.f_setLang("tr")
	# 1) uc ayni yazi ayni noktada
	game.j_FT.clear()
	for i in 3: game.effects.f_ftext("PİDE HAZIR", 100.0, 150.0, "#ffd34e", {"life": 1.2})
	var ys: Array = []
	for f in game.j_FT: ys.append(float(f.y))
	check(ys.size() == 3, "uc yazi da olusur")
	check(ys.size() == 3 and ys[0] == 150.0 and ys[1] <= ys[0] - 9.0 and ys[2] <= ys[1] - 9.0, "ayni noktada ust uste binmez: her yazi >= 9 px yukarida (%s)" % [ys])
	# 2) yatayda uzak
	game.j_FT.clear()
	game.effects.f_ftext("PİDE HAZIR", 100.0, 150.0, "#ffd34e")
	game.effects.f_ftext("PİDE HAZIR", 300.0, 150.0, "#ffd34e")
	check(float(game.j_FT[1].y) == 150.0, "yatayda uzak yazi kaymaz")
	# 3) eski yazi cakisma sayilmaz
	game.j_FT.clear()
	game.effects.f_ftext("PİDE HAZIR", 100.0, 150.0, "#ffd34e")
	game.j_FT[0].t = 0.9
	game.effects.f_ftext("PİDE HAZIR", 100.0, 150.0, "#ffd34e")
	check(float(game.j_FT[1].y) == 150.0, "0,7 sn'den eski yazi cakisma sayilmaz")
	# 4) olcekli yazi
	game.j_FT.clear()
	game.effects.f_ftext("EFSANE!", 100.0, 150.0, "#ffd34e", {"sc": 2.0})
	game.effects.f_ftext("EFSANE!", 100.0, 150.0, "#ffd34e", {"sc": 2.0})
	check(float(game.j_FT[1].y) <= 150.0 - 18.0, "sc 2.0 yazi >= 18 px kayar (%s)" % game.j_FT[1].y)
	# 5) dikey olarak uzak yazi kaymaz
	game.j_FT.clear()
	game.effects.f_ftext("A", 100.0, 150.0, "#fff")
	game.effects.f_ftext("B", 100.0, 100.0, "#fff")
	check(float(game.j_FT[1].y) == 100.0, "dikeyde uzak yazi kaymaz")
	# 6) 40 siniri
	game.j_FT.clear()
	for i in 60: game.effects.f_ftext("X%d" % i, float(i * 50 % 400), 20.0 + float(i % 9) * 20.0, "#fff")
	check(game.j_FT.size() <= 41, "yazi listesi sinirli (%s)" % game.j_FT.size())
	print("YUZER YAZI ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	game.free(); quit(0 if failures.is_empty() else 1)
