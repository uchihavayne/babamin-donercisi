# PIXELFX ODUL EFEKTLERI, MANTIK (25. tur, kullanici: "pixelfx var ayrica"). rendering/ui/pixelfx_hd.gd: yukseltme alinca altin toplama patlamasi,
# basarim bildirimi acilinca madalya kivilcimi, "BORC BITTI" kartinda konfeti; pixelfx (MIT) kare dizileri assets/remake/pixelfx atlasindadir.
# SALT GORSEL: oyun durumu, rastgele sayi akisi, girdi, ses ve kayit degismez. GPU pikselleri: tests/pixelfx_hd_visual.gd. Bu test:
#  1) atlas sozlesmesi: efekt tablosu (kare / fps / sure) ve her karenin parcasi atlasta (eksik kare = oyunda delik)
#  2) yasam dongusu: f_oyna ekler, f_tick yaslandirir, omrunun sonunda siler; kare numarasi zamanla ilerler ve sinirlidir; bilinmeyen efekt yok sayilir
#  3) tekrar siniri (ayni yer, kisa sure) ve ayni anda en cok MAKS efekt (eskisi atilir)
#  4) sahne degisince kalan efektler atilir (dukkandaki patlama oyuna / gune sizmaz)
#  5) saflik: efekt baslatmak / yaslandirmak / cizmek rastgele sayi cekmez, oyun durumunu (G) degistirmez
#  6) GERCEK akislar: yukseltme alimi (altin patlama + ilk yatirim basarimi icin madalya kivilcimi, ikisi de TEK sefer), borc bitti karti (konfeti TEK sefer)
#  7) CPU tuvali (testler, HD kapali): efektli kare efektsiz kareyle BIREBIR ayni (piksel referanslari ve botlar etkilenmez)
#   godot --headless --path . --script tests/pixelfx_hd.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var failures: Array[String] = []
var checks := 0
const DT := 1.0 / 60

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(n: int = 1) -> void:
	for i in n: game.advance(DT)

func tikla(p: Vector2) -> void:
	game.pointer(p)
	step(2)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p; e.pressed = down; e.button_index = MOUSE_BUTTON_LEFT
		game._input(e); step(2)

func piksel_ozeti() -> String:
	var bytes: PackedByteArray = game.screen_canvas.image.get_data()
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256); h.update(bytes)
	return h.finish().hex_encode()

func kare_ciz() -> String:
	game.random_state = 777
	game.advance(0.0)
	return piksel_ozeti()

# oyunun adim adim temiz bir gununu kurar
func gun_kur(gun: float = 1.0) -> void:
	game.random_state = 424242
	game.clock_ms = 0.0; game.j__last = 0.0
	game.session_system.f_resetProgress()
	game.j_G.prologueSeen = true
	game.j_G.dersGorulmus = true
	game.j_G.day = gun
	game.f_startDay()
	var G: Dictionary = game.j_G
	G.t = 0.0; G.sceneT = 0.0; G.bsT = 0.0
	G.tut = 99; G.shutT = 0; G.spawnT = 100000; G.timeLeft = 100000; G.hintT = 0
	G.customers = []; G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	for p in [game.j_SESP, game.j_STATS, game.j_BSP, game.j_CUSTOM, game.j_PAYP, game.j_BRP, game.j_TARIFP]: p.open = false
	game.j_BSQ.kuyruk = []
	game.pixelfx.f_temizle()

func yeni_oyun() -> Node:
	var g: Node = load("res://scripts/platform_game.gd").new()
	g.storage.path = "res://artifacts/pixelfx-hd-save.json"; g.storage.values = {}
	root.add_child(g); g.set_process(false); g.j_MUTED = true
	g.localization.f_setLang("tr")
	return g

func run() -> void:
	game = yeni_oyun()
	var P = game.pixelfx

	# 1) atlas sozlesmesi
	var A: Dictionary = game.atlas("pixelfx")
	check(not A.is_empty() and int(A.hd) == 2, "pixelfx atlasi yuklenir (hd = 2)")
	var beklenen := {"altin": [42, 30.0, 1.4], "altin_k": [42, 30.0, 1.4], "konfeti": [52, 15.0, 3.4667]}
	for ad in beklenen:
		var e: Dictionary = A.get("efekt", {}).get(ad, {})
		check(not e.is_empty() and int(e.kare) == int(beklenen[ad][0]) and absf(float(e.fps) - float(beklenen[ad][1])) < 0.01 and absf(float(e.sure) - float(beklenen[ad][2])) < 0.01, "%s: kare / fps / sure tablosu (%s)" % [ad, str(e)])
		var eksik := 0
		for k in int(e.get("kare", 0)):
			if not A.parca.has("%s_%d" % [ad, k]): eksik += 1
		check(eksik == 0 and int(e.get("kare", 0)) > 0, "%s: her karenin parcasi atlasta (eksik %d)" % [ad, eksik])

	# 2) yasam dongusu
	gun_kur()
	game.j_G.scene = "shop"
	P.f_tick(DT)                                   # sahneyi ogrenir
	P.f_oyna("altin", 100.0, 100.0)
	check(P.f_sayi() == 1 and P.f_baslatilan() >= 1, "f_oyna efekti ekler")
	check(P.f_kare("altin", 0.0) == 0 and P.f_kare("altin", 0.5) == 15 and P.f_kare("altin", 99.0) == 41 and P.f_kare("altin", -1.0) == 0, "kare numarasi zamanla ilerler ve [0, kare-1] ile sinirli (0.5 sn -> 15)")
	check(P.f_kare("konfeti", 1.0) == 15 and P.f_kare("konfeti", 99.0) == 51, "konfeti 15 fps: 1 sn -> 15. kare, sonda 51")
	check(P.f_kare("yok", 1.0) == -1, "bilinmeyen efektin kare numarasi -1")
	var oncekini: int = P.f_baslatilan()
	P.f_oyna("yok", 10.0, 10.0)
	check(P.f_sayi() == 1 and P.f_baslatilan() == oncekini, "bilinmeyen efekt yok sayilir")
	for i in 80: P.f_tick(DT)                      # 1.33 sn: omrun (1.4 sn) icinde
	check(P.f_sayi() == 1, "omrunun icinde efekt durur (1.33 sn)")
	for i in 8: P.f_tick(DT)                       # 1.47 sn
	check(P.f_sayi() == 0, "omrunun sonunda efekt silinir (1.47 sn)")

	# 3) tekrar siniri + ust sinir
	P.f_oyna("altin", 50.0, 50.0)
	P.f_oyna("altin", 52.0, 51.0)
	check(P.f_sayi() == 1, "ayni efekt ayni yerde kisa sure icinde tekrar baslatilmaz (cift tetik)")
	P.f_oyna("altin", 120.0, 50.0)
	check(P.f_sayi() == 2, "baska bir yerde baslatilir")
	for i in 20: P.f_tick(DT)                      # 0.33 sn > TEKRAR
	P.f_oyna("altin", 50.0, 50.0)
	check(P.f_sayi() == 3, "TEKRAR suresi gecince ayni yerde yeniden baslatilir")
	for i in 12: P.f_oyna("altin_k", 10.0 + 20.0 * float(i), 200.0)
	check(P.f_sayi() == P.MAKS, "ayni anda en cok MAKS (%d) efekt: fazlasinda en eskisi atilir (%d)" % [P.MAKS, P.f_sayi()])

	# 4) sahne degisince kalanlar atilir
	game.j_G.scene = "intro"
	P.f_tick(DT)
	check(P.f_sayi() == 0, "sahne degisince (dukkan -> giris karti) kalan efektler atilir")

	# 5) saflik: rastgele sayi / oyun durumu (YEPYENI oyun: onceki bolumlerde baslatilan efektlerin G'ye biraktigi bir iz h0'a girmesin)
	game.free()
	game = yeni_oyun()
	P = game.pixelfx
	gun_kur()
	game.j_G.scene = "shop"
	P.f_tick(DT)
	var G: Dictionary = game.j_G
	var rs0: int = game.random_state
	var h0: int = G.hash()
	P.f_oyna("altin", 200.0, 120.0); P.f_oyna("konfeti", 240.0, 170.0)
	for i in 30: P.f_tick(DT)
	P.f_ciz()
	check(game.random_state == rs0, "efekt baslatma / yaslandirma / cizim rastgele sayi CEKMEZ")
	check(G.hash() == h0, "efekt baslatma / yaslandirma / cizim oyun durumunu (G) DEGISTIRMEZ")
	P.f_temizle()

	# 6a) gercek akis: yukseltme alimi (arayuzden, gercek fare tiklamasiyla)
	gun_kur(18.0)
	G = game.j_G
	G.money = 900000.0
	G.scene = "shop"; G.sceneT = 0.0
	game.j_SHOP.sec = "fryer"
	step(40)
	var seviye0: int = int(G.up.get("fryer", 0))
	var kb: Rect2 = game.j_SHOP.kartKutu
	check(kb.size.x > 0.0, "dukkanda yukseltme karti acik")
	var bas: int = P.f_baslatilan()
	tikla(Vector2(kb.end.x - 74.0 + 33.0, kb.end.y - 19.0 + 7.0))
	check(int(G.up.get("fryer", 0)) == seviye0 + 1, "AL dugmesi yukseltmeyi aldi (seviye %d -> %d)" % [seviye0, int(G.up.get("fryer", 0))])
	var altin_var := false
	for o in P._liste:
		if o.ad == "altin" and o.x > 0.0 and o.x < 480.0 and o.y > 0.0 and o.y < 270.0: altin_var = true
	check(altin_var and P.f_baslatilan() > bas, "yukseltme alininca rozetin uzerinde altin toplama patlamasi basladi")
	# ilk yatirim basarimi (0,5 sn'lik tarama) -> bildirim yerine oturunca madalya kivilcimi, TEK sefer
	step(120)
	var k_sayisi: int = P.f_baslatilan()
	step(260)                                      # bildirimin tum omru (3,4 sn) boyunca
	check(k_sayisi >= bas + 2, "basarim bildirimi acilinca madalya kivilcimi (altin_k) basladi (baslatilan %d -> %d)" % [bas, k_sayisi])
	check(P.f_baslatilan() == k_sayisi, "madalya kivilcimi bildirim basina TEK sefer (bildirim omru boyunca yeniden baslamaz)")

	# 6b) gercek akis: borc bitti karti -> konfeti TEK sefer
	gun_kur()
	G = game.j_G
	G.debt = 50.0; G.money = 5000.0
	game.session_system.f_endDay()
	G.tarif.yeni = []
	G.celeb = {"t": 0.0}
	P.f_temizle()
	var b0: int = P.f_baslatilan()
	step(30)                                       # 0.5 sn: kart henuz yerine oturmadi
	check(P.f_baslatilan() == b0, "kart yerine oturmadan konfeti baslamaz")
	step(30)                                       # 1.0 sn
	var konfeti_var := false
	for o in P._liste:
		if o.ad == "konfeti" and absf(o.x - 240.0) < 1.0 and absf(o.y - 170.0) < 1.0: konfeti_var = true
	check(konfeti_var and P.f_baslatilan() == b0 + 1, "kart yerine oturunca konfeti kartin alt kenarinda (240, 170) basladi")
	step(360)                                      # konfetinin omru (3,5 sn) bitip kart hala acikken
	check(P.f_baslatilan() == b0 + 1 and P.f_sayi() == 0, "konfeti TEK sefer: omru bitince yeniden baslamaz (baslatilan %d)" % (P.f_baslatilan() - b0))

	# 7) CPU tuvali: efektli kare efektsiz kareyle BIREBIR ayni
	gun_kur()
	game.j_G.scene = "shop"
	step(5)
	P.f_temizle()
	var bos: String = kare_ciz()
	P.f_oyna("altin", 240.0, 135.0); P.f_oyna("konfeti", 240.0, 170.0)
	for i in 20: P.f_tick(DT)
	check(P.f_sayi() == 2, "iki efekt aktif")
	var efektli: String = kare_ciz()
	check(efektli == bos, "CPU tuvalinde (HD yok) efektli kare efektsiz kareyle BIREBIR ayni")
	check(not game.hd("pixelfx"), "testlerin CPU tuvalinde HD efekt cizimi kapali (game.hd)")

	for f in failures: push_error(f)
	print("PIXELFX HD ", JSON.stringify({"checks": checks, "failures": failures}))
	game.free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
