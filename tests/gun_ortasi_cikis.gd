# GUN ORTASI CIKIS (24. tur, kullanici karari; 11. turdaki "gun ici kayit" kararinin TERSI):
# "oyundan cikinca o gunun gitmesi lazim, o gun sayilmayacak, kaldigimiz yerden (musteriler vb.) devam etmemeliyiz; gun bittikten sonra save
#  alinir, o save'den devam edebiliriz; gun bitmeden kapatirsak gunu bastan baslatalim."
#  1) gunun ORTASINDA (oyun / mola) hicbir sey kaydedilmez: f_saveAll, uygulama arka plana gitmesi / pencere kapanisi (f_appPause) kayit dosyasini DEGISTIRMEZ;
#     gun ici anlik goruntu anahtari hic yazilmaz; (23. tur) serbest mod kilidi acma kancasi yine calisir
#  2) kapat / yeniden ac -> DEVAM ET: gunun GIRIS KARTI (gunun basi): kazanc, musteri, sure, istatistik gitmis, kayit gunun basindaki hal
#  3) Mola > ANA MENU: onay ister (VAZGEC / CIK); CIK yarim gunu atar (bellek kayittan kurulur: para / sans / istatistik / musteri kalmaz), DEVAM ET giris kartina gider
#  4) gun bittikten sonra (gun sonu ekrani / dukkan) kapat -> DEVAM ET: DUKKAN (biten gun tekrar oynanmaz, kazanc iki kez sayilmaz); dukkanda yapilan kayit da
#     "gun bitti" der; yeni gun baslayinca (f_gunBaslat) kayit yeni gunun basini gosterir ve DEVAM ET giris kartina gider
#  5) eski kayit (gunBitti alani yok) giris kartina gider; eski surumun "_gunici" anahtari okunmaz ve temizlenir; bozuk gunBitti alani atilir
#  6) serbest yuvada da ayni
#   godot --headless --path . --script tests/gun_ortasi_cikis.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func step(g: Node, n := 1) -> void:
	for i in n: g.advance(1.0 / 60)

func yeni_oyun(depo: Dictionary = {}) -> Node:
	var g: Node = load("res://scripts/platform_game.gd").new()
	g.storage.path = "res://artifacts/gun-ortasi-cikis-save.json"
	g.storage.values = depo.duplicate(true)
	root.add_child(g); g.set_process(false); g.j_MUTED = true
	g.localization.f_setLang("tr")
	g.controls.set_mode("mouse")
	return g

# "uygulama kapandi, yeniden acildi, DEVAM ET": ayni depolamayla yeni oyun nesnesi
func devam_et(g: Node) -> Node:
	var g2: Node = yeni_oyun(g.storage.values)
	g2.session_system.f_modYukle()
	g2.save_system.f_loadAndGo()
	return g2

func tikla(g: Node, p: Vector2) -> void:
	var mm := InputEventMouseMotion.new(); mm.position = p; mm.relative = Vector2.ZERO; g._input(mm); step(g, 1)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p; e.pressed = down; e.button_index = MOUSE_BUTTON_LEFT
		g._input(e); step(g, 2)

func hedef(g: Node, etiket: String) -> Rect2:
	for t in g.controls.targets:
		if str(t.label) == etiket: return t.rect
	return Rect2()

func yazilar_al(g: Node, kare := 2) -> Array:
	g.text_draw.izle = []
	step(g, kare)
	var out: Array = []
	for y in g.text_draw.izle:
		if y.has("s"): out.append(str(y.s))
	g.text_draw.izle = null
	return out

# yeni oyun, 5. gun, 1000 $, gunun basinda KAYIT NOKTASI (f_gunBaslat'in yazdigi gibi: giris kartindayken kaydedilir), sonra gun baslar
func gun_basi(serbest := false) -> Node:
	var g := yeni_oyun()
	g.session_system.f_serbestAc()
	if serbest: g.session_system.f_modSec(true)
	g.session_system.f_resetProgress()
	g.j_G.day = 5.0; g.j_G.money = 1000.0; g.j_G.prologueSeen = true; g.j_G.luck = 2.0
	g.j_G.scene = "intro"
	g.save_system.f_saveAll()
	g.f_startDay(); g.j_G.tut = 99; g.j_G.shutT = 0.0
	return g

func ham_kayit(g: Node) -> String:
	return str(g.storage.getItem(g.j_SAVEKEY))

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	# ---- 1) gunun ortasinda hicbir sey kaydedilmez
	game = gun_basi()
	var S = game.session_system
	var onceki: String = ham_kayit(game)
	check(onceki != "<null>" and JSON.parse_string(onceki).money == 1000.0 and JSON.parse_string(onceki).day == 5.0, "kayit noktasi: gunun basinda kayit var (5. gun, 1000 $)")
	check(not bool(JSON.parse_string(onceki).get("gunBitti", true)), "gunun basindaki kayit 'gun bitti' demez")
	game.j_G.money = 1450.0; game.j_G.luck = 5.0; game.j_G.stats.fed = 3.0
	game.customer_system.f_spawnCustomer()
	check(S.f_gunIcinde(), "oyun sahnesi gunun ortasidir")
	game.save_system.f_saveAll()
	check(ham_kayit(game) == onceki, "oyun sahnesinde f_saveAll kayit dosyasini DEGISTIRMEZ")
	game.j_G.scene = "pause"
	game.save_system.f_saveAll()
	check(S.f_gunIcinde() and ham_kayit(game) == onceki, "mola sahnesinde de yazilmaz")
	game.j_G.scene = "play"
	game.f_appPause()
	check(ham_kayit(game) == onceki, "uygulama arka plana gidince / pencere kapaninca (f_appPause) gunun ortasi kaydedilmez")
	check(game.storage.getItem(game.save_system.gunici_anahtar()) == null, "gun ici anlik goruntu anahtari hic yazilmaz")
	# 23. tur kancasi: gelistirici "SIFIR" gunun ortasinda borcu bitirirse serbest mod kilidi yine acilir (kayit yine degismez)
	game.session_system.f_serbestKilitle()
	game.j_G.debt = 0.0; game.j_G.scene = "play"
	game.save_system.f_saveAll()
	check(game.serbest_acik and ham_kayit(game) == onceki, "gun ortasinda borc 0: serbest kilidi acilir ama kayit dosyasi degismez")
	game.j_G.debt = float(game.j_DEBT_START)
	# ---- 2) kapat / ac -> DEVAM ET: gunun giris karti, kayit gunun basi
	var g2 := devam_et(game)
	check(str(g2.j_G.scene) == "intro" and float(g2.j_G.day) == 5.0, "gun ortasi kapatilinca DEVAM ET gunun GIRIS KARTINA gider (sahne %s, gun %s)" % [g2.j_G.scene, g2.j_G.day])
	check(float(g2.j_G.money) == 1000.0 and float(g2.j_G.get("luck", 0.0)) == 2.0 and float(g2.j_G.stats.get("fed", 0.0)) == 0.0, "yarim gunun kazanci / sansi / istatistigi gitmis: 5. gun 1000 $ (para %s, sans %s)" % [g2.j_G.money, g2.j_G.get("luck")])
	check(not bool(g2.j_G.get("gunBitti", false)), "giris kartinda 'gun bitti' isareti yok")
	g2.j_G.gunBitti = true   # bayrak baska bir yoldan takili kalmis olsa bile (f_gunBaslat disinda baslatilan gun) gun baslayinca kalkar
	g2.f_startDay()
	check(g2.j_G.customers.is_empty() and float(g2.j_G.timeLeft) > 30.0 and str(g2.j_G.scene) == "play", "gun BASTAN baslar: musteri yok, sure tam (sure %s)" % g2.j_G.timeLeft)
	check(not bool(g2.j_G.get("gunBitti", false)), "f_startDay 'gun bitti' isaretini kaldirir (dukkan kaydi yanlis etiketlenmez)")
	g2.free()
	# ---- 3) Mola > ANA MENU: onay -> VAZGEC / CIK
	var m := gun_basi()
	m.j_G.money = 1666.0; m.j_G.luck = 9.0
	m.customer_system.f_spawnCustomer()
	m.j_G.scene = "pause"; step(m, 4)
	var r_ana := hedef(m, "ANA MENÜ")
	check(r_ana.size.x > 0.0 and hedef(m, "DEVAM ET").size.x > 0.0, "mola menusunde DEVAM ET ve ANA MENU var")
	tikla(m, r_ana.get_center())
	check(bool(m.ana_menu_onay) and str(m.j_G.scene) == "pause", "ANA MENU tek basina cikmaz: onay ekrani acilir, sahne mola")
	var yz := yazilar_al(m)
	check("DİKKAT!" in yz and "Çıkarsan bu gün" in yz and "sayılmaz; devam edince" in yz and "gün baştan başlar." in yz, "onay ekrani 'bu gun sayilmaz, gun bastan baslar' der (%s)" % str(yz.slice(0, 8)))
	check(hedef(m, "VAZGEÇ").size.x > 0.0 and hedef(m, "ÇIK").size.x > 0.0 and hedef(m, "ANA MENÜ").size.x == 0.0, "onayda VAZGEC / CIK var, ANA MENU / DEVAM ET yok")
	tikla(m, hedef(m, "VAZGEÇ").get_center())
	check(not bool(m.ana_menu_onay) and str(m.j_G.scene) == "pause" and float(m.j_G.money) == 1666.0, "VAZGEC: mola menusune doner, gun duruyor (para 1666)")
	tikla(m, hedef(m, "ANA MENÜ").get_center())
	# onay acikken mola kapatilip yeniden acilirsa onay takili kalmaz
	m.j_G.scene = "play"; step(m, 2); m.j_G.scene = "pause"; step(m, 3)
	check(not bool(m.ana_menu_onay) and hedef(m, "ANA MENÜ").size.x > 0.0, "mola yeniden acilinca onay kapali baslar")
	tikla(m, hedef(m, "ANA MENÜ").get_center())
	var depo_once: String = ham_kayit(m)
	tikla(m, hedef(m, "ÇIK").get_center())
	check(str(m.j_G.scene) == "title" and not bool(m.ana_menu_onay), "CIK: ana menuye doner")
	check(ham_kayit(m) == depo_once, "CIK kayit dosyasini degistirmez (kayit zaten gunun basi)")
	check(float(m.j_G.money) == 0.0 and float(m.j_G.get("luck", 0.0)) == 2.0 and m.j_G.customers.is_empty(), "yarim gun ATILDI: bellek SOGUK ACILIS gibi kuruldu (yarim gunun parasi 1666 / sansi 9 / musterisi yok; para %s sans %s: kayit DEVAM ET ile yuklenir)" % [m.j_G.money, m.j_G.get("luck")])
	# DEVAM ET her zaman kayittan kurar: bellegi baska bir yoldan kirlenmis olsa bile (sans yalniz acilista / kurulumda okunur) kalinti sizmaz
	m.j_G.luck = 9.0; m.j_G.money = 777.0
	m.save_system.f_loadAndGo()
	check(str(m.j_G.scene) == "intro" and float(m.j_G.money) == 1000.0 and float(m.j_G.day) == 5.0, "ANA MENU > CIK > DEVAM ET: gunun giris karti, gun BASTAN (sahne %s)" % m.j_G.scene)
	check(float(m.j_G.get("luck", 0.0)) == 2.0, "DEVAM ET bellegi kayittan kurar: bellekte kalan sans (9) degil kayittaki (2) (sans %s)" % m.j_G.get("luck", 0.0))
	m.free()
	# ---- 4) gun bittikten sonra
	var d := gun_basi()
	d.j_G.money = 1450.0
	d.session_system.f_endDay()
	check(str(d.j_G.scene) == "dayend" and bool(d.j_G.gunBitti), "gun bitti: gun sonu ekrani, 'gun bitti' isareti")
	var kd: Dictionary = JSON.parse_string(ham_kayit(d))
	check(float(kd.money) == 1450.0 and float(kd.day) == 5.0 and bool(kd.gunBitti), "gun sonu kaydi: kazanc eklendi (1450), gun 5, gunBitti = true")
	var d2 := devam_et(d)
	check(str(d2.j_G.scene) == "shop" and float(d2.j_G.day) == 5.0 and float(d2.j_G.money) == 1450.0, "gun sonu ekraninda kapatilip DEVAM ET: DUKKAN (biten gun tekrar oynanmaz; sahne %s, gun %s, para %s)" % [d2.j_G.scene, d2.j_G.day, d2.j_G.money])
	check(bool(d2.j_G.gunBitti), "dukkanda 'gun bitti' isareti korunur")
	# dukkanda kayit ('gelistirme') da gun bitti der: dukkanda kapatilip acilirsa yine dukkan
	d2.j_G.money = 1300.0
	d2.save_system.f_saveAll()
	var d3 := devam_et(d2)
	check(str(d3.j_G.scene) == "shop" and float(d3.j_G.money) == 1300.0, "dukkanda kayit sonrasi kapat-ac: yine dukkan, 1300 $ (sahne %s)" % d3.j_G.scene)
	d3.shop_draw.f_gunBaslat()
	check(str(d3.j_G.scene) == "intro" and float(d3.j_G.day) == 6.0 and not bool(d3.j_G.gunBitti), "dukkandan YENI GUN: 6. gunun giris karti, 'gun bitti' kalkar")
	var kd3: Dictionary = JSON.parse_string(ham_kayit(d3))
	check(float(kd3.day) == 6.0 and not bool(kd3.gunBitti) and float(kd3.money) == 1300.0, "yeni gunun basinda kayit: gun 6, gunBitti = false, para 1300")
	var d4 := devam_et(d3)
	check(str(d4.j_G.scene) == "intro" and float(d4.j_G.day) == 6.0, "yeni gunun giris kartinda kapat-ac: 6. gunun giris karti (sahne %s)" % d4.j_G.scene)
	d4.f_startDay(); d4.j_G.money = 9999.0
	var d5 := devam_et(d4)
	check(str(d5.j_G.scene) == "intro" and float(d5.j_G.day) == 6.0 and float(d5.j_G.money) == 1300.0, "6. gun ortasinda kapatilinca: 6. gun BASTAN, para 1300 (9999 gitti)")
	d5.free(); d4.free(); d3.free(); d2.free(); d.free()
	# ---- 5) eski kayitlar
	var eski := yeni_oyun()
	eski.storage.setItem(eski.session_system.KAYIT_NORMAL, JSON.stringify({"day": 7.0, "money": 321.0, "sema": eski.j_SAVE_SEMA, "prologueSeen": true, "debt": 4000000.0}))
	eski.storage.setItem(eski.session_system.KAYIT_NORMAL + "_gunici", "{\"surum\":1,\"gun\":7,\"G\":{}}")
	var e2 := devam_et(eski)
	check(str(e2.j_G.scene) == "intro" and float(e2.j_G.day) == 7.0 and float(e2.j_G.money) == 321.0, "gunBitti alani olmayan eski kayit gunun giris kartina gider (sahne %s)" % e2.j_G.scene)
	check(e2.storage.getItem(e2.session_system.KAYIT_NORMAL + "_gunici") == null, "eski surumun '_gunici' anahtari okunmaz ve temizlenir")
	var temiz: Dictionary = e2.save_system.kayit_temizle({"gunBitti": "evet", "day": 3.0})
	check(not temiz.has("gunBitti"), "bozuk (metin) gunBitti alani atilir")
	temiz = e2.save_system.kayit_temizle({"gunBitti": 1.0, "day": 3.0})
	check(temiz.gunBitti == true, "sayi olarak gelen gunBitti mantiga cevrilir")
	e2.free(); eski.free()
	# ---- 6) serbest yuvada ayni
	var s1 := gun_basi(true)
	check(bool(s1.j_G.serbest) and float(s1.j_G.debt) == 0.0, "serbest yuvada gun basladi (borc 0)")
	s1.j_G.money = 2222.0
	s1.save_system.f_saveAll(); s1.f_appPause()
	var s2 := devam_et(s1)
	check(str(s2.j_G.scene) == "intro" and bool(s2.j_G.serbest) and float(s2.j_G.money) == 1000.0, "serbest: gun ortasi kapatilinca giris karti, 1000 $ (para %s)" % s2.j_G.money)
	s2.f_startDay(); s2.j_G.money = 1800.0
	s2.session_system.f_endDay()
	var s3 := devam_et(s2)
	check(str(s3.j_G.scene) == "shop" and bool(s3.j_G.serbest) and float(s3.j_G.money) == 1800.0, "serbest: gun bittikten sonra DEVAM ET dukkan (sahne %s)" % s3.j_G.scene)
	s3.free(); s2.free(); s1.free(); game.free()
	print("GUN ORTASI CIKIS ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
