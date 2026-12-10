# EKRAN SENARYOLARI (birlesik surum, 11. tur): belirli oyun durumlarini kurar ve
# ekran goruntusu kaydeder; "bu ekran su dilde / su telefon boyunda nasil gorunuyor?"
# sorusu icin. Test degildir (gercek grafik penceresi ister), oyunu degistirmez.
#
#   godot --path . --resolution 960x540 --script tools/ekran_senaryo.gd -- --test --gpu-test \
#         --senaryo kalabalik --dil de --cikti artifacts/galeri
#
# Secenekler:
#   --senaryo AD     asagidaki adlardan biri (varsayilan: bos = sahne kurmadan baslik)
#   --dil KOD        tr en de fr es pt
#   --boyut GxY      pencere boyutu, orn. 1200x540 (20:9 telefon), 720x540 (4:3 tablet)
#   --touch-preview  dokunmatik kip (telefon gibi)
#   --serbest 1      senaryoyu SERBEST modda kurar (22. tur: borc / icra yok; baslik senaryosu kendi --serbest'ini kullanir)
#   --eski 1         eski (HD kapali) cizim
#   --cikti KLASOR   PNG'lerin yazilacagi klasor (varsayilan res://artifacts)
# Senaryolar: kalabalik mufettis5 mufettis2 lider ferman hesap gunsonu dukkan subeler
#   kisisel rekor borc ses_dukkan basarim ses rekor_baslik mola giris ogretici telefon
#   gece_caldi son_saniye yardim ayarlar defter yeni_sayfa dukkan_defter tarif_balon
#   ogretici_depo (ogretici 4. adim: DEPO paneli acik, serit ustte)
#   dukkan_ders (27. tur: dukkan dersinin 3 adimi)
#   prolog_sahne (27. tur: prologun tek sahnesi: --no 1-5, --t sn, --dil)
#   ilk_oyun (27. tur: ilk oyun akisi: baslik, prolog 5 sahne, gun girisi, 1. gun sonu, dukkan + ders; --dokunma 1 dokunmatik metinler)
#   ogretici_hepsi (27. tur: ogreticinin 14 adiminin hepsi + acik depo; karartma ekranin tamamini kaplamali; --dokunma 1)
#   patates_ucus fritoze_koy (akicilik: ucan patates / fritoze koyma kareleri; --adim N kare araligi, --say N goruntu)
#   patates_tahta (tezgahtaki patates tahtasi, oyun donuk: --durum bos|patates|kesim|dolu, --seviye N = tum gelistirmeler N. kademe, yoksa hepsi tam)
#   kesme_efekt (patates kesme animasyonu kare serisi: fare tahtada basili; --seviye N (varsayilan 2), --adim N oyun karesi / goruntu (2), --say N goruntu (110), --bekle N ilk kare)
#   panel_gecis (panel / mola acilis gecisi kare serisi: --panel mola|ses|rekor|basarim|sube|kisisel|borc (mola), --say N goruntu (14), --adim N oyun karesi / goruntu (1);
#                kanca kapali eski sert kesme icin HD_KAPALI=panel_gecis)
#   ret (reddedilen islem: lavassiz et eklemeye calisir, imlecin ustunde kirmizi X + sallanan uyari yazisi; --say N goruntu (20), --adim N (1); HD_KAPALI=ret_fx eski hal)
#   icra_tamam / icra_ihtar / icra_muhur (sabah kapida icra memuru karti; --bekle N kare), icra_uyari (dukkan cubugu: --gun N, --kasa $), icra_hud (oyun ici etiket: --gun N, --kasa $),
#   icra_gunsonu (gun sonu karti: taksit birikti satiri)
#   yeni_alim (gun basinda "YENI" alim plakasi + parlayan istasyonlar)
#   doner_kes (dönerin kesme animasyonu kare serisi: fare donerde yukari-asagi; --say N, --adim N, --seviye N bicak, --x px)
#   doner_supurme (bicak gorunmeyen kesim: bicak tum doner boyunca suzulur; --say N, --adim N, --seviye N)
#   sarimsak_kilit (Sos Standi var, sarimsakli sos kilitli: orta sise asma kilit; --bulundu 1: Annenin tarifi bulunmus, kilit yok)
#   dev_konsol (gelistirici konsolu acik: tum dugmeler; --gun N)
#   isabet (isabet haritasi: her istasyonun gercek tiklama dikdortgeni ekranda cizgiyle; --depo 1 acik depo, --gun N, --seviye N; "cizilen alan = tiklanan alan" taramasi)
#   elestirmen / elestirmen_yorum (elestirmen balonu; HUD yorum plakasi: --yorum 0.25|-0.25, --n seri)
#   tanisma (ozel karakter ilk gelis repligi: --kalip kuzeyli|kimyager|cirak|kralice|bilge, --bekle kare)
#   giris (gun giris karti: --hava rain|kar|sicak, --mac 0|1, --itibar 0-5 dukkan itibari satiri; gun >= 3 iken gorunur)
#   gun_notu (gun sonu karti damgasi: --kacan N, --musteri N, --seri N, --ceza $, --kare N, --acele_var N, --acele_ok N)
#   acele / acele_gelis (acele musteri balonu: --sabir 0.8; gelis kareleri: --mesafe px, --say N, --adim N)
#   seri / seri_kirik (oyun ici seri gostergesi, --n zincir (7), --k bozulmadan gecen sn (0.2)); seri_kutla (kilometre tasi kare serisi, --n onceki zincir (4), --say N, --adim N)
#   hikaye (gun sonu hikaye karti: --yazi KIMLIK), epilog_demirkent (kapanis hikayesinin Demirkent sahnesi: --varyant uyum|sifa|direnis, --eksik 1)
#   borc_bitti (borc bitti karti + "SERBEST MOD ACILDI" duyurusu, 23. tur: --yeni 0 duyuruyu kapatir, --t sn kartin yasi (3.0))
#   baslik (23. tur: --acik 1 serbest kilidini acar; varsayilan KILITLI; --ipucu 1 kilitli SERBEST'e dokunur; 29. tur: --onay 1 YENI OYUN silme onayi, --kayit 1 ile)
#   acilis (29. tur: AION acilisi + baslik sahnesi girisi kare serisi: --ani 0.8,1.8,... acilisin basindan saniyeler, --kayit 0|1)
#   sehir_giris / sehir_gunsonu (oynanan sehrin kurali giris kartinda / ziyaret primi yildizi gun sonunda; --sehir N, --gun N); subeler (kural rozetleri)
#   firari (28. tur: firari musteri + duvardaki sopa: --faz duvar|kosu|el|vurus|para, --gun N, --kisi N, --x px, --say N, --adim N)
#   (defter: --sayfa 1-8, --gun N bulunan sayfalarin gunu; yeni_sayfa: --gun N, --sayfa 1-8, --kare N)
# Linux'ta ekransiz sunucuda: xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 ...
extends SceneTree

var shell: Control
var g: Node
var G: Dictionary
var klasor := ""
var ad := ""

func arg(a: String, v: String = "") -> String:
	var u := OS.get_cmdline_user_args()
	var i := u.find(a)
	return u[i + 1] if i >= 0 and i + 1 < u.size() else v

func _initialize() -> void:
	create_timer(150.0).timeout.connect(func() -> void: print("BEKCI"); quit(2))
	call_deferred("calis")

func adim(n: int = 3) -> void:
	for i in n:
		g.advance(1.0 / 60.0)
		await process_frame

func kaydet(ek: String = "") -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(klasor + "/" + ad + ek + ".png")
	print("KAYIT ", ad + ek)

func kur(gun: float, tam: bool, sehir: int = -1, seviye: int = -1) -> void:
	g.session_system.f_resetProgress()
	G = g.j_G
	G.prologueSeen = true
	if tam:
		for u in g.j_UPG: G.up[u.id] = float(u.lv.size())
	elif seviye >= 0:
		for u in g.j_UPG: G.up[u.id] = float(mini(seviye, u.lv.size()))
	G.day = gun
	if sehir >= 0:
		G.branch = float(sehir + 1)
		g.branch_draw.f_sehreGit(float(sehir))
	g.f_startDay()
	G = g.j_G
	G.tut = 99; G.shutT = 0; G.spawnT = 1000; G.hintT = 0
	G.inspect = null; G.kedi = null; G.rakip = null; G.kesinti = null
	G.weather = "sun"
	G.meat = 12; G.friesTray = 12
	for k in G.stock.keys():
		G.stock[k] = 12; G.stockAnim[k] = 12
	g.j_FT.clear()

func doldur(n: int = -1) -> void:
	var adet: int = int(G.cfg.slots) if n < 0 else n
	for i in adet:
		g.customer_system.f_spawnCustomer()
		var c: Dictionary = G.customers.back()
		c.state = "wait"; c.x = c.tx; c.bubble = 1.0; c.patMax = 9999.0

func calis() -> void:
	var boyut := arg("--boyut", "960x540").split("x")
	root.size = Vector2i(int(boyut[0]), int(boyut[1]))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(960, 540)
	shell = load("res://scenes/main.tscn").instantiate()
	root.add_child(shell)
	g = shell.game
	g.j_MUTED = true
	g.localization.f_setLang(arg("--dil", "tr"))
	if arg("--eski") == "1": g.hd_acik = false   # eski (HD kapali) cizimi goster
	klasor = arg("--cikti", "res://artifacts")
	ad = arg("--senaryo", "bos")
	# 23. tur: serbest mod KILITLI basladigi icin --serbest 1 (ve --acik 1) once kilidi acar; --acik 1 yalniz kilidi acar (baslikta acik secici gorunur)
	if arg("--serbest", "0") == "1" or arg("--acik", "0") == "1": g.session_system.f_serbestAc()
	if arg("--serbest", "0") == "1" and ad != "baslik": g.session_system.f_modSec(true)   # 22. tur: her senaryo SERBEST modda gosterilebilir
	G = g.j_G
	match ad:
		"mufettis5", "mufettis2":
			kur(12.0, ad == "mufettis5", -1, int(arg("--seviye", "-1")))
			doldur()
			G.trash = 0.9 if ad == "mufettis2" else 0.1
			G.inspect = {"state": "wait", "t": 0.0, "x": g.j_W + 26.0, "y": 152.0, "tx": g.event_system.mufettis_x(), "dirty": false, "fine": 0.0, "line": ""}
			await adim(230)
			await kaydet("_a")
			await adim(210)
			await kaydet("_b")
		"lider":
			kur(60.0, true, 8)
			doldur()
			if G.get("lider") == null:
				G.lider = {"state": "bekle", "t": 0.0, "x": g.j_W + 40.0, "y": 152.0, "tx": 250.0, "sabir": 1.0, "istek": null, "sonuc": null}
			G.lider.t = 0.0
			await adim(60)
			await kaydet("_a")
			await adim(300)
			await kaydet("_b")
		"ferman":
			kur(60.0, true, 8)
			doldur(3)
			await adim(40)
			await kaydet("_a")
			await adim(400)
			await kaydet("_b")
		"hesap":
			kur(60.0, true, 8)
			G.stat.wraps = 14.0; G.stat.earned = 5200.0; G.stat.tips = 310.0
			g.session_system.f_endDay()
			await adim(60)
			await kaydet("_a")
			await adim(400)
			await kaydet("_b")
		"icra_tamam", "icra_ihtar", "icra_muhur":
			# sabah kapida icra memuru (events/icra_system.gd): hesap tamam / ihtar / kepenk muhru karti
			kur(12.0, false, -1, 3)
			G.money = 4200.0 if ad == "icra_tamam" else 120.0
			G.icra.birikim = 1850.0
			G.icra.ihtar = 1.0 if ad == "icra_muhur" else 0.0
			G.scene = "shop"; G.sceneT = 3.0
			await adim(20)
			g.icra_system.f_sabahZiyareti()
			await adim(int(arg("--bekle", "70")))
			await kaydet()
		"icra_uyari", "icra_hud":
			# icra yaklasirken: dukkan cubugu uyarisi (kasada kalmasi gereken taksit) / oyun ici etiket
			kur(float(arg("--gun", "12")), false, -1, 3)
			G.money = float(arg("--kasa", "400")); G.icra.birikim = 1850.0
			if ad == "icra_hud":
				doldur(2)
			else:
				G.scene = "shop"; G.sceneT = 3.0
			await adim(70)
			await kaydet()
		"sube_gunsonu":
			# sube geliri net + zincir gideri + performans satirlari (12. tur)
			kur(float(arg("--gun", "60")), true)
			G.branch = float(arg("--sube", "6"))
			G.stat.wraps = 60.0; G.stat.isk = 14.0; G.stat.drinks = 30.0; G.stat.lost = float(arg("--kacan", "12")); G.stat.earned = 9800.0; G.stat.tips = 412.0
			G.money = 9800.0
			g.session_system.f_endDay()
			G.tarif.yeni = []
			await adim(500)
			await kaydet()
		"sehir_giris", "sehir_gunsonu":
			# oynanan sehrin kurali (gun giris karti) / ziyaret primi yildizi (gun sonu) - 12. tur; --sehir N (0 Istanbul ... 7 New York)
			kur(float(arg("--gun", "60")), true, int(arg("--sehir", "0")))
			if ad == "sehir_giris":
				G.scene = "intro"; G.sceneT = 3.0
				await adim(70)
			else:
				G.stat.wraps = 60.0; G.stat.isk = 14.0; G.stat.drinks = 30.0; G.stat.lost = 12.0; G.stat.earned = 9800.0; G.stat.tips = 412.0
				G.money = 9800.0
				g.session_system.f_endDay()
				G.tarif.yeni = []
				await adim(500)
			await kaydet()
		"hikaye":
			# gun sonu hikaye karti (data/hikaye.gd); --yazi KIMLIK (icra_zarf, rakip_tanisma, ilk_sube, icra_memur, rakip_kapandi, yari_yol, demirkent_mektup, demirkent_ilk)
			kur(30.0, false, -1, 2)
			G.stat.wraps = 21.0; G.stat.earned = 1840.0; G.money = 1840.0
			g.session_system.f_endDay()
			G.tarif.yeni = []
			G.hikaye = {"gorulen": [], "sira": [arg("--yazi", "icra_zarf")]}
			await adim(int(arg("--bekle", "300")))
			await kaydet()
		"epilog_demirkent":
			# kapanis hikayesinin Demirkent sahnesi; --varyant uyum | sifa | direnis, --kare N (bekleme)
			kur(90.0, true)
			G.stats.fgunEn = 12.0
			G.stats.fed = 7.0 if arg("--varyant", "uyum") == "sifa" else 0.0
			G.stats.muhur = 2.0 if arg("--varyant", "uyum") == "direnis" else 0.0
			G.hane = g.progression_system.f_haneKur()
			if arg("--eksik", "0") == "1": G.hane[1].gitti = true
			g.story_draw.f_epiStart()
			g.j_PRO.i = 3.0
			await adim(int(arg("--kare", "320")))
			await kaydet()
		"borc_bitti":
			# borc bitti karti (kutlama) + serbest mod KILIDI duyurusu (23. tur): son taksit gun sonunda borcu bitirir, kilit acilir;
			# --yeni 0 duyuruyu kapatir (ikinci kez bitirme), --t sn kartin yasi (3.0)
			g.storage.path = "res://artifacts/senaryo-borc-bitti-save.json"; g.storage.values = {}
			kur(40.0, false, -1, 2)
			G.debt = 50.0; G.money = 5000.0; G.stat.earned = 5000.0
			g.session_system.f_endDay()
			if arg("--yeni", "1") == "0": g.serbest_yeni = false
			G.tarif.yeni = []
			G.celeb = {"t": float(arg("--t", "3.0"))}
			await adim(int(arg("--bekle", "6")))
			await kaydet()
		"icra_gunsonu":
			kur(8.0, false, -1, 2)
			G.stat.wraps = 21.0; G.stat.isk = 4.0; G.stat.drinks = 9.0; G.stat.boxes = 6.0; G.stat.sweets = 3.0
			G.stat.lost = 2.0; G.stat.earned = 1840.0; G.stat.tips = 212.0
			G.money = 1840.0; G.icra.birikim = 1130.0
			g.session_system.f_endDay()
			G.tarif.yeni = []   # yeni sayfa karti gun sonu satirlarini kapatmasin
			await adim(500)
			await kaydet()
		"gunsonu":
			kur(18.0, false, -1, 2)
			G.stat.wraps = 21.0; G.stat.isk = 4.0; G.stat.drinks = 9.0; G.stat.boxes = 6.0; G.stat.sweets = 3.0
			G.stat.lost = 2.0; G.stat.earned = 1840.0; G.stat.tips = 212.0
			G.money = 1840.0
			g.session_system.f_endDay()
			await adim(40)
			await kaydet("_a")
			await adim(500)
			await kaydet("_b")
		"dukkan":
			kur(18.0, false, -1, 2)
			G.money = 3200.0
			G.scene = "shop"; G.sceneT = 0.0
			await adim(60)
			g.pointer(Vector2(float(arg("--x", "60")), float(arg("--y", "110"))))
			await adim(60)
			await kaydet()
		"yukseltme_karti":
			# dukkanda bir yukseltmenin karti (satin almadan): --id yukseltme (tongs), --seviye mevcut seviye (0), --dil
			kur(10.0, false, -1, 0)
			G.money = 900000.0
			G.up[arg("--id", "tongs")] = float(int(arg("--seviye", "0")))
			G.scene = "shop"; G.sceneT = 0.0
			g.j_SHOP.sec = arg("--id", "tongs")
			await adim(40)
			await kaydet()
		"yukseltme_kartlari":
			# 27. tur: HER yukseltmenin karti kendi rozetinin yaninda (hangi rozet ortuldu mu?): --idler a,b,c (varsayilan hepsi), --seviye mevcut seviye (0),
			# --dil; her yukseltme icin yukseltme_kartlari_<id>.png
			kur(10.0, false, -1, 0)
			G.money = 900000.0
			G.scene = "shop"; G.sceneT = 0.0
			var idler: Array = []
			if arg("--idler", "") != "": idler = arg("--idler").split(",")
			else:
				for u in g.j_UPG: idler.append(str(u.id))
			var sv := float(int(arg("--seviye", "0")))
			for id in idler:
				for u in g.j_UPG: G.up[u.id] = minf(sv, float(u.lv.size()))
				g.j_SHOP.sec = id
				await adim(30)
				await kaydet("_" + str(id))
		"yukseltme_alimi":
			# yukseltme alinca rozetin uzerinde altin toplama patlamasi (pixelfx, 25. tur): kart acilir, AL dugmesine gercek fare tiklamasi;
			# --id yukseltme (fryer), --bekle N kare (patlamanin yasi, 20)
			kur(18.0, false, -1, 2)
			G.money = 900000.0
			G.scene = "shop"; G.sceneT = 0.0
			g.j_SHOP.sec = arg("--id", "fryer")
			await adim(40)
			var kb: Rect2 = g.j_SHOP.kartKutu
			var hedef := Vector2(kb.end.x - 74.0 + 33.0, kb.end.y - 19.0 + 7.0)
			g.pointer(hedef)
			await adim(2)
			var bas := InputEventMouseButton.new(); bas.position = hedef; bas.pressed = true; bas.button_index = MOUSE_BUTTON_LEFT
			g._input(bas); await adim(2)
			var birak := InputEventMouseButton.new(); birak.position = hedef; birak.pressed = false; birak.button_index = MOUSE_BUTTON_LEFT
			g._input(birak)
			await adim(int(arg("--bekle", "20")))
			print("PIXELFX baslatilan=", g.pixelfx.f_baslatilan(), " aktif=", g.pixelfx.f_sayi())
			await kaydet()
		"doldurma":
			# kademeli doldurma (26. tur): yarim dolu durum (et 2, turşu 3, yogurt 1, patates 0), iki musteri bekliyor; --masa N (maşa seviyesi)
			kur(8.0, false, -1, 0)
			G.up["tongs"] = float(int(arg("--masa", "0")))
			doldur(2)
			g.order_system.f_newWrap(0)
			G.act = 0.0
			for i in 2: g.assembly_system.f_addMeat()
			for i in 3: g.assembly_system.f_addIng("pickle")
			g.assembly_system.f_addIng("yogurt")
			await adim(int(arg("--bekle", "25")))
			await kaydet()
		"depo_el":
			# Yardimci El (26. tur): depo acilir, el eksik malzemeleri sirayla doldurur; --bekle N kare (depo acildiktan sonra, 40),
			# --seviye (yardimci el seviyesi, 1), --bos 1: stoklar bos baslar
			kur(12.0, false, -1, 1)
			G.up["hand"] = float(int(arg("--seviye", "1")))
			for k in G.stock.keys():
				G.stock[k] = 0.0; G.stockAnim[k] = 0.0
			G.stock.pickle = 6.0; G.stockAnim.pickle = 6.0
			await adim(30)
			g.stock_system.f_crateClick(0.0, 0.0)
			await adim(int(arg("--bekle", "40")))
			print("DEPO EL durum=", G.crate.get("elDurum"), " k=", G.crate.get("elK"), " turşu=", G.stock.pickle, " yogurt=", G.stock.yogurt)
			await kaydet()
		"depo_simgeler":
			# DEPO simgeleri + turşu sprite'i (27. tur): her sey acik (6 malzeme), depo acik, stoklar farkli doluluk; siparis balonlari + hazirlama seridi gorunur
			# --gun N (25), --bekle N kare (60)
			kur(float(arg("--gun", "25")), true)
			doldur()
			var yok_sayac := 0
			for c in G.customers:   # ilk iki musteri "turşusuz" / "yogurtsuz" ister: "istemiyor" cipleri gorunsun
				for it in c.items:
					if it is Dictionary and str(it.get("kind", "")) == "wrap":
						it["yok"] = ["pickle"] if yok_sayac == 0 else ["yogurt"]; yok_sayac += 1; break
				if yok_sayac >= 2: break
			g.f_newWrap(0)
			G.boards[0].meat = 3.0; G.boards[0].pickleN = 2.0
			var oranlar := [1.0, 0.7, 0.45, 0.2, 0.9, 0.05]
			var sira := 0
			for k in ["pickle", "yogurt", "ayran", "sweet", "tomato", "pepper"]:
				G.stock[k] = floorf(float(g.stock_system.f_crateMax(k)) * float(oranlar[sira])); G.stockAnim[k] = G.stock[k]
				sira += 1
			G.crate.open = true; G.crate.a = 1.0
			await adim(int(arg("--bekle", "60")))
			await kaydet()
		"subeler", "kisisel", "rekor", "borc", "ses_dukkan":
			kur(30.0, true)
			G.money = 61000.0; G.branch = 3.0
			G.stats.wraps = 812.0; G.stats.earned = 96400.0; G.stats.days = 29.0; G.stats.lost = 12.0
			G.scene = "shop"; G.sceneT = 0.0
			await adim(30)
			match ad:
				"subeler": g.j_BRP.open = true
				"kisisel": g.j_CUSTOM.open = true
				"rekor": g.j_STATS.open = true
				"borc": g.j_PAYP.open = true
				"ses_dukkan": g.j_SESP.open = true
			await adim(60)
			await kaydet()
		"basarim", "ses", "rekor_baslik":
			G.scene = "title"
			await adim(30)
			if arg("--acik") == "1":
				# butun basarimlar acik (rozetlerin renkli hali)
				if not (g.j_G.get("bs") is Dictionary): g.j_G.bs = {}
				for b in g.j_BASARIM: g.j_G.bs[b.id] = 1.0
			match ad:
				"basarim": g.j_BSP.open = true
				"ses": g.j_SESP.open = true
				"rekor_baslik": g.j_STATS.open = true
			await adim(60)
			await kaydet()
		"mola":
			# mola menusu (--onay 1: Mola > ANA MENU onay ekrani, 24. tur: "cikarsan bu gun sayilmaz")
			kur(12.0, true)
			doldur()
			await adim(30)
			G.scene = "pause"
			await adim(30)
			if arg("--onay", "0") == "1":
				g.ana_menu_onay = true
				await adim(30)
			await kaydet()
		"giris":
			kur(7.0, false, -1, 1)
			g.session_system.f_goIntro()
			G = g.j_G
			if arg("--hava") != "": G.weather = arg("--hava")
			G.macGun = arg("--mac", "1") == "1"
			if arg("--itibar") != "": G.stats.itibar = float(arg("--itibar"))   # 17. tur: dukkan itibari satiri (yildizlar + etki)
			await adim(50)
			await kaydet()
		"ogretici":
			g.session_system.f_resetProgress()
			G = g.j_G
			G.prologueSeen = true
			g.f_startDay()
			G = g.j_G
			G.shutT = 0
			for i in 6:
				await adim(45)
				await kaydet("_%d" % i)
				if i < 5: G.tut = float(i + 1)
		"ogretici_hepsi":   # 27. tur ("ogretici icin ekrani karartinca ust taraf acik"): ogreticinin 14 adiminin HEPSI (+ acik depo), her biri ayri goruntu; --dokunma 1: dokunmatik metinleri
			g.session_system.f_resetProgress()
			G = g.j_G
			G.prologueSeen = true
			g.f_startDay()
			G = g.j_G
			G.shutT = 0
			if arg("--dokunma", "0") == "1": g.j_TOUCH = true
			for i in 15:
				var adim_no: int = i if i < 4 else i - 1       # 3. goruntu depo kapali, 4. goruntu depo ACIK (3. adim iki kez)
				G.tut = float(adim_no)
				G.crate.open = (i == 4)
				g.j_TUTFX.ilk = true; g.j_TUTFX.karart = 0.0
				if adim_no == 12 and G.customers.is_empty(): doldur(1)
				if adim_no == 13: G.coins = [{"x": 300.0, "y": 150.0, "vy": 0.0, "vx": 0.0, "v": 5.0, "t": 0.0, "landed": 1.0, "life": 0.0, "ph": 0.0}]
				if arg("--basarim", "0") == "1" and adim_no == 13: g.j_BSQ.kuyruk = [{"b": g.j_BASARIM[0], "t": 0.0}]   # ilk durum aninda "Ilk Durum" basarim bildirimi: serit ile cakismamali
				await adim(40)
				await kaydet("_%02d" % i)
		"prolog_sahne":   # 27. tur: prologun TEK sahnesi (--no 1-5, --t sn); ilk oyunun ilk ekranlari her dilde dogru gorunmeli (--dil)
			g.session_system.f_resetProgress()
			G = g.j_G
			g.story_draw.f_proStart()
			var no: int = clampi(int(arg("--no", "4")), 1, g.j_PRO_SCENES.size()) - 1
			g.j_PRO.i = float(no); g.j_PRO.t = float(arg("--t", "6.0")); g.j_PRO.ch = 1000.0
			await adim(20)
			await kaydet("_%d" % (no + 1))
		"ilk_oyun":   # 27. tur ("her detayina kadar test et"): ILK OYUN akisi gercek islevlerle: baslik, prolog (5 sahne), gun girisi, 1. gun sonu, dukkan + ders; --dokunma 1: dokunmatik metinler
			g.session_system.f_resetProgress()
			G = g.j_G
			if arg("--dokunma", "0") == "1": g.j_TOUCH = true
			G.scene = "title"; G.sceneT = 6.0
			await adim(40)
			await kaydet("_00")
			g.story_draw.f_proStart()
			for k in g.j_PRO_SCENES.size():
				g.j_PRO.i = float(k); g.j_PRO.t = float(g.j_PRO_SCENES[k].dur) - 1.5; g.j_PRO.ch = 1000.0
				await adim(20)
				await kaydet("_%02d" % (k + 1))
			g.story_draw.f_proFinish()
			G = g.j_G
			await adim(70)
			await kaydet("_06")
			g.f_startDay()
			G = g.j_G
			G.tut = 99; G.shutT = 0; G.spawnT = 100000
			G.stat.wraps = 4.0; G.stat.earned = 88.0; G.stat.musteri = 4.0; G.money = 88.0
			g.session_system.f_endDay()
			G = g.j_G
			G.sceneT = 6.0
			await adim(40)
			await kaydet("_07")
			G.scene = "shop"; G.sceneT = 6.0
			G.dersGorulmus = false; G.ders = null
			await adim(40)
			await kaydet("_08")
		"dukkan_ders":   # 27. tur: DUKKAN dersi (3 adim: dukkan / etiketler (tongs) / ilk gelistirme (store)); karartma ekranin tamamini kaplamali, rozetler yeni konumlarinda
			kur(2.0, false, -1, 0)
			G.money = 400.0
			G.scene = "shop"; G.sceneT = 0.0
			G.dersGorulmus = false
			for i in 3:
				G.ders = {"adim": float(i), "t": 0.0}
				await adim(30)
				await kaydet("_%d" % i)
		"ogretici_depo":   # 21. tur (A-07): ogretici 4. adim, DEPO paneli acik: serit panelin Yogurt satirini ortmemeli
			g.session_system.f_resetProgress()
			G = g.j_G
			G.prologueSeen = true
			g.f_startDay()
			G = g.j_G
			G.shutT = 0
			G.tut = 3.0
			G.crate.open = true
			await adim(60)
			await kaydet("_a")
		"telefon":
			kur(20.0, true)
			doldur()
			G.phone.state = "ring"; G.phone.ringT = 0.5
			await adim(30)
			await kaydet("_a")
			g.phone_system.f_phoneClick()
			await adim(40)
			await kaydet("_b")
		"gece_caldi":
			kur(20.0, false, -1, 1)
			G.money = 900.0
			G.night = {"t": 0.0, "phase": 0.0, "stole": true, "amount": 120.0, "sec": 0.0, "line": "Kasadan aldığını götürdü…", "paid": false}
			G.scene = "night"; G.sceneT = 0.0
			await adim(int(arg("--kare", "330")))
			await kaydet()
		"yardim", "ayarlar":
			kur(12.0, true)
			doldur()
			await adim(30)
			if ad == "yardim": shell.show_help()
			else: shell.show_settings()
			await adim(20)
			await kaydet()
		"son_saniye":
			kur(15.0, true)
			doldur()
			G.timeLeft = float(arg("--sure", "7.5"))
			await adim(20)
			await kaydet("_a")
			await adim(60)
			await kaydet("_b")
		"defter", "dukkan_defter":
			# Baba'nin Defteri: bulunmus sayfalar, farkli ustalik seviyeleri; --sayfa N secili sekme
			kur(float(arg("--gun", "80")), ad == "defter", -1, 2)
			G.money = 61000.0 if ad == "defter" else 3200.0
			G.scene = "shop"; G.sceneT = 5.0
			var dd: Dictionary = g.tarif_system.f_durum()
			for t in g.j_TARIF:
				if int(t.gun) <= int(G.day): dd.bulunan.append(str(t.id))
			dd.servis = {"acili": 27, "sarimsakli": 6, "tursusuz": 45}
			dd.gorulen = ["acili"] if ad == "defter" else []
			if ad == "defter":
				g.j_TARIFP.open = true
				g.j_TARIFP.sec = int(arg("--sayfa", "1")) - 1
			await adim(40)
			await kaydet()
		"yeni_sayfa":
			# gun sonunda bulunan sayfa karti; --gun N, --sayfa N (gosterilecek sayfa)
			kur(float(arg("--gun", "30")), false, -1, 2)
			G.stat.wraps = 21.0; G.stat.earned = 1840.0; G.stat.tips = 212.0; G.money = 1840.0
			g.session_system.f_endDay()
			g.hikaye_system.f_durum().sira = []   # hikaye kartlari (icra zarfi vb.) tarif kartinin onune gecmesin
			var yd: Dictionary = g.tarif_system.f_durum()
			if arg("--sayfa") != "":
				var yid: String = str(g.j_TARIF[int(arg("--sayfa")) - 1].id)
				yd.bulunan = [yid]; yd.yeni = [yid]
			await adim(int(arg("--kare", "60")))
			await kaydet()
		"tarif_balon":
			# siparis balonlarinda altin yildiz + hazirlik seridinde yildiz (secili tarif siparisi)
			kur(60.0, true)
			var tb: Dictionary = g.tarif_system.f_durum()
			for t in g.j_TARIF: tb.bulunan.append(str(t.id))
			doldur(4)
			var idler := ["acili", "tursusuz", "menu", "gece"]
			for i in G.customers.size():
				var c: Dictionary = G.customers[i]
				var kalemler: Array = [g.tarif_system.f_siparisKalemi(idler[i])]
				kalemler.append_array(g.tarif_system.f_ekKalemler(idler[i]))
				c.items = kalemler; c.done = []
				for _k in kalemler: c.done.append(false)
			g.order_system.f_newWrap(0)
			G.act = 0.0
			await adim(int(arg("--kare", "120")))
			g.j_BSQ.kuyruk = []   # basarim bildirimi hazirlik seridini ortmesin
			await adim(3)
			await kaydet()
		"patates_ucus":
			# cuvaldan tahtaya ucan patates: --adim kare araliginda --say goruntu (varsayilan 3 karede bir, 10 goruntu)
			kur(12.0, false, -1, 0)   # gelistirme yok: otomatik patates yok
			G.cut.potato = false; G.cut.raw = 0.0
			g.j_BSQ.kuyruk = []
			await adim(10)
			g.potato_system.f_potatoTake()
			for i in int(arg("--say", "10")):
				await adim(int(arg("--adim", "3")))
				g.j_BSQ.kuyruk = []
				await kaydet("_%02d" % i)
		"fritoze_koy":
			# ham cubuklar tahtadan fritoze: tikla -> --say goruntu, --adim kare araliginda (varsayilan 2 karede bir, 12 goruntu)
			kur(12.0, false, -1, 0)
			G.cut.potato = false; G.cut.raw = 3.0
			g.j_BSQ.kuyruk = []
			await adim(10)
			g.potato_system.f_fryerClick()
			for i in int(arg("--say", "12")):
				await adim(int(arg("--adim", "2")))
				g.j_BSQ.kuyruk = []
				await kaydet("_%02d" % i)
		"patates_tahta":
			# patates tahtasi + komsulari (sos, kagit, fritoz, kutu): oyun donuk, otomatik dograyici / fritoz tahtayi degistirmez
			var sev := arg("--seviye", "")
			kur(12.0, sev == "", -1, int(sev) if sev != "" else -1)
			g.set_process(false)
			var durum := arg("--durum", "dolu")
			G.cut.potato = durum == "patates" or durum == "kesim" or durum == "dolu"
			G.cut.prog = 0.5 if durum == "kesim" else 0.0
			G.cut.raw = 14.0 if durum == "dolu" else (3.0 if durum == "kesim" else 0.0)
			G.cut.land = 0.0; G.cut.cutting = false; G.cut.slash = []
			G.flyP = null; G.flyF = null
			G.fryer.state = "fry"; G.fryer.t = 0.0; G.fryer.dur = 99999.0; G.fryer.load = 3.0
			g.j_BSQ.kuyruk = []
			g.j_IN.x = 2.0; g.j_IN.y = 2.0
			g.advance(0.0)
			await process_frame
			await kaydet("_" + durum + ("" if sev == "" else "_s" + sev))
		"kesme_efekt":
			# kesme animasyonu: patates tahtada, fare tahtanin ustunde BASILI (oyunun gercek kesme yolu); --adim oyun karesi arayla --say goruntu
			kur(12.0, false, -1, int(arg("--seviye", "2")))
			G.cut.potato = true; G.cut.prog = 0.0; G.cut.raw = 0.0; G.cut.land = 0.0
			G.fryer.state = "idle"
			g.j_BSQ.kuyruk = []
			var tc: Dictionary = g.j_ST.cut
			var fare: bool = arg("--fare", "0") == "1"
			# varsayilan: imlec / ipucu goruntuyu kapatmasin diye basili fare kesme yolunu taklit eder (hold + her 0,17 sn'de f_slashAt);
			# --fare 1: gercek fare yolu (imlec tahtanin ustunde)
			g.j_IN.x = float(tc.x) + 18.0 if fare else 2.0
			g.j_IN.y = float(tc.y) + 18.0 if fare else 2.0
			g.j_IN.down = false
			await adim(int(arg("--bekle", "6")))
			if fare: g.j_IN.down = true; g.j_IN.downX = g.j_IN.x; g.j_IN.downY = g.j_IN.y
			var kes_t := 0.0
			for i in int(arg("--say", "110")):
				for _a in int(arg("--adim", "2")):
					if not fare and G.cut.potato:
						G.cut.cutting = true; G.cut.hold = 0.12
						kes_t -= 1.0 / 60.0
						if kes_t <= 0.0:
							kes_t = 0.17
							g.potato_system.f_slashAt()
					await adim(1)
				g.j_BSQ.kuyruk = []
				await kaydet("_%03d" % i)
		"panel_gecis":
			# panel / mola acilis gecisi (rendering/ui/modal_fx.gd): once dinlenme kareleri, sonra panel acilir; --say goruntu, --adim oyun karesi arayla
			var panel: String = arg("--panel", "mola")
			if panel in ["sube", "kisisel", "borc"]:
				kur(19.0, false, -1, 2)
				G.money = 3200.0
				G.scene = "shop"; G.sceneT = 0.0
			else:
				kur(12.0, true)
				doldur()
				if panel != "mola": G.scene = "pause"; G.sceneT = 0.0
			await adim(45)
			await kaydet("_once")
			match panel:
				"mola": G.scene = "pause"; G.sceneT = 0.0
				"ses": g.j_SESP.open = true
				"rekor": g.j_STATS.open = true
				"basarim": g.j_BSP.open = true
				"sube": g.j_BRP.open = true
				"kisisel": g.j_CUSTOM.open = true
				"borc": g.j_PAYP.open = true
			for i in int(arg("--say", "14")):
				await adim(int(arg("--adim", "1")))
				await kaydet("_%02d" % i)
		"ret":
			# reddedilen islem: tezgah bos, lavassiz et eklemek reddedilir (bad + uyari yazisi) -> imlecin ustunde kirmizi X, yazi sallanir
			kur(12.0, true)
			G.boards = [null, null, null]
			g.pointer(Vector2(float(arg("--x", "300")), float(arg("--y", "205"))))
			await adim(30)
			await kaydet("_once")
			g.assembly_system.f_addMeat()
			for i in int(arg("--say", "20")):
				await adim(int(arg("--adim", "1")))
				await kaydet("_%02d" % i)
		"seri", "seri_kirik":
			# oyun ici seri gostergesi (alev + SERI xN + prim % + esige ilerleme); seri_kirik: zincir koptu (gri alev + SERI BOZULDU)
			kur(float(arg("--gun", "25")), true)
			doldur(3)
			G.stat.seri = float(int(arg("--n", "7"))); G.stat.musteri = G.stat.seri
			if ad == "seri_kirik":
				G.stat.seriKirikT = float(G.t) - float(arg("--k", "0.2")); G.stat.seriKirikN = G.stat.seri; G.stat.seri = 0.0
			await adim(int(arg("--bekle", "30")))
			await kaydet()
		"gun_notu":
			# gun sonu karti: gun notu damgasi (S/A/B/C) + en uzun seri; --kacan N kacan musteri, --musteri N, --seri N, --ceza $
			kur(float(arg("--gun", "9")), false, -1, 2)
			G.stat.wraps = 21.0; G.stat.isk = 4.0; G.stat.drinks = 9.0; G.stat.boxes = 6.0; G.stat.sweets = 3.0
			G.stat.lost = float(arg("--kacan", "0")); G.stat.musteri = float(arg("--musteri", "34")); G.stat.seriEn = float(arg("--seri", "14"))
			G.stat.fine = float(arg("--ceza", "0")); G.stat.earned = 1840.0; G.stat.tips = 212.0; G.stat.seriPrim = 61.0
			G.stat.aceleVar = float(arg("--acele_var", "0")); G.stat.aceleOk = float(arg("--acele_ok", "0"))
			G.money = 1840.0
			g.session_system.f_endDay()
			g.hikaye_system.f_durum().sira = []
			g.tarif_system.f_durum().yeni = []
			await adim(int(arg("--kare", "150")))
			await kaydet()
		"acele", "acele_gelis":
			# acele musteri: siparis balonunda turuncu cerceve + "!" rozeti + yarim isaretli cubuk (--sabir kalan sabir, 0.8); acele_gelis: tezgaha ulasma
			# kareleri (zil sesi + "ACELE!" yazisi; --mesafe px, --say N goruntu, --adim N kare)
			kur(float(arg("--gun", "25")), true)
			doldur(3)
			var ac: Dictionary = G.customers[1]
			g.acele_system.f_yap(ac)
			ac.patMax = 9999.0
			ac.patience = float(arg("--sabir", "0.8"))
			if ad == "acele_gelis":
				ac.state = "walkin"; ac.x = ac.tx + float(arg("--mesafe", "60")); ac.bubble = 0.0
				g.j_FT.clear()
				for i in int(arg("--say", "8")):
					await adim(int(arg("--adim", "14")))
					await kaydet("_%02d" % i)
			else:
				await adim(int(arg("--bekle", "40")))
				await kaydet()
		"elestirmen", "elestirmen_yorum":
			# elestirmen musteri: mor cerceveli balon + yildiz rozeti; elestirmen_yorum: HUD'da YORUM +%25 / -%25 plakasi (--yorum 0.25|-0.25) + seri plakasi
			kur(float(arg("--gun", "25")), true)
			doldur(3)
			var el: Dictionary = G.customers[1]
			g.elestirmen_system.f_yap(el)
			el.patMax = 9999.0
			el.patience = float(arg("--sabir", "0.8"))
			if ad == "elestirmen_yorum":
				G.stat.yorum = float(arg("--yorum", "0.25")); G.stat.seri = float(int(arg("--n", "6"))); G.stat.musteri = G.stat.seri
			await adim(int(arg("--bekle", "40")))
			await kaydet()
		"tanisma":
			# ozel karakter ilk kez tezgahta: replik ipucu (--kalip kuzeyli|kimyager|cirak|kralice|bilge, --bekle kare)
			kur(float(arg("--gun", "25")), true)
			doldur(2)
			G.stats.erase("tanisilan")
			var tc: Dictionary = G.customers[1]
			tc.look = tc.look.duplicate(); tc.look.kalip = arg("--kalip", "kuzeyli")
			tc.state = "walkin"; tc.x = tc.tx + 30.0
			await adim(int(arg("--bekle", "150")))
			await kaydet()
		"seri_kutla":
			# kilometre tasi: seri N-1 iken kusursuz teslim -> N (5 = ISINIYOR!, 10 = ALEV ALDI!); kare serisi
			kur(float(arg("--gun", "25")), true)
			doldur(3)
			G.stat.seri = float(int(arg("--n", "4"))); G.stat.musteri = G.stat.seri
			var c0: Dictionary = G.customers[0]
			c0.items = [{"kind": "wrap"}]; c0.done = [false]; c0.earn = 0; c0.patience = 0.9
			G.hand = {"kind": "wrap", "meat": 4, "pickleN": 4, "yogurtN": 4, "friesN": 4, "sauce": null, "state": "ready", "paper": true, "grilled": true, "burnt": false}
			g.f_deliver(c0)
			for i in int(arg("--say", "10")):
				await adim(int(arg("--adim", "6")))
				await kaydet("_%02d" % i)
		"yeni_alim":
			# dukkanda alinanlar gunun ilk saniyelerinde: ust ortada YENI plakasi + istasyonlar parlar (platform_game.yeni_alim_ciz)
			kur(25.0, true)
			doldur()
			for i in 3: g.customer_system.f_spawnCustomer()
			G.yeniAlim = [{"id": "fryer", "st": "fryer", "ad": "Fritöz", "ozet": "6.5sn > 4.8sn"}, {"id": "knife", "st": "spit", "ad": "Bıçak", "ozet": "0.3sn > 0.24sn"}, {"id": "grill", "st": "grill", "ad": "Izgara", "ozet": "ADET 1 > 2"}]
			await adim(50)
			await kaydet()
		"kalabalik":
			# en yogun an: 5 musteri + sira + telefon fisi + kedi + rakip + mufettis
			kur(25.0, true)
			doldur()
			for i in 3: g.customer_system.f_spawnCustomer()
			var M: Dictionary = g.street_background.f_stM()
			G.kedi = {"faz": "bekle", "t": 0.0, "girisT": 0.0, "miyav": 0.0, "x": M.gx + floorf(M.gw * 0.53 + 0.5), "doydu": false}
			G.phone.state = "order"
			G.phone.order = [{"kind": "wrap", "sauce": "garlic", "yok": ["pickle"]}, {"kind": "wrap", "sauce": "hot"}, {"kind": "fbox"}, {"kind": "drink", "type": "cola"}, {"kind": "sweet"}]
			G.phone.done = [false, true, false, false, false]
			for i in G.customers.size():
				var c: Dictionary = G.customers[i]
				if c.state == "wait" and i % 2 == 0:
					c.items = [{"kind": "wrap", "sauce": "garlic", "yok": ["fries"]}, {"kind": "drink", "type": "fanta"}, {"kind": "fbox"}, {"kind": "plate"}]
					c.done = [false, true, false, false]
			await adim(200)
			await kaydet()
		"doner_kes":
			# dönerin kesme animasyonu kare serisi (19. tur): fare donerin ustunde yukari-asagi fircalar (oyunun GERCEK fare kesme yolu);
			# --say N goruntu (36), --adim N oyun karesi / goruntu (3), --seviye N bicak kademesi (1), --x px (70), --bekle N ilk kare (20)
			kur(12.0, false, -1, int(arg("--seviye", "1")))
			G.meat = 0.0
			# --dokunma 1: parmak donerin ustunde BASILI (dokunmatik / kumanda yolu: bicak ucu parmagin etrafinda +-18 px salinir, her bekleme suresinde kesim)
			var dokunma: bool = arg("--dokunma", "0") == "1"
			g.controls.set_mode("touch" if dokunma else "mouse")
			g.mouse_in_game = true
			var gx: float = float(arg("--x", "70"))
			g.pointer(Vector2(gx, float(arg("--y", "100")) if dokunma else 30.0))
			await adim(int(arg("--bekle", "20")))
			if dokunma: g.j_IN.down = true; g.j_IN.downX = g.j_IN.x; g.j_IN.downY = g.j_IN.y
			var kare := 0
			for i in int(arg("--say", "36")):
				for _a in int(arg("--adim", "3")):
					kare += 1
					if dokunma:
						await adim(1)
						continue
					# 0,9 sn'lik gidis-donus: 60..150 arasi (ucgen dalga)
					var u: float = fposmod(float(kare) / 54.0, 1.0)
					var yy: float = 60.0 + 90.0 * (u * 2.0 if u < 0.5 else 2.0 - u * 2.0)
					var nokta := Vector2(gx, yy)
					g.pointer(nokta)
					g.record_mouse_cut(nokta)
					await adim(1)
				# --kapat fx,serit,ps,bant: hata ayiklama (hangi katman neyi ciziyor): ilgili katman kayittan hemen once bosaltilir (sonraki kare yine dolar)
				var kapat: String = arg("--kapat", "")
				if "fx" in kapat: g.cut_fx.clear()
				if "serit" in kapat: G.flyMeat = []
				if "ps" in kapat: g.j_PS.clear()
				if "bant" in kapat:
					g.kesimler.clear(); g.kesim_bantlari = []
				if "bicak" in kapat: g.j_IN.x = -100.0
				if kapat != "": await adim(1)
				await kaydet("_%03d" % i)
			print("ET ", G.meat)
		"doner_supurme":
			# bicagin GORUNMEDIGI kesim (otomatik kesici / kisayol; 20. tur): bicak donerin yuzeyine degerek tum boyunca suzulur, arkasinda taze yuz acilir;
			# --say N goruntu (24), --adim N oyun karesi / goruntu (2), --seviye N bicak kademesi (1), --bekle N ilk kare (10)
			kur(12.0, false, -1, int(arg("--seviye", "1")))
			G.meat = 0.0
			g.controls.set_mode("mouse")
			g.mouse_in_game = true
			g.pointer(Vector2(300.0, 200.0))
			await adim(int(arg("--bekle", "10")))
			g.f_doSlice()
			for i in int(arg("--say", "24")):
				await adim(int(arg("--adim", "2")))
				await kaydet("_%03d" % i)
			print("ET ", G.meat)
		"baslik":
			# baslik ekrani (22. tur, mod secici NORMAL | SERBEST): --serbest 0|1 secili mod (1 = kilit de acilir), --acik 0|1 yalniz kilidi ac (varsayilan: SERBEST kilitli),
			# --kayit 0|1 secili yuvada kayit var (DEVAM ET / YENI OYUN), --ipucu 0|1 kilitli SERBEST'e dokun (ipucu baloncugu), --bekle N kare (30)
			g.storage.path = "res://artifacts/senaryo-baslik-save.json"; g.storage.values = {}
			g.session_system.f_modSec(arg("--serbest", "0") == "1")
			if arg("--kayit", "0") == "1":
				g.storage.setItem(g.j_SAVEKEY, JSON.stringify({"day": 5.0, "money": 120.0, "best": 7.0, "sema": g.j_SAVE_SEMA, "prologueSeen": true, "serbest": g.mod_serbest, "debt": 0.0 if g.mod_serbest else 4000000.0}))
			g.j_G.scene = "title"; g.j_G.sceneT = 5.0
			await adim(int(arg("--bekle", "30")))
			if arg("--onay", "0") == "1":   # 29. tur: kayitli yuvada YENI OYUN silme onayi (--kayit 1 ile)
				g.title_draw.yeni_onay = true
				await adim(4)
			if arg("--ipucu", "0") == "1":   # 23. tur: kilitli SERBEST dugmesine gercek dokunus -> "bad" sesi + ipucu baloncugu
				for r in g.controls.targets:
					if str(r.label) == "SERBEST":
						g.pointer(r.rect.get_center())
						g.j_IN.pressed = true
						break
				await adim(2)
				g.j_IN.pressed = false
				await adim(8)
			await kaydet()
		"serbest_giris":
			# serbest mod ilk gun karti + oyun ici HUD etiketi (22. tur): --adim N kare (60)
			g.session_system.f_serbestAc()
			g.session_system.f_modSec(true)
			g.session_system.f_resetProgress()
			G = g.j_G
			g.session_system.f_goIntro()
			await adim(int(arg("--bekle", "60")))
			await kaydet("_giris")
			g.f_startDay()
			G = g.j_G
			G.tut = 99; G.shutT = 0; G.spawnT = 1000
			await adim(40)
			await kaydet("_oyun")
		"sokak":
			# sokak (pencere) manzarasi (22. tur: yayalar / semsiyeler / sokak esyalari katman denetimi): --hava rain|kar|sicak|sun (sun),
			# --bekle N ilk kare (60), --say N goruntu (1), --adim N oyun karesi / goruntu (45), --gun N (12)
			kur(float(arg("--gun", "12")), false)
			G.weather = arg("--hava", "sun")
			await adim(int(arg("--bekle", "60")))
			for i in int(arg("--say", "1")):
				await kaydet("_%03d" % i)
				await adim(int(arg("--adim", "45")))
		"acilis":
			# AION acilisi + baslik sahnesinin girisi (29. tur, kare serisi): --ani 0.8,1.8,... acilisin basindan saniyeler (virgullu), --kayit 0|1
			g.storage.path = "res://artifacts/senaryo-acilis-save.json"; g.storage.values = {}
			if arg("--kayit", "0") == "1":
				g.storage.setItem(g.j_SAVEKEY, JSON.stringify({"day": 5.0, "money": 120.0, "best": 7.0, "sema": g.j_SAVE_SEMA, "prologueSeen": true, "serbest": false, "debt": 4000000.0}))
			g.acilis_draw.zorla = true
			g.acilis_draw.f_sifirla()
			g.j_G.scene = "title"; g.j_G.sceneT = 5.0
			var onceki := 0.0
			for sn in arg("--ani", "0.8,1.8,2.6,3.4,4.2,5.4,6.4").split(","):
				var hedef := float(sn)
				await adim(maxi(1, int(round((hedef - onceki) * 60.0))))
				onceki = hedef
				await kaydet("_" + sn.replace(".", "_"))
		"firari":
			# firari musteri + duvardaki sopa (28. tur): --faz duvar (bekleyen firari: ter damlasi + sopa duvarda) | kosu (kosuyor, sopa nabiz atar) |
			# el (sopa elde, hedefe nisan) | vurus (vurus kareleri: --say N goruntu (6), --adim N (3)) | para (vurulan sersem + dokulen / dusen paralar)
			# --gun N (8), --kisi N (3 bekleyen), --x px (firarinin x'i, 142)
			kur(float(arg("--gun", "8")), true)
			g.firari_system.zar_test = 1.0
			doldur(int(arg("--kisi", "3")))
			var fz := arg("--faz", "kosu")
			var fc: Dictionary = G.customers[1] if G.customers.size() > 1 else G.customers[0]
			fc.x = float(arg("--x", "142")); fc.tx = fc.x
			g.firari_system.f_yap(fc)
			if fz != "duvar":
				fc.earn = 60.0
				g.firari_system.f_odemeKesildi(fc)
				await adim(int(arg("--bekle", "20")))
			else:
				await adim(30)
			match fz:
				"el", "vurus", "para":
					g.firari_system.f_sopaAl()
					g.pointer(Vector2(float(fc.x), float(fc.y) - 30.0))
					await adim(8)
					if fz == "el":
						await kaydet()
					else:
						var f_x: float = float(fc.x); var f_y: float = float(fc.y)
						g.pointer(Vector2(f_x, f_y - 30.0))
						g.firari_system.f_vur(f_x, f_y - 30.0)
						if fz == "vurus":
							for i in int(arg("--say", "6")):
								await kaydet("_%02d" % i)
								await adim(int(arg("--adim", "3")))
						else:
							await adim(70)
							await kaydet()
				_:
					await kaydet()
		"sarimsak_kilit":
			# Sos Standi alindi, "Annenin Sarimsaklisi" sayfasi bulunmadi (19. tur): orta sise kilitli; --bulundu 1: sayfa bulunmus (kilit yok); --gun N (5)
			kur(float(arg("--gun", "5")), false, -1, 1)
			G.up["sauce"] = 1.0
			if arg("--bulundu", "0") == "1":
				var d: Dictionary = g.tarif_system.f_durum()
				if not ("sarimsakli" in d.bulunan): d.bulunan.append("sarimsakli")
			else:
				g.tarif_system.f_durum().bulunan.erase("sarimsakli")
			await adim(30)
			await kaydet()
		"dev_konsol":
			# gelistirici konsolu (19. tur): panel acik, ikinci dugme satiri (DEFTER+ / GUN +10 / ITIBAR / ELESTIRMEN / ACELE / MUFETTIS); --gun N (9)
			kur(float(arg("--gun", "9")), true)
			g.j_window.__DEV_BUILD = true
			G.test = true
			await adim(12)
			await kaydet()
		"isabet":
			# ISABET HARITASI (19. tur, "cizilen alan = tiklanan alan" taramasi): her istasyonun / nesnenin GERCEK tiklama dikdortgeni
			# (stations.targets) ekran goruntusune renkli cizgiyle bindirilir; satirlar stdout'a "ISABET kimlik x y w h" yazilir.
			# --depo 1: depo paneli acik; --gun N (25); --seviye N (yoksa hepsi tam)
			kur(float(arg("--gun", "25")), arg("--seviye", "") == "", -1, int(arg("--seviye", "-1")))
			doldur()
			g.f_newWrap(0)
			G.boards[0].meat = 4.0; G.boards[0].pickleN = 2.0
			G.kedi = {"faz": "bekle", "t": 0.0, "girisT": 0.0, "miyav": 0.0, "x": 40.0, "doydu": false}
			if arg("--depo", "0") == "1":
				G.crate.open = true; G.crate.a = 1.0
			await adim(150)
			g.stations.refresh()
			await RenderingServer.frame_post_draw
			var img: Image = root.get_texture().get_image()
			var olcek: float = float(img.get_width()) / float(g.j_W)
			var renkler := {"ingredient": Color(0.1, 1.0, 0.1), "board": Color(0.2, 0.5, 1.0), "customer": Color(1.0, 0.2, 1.0), "crate": Color(1.0, 0.6, 0.0), "coin": Color(1.0, 1.0, 0.0)}
			for t in g.stations.targets:
				var r: Rect2 = t.rect
				var c: Color = Color(0.0, 1.0, 1.0) if t.id == "spit" else renkler.get(t.group, Color(1.0, 0.1, 0.1))
				var px := Rect2i(int(r.position.x * olcek), int(r.position.y * olcek), maxi(2, int(r.size.x * olcek)), maxi(2, int(r.size.y * olcek)))
				img.fill_rect(Rect2i(px.position.x, px.position.y, px.size.x, 2), c)
				img.fill_rect(Rect2i(px.position.x, px.position.y + px.size.y - 2, px.size.x, 2), c)
				img.fill_rect(Rect2i(px.position.x, px.position.y, 2, px.size.y), c)
				img.fill_rect(Rect2i(px.position.x + px.size.x - 2, px.position.y, 2, px.size.y), c)
				print("ISABET ", t.id, " ", r.position.x, " ", r.position.y, " ", r.size.x, " ", r.size.y)
			img.save_png(klasor + "/" + ad + ".png")
			print("KAYIT ", ad)
	for satir in g.j_FT: print("YAZI ", satir.s)
	print("BITTI ", ad)
	quit(0)
