# SES KANALLARI (birlesik surum, 16. tur): ayarlardaki MUZIK kaydiricisi eskiden hicbir sey yapmiyordu (prosedurel muzik, ornekli sokak sesi
# varken kapali: native_platform.f_musSet); sokak / yagmur / cam yagmuru ortam dongulari artik "mus" kanalinda ("MUZIK VE ORTAM"),
# kizartma / para / korna "sfx" kanalinda. Iki kaydirici gercekten ayri seyleri kisar.
#   godot --headless --path . --script tests/ses_kanallari.gd --quit-after 3000 -- --test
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
	game.storage.path = "res://artifacts/ses-kanallari-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false)
	game.j_MUTED = false
	var S: Dictionary = game.j_SND
	for k in ["street", "rain", "camYagmur"]: check(S[k].tur == "mus", "ambience loop '%s' is on the music channel" % k)
	for k in ["fry", "coin", "korna1", "korna2"]: check(S[k].tur == "sfx", "effect '%s' stays on the sfx channel" % k)
	game.j_VOL.mus = 100.0; game.j_VOL.sfx = 100.0
	check(game.f_sndElVol(S.street) > 0.0 and game.f_sndElVol(S.fry) > 0.0, "both channels are audible at 100")
	game.j_VOL.mus = 0.0
	check(game.f_sndElVol(S.street) == 0.0 and game.f_sndElVol(S.rain) == 0.0 and game.f_sndElVol(S.camYagmur) == 0.0, "the MUSIC slider at 0 silences the ambience loops")
	check(game.f_sndElVol(S.fry) > 0.0 and game.f_sndElVol(S.coin) > 0.0, "...but not the effects")
	game.j_VOL.mus = 100.0; game.j_VOL.sfx = 0.0
	check(game.f_sndElVol(S.fry) == 0.0 and game.f_sndElVol(S.coin) == 0.0, "the EFFECTS slider at 0 silences the effects")
	check(game.f_sndElVol(S.street) > 0.0, "...but not the ambience")
	for dil in ["tr", "en", "de", "fr", "es", "pt"]:
		game.localization.f_setLang(dil)
		var etiket := str(game.localization.f_T("MÜZİK VE ORTAM"))
		check(etiket != "" and (dil == "tr" or etiket != "MÜZİK VE ORTAM"), "%s: the slider label is translated ('%s')" % [dil, etiket])
	game.localization.f_setLang("tr")
	print("SES KANALLARI ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free(); quit(0 if failures.is_empty() else 1)
