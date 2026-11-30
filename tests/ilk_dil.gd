# ILK ACILIS DILI (birlesik surum, 13. tur, yayin oncesi): yerel derlemede kayitli dil secimi yoksa oyun aygitin dilini izler;
# kayitli secim her zaman onceliklidir; desteklenmeyen dil Ingilizceye duser. (Web: ?dil=xx / tarayici dili ayri yolda, test edilmez.)
#   godot --headless --path . --script tests/ilk_dil.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func ac(sistem: String, kayitli: String) -> String:
	game.j_LANG = "en"
	game.j_localStorage.removeItem(game.j_LANGKEY)
	if kayitli != "": game.j_localStorage.setItem(game.j_LANGKEY, kayitli)
	game.localization.sistem_dili_deneme = sistem
	game.localization.f_loadLang()
	return str(game.j_LANG)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/ilk-dil-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	# aygit dili desteklenenlerden biriyse onu izler
	for kod in ["tr", "en", "de", "fr", "es", "pt"]:
		check(ac(kod, "") == kod, "first launch follows a supported device language: " + kod)
	# bolge / buyuk harf bicimleri (OS dili yalniz dil kodu verir; yine de buyuk harf)
	check(ac("DE", "") == "de", "device language is case-insensitive")
	# desteklenmeyen dil: Ingilizce
	check(ac("ja", "") == "en", "an unsupported device language falls back to English")
	check(ac("zh", "") == "en", "Chinese falls back to English")
	# bos (test kipi / bilinmeyen): degismez
	check(ac("", "") == "en", "unknown device language keeps the default")
	# kayitli secim her zaman onceliklidir
	check(ac("de", "tr") == "tr", "a saved language choice wins over the device language")
	check(ac("tr", "fr") == "fr", "a saved choice wins even when the device language is supported")
	# gecersiz kayitli secim yok sayilir, aygit dili kullanilir
	check(ac("es", "xx") == "es", "an invalid saved choice is ignored")
	# --test kipinde (sistem_dili_deneme bos) ortamin dili okunmaz
	game.localization.sistem_dili_deneme = ""
	check(game.localization.f_sistemDili() == "", "under --test the OS locale is not read")
	print("ILK DIL ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
