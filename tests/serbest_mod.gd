# SERBEST MOD (22. tur). Kullanici: "hic icra vs olmadan direkt oynayabildigimiz bir mod olsun: icra yok, sadece musteriler, upgradeler vs".
# Ana oyun AYNEN kalir; serbest mod EK bir moddur: borc yok, icra yok, ayri kayit yuvasi, prolog yok, borc hikayeleri / basarimlari yok,
# hijyen cezasi kasadan. Bu test:
#  1) varsayilan ana oyun: mod kapali, kayit anahtari eski, borc 5 000 000, icra isliyor (ana oyunun hicbir sey degismedi)
#  2) mod secimi: kayit yuvasi doner, secim "doner_mod"da hatirlanir ve acilista uygulanir, baska yuvaya dokunulmaz
#  3) serbest oyun: borc 0, icra hicbir gun birikmez / ziyaret etmez, borc hikayeleri ve basarimlari acilmaz, hijyen cezasi kasadan
#  4) kayit: serbest ve ana yuva birbirinden bagimsiz; gun ici anlik goruntu anahtari moda gore; bozuk "serbest" alani temizlenir
#  5) baslik ekrani: SERBEST dugmesi gercek tikla modu degistirir, BASLA taze serbest oyunu kurar, NORMAL'e donunce ana kayit duruyor
#   godot --headless --path . --script tests/serbest_mod.gd --quit-after 3000 -- --test
extends SceneTree
var game: Node
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func yeni_oyun(disk: String) -> Node:
	var g: Node = load("res://scripts/platform_game.gd").new()
	g.storage.path = "res://artifacts/%s.json" % disk
	g.storage.values = {}
	root.add_child(g)
	g.set_process(false); g.j_MUTED = true
	g.localization.f_setLang("tr")
	g.controls.set_mode("mouse")
	return g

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
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	game = yeni_oyun("serbest-mod-save")
	var S = game.session_system
	var G: Dictionary = game.j_G
	# ---- 1) varsayilan: ana oyun
	check(not game.mod_serbest and str(game.j_SAVEKEY) == S.KAYIT_NORMAL, "varsayilan mod ana oyun, kayit anahtari eski (%s)" % game.j_SAVEKEY)
	S.f_resetProgress()
	G = game.j_G
	check(not bool(G.get("serbest", false)) and float(G.debt) == float(game.j_DEBT_START) and float(game.j_DEBT_START) == 5000000.0, "ana oyun: borc 5 000 000, serbest isareti yok (%s)" % G.debt)
	check(game.icra_system.f_aktif(), "ana oyun: icra isliyor")
	check(game.hikaye_system.f_kosul("icra_zarf") == (float(G.day) >= float(S.TAKSIT_GUN)), "ana oyun: icra hikayesi kosulu degismedi")
	# ---- 2) mod secimi
	S.f_modSec(true)
	check(game.mod_serbest and str(game.j_SAVEKEY) == S.KAYIT_SERBEST and str(game.storage.getItem(S.MOD_ANAHTAR)) == "serbest", "serbest secilince kayit yuvasi doner ve secim hatirlanir")
	check(bool(G.serbest) and bool(G.prologueSeen), "serbest secili: G.serbest, prolog atlanir")
	check(game.save_system.gunici_anahtar() == S.KAYIT_SERBEST + "_gunici", "gun ici anlik goruntu anahtari moda gore (%s)" % game.save_system.gunici_anahtar())
	S.f_modSec(false)
	check(not game.mod_serbest and str(game.j_SAVEKEY) == S.KAYIT_NORMAL and str(game.storage.getItem(S.MOD_ANAHTAR)) == "normal", "ana oyuna donunce eski anahtar")
	check(game.save_system.gunici_anahtar() == S.KAYIT_NORMAL + "_gunici", "ana oyunun gun ici anahtari degismedi")
	S.f_modSec(true)
	# acilista uygulanir: ayni depolama ile yeni bir oyun
	var g2: Node = yeni_oyun("serbest-mod-save2")
	g2.storage.values = game.storage.values.duplicate(true)
	g2.session_system.f_modYukle()
	check(g2.mod_serbest and str(g2.j_SAVEKEY) == S.KAYIT_SERBEST, "yeniden acilista hatirlanan mod uygulanir")
	g2.storage.values.erase(S.MOD_ANAHTAR)
	g2.session_system.f_modYukle()
	check(not g2.mod_serbest and str(g2.j_SAVEKEY) == S.KAYIT_NORMAL, "kayitli mod yoksa ana oyun")
	g2.free()
	# ---- 3) serbest oyun
	S.f_resetProgress()
	G = game.j_G
	check(bool(G.serbest) and float(G.debt) == 0.0 and bool(G.prologueSeen) and float(G.day) == 1.0, "serbest oyun: borc 0, prolog atlandi, gun 1 (borc %s)" % G.debt)
	check(not game.icra_system.f_aktif(), "serbest: icra hic islemez")
	check(game.icra_system.f_kalanGun() == -1 and not game.icra_system.f_yaklasti(), "serbest: icra sayaci / uyarisi yok")
	var icra_ihlal := 0
	for gun in range(1, 61):
		G.day = float(gun)
		G.money = 1.0e6
		G.stat = {"earned": 100000.0, "debtPaid": 0.0, "taksitBirikti": 0.0, "fine": 0.0}
		var alinan: float = game.icra_system.f_gunSonu()
		if alinan != 0.0 or float(game.icra_system.f_durum().birikim) != 0.0 or float(G.stat.taksitBirikti) != 0.0: icra_ihlal += 1
		if game.icra_system.f_sabahZiyareti(): icra_ihlal += 1
		if float(G.debt) != 0.0 or float(G.money) != 1.0e6: icra_ihlal += 1
	check(icra_ihlal == 0, "serbest: 60 gun boyunca taksit birikmez, memur gelmez, borc / kasa degismez (%d ihlal)" % icra_ihlal)
	# savunma: serbest oyunda borc bir sekilde > 0 olsa bile (bozuk / elle duzenlenmis durum) icra ISLEMEZ
	G.debt = 750000.0; G.money = 1.0e6; G.day = 20.0
	G.stat = {"earned": 100000.0, "debtPaid": 0.0, "taksitBirikti": 0.0, "fine": 0.0}
	check(not game.icra_system.f_aktif() and game.icra_system.f_kalanGun() == -1, "serbest: borc > 0 olsa bile icra aktif degil (savunma)")
	check(game.icra_system.f_gunSonu() == 0.0 and not game.icra_system.f_sabahZiyareti() and float(G.money) == 1.0e6 and float(G.debt) == 750000.0, "serbest: borc > 0 olsa bile gun sonu / sabah ziyareti kasadan hicbir sey almaz")
	G.debt = 0.0; G.stat = {"earned": 0.0, "debtPaid": 0.0, "taksitBirikti": 0.0, "fine": 0.0}
	G.day = 30.0
	check(not game.hikaye_system.f_kosul("icra_zarf") and not game.hikaye_system.f_kosul("yari_yol") and not game.hikaye_system.f_kosul("icra_memur"), "serbest: borc / icra hikaye kartlari cikmaz")
	var b196 = game.achievement_conditions._closure_196([G.stats, G])
	var b197 = game.achievement_conditions._closure_197([G.stats, G])
	var b198 = game.achievement_conditions._closure_198([G.stats, G])
	check(float(b196) == 0.0 and float(b197) == 0.0 and float(b198) == 0.0, "serbest: borc basarimlari (yari yol / borcsuz / hizli) acilmaz (%s %s %s)" % [b196, b197, b198])
	G.serbest = false
	var n196 = game.achievement_conditions._closure_196([G.stats, G])
	var n197 = game.achievement_conditions._closure_197([G.stats, G])
	check(float(n196) == 1.0 and float(n197) == 1.0, "kontrol: ayni durum (borc 0) ana oyunda basarimi acar, yani serbest korumasi gercekten calisiyor")
	G.serbest = true
	# hijyen cezasi: serbest modda kasadan, ana oyunda borca
	G.trash = 0.9
	G.money = 1000.0
	G.inspect = {"state": "check", "t": 4.6, "x": 100.0, "y": 150.0, "dirty": false, "fine": 0.0, "line": ""}
	game.event_system.f_maybeInspector(0.1)
	var ceza: float = float(G.inspect.fine)
	check(ceza > 0.0 and float(G.debt) == 0.0 and absf(float(G.money) - maxf(0.0, 1000.0 - ceza)) < 0.01, "serbest: hijyen cezasi kasadan dusulur, borca eklenmez (ceza %s, kasa %s, borc %s)" % [ceza, G.money, G.debt])
	G.serbest = false
	G.debt = 100.0; G.money = 1000.0
	G.inspect = {"state": "check", "t": 4.6, "x": 100.0, "y": 150.0, "dirty": false, "fine": 0.0, "line": ""}
	game.event_system.f_maybeInspector(0.1)
	var ceza2: float = float(G.inspect.fine)
	check(ceza2 > 0.0 and absf(float(G.debt) - (100.0 + ceza2)) < 0.01 and float(G.money) == 1000.0, "ana oyun: hijyen cezasi borca eklenir (kasa degismez) - kural AYNI (ceza %s, borc %s)" % [ceza2, G.debt])
	G.serbest = true; G.debt = 0.0
	# ---- 4) kayit
	G.day = 17.0; G.money = 4321.0; G.up = {"knife": 2.0}
	S.f_modSec(true)
	game.save_system.f_saveAll()
	var ham: Variant = game.storage.getItem(S.KAYIT_SERBEST)
	check(ham != null and game.storage.getItem(S.KAYIT_NORMAL) == null, "serbest kayit kendi anahtarina yazilir, ana yuva bos kalir")
	var d: Dictionary = JSON.parse_string(str(ham))
	check(bool(d.serbest) and float(d.debt) == 0.0 and float(d.day) == 17.0, "serbest kayit: serbest = true, borc 0, gun 17")
	S.f_modSec(false)
	S.f_resetProgress()
	game.j_G.day = 9.0; game.j_G.money = 55.0
	game.save_system.f_saveAll()
	var dn: Dictionary = JSON.parse_string(str(game.storage.getItem(S.KAYIT_NORMAL)))
	check(not bool(dn.get("serbest", false)) and float(dn.debt) == 5000000.0 and float(dn.day) == 9.0, "ana kayit: serbest degil, borc 5 000 000, gun 9")
	check(float(JSON.parse_string(str(game.storage.getItem(S.KAYIT_SERBEST))).day) == 17.0, "ana oyunu kaydetmek serbest kaydi bozmaz")
	S.f_modSec(true)
	game.save_system.f_loadAndGo()
	check(float(game.j_G.day) == 17.0 and bool(game.j_G.serbest) and float(game.j_G.debt) == 0.0 and float(game.j_G.money) == 4321.0, "serbest yuvadan devam: gun 17, kasa 4321, serbest, borc 0")
	S.f_modSec(false)
	game.save_system.f_loadAndGo()
	check(float(game.j_G.day) == 9.0 and not bool(game.j_G.serbest) and float(game.j_G.debt) == 5000000.0, "ana yuvadan devam: gun 9, serbest degil, borc 5 000 000 (iki yuva birbirine karismaz)")
	var temiz: Dictionary = game.save_system.kayit_temizle({"serbest": 1.0, "day": 3.0})
	check(temiz.serbest == true, "sayi olarak gelen serbest alani mantiga cevrilir")
	temiz = game.save_system.kayit_temizle({"serbest": "evet", "day": 3.0})
	check(not temiz.has("serbest"), "bozuk (metin) serbest alani atilir")
	# serbest kayitta borc alani yanlislikla > 0 ise yuklemede 0'a cekilir (serbest oyunda borc olmaz)
	S.f_modSec(true)
	game.storage.setItem(S.KAYIT_SERBEST, JSON.stringify({"day": 6.0, "money": 10.0, "sema": game.j_SAVE_SEMA, "serbest": true, "debt": 123456.0}))
	game.save_system.f_loadAndGo()
	check(bool(game.j_G.serbest) and float(game.j_G.debt) == 0.0 and float(game.j_G.day) == 6.0, "serbest kayitta borc > 0 olsa bile yuklemede 0 (serbest oyunda borc yok)")
	# eski ana oyun kaydi (serbest alani yok) ana oyun olarak yuklenir
	S.f_modSec(false)
	game.storage.setItem(S.KAYIT_NORMAL, JSON.stringify({"day": 4.0, "money": 10.0, "sema": game.j_SAVE_SEMA, "debt": 3000000.0}))
	game.save_system.f_loadAndGo()
	check(not bool(game.j_G.serbest) and float(game.j_G.debt) == 3000000.0 and game.icra_system.f_aktif(), "serbest alani olmayan eski kayit ana oyun olarak yuklenir, icra isler")
	# ---- 5) baslik ekrani
	game.free()
	game = yeni_oyun("serbest-mod-save3")
	S = game.session_system
	G = game.j_G
	game.storage.setItem(S.KAYIT_NORMAL, JSON.stringify({"day": 5.0, "money": 120.0, "best": 7.0, "sema": game.j_SAVE_SEMA, "prologueSeen": true, "debt": 4000000.0}))
	baslik_ekrani()
	check(hedef("DEVAM ET").size.x > 0.0 and hedef("NORMAL").size.x > 0.0 and hedef("SERBEST").size.x > 0.0, "baslik: ana kayit varken DEVAM ET + mod secici (NORMAL | SERBEST) var")
	tikla(hedef("SERBEST").get_center())
	check(game.mod_serbest and str(game.j_SAVEKEY) == S.KAYIT_SERBEST, "SERBEST'e gercek tikla mod degisir")
	check(hedef("BAŞLA").size.x > 0.0 and hedef("DEVAM ET").size.x == 0.0, "serbest yuvada kayit yok: BASLA var, DEVAM ET yok")
	check(game.storage.getItem(S.KAYIT_NORMAL) != null, "mod degistirmek ana kaydi silmez")
	tikla(hedef("NORMAL").get_center())
	check(not game.mod_serbest and hedef("DEVAM ET").size.x > 0.0, "NORMAL'e donunce DEVAM ET geri gelir")
	tikla(hedef("SERBEST").get_center())
	tikla(hedef("BAŞLA").get_center())
	check(str(game.j_G.scene) == "intro" and bool(game.j_G.serbest) and float(game.j_G.debt) == 0.0 and float(game.j_G.day) == 1.0, "BASLA: taze serbest oyun, ilk gun karti (sahne %s, borc %s)" % [game.j_G.scene, game.j_G.debt])
	check(game.storage.getItem(S.KAYIT_NORMAL) != null, "serbest oyun baslatmak ana kaydi silmez")
	# ---- 6) mod gecisi (bagimsiz gozden gecirme bulgusu): bellekteki ilerleme diger modun oyunundan KALMAZ, kayitlar / gun ici goruntuler yerinde kalir
	game.free()
	game = yeni_oyun("serbest-mod-save4")
	S = game.session_system
	S.f_modSec(true)
	S.f_resetProgress()
	var Gs: Dictionary = game.j_G
	Gs.day = 5.0; Gs.money = 777.0; Gs.up = {"knife": 2.0}; Gs.stats.earned = 999.0; Gs.rakipTanisti = true
	game.storage.setItem(S.KAYIT_SERBEST, JSON.stringify({"day": 5.0, "money": 777.0, "up": {"knife": 2.0}, "best": 5.0, "sema": game.j_SAVE_SEMA, "serbest": true, "prologueSeen": true, "debt": 0.0}))
	game.storage.setItem(S.KAYIT_SERBEST + "_gunici", "{\"x\":1}")
	game.storage.setItem(S.KAYIT_NORMAL + "_gunici", "{\"x\":2}")
	baslik_ekrani()
	tikla(hedef("NORMAL").get_center())
	var Gn: Dictionary = game.j_G
	check(not game.mod_serbest and not bool(Gn.serbest), "serbest oyundan NORMAL'e gecince serbest isareti kalkar")
	check(float(Gn.day) == 1.0 and float(Gn.money) == 0.0 and Gn.up.is_empty() and float(Gn.stats.earned) == 0.0 and not bool(Gn.rakipTanisti) and float(Gn.debt) == float(game.j_DEBT_START), "NORMAL'e gecince bellek taze: serbest oyunun gunu / parasi / yukseltmeleri / istatistigi sizmaz, borc 5 000 000 (gun %s, para %s, borc %s)" % [Gn.day, Gn.money, Gn.debt])
	check(game.storage.getItem(S.KAYIT_SERBEST) != null and game.storage.getItem(S.KAYIT_SERBEST + "_gunici") != null and game.storage.getItem(S.KAYIT_NORMAL + "_gunici") != null, "mod degistirmek ne kaydi ne gun ici anlik goruntuleri siler")
	tikla(hedef("BAŞLA").get_center())
	check(str(game.j_G.scene) in ["prologue", "intro"] and not bool(game.j_G.serbest) and float(game.j_G.debt) == float(game.j_DEBT_START) and float(game.j_G.day) == 1.0 and game.j_G.up.is_empty(), "ana yuvada kayit yokken BASLA gercek bir ANA OYUN baslatir: borc 5 000 000, gun 1, yukseltme yok (sahne %s, borc %s)" % [game.j_G.scene, game.j_G.debt])
	# ana oyunda biraz ilerleme -> basliga -> SERBEST: DEVAM ET kayittan yukler, sizinti yok
	game.j_G.day = 9.0; game.j_G.money = 4242.0; game.j_G.rakipTanisti = true; game.j_G.up = {"fryer": 1.0}
	baslik_ekrani()
	tikla(hedef("SERBEST").get_center())
	check(game.mod_serbest and bool(game.j_G.serbest) and float(game.j_G.debt) == 0.0 and float(game.j_G.day) == 1.0 and game.j_G.up.is_empty() and not bool(game.j_G.rakipTanisti), "ana oyundan SERBEST'e gecince bellek taze: ana oyunun gunu / yukseltmeleri sizmaz, borc 0")
	check(hedef("DEVAM ET").size.x > 0.0, "serbest yuvada kayit var: DEVAM ET gorunur")
	tikla(hedef("DEVAM ET").get_center())
	check(float(game.j_G.day) == 5.0 and float(game.j_G.money) == 777.0 and float(game.j_G.up.get("knife", 0.0)) == 2.0 and bool(game.j_G.serbest) and float(game.j_G.debt) == 0.0 and not bool(game.j_G.rakipTanisti), "DEVAM ET serbest kaydi yukler (gun 5, kasa 777, bicak 2, borc 0), ana oyundan hicbir alan sizmaz")
	# gun giris karti (gun >= 2): serbest modda "Borc bitti" demez; ana oyunda borc gercekten bittiyse (borc 0) o yazi AYNEN durur
	S.f_modSec(true)
	game.j_G.day = 3.0
	S.f_goIntro()
	game.text_draw.izle = []
	step(3)
	var yazilar: Array = []
	for y in game.text_draw.izle:
		if y.has("s"): yazilar.append(str(y.s))
	game.text_draw.izle = null
	check(not ("Borç bitti — dükkân tamamen senin!" in yazilar) and ("borçsuz • icrasız" in yazilar), "serbest gun giris karti 'Borc bitti' demez, 'borcsuz • icrasiz' der (%s)" % str(yazilar.slice(0, 8)))
	S.f_modSec(false)
	game.j_G.day = 3.0; game.j_G.debt = 0.0
	S.f_goIntro()
	game.text_draw.izle = []
	step(3)
	yazilar = []
	for y in game.text_draw.izle:
		if y.has("s"): yazilar.append(str(y.s))
	game.text_draw.izle = null
	check("Borç bitti — dükkân tamamen senin!" in yazilar and not ("borçsuz • icrasız" in yazilar), "kontrol: ana oyunda borc gercekten bittiyse 'Borc bitti' yazisi AYNEN duruyor")
	print("SERBEST MOD ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	game.free(); quit(0 if failures.is_empty() else 1)
