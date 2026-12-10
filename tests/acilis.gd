# AION ACILISI + RESIMLI BASLIK EKRANI, MANTIK (29. tur). Piksel olcumleri: tests/acilis_gorsel.gd (GPU). Bu test ekransiz / basliksiz calisir:
#  1) varliklar: assets/remake/acilis/ png'leri + acilis.json birbiriyle uyumlu (boyutlar, dugme kaplama dilimleri, .import dosyalari); canli efekt
#     konumlari (yildiz / pencere isigi / ip isigi) gercekten arka planin parlak noktalarinda ("resmi degistirip betigi yeniden calistirmayi unutma" tuzagi)
#  2) kapi: HD olmayan / GPU olmayan tuvalde yeni baslik ekrani cizilmez (f_hazir false, f_baslikCiz false): eski baslik ekrani yerinde, kaplama kancasi etkisiz
#  3) acilis istenir mi: bitti > zorla > test kipi > ortam (ACILIS=0 / --acilissiz / tarayicida ?acilis=0)
#  4) durum makinesi: f_sifirla / f_atla / f_aktif / f_gecen; ikinci f_atla bir sey degistirmez
#  5) f_giris (dugme satirlari sagdan kayar): kayma azalir, alfa artar, satirlar sirayla; bitince [0, 1]; sure 0 ise hep [0, 1]
#  6) f_satirla: alti dilde uyari / ipucu en cok iki satir, kelimeler korunur, en dengeli bolme, tek uzun kelime bolunmez
#  7) deterministik sozde rastgele (_h): aralik, tekrar, cesitlilik
#  8) zaman cizelgesi: sabitler sirali, acilis 6 sn'yi asmaz (can sikmasin), girdi kapisi acilistan kisa
#   godot --headless --path . --script tests/acilis.gd --quit-after 3000 -- --test
extends SceneTree
const WebOrtam = preload("res://scripts/web_ortam.gd")
const KOK := "res://assets/remake/acilis/"
const DILLER := ["tr", "en", "de", "fr", "es", "pt"]
var game: Node
var A: Variant
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func run() -> void:
	game = load("res://scripts/platform_game.gd").new()
	game.storage.path = "res://artifacts/acilis-save.json"; game.storage.values = {}
	root.add_child(game); game.set_process(false); game.j_MUTED = true
	A = game.acilis_draw
	varliklar()
	kapi()
	istenir()
	durum()
	giris()
	satirla()
	sozde_rastgele()
	cizelge()
	for f in failures: push_error(f)
	print("ACILIS ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)

# ---- 1) varliklar
func gorunum(ad: String) -> Image:
	return (load(KOK + ad + ".png") as Texture2D).get_image()

func varliklar() -> void:
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(KOK + "acilis.json"))
	check(meta is Dictionary, "acilis.json okunur")
	if not (meta is Dictionary): return
	check(int(meta.hd) == 2, "HD olcegi 2")
	for ad in ["arka", "dugme", "aion", "aion_hale", "aion_parilti"]:
		check(ResourceLoader.exists(KOK + ad + ".png"), "%s.png yuklenebilir" % ad)
		check(FileAccess.file_exists(KOK + ad + ".png.import"), "%s.png.import depoda (disa aktarimda gerekli)" % ad)
	check(FileAccess.file_exists(KOK + "acilis.json"), "acilis.json var")
	var arka: Image = gorunum("arka")
	check(arka.get_width() == int(meta.boyut[0]) and arka.get_height() == int(meta.boyut[1]), "arka plan boyutu json ile ayni (%dx%d)" % [arka.get_width(), arka.get_height()])
	check(arka.get_width() == 960 and arka.get_height() == 540, "arka plan HD tuval boyunda (960x540)")
	var aion: Image = gorunum("aion")
	check(aion.get_width() == int(meta.aion.w) and aion.get_height() == int(meta.aion.h), "logo boyutu json ile ayni")
	var par: Image = gorunum("aion_parilti")
	check(par.get_width() == aion.get_width() and par.get_height() == aion.get_height(), "parilti kopyasi logo ile ayni boyutta (dilimler hizali)")
	var hale: Image = gorunum("aion_hale")
	var pay := int(meta.aion.pay)
	check(hale.get_width() == aion.get_width() + 2 * pay and hale.get_height() == aion.get_height() + 2 * pay, "hale = logo + her yandan %d px pay" % pay)
	var dug: Image = gorunum("dugme")
	for ad in ["kirmizi", "kirmizi_sade", "koyu", "koyu_sade"]:
		check(meta.dugme.has(ad), "kaplama '%s' tanimli" % ad)
		if not meta.dugme.has(ad): continue
		var d: Array = meta.dugme[ad]
		var sx := int(d[0]); var sy := int(d[1]); var sw := int(d[2]); var sh := int(d[3]); var kap := int(d[4])
		check(sx >= 0 and sy >= 0 and sx + sw <= dug.get_width() and sy + sh <= dug.get_height(), "kaplama '%s' dokunun icinde" % ad)
		var yan: int = A.SADE_KAPAK if ad.ends_with("_sade") else kap
		check(yan * 2 < sw and A.KOSE_Y * 2 < sh, "kaplama '%s': kapaklar ortada cakismaz (yan %d, kose %d, %dx%d)" % [ad, yan, A.KOSE_Y, sw, sh])
		# dikdortgenler birbirine binmez (ayni dokuda dort kaplama)
		for ad2 in ["kirmizi", "kirmizi_sade", "koyu", "koyu_sade"]:
			if ad2 == ad or not meta.dugme.has(ad2): continue
			var e: Array = meta.dugme[ad2]
			var r1 := Rect2i(sx, sy, sw, sh)
			var r2 := Rect2i(int(e[0]), int(e[1]), int(e[2]), int(e[3]))
			check(not r1.intersects(r2), "kaplamalar '%s' ve '%s' dokuda birbirine binmez" % [ad, ad2])
		# orta sutun (gerilen dilim) bos degil: kaplamanin ortasinda opak piksel var
		var orta: Color = dug.get_pixel(sx + sw / 2, sy + sh / 2)
		check(orta.a > 0.9, "kaplama '%s' ortasi opak (alfa %.2f)" % [ad, orta.a])
	# canli efekt konumlari: arka plandaki parlak noktalara oturur
	var cl: Dictionary = meta.canli
	check(cl.yildiz.size() >= 30 and cl.isik.size() >= 100 and cl.ampul.size() == 6, "canli listeler dolu (yildiz %d, isik %d, ampul %d)" % [cl.yildiz.size(), cl.isik.size(), cl.ampul.size()])
	var kotu_yildiz := 0
	for s in cl.yildiz:
		var x := int(s[0]); var y := int(s[1])
		if x < 0 or y < 0 or x >= 960 or y >= 540: kotu_yildiz += 1; continue
		var en: float = 0.0
		for yy in range(maxi(0, y - 1), mini(540, y + 2)):
			for xx in range(maxi(0, x - 1), mini(960, x + 2)):
				var c: Color = arka.get_pixel(xx, yy)
				en = maxf(en, 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b)
		if en < 0.30: kotu_yildiz += 1
	check(kotu_yildiz == 0, "her yildiz arka plandaki parlak bir noktada (%d tanesi oturmuyor)" % kotu_yildiz)
	var kotu_isik := 0
	var kapanir := 0
	for s in cl.isik:
		var bx := int(s[0]); var by := int(s[1]); var bw := int(s[2]); var bh := int(s[3])
		kapanir += int(s[4])
		if bw < 1 or bh < 1 or bw > 12 or bh > 12 or bx < 0 or by < 0 or bx + bw > 960 or by + bh > 540: kotu_isik += 1; continue
		if int(s[4]) != 0 and int(s[4]) != 1: kotu_isik += 1; continue
		if int(s[5]) < 0 or int(s[5]) > 0xFFFFFF: kotu_isik += 1; continue
		var top := 0.0
		for yy in range(by, by + bh):
			for xx in range(bx, bx + bw):
				var c2: Color = arka.get_pixel(xx, yy)
				top += 0.2126 * c2.r + 0.7152 * c2.g + 0.0722 * c2.b
		if top / float(bw * bh) < 0.2: kotu_isik += 1   # parlak degil: hayalet dikdortgen olurdu
	check(kotu_isik == 0, "her pencere isigi kucuk (<= 12 px) ve arka plandaki parlak bir noktanin ustunde (%d tanesi bozuk)" % kotu_isik)
	check(kapanir >= 10 and kapanir < cl.isik.size() / 2, "bir kisim isik sonup yanar (%d / %d)" % [kapanir, cl.isik.size()])
	var kotu_ampul := 0
	for s in cl.ampul:
		var c3: Color = arka.get_pixel(int(s[0]), int(s[1]))
		if 0.2126 * c3.r + 0.7152 * c3.g + 0.0722 * c3.b < 0.85: kotu_ampul += 1
	check(kotu_ampul == 0, "ip isiklari arka plandaki ampullerin ustunde (%d tanesi oturmuyor)" % kotu_ampul)

# ---- 2) kapi: bu testte tuval CPU tuvali (GPU yok) -> yeni baslik cizilmez, eski baslik yerinde
func kapi() -> void:
	check(not game.hd_gpu(), "bu testte GPU tuvali yok")
	check(not A.f_hazir(), "f_hazir: GPU tuvali yokken false")
	check(not A.f_baslikCiz(1.0), "f_baslikCiz: false (eski baslik ekrani cizilir)")
	check(not A.f_aktif() and not A.bitti, "kapi kapaliyken acilis durumu degismez")
	# kaplama kancasi: kaplama ayarli olsa bile dokular yokken etkisiz (dugme eski gorunumle cizilir)
	A.kaplama = "kirmizi"
	check(not A.kaplama_ciz(10.0, 10.0, 60.0, 20.0, "BAŞLA", false, 0.0, false), "kaplama_ciz: dokular yokken false")
	A.kaplama = ""
	# f_dugme kaplamayi her durumda geri alir
	A.f_dugme(10.0, 10.0, 60.0, 20.0, "TEST", "kirmizi", false, "ses", true)
	check(A.kaplama == "" and A.kaplama_ikon == "" and not A.kaplama_hafif, "f_dugme sonrasi kaplama ayarlari sifirlanir")
	# eski baslik ekrani CPU tuvalinde hatasiz cizilir
	game.j_G.scene = "title"; game.j_G.sceneT = 5.0
	for i in 3: game.advance(1.0 / 60.0)
	check(str(game.j_G.scene) == "title", "baslik sahnesi cizim sonrasi hala baslik")
	check(A.kaplama == "", "cizim sonrasi kaplama ayari sizmaz")

# ---- 3) acilis istenir mi
func istenir() -> void:
	var test0: bool = game.test_mode
	game.test_mode = true
	A.bitti = false; A.zorla = false
	check(not A._acilis_istenir(), "test kipinde acilis oynamaz")
	A.zorla = true
	check(A._acilis_istenir(), "zorla: test kipinde de oynar")
	A.bitti = true
	check(not A._acilis_istenir(), "bitti: zorla bile olsa ikinci kez oynamaz")
	A.bitti = false; A.zorla = false
	game.test_mode = false
	OS.unset_environment("ACILIS")
	check(not WebOrtam.acilis_kapali(), "ortam degiskeni yokken acilis kapali degil")
	check(A._acilis_istenir(), "normal calistirmada acilis istenir")
	OS.set_environment("ACILIS", "0")
	check(WebOrtam.acilis_kapali(), "ACILIS=0: kapali")
	check(not A._acilis_istenir(), "ACILIS=0: acilis istenmez")
	A.zorla = true
	check(A._acilis_istenir(), "ACILIS=0 iken bile zorla acar (ekran araci / testler)")
	A.zorla = false
	OS.set_environment("ACILIS", "1")
	check(not WebOrtam.acilis_kapali(), "ACILIS=1: kapali degil")
	OS.unset_environment("ACILIS")
	check(not WebOrtam.acilis_kapali(), "ortam degiskeni kaldirilinca acilis geri gelir")
	check(FileAccess.get_file_as_string("res://scripts/web_ortam.gd").contains("\"--acilissiz\""), "masaustu bayragi --acilissiz tanimli")
	game.test_mode = test0
	A.bitti = false; A.zorla = false

# ---- 4) durum makinesi
func durum() -> void:
	A.f_sifirla()
	check(not A.bitti and not A.f_aktif() and is_equal_approx(A.f_gecen(), -1.0), "f_sifirla: acilis calismiyor, gecen -1")
	A._t0 = 10.0; A._t = 10.5
	check(A.f_aktif() and is_equal_approx(A.f_gecen(), 0.5), "calisirken gecen sure (0,5)")
	A._t = 11.0
	A.f_atla()
	check(A.bitti and not A.f_aktif() and is_equal_approx(A.f_gecen(), -1.0), "f_atla: bitti, aktif degil")
	check(is_equal_approx(A._sahne_t0, 11.0) and A._sahne_sure > 0.0 and A._ui_sure > 0.0, "f_atla: sahne ve dugmeler yumusak gelir")
	var t0: float = A._sahne_t0
	A._t = 12.0
	A.f_atla()
	check(is_equal_approx(A._sahne_t0, t0), "ikinci f_atla hicbir seyi yeniden baslatmaz")
	A.f_sifirla()
	check(not A.bitti and not A.f_aktif() and A._t_son < 0.0, "f_sifirla: bastan oynayabilir")
	A.f_sifirla()

# ---- 5) f_giris
func giris() -> void:
	A._sahne_t0 = 100.0; A._ui_gec = 0.1; A._ui_sure = 0.0
	A._t = 100.0
	var g0: Array = A.f_giris(2)
	check(is_equal_approx(g0[0], 0.0) and is_equal_approx(g0[1], 1.0), "sure 0: dugmeler aninda yerinde [0, 1]")
	A._ui_sure = A.S_UI
	for satir in 5:
		A._t = 100.0
		var bas: Array = A.f_giris(satir)
		check(is_equal_approx(bas[0], 64.0) and is_equal_approx(bas[1], 0.0), "satir %d: baslangicta sagda ve saydam" % satir)
		A._t = 100.0 + 0.1 + float(satir) * A.S_UI_ARA + A.S_UI
		var son: Array = A.f_giris(satir)
		check(is_equal_approx(son[0], 0.0) and is_equal_approx(son[1], 1.0), "satir %d: bitince yerinde ve opak" % satir)
		var on_dx := 1000.0
		var on_a := -1.0
		var tek_yonlu := true
		for i in 41:
			A._t = 100.0 + 0.9 * float(i) / 40.0
			var r: Array = A.f_giris(satir)
			if r[0] > on_dx + 0.0001 or r[1] < on_a - 0.0001 or r[0] < -0.0001 or r[0] > 64.0001 or r[1] < -0.0001 or r[1] > 1.0001: tek_yonlu = false
			on_dx = r[0]; on_a = r[1]
		check(tek_yonlu, "satir %d: kayma azalir, alfa artar, sinirlar asilmaz" % satir)
	A._t = 100.0 + 0.1 + 0.3
	var a0: Array = A.f_giris(0)
	var a3: Array = A.f_giris(3)
	check(a0[1] > a3[1] and a0[0] < a3[0], "ustteki satir alttakinden once gelir (alfa %.2f > %.2f)" % [a0[1], a3[1]])
	A._ui_sure = 0.0; A._ui_gec = 0.0; A._sahne_t0 = 0.0; A._t = 0.0

# ---- 6) f_satirla
func satirla() -> void:
	var diller_once: String = game.j_LANG
	for dil in DILLER:
		game.localization.f_setLang(dil)
		for anahtar in ["İLERLEME SİLİNECEK!", "Serbest mod: hikâyeyi bitirince açılır", "borçsuz • icrasız"]:
			var s: String = str(game.localization.f_T(anahtar))
			var satirlar: Array = A.f_satirla(s, A.KOL_W)
			check(satirlar.size() >= 1 and satirlar.size() <= 2, "%s: '%s' en cok iki satir (%d)" % [dil, s, satirlar.size()])
			check(" ".join(satirlar) == s, "%s: bolme kelimeleri korur ('%s')" % [dil, " | ".join(satirlar)])
			var en_genis := 0.0
			for l in satirlar: en_genis = maxf(en_genis, float(game.f_textW(l)))
			if satirlar.size() == 1:
				check(float(game.f_textW(s)) <= A.KOL_W or not (" " in s), "%s: tek satir ya sigar ya tek kelime ('%s' %d px)" % [dil, s, int(game.f_textW(s))])
			else:
				check(float(game.f_textW(s)) > A.KOL_W, "%s: sigan metin bolunmez ('%s')" % [dil, s])
				# en dengeli bolme: baska hicbir kesme daha dar bir en genis satir vermez
				var kel: PackedStringArray = s.split(" ")
				var en_iyi := INF
				for i in range(1, kel.size()):
					en_iyi = minf(en_iyi, maxf(float(game.f_textW(" ".join(kel.slice(0, i)))), float(game.f_textW(" ".join(kel.slice(i))))))
				check(absf(en_genis - en_iyi) < 0.01, "%s: bolme en dengeli (%.0f px, en iyi %.0f px)" % [dil, en_genis, en_iyi])
				check(en_genis <= A.KOL_W + 0.01, "%s: iki satir da kolona sigar ('%s' %.0f px <= %.0f)" % [dil, " | ".join(satirlar), en_genis, A.KOL_W])
	game.localization.f_setLang(diller_once)
	var uzun: Array = A.f_satirla("SUPERCALIFRAGILISTICEXPIALIDOCIOUS_UZUN_KELIME", 20.0)
	check(uzun.size() == 1, "tek uzun kelime bolunmez (taşma maxw ile kısaltılır)")
	var bos: Array = A.f_satirla("", 124.0)
	check(bos.size() == 1 and bos[0] == "", "bos metin sorun cikarmaz")

# ---- 7) deterministik sozde rastgele
func sozde_rastgele() -> void:
	var aralik_ok := true
	var tekrar_ok := true
	var toplam := 0.0
	var farkli := {}
	for i in 300:
		for k in range(0, 22):
			var v: float = A._h(i, k)
			if v < 0.0 or v >= 1.0: aralik_ok = false
			if v != A._h(i, k): tekrar_ok = false
			toplam += v
			if k == 3: farkli[int(v * 1000.0)] = true
	check(aralik_ok, "_h her zaman [0, 1) icinde")
	check(tekrar_ok, "_h ayni girdiye ayni sonucu verir (rastgele durum kullanmaz)")
	var ort: float = toplam / (300.0 * 22.0)
	check(ort > 0.4 and ort < 0.6, "_h ortalamasi ~0,5 (%.3f)" % ort)
	check(farkli.size() > 150, "_h cesitli (%d farkli deger / 300)" % farkli.size())
	check(A._h(5, 1) != A._h(5, 2) and A._h(5, 1) != A._h(6, 1), "_h ozellik ve ogeye gore degisir")

# ---- 8) zaman cizelgesi
func cizelge() -> void:
	check(A.S_KARA > 0.0 and A.S_KARA < A.S_PARILTI and A.S_PARILTI < A.S_SOLMA and A.S_SOLMA < A.S_BITIS, "zaman cizelgesi sirali (kara < parilti < solma < bitis)")
	check(A.S_PARILTI + A.S_PARILTI_SURE <= A.S_SOLMA + 0.001, "parilti, logo solmadan once biter")
	check(A.S_KARA + A.S_LOGO < A.S_SOLMA, "logo tam gorunur kaldiktan sonra solar")
	check(A.S_BITIS <= 6.0, "acilis 6 sn'yi asmaz (%.1f sn)" % A.S_BITIS)
	check(A.S_GIRDI_BEKLE > 0.0 and A.S_GIRDI_BEKLE < A.S_KARA, "girdi kapisi (%.1f sn) acilisin siyah bolumunden kisa" % A.S_GIRDI_BEKLE)
	check(A.KOL_CX + A.KOL_W / 2.0 <= A.KOL_SAG + 0.01 and A.KOL_SAG <= 480.0, "menu kolonu ekrana sigar (sag kenar %.0f)" % (A.KOL_CX + A.KOL_W / 2.0))
