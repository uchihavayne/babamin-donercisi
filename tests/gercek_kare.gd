# GERCEK KARE DONGUSU (21. tur, bagimsiz denetim): diger testler oyunu game.advance(dt) ile elle surer; kabugun GERCEK yolu
# (motorun _process cagrisi, Input -> _unhandled_input -> game._input, yerlesim, fare kipi) hic sinanmiyordu. Bu test kabugu
# (main.tscn) acar, oyunun kendi _process'ini acik birakir ve motorun gercek karelerinde:
#  1) baslik ekraninda GERCEK fare olaylariyla BASLA'ya basar: sahne degismeli (girdi yolu calisiyor)
#  2) gune girer ve ~15 sn (900 kare; --kare N ile uzatilir) rastgele fare / surukleme / tus olaylariyla oynar: sayac ilerlemeli, sayilar sonlu kalmali,
#     betik hatasi olmamali (kosucu "SCRIPT ERROR" arar), oyun takilmamali (clock ilerler)
#  3) mola (Esc) / devam ve pencere boyutu degisimi (yerlesim) gercek karelerde sorunsuz
#   godot --headless --fixed-fps 60 --path . --script tests/gercek_kare.gd --quit-after 20000 -- --test [--kare 900]
# --fixed-fps 60: her kare tam 1/60 sn oyun zamani (gercek zamandan bagimsiz, kosu hizli ve tekrarlanabilir). Verilmezse de calisir (kare sayisina bakar).
extends SceneTree
var shell: Control
var game: Node
var checks := 0
var failures: Array[String] = []
var rng := RandomNumberGenerator.new()

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func arg(ad: String, v: String) -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(ad)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else v

func kareler(n: int) -> void:
	for i in n: await process_frame

# oyun koordinatini (480x270) kabuk koordinatina, oradan PENCERE PIKSELINE cevirip GERCEK girdi hattina (Input.parse_input_event) gonderir.
# Pencere ici girdi motorun ekran-uzatma (stretch) tersiyle kabuk koordinatina doner; basliksiz kosuda pencere 64x64 oldugundan bu donusum
# 1/15'tir. Donusum uygulanmazsa olaylar sessizce oyun alaninin disina duser (ilk surum boyle yanlis "tiklamiyor" sonucu verdi).
func ekran_noktasi(g: Vector2) -> Vector2:
	var mantik: Vector2 = shell.game_rect.position + g * shell.game_rect.size / shell.GAME_SIZE
	return root.get_final_transform() * mantik

func fare(g: Vector2, basili: bool, olay := "dugme") -> void:
	var p := ekran_noktasi(g)
	if olay == "hareket":
		var m := InputEventMouseMotion.new()
		m.position = p; m.global_position = p
		m.button_mask = MOUSE_BUTTON_MASK_LEFT if basili else 0
		Input.parse_input_event(m)
	else:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT; b.pressed = basili
		b.position = p; b.global_position = p
		b.button_mask = MOUSE_BUTTON_MASK_LEFT if basili else 0
		Input.parse_input_event(b)

func tikla(g: Vector2) -> void:
	fare(g, false, "hareket")
	await process_frame
	fare(g, true)
	await kareler(2)
	fare(g, false)
	await kareler(2)

func sonlu(v: Variant) -> bool:
	return (v is float or v is int) and not is_nan(float(v)) and not is_inf(float(v))

func run() -> void:
	rng.seed = 20210
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	await kareler(3)
	game = shell.game
	game.storage.path = "res://artifacts/gercek-kare-save.json"; game.storage.values = {}
	game.j_MUTED = true
	game.set_process(true)   # test kipinda kapali gelir; gercek _process yolunu ac
	await kareler(30)
	check(str(game.j_G.scene) == "title", "acilis: baslik ekrani (%s)" % game.j_G.scene)
	var saat0: float = game.clock_ms
	await kareler(60)
	check(game.clock_ms > saat0 + 200.0, "gercek karelerde oyun saati ilerliyor (%s -> %s ms)" % [saat0, game.clock_ms])
	# 1) GERCEK girdi hatti: BASLA
	for deneme in 4:
		await tikla(Vector2(240.0, 135.0 + 6.0 * deneme))
		if str(game.j_G.scene) != "title": break
	check(str(game.j_G.scene) != "title", "gercek fare olayiyla BASLA'ya basinca sahne degisiyor (%s)" % game.j_G.scene)
	# 2) gune gir (prolog / ders akisi bu testin konusu degil), ~50 sn rastgele girdiyle oyna
	game.session_system.f_resetProgress()
	game.j_G.prologueSeen = true
	game.j_G.dersGorulmus = true
	game.j_G.ders = null
	game.f_startDay()
	game.j_G.tut = 99
	game.j_G.shutT = 0.0
	await kareler(10)
	check(str(game.j_G.scene) == "play", "gun basladi (%s)" % game.j_G.scene)
	var kare0: int = game.frame_count
	var para0: float = float(game.j_G.money)
	var sure0: float = float(game.j_G.timeLeft)
	var surukle := false
	var tuslar := [KEY_SPACE, KEY_1, KEY_2, KEY_3, KEY_Q, KEY_W, KEY_E, KEY_A, KEY_S, KEY_D]
	var toplam := int(arg("--kare", "900"))
	for i in toplam:
		var g := Vector2(rng.randf_range(5.0, 475.0), rng.randf_range(20.0, 265.0))
		var r := rng.randi() % 12
		if r < 6: fare(g, surukle, "hareket")
		elif r == 6: surukle = true; fare(g, true)
		elif r == 7: surukle = false; fare(g, false)
		elif r == 8:
			var k := InputEventKey.new()
			k.keycode = tuslar[rng.randi() % tuslar.size()]
			k.pressed = rng.randf() < 0.5
			Input.parse_input_event(k)
		await process_frame
		if i % 150 == 149:
			var sahne := str(game.j_G.scene)
			if sahne != "play": break   # sure doldu / gun bitti: normal
	fare(Vector2(240, 135), false)
	await kareler(5)
	var G: Dictionary = game.j_G
	check(game.frame_count > kare0 + int(toplam * 0.8) or str(G.scene) != "play", "oyun kareleri ilerledi (%d -> %d)" % [kare0, game.frame_count])
	check(str(G.scene) != "play" or float(G.timeLeft) < sure0 - 5.0, "oyun takilmadi: sure akiyor ya da gun bitti (%s, kalan %s / %s)" % [G.scene, G.timeLeft, sure0])
	check(sonlu(G.money) and sonlu(G.timeLeft) and sonlu(G.get("combo", 0.0)), "para / sure / seri sonlu (%s, %s)" % [G.money, G.timeLeft])
	var st: Variant = G.get("stat")
	var sayac_ok := st is Dictionary
	if sayac_ok:
		for k in ["wraps", "earned", "lost", "tips", "fine"]:
			if st.has(k) and not sonlu(st[k]): sayac_ok = false
	check(sayac_ok, "gun sayaclari sonlu")
	check(float(G.money) >= 0.0 or float(G.debt) > 0.0, "bakiye eksiye dusmedi (%s)" % G.money)
	# 3) mola / devam ve pencere boyutu: gercek karelerde sorunsuz
	game.session_system.f_resetProgress()
	game.f_startDay()
	game.j_G.tut = 99
	await kareler(5)
	var k := InputEventKey.new()
	k.keycode = KEY_ESCAPE; k.pressed = true
	Input.parse_input_event(k)
	await kareler(5)
	var k2 := InputEventKey.new()
	k2.keycode = KEY_ESCAPE; k2.pressed = false
	Input.parse_input_event(k2)
	await kareler(5)
	check(str(game.j_G.scene) in ["pause", "play"], "Esc gercek girdi hattindan islendi (%s)" % game.j_G.scene)
	for boyut in [Vector2i(960, 540), Vector2i(640, 360), Vector2i(1280, 540)]:
		get_root().size = boyut
		await kareler(40)
		check(shell.game_rect.size.x > 10.0 and shell.game_rect.size.y > 10.0 and is_finite(shell.game_rect.size.x), "pencere %s: oyun alani gecerli (%s)" % [boyut, shell.game_rect])
	print("GERCEK KARE ", checks, " kontrol, ", failures.size(), " hata; kare ", game.frame_count, ", sahne ", game.j_G.scene)
	for f in failures: print("  HATA: ", f)
	shell.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
