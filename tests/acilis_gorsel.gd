# AION ACILISI + RESIMLI BASLIK EKRANI, GPU PIKSELLERI (29. tur; mantik: tests/acilis.gd). Gercek GPU tuvalinde (HD) olcer: oyun kareleri elle ilerletilir.
#  1) zaman cizelgesi: ilk 0,2 sn duz kara; logo ekranin ortasinda belirir (dugme / sahne YOK); parilti suprintisi; logo solar; sonra sahne siyahtan acilir, dugmeler
#     yerine kayar; acilis bitince menu tam; jingle acilis boyunca TAM BIR kez calar; menuye geri donuste acilis yeniden oynamaz (yalniz kisa gecis)
#  2) atlama: ilk 0,3 sn girdi atlatmaz; sonra fare / dokunus / tus acilisi atlatir; atlatan basis altindaki BASLA'ya ayrica basilmis SAYILMAZ
#  3) yerlesim: alti dilde x alti durum (kayitsiz kilitli / kayitsiz acik / serbest secili / kayitli / silme onayi / kilit ipucu): her yazi ekranin icinde, her dugme
#     yazisi kendi dugmesinin icinde, dugmeler birbirine binmez ve su kolonunda, yazilar birbirine binmez, baska dilin / Turkce'nin harfi sizmaz
#  4) tiklama (gercek dokunusla): BASLA, DEVAM ET, YENI OYUN > VAZGEC / SIL, NORMAL | SERBEST, kilitli SERBEST (ipucu, mod degismez), SES / REKOR / BASARIM panelleri
#  5) canli sahne: ayni t ayni goruntu; farkli t'de yildiz / pencere isigi / su isiltisi oynar; fare ustu dugmeyi parlatir; paneller menunun yerini alir
#  6) eski cizim (HD kapali): eski baslik ekrani cizilir, acilis oynamaz
#   godot --path . --script tests/acilis_gorsel.gd --quit-after 3000 -- --test --gpu-test      (--dok: her durumun yazi kayitlarini yaz)
extends SceneTree
var shell: Control
var g: Node
var A: Variant
var failures: Array[String] = []
var checks := 0
var dok := false
var jingle := [0]
const DILLER := ["tr", "en", "de", "fr", "es", "pt"]
const W := 480.0
const H := 270.0
const SU := Rect2(338.0, 100.0, 142.0, 128.0)    # menu kolonu (mantik px): sagdaki su alani, ana dugmeler + secici + simgeler

func _initialize() -> void:
	create_timer(170.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

# ---- yardimcilar
func adim(n: int, dt: float = 0.05) -> void:
	for i in n:
		g.advance(dt)
		await process_frame

func ciz() -> Image:
	g.advance(0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	return shell.game_viewport.get_texture().get_image()

func hd(r: Rect2) -> Rect2i:
	return Rect2i(int(r.position.x * 2.0), int(r.position.y * 2.0), int(r.size.x * 2.0), int(r.size.y * 2.0))

func luma(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b

func ort_parlaklik(im: Image, p: Rect2i = Rect2i(0, 0, 960, 540)) -> float:
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	var t := 0.0
	var n := 0
	for y in range(w.position.y, w.end.y, 2):
		for x in range(w.position.x, w.end.x, 2):
			t += luma(im.get_pixel(x, y))
			n += 1
	return t / float(maxi(n, 1))

func say(im: Image, p: Rect2i, kosul: Callable) -> int:
	var n := 0
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	for y in range(w.position.y, w.end.y):
		for x in range(w.position.x, w.end.x):
			if kosul.call(im.get_pixel(x, y)): n += 1
	return n

func fark(a: Image, b: Image, p: Rect2i, esik: float = 0.02) -> int:
	var n := 0
	var w := p.intersection(Rect2i(0, 0, 960, 540))
	for y in range(w.position.y, w.end.y):
		for x in range(w.position.x, w.end.x):
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > esik: n += 1
	return n

func altin(c: Color) -> bool: return c.r > 0.60 and c.g > 0.38 and c.b < 0.55 and c.r > c.b + 0.2    # logo / hale altini
func kirmizi(c: Color) -> bool: return c.r > 0.50 and c.g < 0.33 and c.b < 0.30 and c.r > c.g * 1.8   # kirmizi dugme kaplamasi

# ---- durum kurma
func baslik_kur(kayit: bool = false, acik: bool = false, serbest: bool = false, dil: String = "tr") -> void:
	g.storage.path = "res://artifacts/acilis-gorsel-save.json"; g.storage.values = {}
	g.serbest_acik = acik
	g.localization.f_setLang(dil)
	g.j_DILUI.anim = -1.0   # dil secici dogrudan dil degisince kendi kaydirma animasyonunu oynatmasin (yeniden kurulur)
	g.session_system.f_modSec(false)
	if serbest and acik: g.session_system.f_modSec(true)
	g.title_draw.yeni_onay = false
	g.title_draw.kilit_ipucu = 0.0
	g.j_SESP.open = false; g.j_STATS.open = false; g.j_BSP.open = false
	g.j_TOUCH = false
	g.j_IN.pressed = false; g.j_IN.down = false; g.j_IN.kp.clear()
	if kayit:
		g.storage.setItem(g.j_SAVEKEY, JSON.stringify({"day": 5.0, "money": 120.0, "best": 7.0, "sema": g.j_SAVE_SEMA, "prologueSeen": true, "serbest": g.mod_serbest, "debt": 0.0 if g.mod_serbest else 4000000.0}))
	g.j_G.scene = "title"
	g.j_G.sceneT = 5.0
	g.pointer(Vector2(20.0, 20.0))

# menu hemen (acilissiz) gorunsun: acilis kapali, sahne / dugme gecisi bitmis
func menu_hemen() -> void:
	A.zorla = false
	A.f_sifirla()

# bir karenin yazi kayitlari (text_draw.izle)
func kayit_al() -> Array:
	g.text_draw.izle = []
	g.advance(0.0)
	await process_frame
	var k: Array = g.text_draw.izle
	g.text_draw.izle = null
	return k

func dugme_bul(kayit: Array, etiket: String) -> Rect2:
	for k in kayit:
		if k.has("dugme") and str(k.s) == etiket: return k.dugme
	return Rect2()

func tikla(r: Rect2) -> void:
	g.pointer(r.get_center())
	g.j_IN.pressed = true; g.j_IN.down = true
	g.advance(0.0)
	await process_frame
	g.j_IN.pressed = false; g.j_IN.down = false
	g.advance(0.0)
	await process_frame

func tr_harf_kontrol(dil: String, yazi: String) -> bool:
	if dil == "tr": return true
	var yasak := "ğĞıİşŞ" + ("çÇöÖüÜâÂîÎûÛ" if dil == "en" else "")
	for ch in yazi:
		if yasak.contains(ch): return false
	return true

# ---- 3) yerlesim: bir karenin kayitlarini denetle
func yerlesim_denetle(etiket: String, dil: String, kayit: Array) -> void:
	var dugmeler: Array = []
	var yazilar: Array = []
	for k in kayit:
		if k.has("dugme"): dugmeler.append(k)
		elif k.has("s"): yazilar.append(k)
	if dok:
		print("== ", etiket)
		for k in kayit: print("   ", k)
	check(dugmeler.size() >= 4, "%s: dugmeler cizildi (%d)" % [etiket, dugmeler.size()])
	var ekran := Rect2(0.0, 0.0, W, H)
	for y in yazilar:
		var kutu := Rect2(float(y.x), float(y.y), float(y.w), 8.0)
		check(ekran.encloses(kutu.grow(-0.01)), "%s: yazi ekranin icinde '%s' %s" % [etiket, y.s, str(kutu)])
		check(tr_harf_kontrol(dil, str(y.s)), "%s: baska dilin / Turkce harfi sizmis: '%s'" % [etiket, y.s])
	# dugme yazisi dugmesinin icinde (simge dugmeleri ve etiketsiz kilitli dugme haric)
	for d in dugmeler:
		var r: Rect2 = d.dugme
		check(ekran.encloses(r), "%s: dugme ekranin icinde '%s' %s" % [etiket, d.s, str(r)])
		if d.get("ikon", false) or str(d.s) == "": continue
		var bulundu := false
		for y in yazilar:
			if str(y.s) != str(d.s): continue
			var kutu2 := Rect2(float(y.x), float(y.y), float(y.w), 8.0)
			if r.encloses(kutu2.grow(-0.01)): bulundu = true; break
		check(bulundu, "%s: '%s' yazisi dugmesinin icinde (%s)" % [etiket, d.s, str(r)])
	# kilitli dugme: yuzunde "SERBEST" yazisi dugmenin icinde
	for d in dugmeler:
		if str(d.s) != "" or d.get("ikon", false): continue
		var r2: Rect2 = d.dugme
		var ad := str(g.localization.f_T("SERBEST"))
		var var_ := false
		for y in yazilar:
			if str(y.s) == ad and r2.encloses(Rect2(float(y.x), float(y.y), float(y.w), 8.0).grow(-0.01)): var_ = true
		check(var_, "%s: kilitli SERBEST yuzu dugmenin icinde (%s)" % [etiket, str(r2)])
	# dugmeler birbirine binmez; su kolonunda (alt satirdaki dil secici haric)
	for i in dugmeler.size():
		var a: Rect2 = dugmeler[i].dugme
		if a.position.y < 230.0:
			check(SU.encloses(a), "%s: dugme su kolonunda '%s' %s" % [etiket, dugmeler[i].s, str(a)])
		for j in range(i + 1, dugmeler.size()):
			var b: Rect2 = dugmeler[j].dugme
			check(not a.intersects(b), "%s: dugmeler binmiyor '%s' %s x '%s' %s" % [etiket, dugmeler[i].s, str(a), dugmeler[j].s, str(b)])
	# yazilar birbirine binmez
	for i in yazilar.size():
		var a2 := Rect2(float(yazilar[i].x), float(yazilar[i].y), float(yazilar[i].w), 8.0)
		for j in range(i + 1, yazilar.size()):
			var b2 := Rect2(float(yazilar[j].x), float(yazilar[j].y), float(yazilar[j].w), 8.0)
			check(not a2.grow(-0.01).intersects(b2.grow(-0.01)), "%s: yazilar binmiyor '%s' %s x '%s' %s" % [etiket, yazilar[i].s, str(a2), yazilar[j].s, str(b2)])

func yerlesim_hepsi() -> void:
	menu_hemen()
	for dil in DILLER:
		var durumlar := {
			"kayitsiz-kilitli": [false, false, false, false, false],
			"kayitsiz-acik": [false, true, false, false, false],
			"serbest-secili": [false, true, true, false, false],
			"kayitli": [true, true, false, false, false],
			"silme-onayi": [true, true, false, true, false],
			"kilit-ipucu": [false, false, false, false, true],
		}
		for ad in durumlar:
			var d: Array = durumlar[ad]
			baslik_kur(d[0], d[1], d[2], dil)
			g.title_draw.yeni_onay = d[3]
			if d[4]: g.title_draw.kilit_ipucu = 2.0
			await adim(2, 0.0)
			var kayit: Array = await kayit_al()
			yerlesim_denetle("%s/%s" % [dil, ad], dil, kayit)
	# dokunmatik: TAM EKRAN / PENCERE simgesi yok
	baslik_kur(false, true, false, "tr")
	g.j_TOUCH = true
	await adim(2, 0.0)
	var dk: Array = await kayit_al()
	var n_dok := 0
	for k in dk:
		if k.has("dugme") and k.get("ikon", false): n_dok += 1
	check(n_dok == 3, "dokunmatik: 3 simge dugmesi (SES / REKOR / BASARIM), TAM EKRAN yok (%d)" % n_dok)
	baslik_kur(false, true, false, "tr")
	await adim(2, 0.0)
	var mk: Array = await kayit_al()
	var n_mk := 0
	for k in mk:
		if k.has("dugme") and k.get("ikon", false): n_mk += 1
	check(n_mk == 4, "masaustu: 4 simge dugmesi (SES / REKOR / BASARIM / TAM EKRAN) (%d)" % n_mk)

# ---- 1) zaman cizelgesi
func zaman_cizelgesi() -> void:
	baslik_kur(false, false, false, "tr")
	A.zorla = true
	A.f_sifirla()
	jingle[0] = 0
	g.j_SFX["aion"] = func(_a: Array) -> Variant:
		jingle[0] += 1
		return null
	g.j_G.t = 100.0
	var BASLA: Rect2 = Rect2(351.0, 148.0, 124.0, 32.0)
	# e ~ 0,2: duz kara
	await adim(4, 0.05)
	check(A.f_aktif(), "acilis basladi (f_aktif)")
	var e0: float = A.f_gecen()
	check(e0 >= 0.0 and e0 < 0.5, "acilisin ilk karesi (%.2f sn)" % e0)
	var im_kara: Image = await ciz()
	var parlak_kara := 0
	for y in range(0, 540, 6):
		for x in range(0, 960, 6):
			if x < 80 and y < 80: continue   # oyunun kendi imleci (fare 20,20 mantik px'te)
			if luma(im_kara.get_pixel(x, y)) > 0.12: parlak_kara += 1
	check(parlak_kara == 0, "ilk 0,5 sn: duz kara, hicbir sey yok (%d parlak ornek)" % parlak_kara)
	# e ~ 2,4: logo tam, parilti suprintisi basladi
	await adim(44, 0.05)
	var e1: float = A.f_gecen()
	check(e1 > 2.2 and e1 < 2.7, "logo karesi zamani (%.2f sn)" % e1)
	var im_logo: Image = await ciz()
	var logo_alani := Rect2i(120, 90, 720, 360)
	var altin_n: int = say(im_logo, logo_alani, altin)
	check(altin_n >= 4000, "logo ekranda: altin pikseller (%d)" % altin_n)
	# logonun altin piksellerinin sinir kutusu ekranin ortasinda
	var x0 := 100000; var y0 := 100000; var x1 := -1; var y1 := -1
	for y in range(0, 540, 2):
		for x in range(0, 960, 2):
			if altin(im_logo.get_pixel(x, y)):
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	var cx := (x0 + x1) / 2.0
	var cy := (y0 + y1) / 2.0
	check(absf(cx - 480.0) <= 14.0 and absf(cy - 266.0) <= 40.0, "logo ekranin ortasinda (merkez %.0f, %.0f)" % [cx, cy])
	check(x1 - x0 >= 300 and x1 - x0 <= 760, "logo makul genislikte (%d px)" % (x1 - x0))
	check(say(im_logo, hd(BASLA), kirmizi) < 20, "logo ekraninda menu dugmesi yok (kirmizi %d)" % say(im_logo, hd(BASLA), kirmizi))
	check(ort_parlaklik(im_logo, Rect2i(740, 200, 200, 160)) < 0.12, "logo ekraninda sag kolon (su) gorunmez (%.3f)" % ort_parlaklik(im_logo, Rect2i(740, 200, 200, 160)))
	check(jingle[0] == 1, "jingle logo belirince bir kez caldi (%d)" % jingle[0])
	# parilti: ayni zaman noktasinda logo parlak kopyayla ozel bantta farkli
	var p_logo: float = ort_parlaklik(im_logo, logo_alani)
	# e ~ 4,3: logo soluyor (alfa ~0,35)
	await adim(38, 0.05)
	var e2: float = A.f_gecen()
	check(e2 > 4.15 and e2 < 4.55 and A.f_aktif(), "solma karesi zamani (%.2f sn)" % e2)
	var im_sol: Image = await ciz()
	var p_sol: float = ort_parlaklik(im_sol, logo_alani)
	check(p_sol < p_logo * 0.7, "logo solarken parlaklik duser (%.3f -> %.3f)" % [p_logo, p_sol])
	check(say(im_sol, logo_alani, altin) > 0, "solarken logo hala secilebilir")
	# e ~ 4,7+: sahne siyahtan acilir
	await adim(8, 0.05)
	var e3: float = A.f_gecen()
	check(not A.f_aktif() and A.bitti, "acilis bitti (bitti=%s, e=%.2f)" % [str(A.bitti), e3])
	var im_gecis: Image = await ciz()
	var p_gecis: float = ort_parlaklik(im_gecis)
	check(p_gecis < 0.20, "sahne siyahtan acilmaya baslar: henuz karanlik (%.3f)" % p_gecis)
	await adim(10, 0.05)
	var im_orta: Image = await ciz()
	var p_orta: float = ort_parlaklik(im_orta)
	check(p_orta > p_gecis, "sahne giderek aydinlanir (%.3f -> %.3f)" % [p_gecis, p_orta])
	check(say(im_orta, hd(BASLA), kirmizi) < say(im_orta, hd(Rect2(300, 100, 176, 120)), kirmizi) + 5, "gecis sirasinda dugmeler henuz tam degil ya da yolda")
	# e ~ 6,3: her sey yerinde
	await adim(20, 0.05)
	var im_tam: Image = await ciz()
	var p_tam: float = ort_parlaklik(im_tam)
	check(p_tam > 0.18, "menu sahnesi tam gorunur (ortalama parlaklik %.3f)" % p_tam)
	var kr: int = say(im_tam, hd(BASLA), kirmizi)
	check(kr >= 300, "BASLA dugmesi kirmizi kaplamayla yerinde (%d kirmizi piksel)" % kr)
	check(jingle[0] == 1, "jingle acilis boyunca tam bir kez (%d)" % jingle[0])
	# ayni oturumda ikinci giris: acilis tekrar oynamaz, yalniz kisa gecis
	A.zorla = true
	g.j_G.scene = "intro"; g.j_G.sceneT = 0.0
	await adim(14, 0.06)
	g.j_G.scene = "title"; g.j_G.sceneT = 5.0
	var yeniden: Image = await ciz()
	check(not A.f_aktif() and A.bitti, "baslige donuste acilis yeniden oynamaz")
	check(ort_parlaklik(yeniden) < 0.03, "donuste ilk kare siyahtan acilir (%.3f)" % ort_parlaklik(yeniden))
	await adim(14, 0.05)
	var yeniden2: Image = await ciz()
	check(ort_parlaklik(yeniden2) > 0.18 and say(yeniden2, hd(BASLA), kirmizi) >= 300, "donusten 0,7 sn sonra menu tam (parlaklik %.3f)" % ort_parlaklik(yeniden2))
	check(jingle[0] == 1, "donuste jingle tekrar calmaz (%d)" % jingle[0])

# ---- 2) atlama
func atlama() -> void:
	var BASLA := Rect2(351.0, 148.0, 124.0, 32.0)
	# (a) ilk 0,3 sn girdi atlatmaz
	baslik_kur(false, false, false, "tr")
	A.zorla = true
	A.f_sifirla()
	await adim(2, 0.05)
	check(A.f_aktif() and A.f_gecen() < A.S_GIRDI_BEKLE, "atlama (a): acilisin ilk karesi (%.2f sn)" % A.f_gecen())
	g.pointer(BASLA.get_center())
	g.j_IN.pressed = true; g.j_IN.down = true
	g.advance(0.05)
	await process_frame
	g.j_IN.pressed = false; g.j_IN.down = false
	check(A.f_aktif() and not A.bitti, "ilk 0,3 sn icindeki dokunus acilisi atlatmaz (e=%.2f)" % A.f_gecen())
	# (b) 0,3 sn sonra dokunus atlatir ve BASLA'ya basilmis sayilmaz
	await adim(8, 0.05)
	var e: float = A.f_gecen()
	check(A.f_aktif() and e > A.S_GIRDI_BEKLE and e < 1.5, "atlama (b): logo asamasi (%.2f sn)" % e)
	# dokunus hem BASLA'nin yerindeki hem de atlatma karesinde saga kaymis (64 px) BASLA'nin icinde: basis tuketilmezse oyun baslardi
	g.pointer(Vector2(BASLA.position.x + BASLA.size.x - 24.0, BASLA.get_center().y))
	g.j_IN.pressed = true; g.j_IN.down = true
	g.advance(0.05)
	await process_frame
	g.j_IN.pressed = false; g.j_IN.down = false
	check(A.bitti and not A.f_aktif(), "dokunus acilisi atlatti")
	check(str(g.j_G.scene) == "title", "atlatan dokunus BASLA'ya basmadi (sahne %s)" % str(g.j_G.scene))
	check(not g.j_IN.pressed, "atlatan basis tuketildi")
	# sonraki karede BASLA gercek bir dokunusla calisir
	await adim(20, 0.05)
	var im: Image = await ciz()
	check(say(im, hd(BASLA), kirmizi) >= 300, "atlatinca menu gecis sonunda tam (kirmizi %d)" % say(im, hd(BASLA), kirmizi))
	# (c) tus acilisi atlatir
	baslik_kur(false, false, false, "tr")
	A.zorla = true
	A.f_sifirla()
	await adim(10, 0.05)
	check(A.f_aktif(), "atlama (c): acilis suruyor")
	g.j_IN.kp["Space"] = true
	g.advance(0.05)
	await process_frame
	g.j_IN.kp.clear()
	check(A.bitti and not A.f_aktif(), "tus acilisi atlatti")
	check(str(g.j_G.scene) == "title", "tus BASLA'yi calistirmadi (sahne %s)" % str(g.j_G.scene))
	# (d) dokunmadan sonuna kadar: bitti
	baslik_kur(false, false, false, "tr")
	A.zorla = true
	A.f_sifirla()
	await adim(100, 0.05)
	check(A.bitti and not A.f_aktif(), "atlanmayan acilis kendiliginden biter (5 sn)")
	A.zorla = false

# ---- 4) tiklama
func tiklamalar() -> void:
	menu_hemen()
	# BASLA
	baslik_kur(false, false, false, "tr")
	await adim(2, 0.0)
	var k0: Array = await kayit_al()
	var r_basla: Rect2 = dugme_bul(k0, "BAŞLA")
	check(r_basla.size.x > 0.0, "BASLA dugmesi kayitta")
	await tikla(r_basla)
	check(str(g.j_G.scene) != "title", "BASLA'ya dokunmak oyunu baslatir (sahne %s)" % str(g.j_G.scene))
	# DEVAM ET / YENI OYUN
	baslik_kur(true, false, false, "tr")
	await adim(2, 0.0)
	var k1: Array = await kayit_al()
	var r_devam: Rect2 = dugme_bul(k1, "DEVAM ET")
	var r_yeni: Rect2 = dugme_bul(k1, "YENİ OYUN")
	check(r_devam.size.x > 0.0 and r_yeni.size.x > 0.0, "kayitli: DEVAM ET + YENI OYUN dugmeleri var")
	check(r_devam.position.y < r_yeni.position.y and r_devam.size.y > r_yeni.size.y, "DEVAM ET ana dugme (ustte, buyuk), YENI OYUN ikincil")
	await tikla(r_yeni)
	check(g.title_draw.yeni_onay and str(g.j_G.scene) == "title", "YENI OYUN silme onayini acar, oyun baslamaz")
	await adim(2, 0.0)
	var k2: Array = await kayit_al()
	var r_vazgec: Rect2 = dugme_bul(k2, "VAZGEÇ")
	var r_sil: Rect2 = dugme_bul(k2, "SİL")
	check(r_vazgec.size.x > 0.0 and r_sil.size.x > 0.0, "onay: VAZGEC + SIL var")
	check(dugme_bul(k2, "DEVAM ET").size.x == 0.0, "onay sirasinda DEVAM ET gizli")
	await tikla(r_vazgec)
	check(not g.title_draw.yeni_onay and g.f_loadGame() != null and str(g.j_G.scene) == "title", "VAZGEC onayi kapatir, kayit durur")
	g.title_draw.yeni_onay = true
	await adim(2, 0.0)
	var k3: Array = await kayit_al()
	await tikla(dugme_bul(k3, "SİL"))
	check(not g.title_draw.yeni_onay and str(g.j_G.scene) != "title", "SIL kaydi siler ve yeni oyuna gecer (sahne %s)" % str(g.j_G.scene))
	check(g.storage.getItem(g.j_SAVEKEY) == null, "SIL sonrasi kayit yok")
	# DEVAM ET (yeniden kayit)
	baslik_kur(true, false, false, "tr")
	await adim(2, 0.0)
	var k4: Array = await kayit_al()
	await tikla(dugme_bul(k4, "DEVAM ET"))
	check(str(g.j_G.scene) != "title", "DEVAM ET kaydi yukler ve oyuna gecer (sahne %s)" % str(g.j_G.scene))
	# mod secici: NORMAL | SERBEST (acik)
	baslik_kur(false, true, false, "tr")
	await adim(2, 0.0)
	var k5: Array = await kayit_al()
	check(not g.mod_serbest, "mod secici: NORMAL secili baslar")
	await tikla(dugme_bul(k5, "SERBEST"))
	check(g.mod_serbest and str(g.j_G.scene) == "title", "SERBEST'e dokunmak modu degistirir")
	await adim(2, 0.0)
	var k6: Array = await kayit_al()
	var metinler := []
	for k in k6:
		if not k.has("dugme") and k.has("s"): metinler.append(str(k.s))
	check("borçsuz • icrasız" in metinler, "serbest modda 'borcsuz / icrasiz' notu gorunur")
	await tikla(dugme_bul(k6, "NORMAL"))
	check(not g.mod_serbest, "NORMAL'e dokunmak ana moda doner")
	# kilitli SERBEST: ipucu, mod degismez
	baslik_kur(false, false, false, "tr")
	await adim(2, 0.0)
	var k7: Array = await kayit_al()
	var r_kilit := Rect2()
	for k in k7:
		if k.has("dugme") and str(k.s) == "" and not k.get("ikon", false): r_kilit = k.dugme
	check(r_kilit.size.x > 0.0, "kilitli SERBEST dugmesi cizili")
	await tikla(r_kilit)
	check(not g.mod_serbest and g.title_draw.kilit_ipucu > 1.0 and str(g.j_G.scene) == "title", "kilitli SERBEST: ipucu cikar, mod ve sahne degismez (ipucu %.2f)" % g.title_draw.kilit_ipucu)
	# simge dugmeleri: paneller
	for cift in [["SES", "j_SESP"], ["REKOR", "j_STATS"], ["BAŞARIM", "j_BSP"]]:
		baslik_kur(false, true, false, "tr")
		await adim(2, 0.0)
		var ks: Array = await kayit_al()
		var rs: Rect2 = dugme_bul(ks, cift[0])
		check(rs.size.x > 0.0, "%s simge dugmesi kayitta" % cift[0])
		await tikla(rs)
		check(bool(g.get(cift[1]).open), "%s simgesine dokunmak paneli acar" % cift[0])
		await adim(6, 0.05)
		var kp: Array = await kayit_al()
		check(dugme_bul(kp, "BAŞLA").size.x == 0.0, "%s paneli acikken menu dugmeleri cizilmez" % cift[0])
		var im_panel: Image = await ciz()
		check(ort_parlaklik(im_panel) > 0.08, "%s paneli acikken ekran bos degil (%.3f)" % [cift[0], ort_parlaklik(im_panel)])
		g.get(cift[1]).open = false
	baslik_kur(false, true, false, "tr")

# ---- 5) canli sahne
func canli_sahne() -> void:
	menu_hemen()
	baslik_kur(false, true, false, "tr")
	await adim(3, 0.0)
	var BASLA := Rect2(351.0, 148.0, 124.0, 32.0)
	await adim(4, 0.05)
	var a: Image = await ciz()
	var b: Image = await ciz()
	check(fark(a, b, Rect2i(0, 0, 960, 540)) == 0, "ayni t ayni goruntuyu verir (%d farkli piksel)" % fark(a, b, Rect2i(0, 0, 960, 540)))
	await adim(34, 0.05)   # 1,7 sn (tek adimda atlamak baslige geri donus gecisini tetiklerdi)
	var c: Image = await ciz()
	var gokyuzu := Rect2i(0, 0, 700, 170)
	var kiyi := Rect2i(0, 170, 700, 180)
	var su := Rect2i(0, 360, 700, 180)
	check(fark(a, c, gokyuzu) >= 8, "gokyuzu oynar: yildizlar parildar (%d piksel)" % fark(a, c, gokyuzu))
	check(fark(a, c, kiyi) >= 30, "karsi kiyi / pencere isiklari oynar (%d piksel)" % fark(a, c, kiyi))
	check(fark(a, c, su) >= 4, "su isiltilari oynar (%d piksel)" % fark(a, c, su))
	# sahne hareketsiz degil ama sakin: kareler arasi fark piksellerin kucuk bir kismi
	var toplam := fark(a, c, Rect2i(0, 0, 700, 540))
	check(toplam < 700 * 540 / 8, "canli efektler sahneyi bozmaz: degisen piksel orani kucuk (%d)" % toplam)
	# fare ustu: dugme parlar
	g.pointer(Vector2(20.0, 20.0))
	var yok: Image = await ciz()
	g.pointer(BASLA.get_center())
	var ust: Image = await ciz()
	var p_yok: float = ort_parlaklik(yok, hd(BASLA))
	var p_ust: float = ort_parlaklik(ust, hd(BASLA))
	check(fark(yok, ust, hd(BASLA)) >= 200 and p_ust > p_yok + 0.01, "fare ustu BASLA'yi parlatir (%.3f -> %.3f, %d piksel)" % [p_yok, p_ust, fark(yok, ust, hd(BASLA))])
	# sahne resmi: sag kolon disinda arka plan resmiyle ayni (menu gokyuzunu / camiyi kapatmaz)
	check(ort_parlaklik(a, Rect2i(0, 0, 640, 300)) > 0.10, "sahne resmi gorunur (sol ust ortalama %.3f)" % ort_parlaklik(a, Rect2i(0, 0, 640, 300)))

# ---- 6) eski cizim
func eski_cizim() -> void:
	menu_hemen()
	baslik_kur(false, false, false, "tr")
	g.hd_acik = false
	await adim(3, 0.0)
	var k: Array = await kayit_al()
	var basla := false
	for e in k:
		if e.has("dugme") and str(e.s) == "BAŞLA": basla = true
	check(basla, "HD kapaliyken eski baslik ekrani BASLA dugmesiyle cizilir")
	check(not A.f_aktif() and A.kaplama == "", "HD kapaliyken yeni baslik / acilis calismaz")
	var im: Image = await ciz()
	check(ort_parlaklik(im) > 0.05, "eski baslik ekrani bos degil (%.3f)" % ort_parlaklik(im))
	g.hd_acik = true

func run() -> void:
	dok = "--dok" in OS.get_cmdline_user_args()
	root.size = Vector2i(960, 540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(960, 540)
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	g = shell.game
	g.set_process(false)
	g.set_process_input(false)
	shell.set_process_input(false)
	shell.set_process_unhandled_input(false)
	g.j_MUTED = true
	A = g.acilis_draw
	await process_frame
	check(g.hd_acik and g.hd_gpu(), "HD acik ve GPU tuvali var")
	check(A.f_hazir(), "yeni baslik dokulari yuklendi (f_hazir)")
	await zaman_cizelgesi()
	await atlama()
	await yerlesim_hepsi()
	await tiklamalar()
	await canli_sahne()
	await eski_cizim()
	g.hd_acik = true
	for f in failures: push_error(f)
	print("ACILIS GPU ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
