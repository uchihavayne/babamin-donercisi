# TEKRAR EDEN SESLERDE PERDE CESITLEMESI (27. tur). Kaynak: Godot Game Feel Lab (MIT, CodingQuests): "ayni ses ayni perdede kirk kez ust uste calinca makineli
# tufege doner; birkac yuzde yeter". Kural (core/audio_cues.gd SES_CESIT, game_setup.gd):
#  1) listedeki kisa, perdesiz sesler (pop, pick, drop, chop, slice, knife, scoop, tick, ui ...) her calista 1 +- yayilim perde carpaniyla calar; carpan cagri bitince 1,0'a doner
#  2) sonuclar gercekten degisir (en az 10 farkli deger / 40 cagri), ortalama ~1,0, sinirlar asilmaz
#  3) muzikal / uyari sesleri (coin, cash, ding, serve, bell, levelup, fanfare, fail, bad, angry, warn, phone, horn ...) ASLA cesitlenmez: perde carpani hep 1,0
#  4) oyunun rastgele sayi uretecine (random_state / musteri geliso, siparis) DOKUNMAZ: ayni tohumla ayni gun, sesler calsa da calmasa da ayni
#  5) tekrar sarma katmanlanmaz (f_cesitlendir iki kez cagrilsa bile tek kat); ic ice cagrilan seste dis carpan korunur
#  6) ses cagrisi oyunu bozmaz: dondurdugu deger orijinalinki, calan her ses cagrildi
#   godot --headless --path . --script tests/ses_cesit.gd --quit-after 3000 -- --test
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
	game.storage.path = "res://artifacts/ses-cesit-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	var AC = game.audio_cues
	var cesit: Dictionary = AC.SES_CESIT
	var CESITSIZ := ["coin", "cash", "ding", "serve", "bell", "levelup", "fanfare", "fail", "bad", "angry", "warn", "phone", "horn", "door", "stamp", "fine", "slam", "glass", "steam", "shutter", "moto", "carPass", "pour", "fry", "sizzle", "rain"]
	# ---- 0) liste
	check(cesit.size() >= 15, "enough repeated cues are varied (%d)" % cesit.size())
	var yanlis_liste := ""
	for k in cesit:
		if k in CESITSIZ: yanlis_liste += " " + k
		if float(cesit[k]) <= 0.0 or float(cesit[k]) > 0.12: yanlis_liste += " %s(%s)" % [k, str(cesit[k])]
		if not (game.j_SFX.get(k) is Callable): yanlis_liste += " %s(ses yok)" % k
	check(yanlis_liste == "", "the varied list holds only repeated percussive cues, each spread within 12%%, each a real cue:%s" % yanlis_liste)
	# ---- 1-2) her sesin carpani: orijinalleri probe ile degistirip yeniden sar
	var gorulen: Dictionary = {}
	for k in game.j_SFX.keys():
		var ad: String = str(k)
		game.j_SFX[ad] = func(_a: Array) -> Variant:
			if not gorulen.has(ad): gorulen[ad] = []
			gorulen[ad].append(game.sfx_pitch)
			return "orijinal:" + ad
	AC.f_cesitlendir()
	var rastgele_once: int = game.random_state if "random_state" in game else 0
	var disi := ""
	var yayilim_ihlal := ""
	var az_cesit := ""
	for k in game.j_SFX.keys():
		var ad: String = str(k)
		var donus: Variant = null
		for i in 40: donus = J_method(game.j_SFX, ad)
		if str(donus) != "orijinal:" + ad: disi += " " + ad
		var vals: Array = gorulen.get(ad, [])
		if vals.size() != 40: disi += " %s(%d cagri)" % [ad, vals.size()]; continue
		if cesit.has(ad):
			var y := float(cesit[ad])
			var farkli := {}
			var toplam := 0.0
			for v in vals:
				farkli[snappedf(float(v), 0.0001)] = true
				toplam += float(v)
				if float(v) < 1.0 - y - 1e-6 or float(v) > 1.0 + y + 1e-6: yayilim_ihlal += " %s=%.4f" % [ad, float(v)]
			if farkli.size() < 10: az_cesit += " %s(%d)" % [ad, farkli.size()]
			if absf(toplam / 40.0 - 1.0) > y * 0.6: az_cesit += " %s(ort %.3f)" % [ad, toplam / 40.0]
		else:
			for v in vals:
				if not is_equal_approx(float(v), 1.0): yayilim_ihlal += " SABIT-OLMALI %s=%.4f" % [ad, float(v)]
	check(disi == "", "every cue still runs and returns its own result (40 calls each):%s" % disi)
	check(yayilim_ihlal == "", "varied cues stay inside 1 +- spread, all other cues keep pitch exactly 1.0:%s" % yayilim_ihlal)
	check(az_cesit == "", "the pitch really varies (>= 10 distinct values in 40 calls) and averages near 1.0:%s" % az_cesit)
	check(is_equal_approx(game.sfx_pitch, 1.0), "the pitch multiplier is back to 1.0 after the calls (%s)" % str(game.sfx_pitch))
	# ---- 3) muzikal sesler: CESITSIZ listesindeki her ses hep 1,0
	var muzikal_bozuk := ""
	for k in CESITSIZ:
		for v in gorulen.get(k, []):
			if not is_equal_approx(float(v), 1.0): muzikal_bozuk += " " + k
	check(muzikal_bozuk == "", "musical / alert cues never change pitch:%s" % muzikal_bozuk)
	# ---- 4) oyunun rastgelesine dokunmaz
	var rastgele_sonra: int = game.random_state if "random_state" in game else 0
	check(rastgele_once == rastgele_sonra, "varying the sounds does not consume the game's random state (%s -> %s)" % [str(rastgele_once), str(rastgele_sonra)])
	var rnd_a: Array = []
	var rnd_b: Array = []
	game.random_state = 424242
	for i in 5: rnd_a.append(game.math_utils.f_rnd(0.0, 1.0))
	game.random_state = 424242
	for i in 30: J_method(game.j_SFX, "pop")
	for i in 5: rnd_b.append(game.math_utils.f_rnd(0.0, 1.0))
	check(rnd_a == rnd_b, "same seed gives the same game random numbers whether sounds played in between or not (%s vs %s)" % [str(rnd_a), str(rnd_b)])
	# ---- 5) katmanlanmaz, ic ice
	AC.f_cesitlendir(); AC.f_cesitlendir()
	gorulen.clear()
	for i in 40: J_method(game.j_SFX, "pop")
	var iki_kat := 0
	for v in gorulen.get("pop", []):
		if float(v) < 1.0 - float(cesit["pop"]) - 1e-6 or float(v) > 1.0 + float(cesit["pop"]) + 1e-6: iki_kat += 1
	check(gorulen.get("pop", []).size() == 40 and iki_kat == 0, "wrapping twice does not stack the variation (%d out of range of %d)" % [iki_kat, gorulen.get("pop", []).size()])
	game.sfx_pitch = 1.07
	J_method(game.j_SFX, "pop")
	check(is_equal_approx(game.sfx_pitch, 1.07), "an outer pitch multiplier is restored after a nested cue (%s)" % str(game.sfx_pitch))
	game.sfx_pitch = 1.0
	# ---- 5b) oynaticiya uygulama: yalniz "sfx" kategorisi perdeyi alir (calan ses gercekten farkli perdede calsin)
	var oyn_a := AudioStreamPlayer.new()
	var oyn_b := AudioStreamPlayer.new()
	game.sfx_pitch = 1.07
	game.sfx_perde_uygula(oyn_a, "sfx"); game.sfx_perde_uygula(oyn_b, "mus")
	check(is_equal_approx(oyn_a.pitch_scale, 1.07) and is_equal_approx(oyn_b.pitch_scale, 1.0), "the multiplier reaches an sfx player but never a music player (%s / %s)" % [str(oyn_a.pitch_scale), str(oyn_b.pitch_scale)])
	game.sfx_pitch = 1.0
	game.sfx_perde_uygula(oyn_a, "sfx")
	check(is_equal_approx(oyn_a.pitch_scale, 1.0), "with no variation the player pitch is exactly 1.0 (%s)" % str(oyn_a.pitch_scale))
	oyn_a.free(); oyn_b.free()
	# ---- 6) gercek (probe olmayan) sesler hatasiz calisir
	game.audio_cues.f_cesitlendir()
	var g2: Node = load("res://scripts/platform_game.gd").new()
	root.add_child(g2); g2.set_process(false); g2.j_MUTED = true
	var hata := ""
	for k in g2.j_SFX.keys():
		for i in 3: J_method(g2.j_SFX, str(k))
	check(is_equal_approx(g2.sfx_pitch, 1.0), "real cues run without leaving the pitch changed (%s)" % str(g2.sfx_pitch))
	print("SES CESIT ", JSON.stringify({"checks": checks, "failures": failures}))
	g2.free(); game.free(); quit(0 if failures.is_empty() else 1)

func J_method(o: Variant, k: String) -> Variant:
	return load("res://scripts/js_compat.gd").method(o, k, [])
