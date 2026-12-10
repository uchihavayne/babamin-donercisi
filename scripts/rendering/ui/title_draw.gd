# Title draw. See CODE_MAP.md.
extends "res://scripts/core/game_module.gd"

# YENI OYUN onayi bekleniyor mu (kayit varken)
var yeni_onay := false

# 23. tur: serbest mod KILITLIYKEN dokunulunca gorunen kisa ipucunun kalan suresi (sn). Salt gorsel, kaydedilmez.
const KILIT_IPUCU_SURE := 2.0
var kilit_ipucu := 0.0

# kilitli SERBEST dugmesi (etiketsiz cizilmis yuz): soluklastirir, [asma kilit + etiket] grubunu ortalar (yaz tipi karakter yok: dikdortgenlerle;
# etiket dilden dile uzunlasir ("FREE PLAY"): kilit yaziyla cakismasin diye grup birlikte ortalanir)
func f_kilitCiz(x: float, y: float, w: float, h: float) -> void:
	J.setv(game.j_ctx, "globalAlpha", 0.55)
	game.f_rrect(x, y, w, h, 3.0, "#16100c")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	var s: String = game.localization.f_T("SERBEST")
	var tw: float = float(game.f_textW(s))
	var gx: float = x + floorf((w - (7.0 + 4.0 + tw)) / 2.0)   # grup: kilit (7) + bosluk (4) + etiket
	var py: float = y + floorf((h - 9.0) / 2.0)
	game.f_fr(gx + 2.0, py, 3.0, 1.0, "#d6cdbd")           # kulp: ust
	game.f_fr(gx + 1.0, py + 1.0, 1.0, 3.0, "#d6cdbd")     # kulp: sol
	game.f_fr(gx + 5.0, py + 1.0, 1.0, 3.0, "#d6cdbd")     # kulp: sag
	game.f_fr(gx, py + 4.0, 7.0, 5.0, "#e0b341")           # govde
	game.f_fr(gx, py + 8.0, 7.0, 1.0, "#a67d1e")           # govde: alt golge
	game.f_fr(gx + 3.0, py + 5.0, 1.0, 2.0, "#4a3510")     # anahtar deligi
	game.text_draw.f_txt(s, gx + 11.0 + tw / 2.0, y + floorf((h - 8.0) / 2.0), "#a89a86", {"align": "c", "shadow": 1.0})

# kilitli dugmeye dokununca: dugmenin ustunde kisa bir baloncuk ("hayir" hissi icin ilk 0,3 sn hafif yana sallanir; sabit desen, rastgele yok)
func f_kilitIpucu(cx: float, y: float) -> void:
	var gecen: float = KILIT_IPUCU_SURE - kilit_ipucu
	var desen := [0, -2, 2, -2, 1, -1, 0, 0]
	var dx: float = float(desen[mini(int(gecen / 0.04), desen.size() - 1)]) if gecen < 0.32 else 0.0
	var a: float = clampf(kilit_ipucu / 0.35, 0.0, 1.0)
	var s: String = game.localization.f_T("Serbest mod: hikâyeyi bitirince açılır")
	var tw: float = float(game.f_textW(s)) + 12.0
	var bx: float = clampf(cx - tw / 2.0 + dx, 4.0, float(game.j_W) - tw - 4.0)
	var by: float = maxf(float(game.j_VIEW.top) + 2.0, y - 19.0)
	J.setv(game.j_ctx, "globalAlpha", 0.92 * a)
	game.f_rrect(bx, by, tw, 14.0, 3.0, "#2a0f0b")
	game.f_rrectOut(bx, by, tw, 14.0, 3.0, "#d9694f")
	J.setv(game.j_ctx, "globalAlpha", a)
	game.text_draw.f_txt(s, bx + tw / 2.0, by + 3.0, "#ffd9c8", {"align": "c"})
	J.setv(game.j_ctx, "globalAlpha", 1.0)

# ui.js:513
func f_drawTitle(p_t: Variant = null) -> Variant:
	var v_i: Variant = null
	var v_t: Variant = p_t
	# 29. tur: HD cizimde yeni baslik ekrani (AION acilisi + resimli sahne + kaplamali dugmeler; rendering/ui/acilis_draw.gd).
	# HD olmayan cizimde (headless testler, dokular yok) false doner ve asagidaki eski ekran AYNEN cizilir.
	if game.acilis_draw.f_baslikCiz(float(v_t)): return null
	if J.eq(J.kind(J.ref(game.logo_draw.f_logoGiris, 1)), "function"):
		game.logo_draw.f_logoGiris(v_t)
	game.interface_draw.f_drawShopStatic(v_t, false)
	if J.truth(J.getv(game.j_BSP, "open")):
		game.achievement_draw.f_drawBasarimPanel(v_t)
		return null
	if J.truth(J.getv(game.j_STATS, "open")):
		game.achievement_draw.f_drawStatsPanel(v_t)
		return null
	if J.truth(J.getv(game.j_SESP, "open")):
		game.settings_draw.f_drawSesPanel(v_t)
		return null
	game.modal_fx.f_dim(0.52, "#180d07")   # baslik ekraninin tabani da ayni yerden: paneller arasi gecis surekli olur
	v_i = 0.0
	# BIRLESIK (6. tur performans): 60 cerceveden yalniz ilk 8'i ekrana dusuyor
	# (koseler 8 px yaricapli; 8. cerceveden sonrasi tamamen ekran disi) -> ayni
	# goruntu, kare basina ~3 ms daha az.
	while J.lt(v_i, 8.0):
		J.setv(game.j_ctx, "globalAlpha", (float((0.012 * (60.0 - v_i))) / float(6.0)))
		game.f_rrectOut((-J.n(v_i)), (-J.n(v_i)), J.add(game.j_W, (v_i * 2.0)), J.add(game.j_H, (v_i * 2.0)), 8.0, "#000")
		v_i = J.add(v_i, 1.0)
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	if (not J.eq(J.kind(J.ref(game.logo_draw.f_logoCiz, 3)), "function") or (not J.truth(game.logo_draw.f_logoCiz(v_t, (float(game.j_W) / float(2.0)), game.title_draw.f_baslikLogoUst())))):
		game.title_draw.f_eskiTabela(v_t)
	game.effects.f_psDraw()
	game.title_draw.f_drawTitleMenu(v_t)
	return null

# ui.js:539
func f_baslikLogoUst() -> Variant:
	return (J.add(J.getv(game.j_VIEW, "top"), 1.0) if J.truth(J.getv(game.j_VIEW, "top")) else 24.0)
	return null

# ui.js:540
func f_baslikLogoAlt() -> Variant:
	return J.add(game.title_draw.f_baslikLogoUst(), (game.logo_draw.f_logoYukseklik() if J.eq(J.kind(J.ref(game.logo_draw.f_logoYukseklik, 0)), "function") else 56.0))
	return null

# ui.js:546
func f_eskiTabela(p_t: Variant = null) -> Variant:
	var v_ly: Variant = null
	var v_lw: Variant = null
	var v_b2: Variant = null
	var v_on: Variant = null
	var v_bx2: Variant = null
	var v_t: Variant = p_t
	v_ly = J.add((J.add(J.getv(game.j_VIEW, "top"), 6.0) if J.truth(J.getv(game.j_VIEW, "top")) else 34.0), (sin((v_t * 1.6)) * 2.0))
	v_lw = 258.0
	J.setv(game.j_ctx, "globalAlpha", 0.45)
	game.f_rrect(J.add(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), 3.0), J.add(v_ly, 4.0), v_lw, 56.0, 6.0, "#000")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_rrect(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), v_ly, v_lw, 56.0, 6.0, J.getv(game.j_P, "red3"))
	game.f_rrect(J.add(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), 2.0), J.add(v_ly, 2.0), (v_lw - 4.0), 52.0, 5.0, J.getv(game.j_P, "red1"))
	game.f_rrect(J.add(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), 4.0), J.add(v_ly, 4.0), (v_lw - 8.0), 48.0, 4.0, J.getv(game.j_P, "red0"))
	J.setv(game.j_ctx, "globalAlpha", 0.3)
	game.f_rrect(J.add(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), 4.0), J.add(v_ly, 4.0), (v_lw - 8.0), 16.0, 4.0, "#ffffff")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_rrectOut(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), v_ly, v_lw, 56.0, 6.0, J.getv(game.j_P, "ui5"))
	v_b2 = 0.0
	while J.lt(v_b2, 11.0):
		v_on = J.gt(sin(J.add((v_t * 5.0), (v_b2 * 0.7))), (-J.n(0.35)))
		v_bx2 = J.add(J.add(((float(game.j_W) / float(2.0)) - (float(v_lw) / float(2.0))), 10.0), (v_b2 * 24.0))
		game.f_disc(v_bx2, (v_ly - 1.0), 2.0, (J.getv(game.j_P, "au0") if J.truth(v_on) else "#7a6a3a"))
		game.f_disc(v_bx2, J.add(v_ly, 55.0), 2.0, (J.getv(game.j_P, "au0") if J.truth(v_on) else "#7a6a3a"))
		if J.truth(v_on):
			J.setv(game.j_ctx, "globalAlpha", 0.22)
			game.f_disc(v_bx2, (v_ly - 1.0), 4.0, J.getv(game.j_P, "au1"))
			game.f_disc(v_bx2, J.add(v_ly, 55.0), 4.0, J.getv(game.j_P, "au1"))
			J.setv(game.j_ctx, "globalAlpha", 1.0)
		v_b2 = J.add(v_b2, 1.0)
	game.text_draw.f_txt("BABAMIN", (float(game.j_W) / float(2.0)), J.add(v_ly, 8.0), J.getv(game.j_P, "white"), {"align": "c", "sc": 2.0, "outline": J.getv(game.j_P, "ui5")})
	game.text_draw.f_txt("DÖNERCİSİ", (float(game.j_W) / float(2.0)), J.add(v_ly, 30.0), J.getv(game.j_P, "au0"), {"align": "c", "sc": 3.0, "outline": J.getv(game.j_P, "ui5")})
	game.icon_draw.f_icon("wrap", ((float(game.j_W) / float(2.0)) - 108.0), J.add(v_ly, 30.0), v_t)
	game.icon_draw.f_icon("wrap", J.add((float(game.j_W) / float(2.0)), 108.0), J.add(v_ly, 30.0), v_t)
	if J.truth(game.f_chance(0.25)):
		game.effects.f_part({"x": game.math_utils.f_rnd(((float(game.j_W) / float(2.0)) - 130.0), J.add((float(game.j_W) / float(2.0)), 130.0)), "y": J.add(v_ly, 58.0), "vx": game.math_utils.f_rnd((-J.n(6.0)), 6.0), "vy": game.math_utils.f_rnd((-J.n(28.0)), (-J.n(12.0))), "life": game.math_utils.f_rnd(0.5, 1.0), "col": game.math_utils.f_pick([J.getv(game.j_P, "f1"), J.getv(game.j_P, "f2"), J.getv(game.j_P, "f0")]), "g": (-J.n(10.0)), "sz": 1.0})
	return null

# ui.js:572
func f_drawTitleMenu(p_t: Variant = null) -> Variant:
	var v_hasSave: Variant = null
	var v_yigin: Variant = null
	var v_ust: Variant = null
	var v_sy: Variant = null
	var v_sh: Variant = null
	var v_bw: Variant = null
	var v_bx: Variant = null
	var v_by: Variant = null
	var v_yy: Variant = null
	var v_kx3: Variant = null
	var v_t: Variant = p_t
	v_hasSave = (not (not J.truth(game.f_loadGame())))
	# 22. tur: + mod secici (NORMAL | SERBEST) satiri. Kayit yokken altina "borcsuz / icrasiz" yazisi da sigar (32); kayit varken (DEVAM ET + YENI OYUN ile
	# grup yuksek, alt serit sikisik) yalniz dugmeler (22): yazi, modu ilk kez secen oyuncu icindir (o yuvada kayit yoktur)
	var v_selh: float = 22.0 if J.truth(v_hasSave) else 32.0
	v_yigin = (76.0 if J.truth(v_hasSave) else 54.0) + v_selh
	v_ust = J.add(game.title_draw.f_baslikLogoAlt(), 3.0)
	v_sy = (((game.j_H - J.getv(game.j_VIEW, "bot")) - 38.0) - 24.0)
	v_sh = 22.0
	if J.gt(J.add(v_ust, v_yigin), (v_sy - 2.0)):
		v_sy = J.add(v_sy, 10.0)
		v_sh = 12.0
	v_bw = 132.0
	v_bx = floor(((float(game.j_W) / float(2.0)) - (float(v_bw) / float(2.0))) + 0.5)
	v_by = max(v_ust, floor(J.add(v_ust, (float((((v_sy - 2.0) - v_ust) - v_yigin)) / float(2.0))) + 0.5))
	var v_sel_y: float = v_by   # 22. tur: mod secicinin satiri (asagida, ana dugmelerden SONRA cizilir: kumanda "ilk hedef" = BASLA / DEVAM ET kalir)
	v_by = v_by + v_selh
	if J.truth(v_hasSave):
		if yeni_onay:
			# 21. tur (bagimsiz denetim A-03): YENI OYUN kaydi geri alinamaz silerdi ve DEVAM ET'in 4 px altindaydi (telefonda kazara basma).
			# Artik ikinci bir onay ister: uyari + VAZGEC / SIL. Kayit yalniz SIL ile silinir.
			game.text_draw.f_txt(game.localization.f_T("İLERLEME SİLİNECEK!"), (float(game.j_W) / float(2.0)), J.add(v_by, 8.0), "#ff8a7a", {"align": "c"})
			var v_yarim: float = floor((v_bw - 4.0) / 2.0)
			if J.truth(game.f_button(v_bx, J.add(v_by, 30.0), v_yarim, 22.0, "VAZGEÇ", "#3f8a4a", true)):
				J.method(game.j_SFX, "uiBack", [])
				yeni_onay = false
			if J.truth(game.f_button(J.add(v_bx, v_yarim + 4.0), J.add(v_by, 30.0), v_yarim, 22.0, "SİL", J.getv(game.j_P, "red1"))):
				J.method(game.j_SFX, "ui", [])
				yeni_onay = false
				game.f_clearSave()
				game.session_system.f_resetProgress()
				game.session_system.f_goIntro()
		else:
			if J.truth(game.f_button(v_bx, v_by, v_bw, 26.0, "DEVAM ET", "#3f8a4a", true)):
				J.method(game.j_SFX, "ui", [])
				game.save_system.f_loadAndGo()
			if J.truth(game.f_button(v_bx, J.add(v_by, 30.0), v_bw, 22.0, "YENİ OYUN", J.getv(game.j_P, "red1"))):
				J.method(game.j_SFX, "ui", [])
				yeni_onay = true
	else:
		yeni_onay = false
		if J.truth(game.f_button(v_bx, v_by, v_bw, 30.0, "BAŞLA", J.getv(game.j_P, "red1"), true)):
			J.method(game.j_SFX, "ui", [])
			game.session_system.f_modBaslat()
	# 22. tur (kullanici: "hic icra vs olmadan direkt oynayabildigimiz bir mod olsun"): NORMAL | SERBEST (borc / icra yok, ayri kayit). Secim "doner_mod"da hatirlanir.
	# Silme onayi sirasinda secici gizlenir (onay secili yuvanin kaydi icindir). Ana dugmelerden SONRA cagrilir: kumandada "ilk hedef" (bumper) BASLA / DEVAM ET olur.
	if not yeni_onay:
		var v_ms: bool = game.mod_serbest
		var v_yr: float = floor((v_bw - 2.0) / 2.0)
		var v_acik: bool = game.session_system.f_serbestAcik()
		if J.truth(game.f_button(v_bx, v_sel_y, v_yr, 18.0, "NORMAL", ("#3f8a4a" if not v_ms else "#4a4038"), (not v_ms))) and v_ms:
			J.method(game.j_SFX, "ui", [])
			game.session_system.f_modSec(false)
		if v_acik:
			if J.truth(game.f_button(J.add(v_bx, v_yr + 2.0), v_sel_y, v_yr, 18.0, "SERBEST", ("#3f8a4a" if v_ms else "#4a4038"), v_ms)) and not v_ms:
				J.method(game.j_SFX, "ui", [])
				game.session_system.f_modSec(true)
			if game.mod_serbest and not J.truth(v_hasSave):
				game.text_draw.f_txt("borçsuz • icrasız", (float(game.j_W) / float(2.0)), J.add(v_sel_y, 21.0), "#9ae6a8", {"align": "c"})
		else:
			# 23. tur (kullanici: "serbest mod direkt acik olmasin, hikaye modunu bitince acilsin, simdilik kilitli kalsin"): KILITLI.
			# Dugme yerinde durur (yerlesim / kumanda hedefi ayni), soluk + asma kilit; dokununca "bad" sesi + kisa ipucu. Kayit yoksa altinda kalici ipucu da var.
			var v_sx: float = v_bx + v_yr + 2.0
			# yuz etiketsiz cizilir (etiketi f_kilitCiz kilitle birlikte ortalar); kumanda / test hedefi yine "SERBEST" etiketiyle kayitli
			var v_ctl: Variant = game.get("controls")   # kumanda yalniz platform_game'de var (smoke gibi taban oyun testlerinde yok): get() eksikse null doner
			if v_ctl != null: v_ctl.add_target(Rect2(v_sx, v_sel_y, v_yr, 18.0), "SERBEST")
			if J.truth(game.interface_draw.f_button(v_sx, v_sel_y, v_yr, 18.0, "", "#4a4038", false)):
				J.method(game.j_SFX, "bad", [])
				kilit_ipucu = KILIT_IPUCU_SURE
			f_kilitCiz(v_sx, v_sel_y, v_yr, 18.0)
			# kayit yoksa kalici ipucu satiri zaten gorunur (dokununca yalniz rengi vurgulanir); kayit varken yer olmadigi icin dokununca baloncuk cikar
			var v_ip: bool = kilit_ipucu > 0.0
			if not J.truth(v_hasSave):
				game.text_draw.f_txt("Serbest mod: hikâyeyi bitirince açılır", (float(game.j_W) / float(2.0)), J.add(v_sel_y, 21.0), ("#ffb09a" if v_ip else "#c8b8a0"), {"align": "c"})
			elif v_ip:
				f_kilitIpucu(v_sx + floorf(v_yr / 2.0), v_sel_y)
			if v_ip:
				kilit_ipucu = maxf(0.0, kilit_ipucu - (1.0 / 60.0))
	v_yy = J.add(v_by, (56.0 if J.truth(v_hasSave) else 34.0))
	v_kx3 = floor(((float(game.j_W) / float(2.0)) - 78.0) + 0.5)
	if J.truth(game.f_button(v_kx3, v_yy, 50.0, 20.0, "SES", "#3f8ac0")):
		J.setv(game.j_SESP, "open", true)
		J.method(game.j_SFX, "ui", [])
	if J.truth(game.f_button(J.add(v_kx3, 53.0), v_yy, 50.0, 20.0, "REKOR", "#3f6fbd")):
		J.setv(game.j_STATS, "open", true)
		J.method(game.j_SFX, "ui", [])
	if J.truth(game.f_button(J.add(v_kx3, 106.0), v_yy, 50.0, 20.0, "BAŞARIM", "#b0862a")):
		J.setv(game.j_BSP, "open", true)
		J.method(game.j_SFX, "ui", [])
	if ((not J.truth(game.j_TOUCH)) and J.truth(game.f_button(8.0, 246.0, 84.0, 18.0, ("PENCERE" if J.truth(game.f_fsOn()) else "TAM EKRAN"), "#7a5aa0"))):
		J.method(game.j_SFX, "ui", [])
		game.f_fsToggle()
	J.setv(game.j_ctx, "globalAlpha", 0.7)
	game.f_rrect(((float(game.j_W) / float(2.0)) - 140.0), v_sy, 280.0, v_sh, 4.0, "rgba(20,12,8,.75)")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	if J.gt(v_sh, 12.0):
		game.text_draw.f_txt(J.add(game.localization.f_T("En iyi: Gün "), (J.getv(game.j_G, "best") if J.truth(J.getv(game.j_G, "best")) else 1.0)), (float(game.j_W) / float(2.0)), J.add(v_sy, 2.0), J.getv(game.j_P, "au1"), {"align": "c"})
		game.text_draw.f_txt(J.getv(game.j_TIPS_LOAD, fmod(J.n(floor((float(v_t) / float(4.0)))), J.n(J.getv(game.j_TIPS_LOAD, "length")))), (float(game.j_W) / float(2.0)), J.add(v_sy, 12.0), J.getv(game.j_P, "ui1"), {"align": "c"})
	else:
		if J.eq(fmod(J.n(floor((float(v_t) / float(4.0)))), J.n(2.0)), 0.0):
			game.text_draw.f_txt(J.add(game.localization.f_T("En iyi: Gün "), (J.getv(game.j_G, "best") if J.truth(J.getv(game.j_G, "best")) else 1.0)), (float(game.j_W) / float(2.0)), J.add(v_sy, 2.0), J.getv(game.j_P, "au1"), {"align": "c"})
		else:
			game.text_draw.f_txt(J.getv(game.j_TIPS_LOAD, fmod(J.n(floor((float(v_t) / float(8.0)))), J.n(J.getv(game.j_TIPS_LOAD, "length")))), (float(game.j_W) / float(2.0)), J.add(v_sy, 2.0), J.getv(game.j_P, "ui1"), {"align": "c"})
	game.f_langButtons(((float(game.j_W) / float(2.0)) - 86.0), ((game.j_H - J.getv(game.j_VIEW, "bot")) - 38.0))
	game.effects.f_ftDraw()
	return null

# 29. tur: yeni baslik ekrani menusu (HD resimli sahnenin sag su kolonu; rendering/ui/acilis_draw.gd). MANTIK f_drawTitleMenu ile AYNI:
# BASLA / DEVAM ET + YENI OYUN (onayli silme) / mod secici (NORMAL | SERBEST; kilitliyse asma kilit + dokununca ipucu) / SES REKOR BASARIM / TAM EKRAN /
# dil secici / "En iyi: Gun N". Yalniz yerlesim + gorunum degisti. Kumanda sirasi eskisiyle ayni: ana dugme(ler) ILK hedef, sonra mod, simge dugmeleri, dil.
# Eski menu (f_drawTitleMenu) HD olmayan cizim icin (testler, dokular yok) yerinde kalir.
func f_drawTitleMenuYeni(p_t: float) -> void:
	var A: Variant = game.acilis_draw
	var c: Variant = game.draw_context
	var v_hasSave: bool = J.truth(game.f_loadGame())
	if not v_hasSave: yeni_onay = false
	var v_onay: bool = v_hasSave and yeni_onay
	var v_cx: float = A.KOL_CX
	var v_bw: float = A.KOL_W
	var v_bx: float = v_cx - floorf(v_bw / 2.0)
	var v_ms: bool = game.mod_serbest
	var v_acik: bool = game.session_system.f_serbestAcik()
	# dikey yerlesim (mantik px; kolon sagdaki su alani 112..222): kayitsiz [mod][ipucu][BASLA][simgeler], kayitli [mod][DEVAM ET][YENI OYUN][simgeler]
	var y_mod: float = 110.0 if v_hasSave else 116.0
	var y_ana: float = 132.0 if v_hasSave else 148.0
	var y_yeni: float = y_ana + 36.0
	var y_sim: float = 198.0 if v_hasSave else 190.0
	var h_sim: float = 20.0 if v_hasSave else 22.0
	var g: Array
	# ---- ana dugme(ler)
	g = A.f_giris(1)
	c.globalAlpha = g[1]
	if v_hasSave:
		if v_onay:
			# 21. tur (bagimsiz denetim A-03): YENI OYUN kaydi geri alinamaz silerdi: ikinci onay (uyari + VAZGEC / SIL). Kayit yalniz SIL ile silinir.
			var v_uyari: Array = A.f_satirla(str(game.localization.f_T("İLERLEME SİLİNECEK!")), v_bw)
			for i in v_uyari.size():
				game.text_draw.f_txt(v_uyari[i], v_cx + g[0], 126.0 + float(i) * 10.0, "#ff8a7a", {"align": "c", "outline": "#2a0f0b"})
			var v_wv: float = maxf(46.0, float(game.f_textW("VAZGEÇ")) + 16.0)
			var v_ws: float = maxf(46.0, float(game.f_textW("SİL")) + 16.0)
			var v_x1: float = v_cx - floorf((v_wv + 4.0 + v_ws) / 2.0) + g[0]
			if A.f_dugme(v_x1, 150.0, v_wv, 24.0, "VAZGEÇ", "koyu_sade", true):
				J.method(game.j_SFX, "uiBack", [])
				yeni_onay = false
			if A.f_dugme(v_x1 + v_wv + 4.0, 150.0, v_ws, 24.0, "SİL", "kirmizi_sade"):
				J.method(game.j_SFX, "ui", [])
				yeni_onay = false
				game.f_clearSave()
				game.session_system.f_resetProgress()
				game.session_system.f_goIntro()
		else:
			if A.f_dugme(v_bx + g[0], y_ana, v_bw, 32.0, "DEVAM ET", "kirmizi", true):
				J.method(game.j_SFX, "ui", [])
				game.save_system.f_loadAndGo()
			var v_wy: float = minf(v_bw, maxf(104.0, float(game.f_textW("YENİ OYUN")) + 24.0))
			if A.f_dugme(v_cx - floorf(v_wy / 2.0) + g[0], y_yeni, v_wy, 24.0, "YENİ OYUN", "koyu"):
				J.method(game.j_SFX, "ui", [])
				yeni_onay = true
	else:
		if A.f_dugme(v_bx + g[0], y_ana, v_bw, 32.0, "BAŞLA", "kirmizi", true):
			J.method(game.j_SFX, "ui", [])
			game.session_system.f_modBaslat()
	# ---- mod secici (22. tur: NORMAL | SERBEST; borc / icra yok, ayri kayit). Silme onayi sirasinda gizlenir. Ana dugmelerden SONRA: kumanda "ilk hedef" = BASLA / DEVAM ET
	if not v_onay:
		g = A.f_giris(0)
		c.globalAlpha = g[1]
		var v_wn: float = maxf(50.0, float(game.f_textW("NORMAL")) + 18.0)
		var v_wsb: float = maxf(50.0, float(game.f_textW("SERBEST")) + 18.0 + (0.0 if v_acik else 11.0))
		var v_top: float = v_wn + 2.0 + v_wsb
		var v_mx: float = clampf(v_cx - floorf(v_top / 2.0), 338.0, A.KOL_SAG - v_top) + g[0]
		if A.f_dugme(v_mx, y_mod, v_wn, 20.0, "NORMAL", "kirmizi_sade" if not v_ms else "koyu_sade", false, "", v_ms) and v_ms:
			J.method(game.j_SFX, "ui", [])
			game.session_system.f_modSec(false)
		var v_sx: float = v_mx + v_wn + 2.0
		if v_acik:
			if A.f_dugme(v_sx, y_mod, v_wsb, 20.0, "SERBEST", "kirmizi_sade" if v_ms else "koyu_sade", false, "", not v_ms) and not v_ms:
				J.method(game.j_SFX, "ui", [])
				game.session_system.f_modSec(true)
			if v_ms and not v_hasSave:
				game.text_draw.f_txt("borçsuz • icrasız", v_cx + g[0], y_mod + 23.0, "#9ae6a8", {"align": "c", "outline": "#0f2a14", "maxw": 2.0 * (A.KOL_SAG + 3.0 - v_cx)})   # dar kolonda: ekran kenarini asmaz (Almanca 127 px)
		else:
			# 23. tur (kullanici: "serbest mod direkt acik olmasin, hikaye modunu bitince acilsin"): KILITLI. Dugme yerinde durur (yerlesim / kumanda hedefi ayni),
			# soluk + asma kilit; dokununca "bad" sesi + kisa ipucu baloncugu. Kumanda / test hedefi yine "SERBEST" etiketiyle kayitli (yuz etiketsiz cizilir).
			var v_ctl: Variant = game.get("controls")   # kumanda yalniz platform_game'de var (taban oyun testlerinde yok)
			if v_ctl != null: v_ctl.add_target(Rect2(v_sx, y_mod, v_wsb, 20.0), "SERBEST")
			if A.f_dugme(v_sx, y_mod, v_wsb, 20.0, "", "koyu_sade", false, "", true, true):
				J.method(game.j_SFX, "bad", [])
				kilit_ipucu = KILIT_IPUCU_SURE
			A.f_kilitYuz(v_sx, y_mod, v_wsb, 20.0)
			if kilit_ipucu > 0.0:
				f_kilitIpucu(v_sx + floorf(v_wsb / 2.0), y_mod)
				kilit_ipucu = maxf(0.0, kilit_ipucu - (1.0 / 60.0))
	# ---- simge dugmeleri: SES / REKOR / BASARIM (+ masaustunde TAM EKRAN <-> PENCERE)
	g = A.f_giris(3)
	c.globalAlpha = g[1]
	var v_fs: bool = J.truth(game.f_fsOn())
	var v_sim: Array = [["SES", "ses"], ["REKOR", "rekor"], ["BAŞARIM", "basarim"]]
	if not J.truth(game.j_TOUCH): v_sim.append(["PENCERE" if v_fs else "TAM EKRAN", "pencere" if v_fs else "tam"])
	var v_cw := 28.0
	var v_gap := 4.0
	var v_n: int = v_sim.size()
	var v_sx0: float = v_cx - floorf((float(v_n) * v_cw + float(v_n - 1) * v_gap) / 2.0) + g[0]
	var v_ust: String = ""
	for i in v_n:
		var v_ix: float = v_sx0 + float(i) * (v_cw + v_gap)
		if J.truth(game.math_utils.f_inRect(J.getv(game.j_IN, "x"), J.getv(game.j_IN, "y"), v_ix, y_sim, v_cw, h_sim)): v_ust = str(v_sim[i][0])
		if A.f_dugme(v_ix, y_sim, v_cw, h_sim, str(v_sim[i][0]), "koyu_sade", false, str(v_sim[i][1])):
			J.method(game.j_SFX, "ui", [])
			match i:
				0: J.setv(game.j_SESP, "open", true)
				1: J.setv(game.j_STATS, "open", true)
				2: J.setv(game.j_BSP, "open", true)
				_: game.f_fsToggle()
	if v_ust != "" and g[1] >= 0.95:
		game.text_draw.f_txt(v_ust, v_cx, y_sim + h_sim + 3.0, "#fbe9b8", {"align": "c", "outline": "#2a1006"})
	c.globalAlpha = 1.0
	# ---- dil secici (sabit 172 x 34; kumanda hedefleri platform_game.f_langButtons'ta) + alt satir
	game.f_langButtons(((float(game.j_W) / float(2.0)) - 86.0), ((game.j_H - J.getv(game.j_VIEW, "bot")) - 38.0))
	var v_best: Variant = J.getv(game.j_G, "best") if J.truth(J.getv(game.j_G, "best")) else 1.0
	game.text_draw.f_txt(J.add(game.localization.f_T("En iyi: Gün "), v_best), 476.0, 250.0, "#f2d98f", {"align": "r", "outline": "#1a0c06"})
	game.text_draw.f_txt("(c) 2026 AION GAME STUDIO", 5.0, 262.0, "#d8c9a4", {"outline": "#1a0c06"})
	var v_surum: String = str(ProjectSettings.get_setting("application/config/version", ""))
	if v_surum != "": game.text_draw.f_txt("v" + v_surum, 476.0, 262.0, "#d8c9a4", {"align": "r", "outline": "#1a0c06"})
	game.effects.f_ftDraw()

# ui.js:622
func f_drawTitleBasarim(p_t: Variant = null) -> Variant:
	var v_t: Variant = p_t
	if J.truth(J.getv(game.j_BSP, "open")):
		game.achievement_draw.f_drawBasarimPanel(v_t)
	return null

# ui.js:651
func f_drawIntro(p_t: Variant = null) -> Variant:
	var v_k: Variant = null
	var v_sy: Variant = null
	var v_yagmur: Variant = null
	var v_havaVar: Variant = null
	var v_satir: Variant = null
	var v_ph: Variant = null
	var v_y: Variant = null
	var v_cfg: Variant = null
	var v_sy2: Variant = null
	var v_t: Variant = p_t
	game.interface_draw.f_drawShopStatic(v_t, false)
	J.setv(game.j_ctx, "globalAlpha", 0.55)
	game.f_fr(0.0, 0.0, game.j_W, game.j_H, "#140a06")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	v_k = game.math_utils.f_clamp((J.getv(game.j_G, "sceneT") * 2.2), 0.0, 1.0)
	if J.eq(J.getv(game.j_G, "day"), 1.0) and J.truth(J.getv(game.j_G, "serbest")):
		# 22. tur: serbest mod ilk gun karti (borc / baba anlatisi yok)
		v_sy = game.math_utils.f_lerp((-J.n(120.0)), 40.0, game.math_utils.f_easeOutBack(v_k))
		# 27. tur ("her detayina kadar bak"): kart 122 -> 114 px, dugme 104 -> 88: dugme eskiden kartin alt kenarina 2 px kala bitiyor, cercevesiyle birlesiyordu (alt bosluk 10 px)
		game.interface_draw.f_panel(((float(game.j_W) / float(2.0)) - 120.0), v_sy, 240.0, 114.0, "SERBEST MOD")
		game.text_draw.f_txt("Dükkân senin; borç ve icra yok.", (float(game.j_W) / float(2.0)), J.add(v_sy, 16.0), J.getv(game.j_P, "ink"), {"align": "c", "maxw": 216.0})
		game.text_draw.f_txt("Müşterilere servis yap,", (float(game.j_W) / float(2.0)), J.add(v_sy, 40.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		game.text_draw.f_txt("geliştirmeleri al, şube aç;", (float(game.j_W) / float(2.0)), J.add(v_sy, 52.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		game.text_draw.f_txt("en iyi dükkân sende olsun!", (float(game.j_W) / float(2.0)), J.add(v_sy, 64.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		if (J.gt(J.getv(game.j_G, "sceneT"), 0.5) and J.truth(game.f_button(((float(game.j_W) / float(2.0)) - 46.0), J.add(v_sy, 88.0), 92.0, 16.0, "DÜKKÂNI AÇ", "#3f8a4a", true))):
			J.method(game.j_SFX, "bell", [])
			game.f_startDay()
		game.effects.f_psDraw()
		game.effects.f_ftDraw()
		return null
	if J.eq(J.getv(game.j_G, "day"), 1.0):
		v_sy = game.math_utils.f_lerp((-J.n(120.0)), 40.0, game.math_utils.f_easeOutBack(v_k))
		# 27. tur: kart 122 -> 130 px, dugme 104 -> 106: son satirla dugme arasi 5 px, dugmenin altinda 8 px bosluk (eskiden kenara 2 px kala bitiyordu)
		game.interface_draw.f_panel(((float(game.j_W) / float(2.0)) - 120.0), v_sy, 240.0, 130.0, "USTA DÖNER")
		game.text_draw.f_txt("Baban vefat etti.", (float(game.j_W) / float(2.0)), J.add(v_sy, 12.0), J.getv(game.j_P, "ink"), {"align": "c"})
		game.text_draw.f_txt("Dükkân sana kaldı…", (float(game.j_W) / float(2.0)), J.add(v_sy, 24.0), J.getv(game.j_P, "ink"), {"align": "c"})
		game.text_draw.f_txt("ama üzerinde ağır bir borç var:", (float(game.j_W) / float(2.0)), J.add(v_sy, 40.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		game.text_draw.f_txt(J.add("$", game.math_utils.f_fmtMoney(game.j_DEBT_START)), (float(game.j_W) / float(2.0)), J.add(v_sy, 52.0), "#a83a2a", {"align": "c", "sc": 2.0})
		game.text_draw.f_txt("Tezgâhta kazan, dükkânı büyüt,", (float(game.j_W) / float(2.0)), J.add(v_sy, 74.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		game.text_draw.f_txt("şehre şube aç. Borcu kapat,", (float(game.j_W) / float(2.0)), J.add(v_sy, 84.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		game.text_draw.f_txt("babanın dükkânını kurtar!", (float(game.j_W) / float(2.0)), J.add(v_sy, 94.0), J.getv(game.j_P, "ui4"), {"align": "c"})
		if (J.gt(J.getv(game.j_G, "sceneT"), 0.5) and J.truth(game.f_button(((float(game.j_W) / float(2.0)) - 46.0), J.add(v_sy, 106.0), 92.0, 16.0, "DÜKKÂNI AÇ", "#3f8a4a", true))):
			J.method(game.j_SFX, "bell", [])
			game.f_startDay()
		game.effects.f_psDraw()
		game.effects.f_ftDraw()
		return null
	if J.truth(game.progression_system.f_fermanSehri(game.j_G)):
		game.newspaper_draw.f_drawGazete(v_t, v_k)
		return null
	v_yagmur = J.eq(J.getv(game.j_G, "weather"), "rain")
	v_havaVar = ((v_yagmur if J.truth(v_yagmur) else J.eq(J.getv(game.j_G, "weather"), "kar")) if (J.truth(v_yagmur) or J.eq(J.getv(game.j_G, "weather"), "kar")) else J.eq(J.getv(game.j_G, "weather"), "sicak"))
	v_satir = J.add((1.0 if J.truth(v_havaVar) else 0.0), (1.0 if J.truth(J.getv(game.j_G, "macGun")) else 0.0))
	var v_kural: Dictionary = game.city_rules.f_kural(game.j_G)   # 12. tur: oynanan sehrin kurali (systems/city_rules.gd)
	if not v_kural.is_empty(): v_satir = J.add(v_satir, 1.5)
	var v_itb: bool = game.itibar_system.f_satirGoster()   # 17. tur: dukkan itibari satiri (yildizlar + etki)
	if v_itb: v_satir = J.add(v_satir, 0.5)
	v_ph = J.add(84.0, (v_satir * 24.0))
	v_y = game.math_utils.f_lerp((-J.n(60.0)), ((68.0 - ((v_satir - 1.0) * 8.0)) if J.truth(v_satir) else 80.0), game.math_utils.f_easeOutBack(v_k))
	# BIRLESIK (11. tur): hava / mac aciklamasi (TR 250 px, cevirilerde daha
	# uzun) 192 px'lik karttan disari tasiyordu; kart en genis satira gore
	# genisler, yine de sigmayan metin kisaltilir
	var v_acik: Array = []
	if J.truth(v_yagmur): v_acik.append("az müşteri • bol paket sipariş")
	elif J.eq(J.getv(game.j_G, "weather"), "kar"): v_acik.append("seyrek müşteri • sabırlı • bahşiş bol")
	elif J.eq(J.getv(game.j_G, "weather"), "sicak"): v_acik.append("herkes içecek ister • sabır az • ızgara çabuk yakar")
	if J.truth(J.getv(game.j_G, "macGun")): v_acik.append("gün ortasında taraftar akını — acele ederler, bahşiş bol")
	var v_pw := 192.0
	for v_a in v_acik: v_pw = maxf(v_pw, J.n(game.f_textW(v_a)) + 24.0)
	if not v_kural.is_empty():
		# sehir kurali satirlari (baslik / aciklama / prim) kisaltilmadan sigsin: kart en genis satira gore genisler
		v_pw = maxf(v_pw, J.n(game.f_textW(str(game.localization.f_T(str(v_kural.acik))))) + 24.0)
		v_pw = maxf(v_pw, J.n(game.f_textW(str(game.localization.f_T("ŞEHİR KURALI: ")) + str(game.localization.f_T(str(v_kural.ad))))) + 24.0)
		if game.city_rules.f_ziyaretTaban(game.j_G) > 0.0:
			v_pw = maxf(v_pw, J.n(game.f_textW(str(game.localization.f_T("bu şubede çalışırsan geliri %50 artar")))) + 24.0)
	# "Kalan borc: $... • N sube" satiri (Fransizca / Ispanyolcada 192 px'lik karta 1-3 px siğmiyordu): kart bu satira gore de genisler
	if J.gt(J.getv(game.j_G, "debt"), 0.0):
		var v_borcS: String = str(game.localization.f_T("Kalan borç: $")) + str(game.math_utils.f_fmtMoney(J.getv(game.j_G, "debt"))) + (("   •   " + str(J.getv(game.j_G, "branch")) + str(game.localization.f_T(" şube"))) if J.truth(J.getv(game.j_G, "branch")) else "")
		v_pw = maxf(v_pw, J.n(game.f_textW(v_borcS)) + 24.0)
	if v_itb: v_pw = maxf(v_pw, game.itibar_system.f_satirGenislik() + 24.0)
	v_pw = minf(v_pw, float(game.j_W) - 16.0)
	var v_mw := {"align": "c", "maxw": v_pw - 16.0}
	game.interface_draw.f_panel(((float(game.j_W) / float(2.0)) - v_pw / 2.0), v_y, v_pw, v_ph)
	game.text_draw.f_txt(J.add(game.localization.f_T("GÜN "), J.getv(game.j_G, "day")), (float(game.j_W) / float(2.0)), J.add(v_y, 10.0), J.getv(game.j_P, "red1"), {"align": "c", "sc": 2.0})
	v_cfg = game.progression_system.f_dayCfg(J.getv(game.j_G, "day"), game.j_G)
	v_sy2 = J.add(v_y, 34.0)
	game.text_draw.f_txt(J.add(J.add(J.add(game.localization.f_T("Süre: "), game.math_utils.f_fmtTime(J.getv(v_cfg, "len"))), game.localization.f_T("    Yer: ")), J.getv(v_cfg, "slots")), (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), {"align": "c"})
	v_sy2 = J.add(v_sy2, 12.0)
	if J.gt(J.getv(game.j_G, "debt"), 0.0):
		game.text_draw.f_txt(J.add(J.add(game.localization.f_T("Kalan borç: $"), game.math_utils.f_fmtMoney(J.getv(game.j_G, "debt"))), (J.add(J.add("   •   ", J.getv(game.j_G, "branch")), game.localization.f_T(" şube")) if J.truth(J.getv(game.j_G, "branch")) else "")), (float(game.j_W) / float(2.0)), v_sy2, "#a83a2a", {"align": "c"})
	elif J.truth(J.getv(game.j_G, "serbest")):
		game.text_draw.f_txt("borçsuz • icrasız", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ok"), {"align": "c"})   # 22. tur: serbest modda "borc bitti" demesin
	else:
		game.text_draw.f_txt("Borç bitti — dükkân tamamen senin!", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ok"), {"align": "c"})
	v_sy2 = J.add(v_sy2, 12.0)
	if v_itb:
		# 17. tur: itibar satiri = bes yildiz + etki ozeti (musteri / bahsis yuzdesi)
		var v_ix: float = float(game.j_W) / 2.0 - game.itibar_system.f_satirGenislik() / 2.0
		game.itibar_system.f_yildizCiz(v_ix, v_sy2 - 1.0)
		game.text_draw.f_txt(game.itibar_system.f_etkiMetni(), v_ix + game.itibar_system.YILDIZ_SATIR + game.itibar_system.YILDIZ_BOSLUK, v_sy2, J.getv(game.j_P, "ui3"))
		v_sy2 = J.add(v_sy2, 12.0)
	if J.truth(v_yagmur):
		game.text_draw.f_txt("☂ YAĞMURLU GÜN", (float(game.j_W) / float(2.0)), v_sy2, "#2f5f9e", {"align": "c"})
		v_sy2 = J.add(v_sy2, 10.0)
		game.text_draw.f_txt("az müşteri • bol paket sipariş", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), v_mw)
		v_sy2 = J.add(v_sy2, 12.0)
	else:
		if J.eq(J.getv(game.j_G, "weather"), "kar"):
			game.text_draw.f_txt("KARLI GÜN", (float(game.j_W) / float(2.0)), v_sy2, "#2c5d8f", {"align": "c"})
			v_sy2 = J.add(v_sy2, 10.0)
			game.text_draw.f_txt("seyrek müşteri • sabırlı • bahşiş bol", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), v_mw)
			v_sy2 = J.add(v_sy2, 12.0)
		else:
			if J.eq(J.getv(game.j_G, "weather"), "sicak"):
				game.text_draw.f_txt("SICAK DALGASI", (float(game.j_W) / float(2.0)), v_sy2, "#9a4f00", {"align": "c"})
				v_sy2 = J.add(v_sy2, 10.0)
				game.text_draw.f_txt("herkes içecek ister • sabır az • ızgara çabuk yakar", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), v_mw)
				v_sy2 = J.add(v_sy2, 12.0)
	if J.truth(J.getv(game.j_G, "macGun")):
		game.text_draw.f_txt("MAÇ GÜNÜ", (float(game.j_W) / float(2.0)), v_sy2, "#2c7a22", {"align": "c"})
		v_sy2 = J.add(v_sy2, 10.0)
		game.text_draw.f_txt("gün ortasında taraftar akını — acele ederler, bahşiş bol", (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), v_mw)
		v_sy2 = J.add(v_sy2, 12.0)
	if not v_kural.is_empty():
		# 12. tur: oynanan sehrin kurali + ziyaret primi
		game.text_draw.f_txt(str(game.localization.f_T("ŞEHİR KURALI: ")) + str(game.localization.f_T(str(v_kural.ad))), (float(game.j_W) / float(2.0)), v_sy2, "#7a4f00", {"align": "c", "maxw": v_pw - 16.0})
		v_sy2 = J.add(v_sy2, 10.0)
		game.text_draw.f_txt(str(game.localization.f_T(str(v_kural.acik))), (float(game.j_W) / float(2.0)), v_sy2, J.getv(game.j_P, "ui3"), v_mw)
		v_sy2 = J.add(v_sy2, 11.0)
		if game.city_rules.f_ziyaretTaban(game.j_G) > 0.0:
			game.text_draw.f_txt("bu şubede çalışırsan geliri %50 artar", (float(game.j_W) / float(2.0)), v_sy2, "#2c7a22", v_mw)
			v_sy2 = J.add(v_sy2, 12.0)
	if (J.gt(J.getv(game.j_G, "sceneT"), 0.4) and J.truth(game.f_button(((float(game.j_W) / float(2.0)) - 46.0), J.add(v_sy2, 2.0), 92.0, 18.0, "DÜKKÂNI AÇ", "#3f8a4a", true))):
		J.method(game.j_SFX, "bell", [])
		game.f_startDay()
	game.effects.f_psDraw()
	game.effects.f_ftDraw()
	return null

# ui.js:1318
func f_drawDebtFree(p_t: Variant = null) -> Variant:
	var v_C: Variant = null
	var v_k: Variant = null
	var v_yy: Variant = null
	var v_bw: Variant = null
	var v_bx: Variant = null
	var v_px2: Variant = null
	var v_py2: Variant = null
	var v_fx2: Variant = null
	var v_fy2: Variant = null
	var v_t: Variant = p_t
	v_C = J.getv(game.j_G, "celeb")
	J.setv(v_C, "t", J.add(J.getv(v_C, "t"), (float(1.0) / float(60.0))))
	if J.lt(J.getv(v_C, "t"), 0.05):
		J.method(game.j_SFX, "fanfare", [])
		game.effects.f_flash(0.5, "#ffe9a0")
		game.effects.f_shake(4.0)
	J.setv(game.j_ctx, "globalAlpha", 0.72)
	game.f_fr(0.0, 0.0, game.j_W, game.j_H, "#140a06")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	if (J.lt(J.getv(v_C, "t"), 4.5) and J.truth(game.f_chance(0.75))):
		game.effects.f_part({"x": game.math_utils.f_rnd(0.0, game.j_W), "y": (-J.n(4.0)), "vx": game.math_utils.f_rnd((-J.n(26.0)), 26.0), "vy": game.math_utils.f_rnd(24.0, 70.0), "life": 3.4, "col": game.math_utils.f_pick([J.getv(game.j_P, "au0"), J.getv(game.j_P, "au1"), "#e2483a", "#3f8a4a", "#3f6fbd", "#ffffff"]), "g": 26.0, "sz": 2.0, "drag": 0.3})
	v_k = game.math_utils.f_clamp((J.getv(v_C, "t") * 1.6), 0.0, 1.0)
	v_yy = game.math_utils.f_lerp((-J.n(70.0)), 54.0, game.math_utils.f_easeOutBack(v_k))
	if J.ge(J.getv(v_C, "t"), 0.62) and not v_C.get("fx", false):
		v_C["fx"] = true   # kart yerine oturunca iki konfeti patlagi, kartin alt kenarinda (pixelfx, yalniz HD; kayda girmez)
		game.pixelfx.f_oyna("konfeti", float(game.j_W) / 2.0, 54.0 + 116.0)
	v_bw = 300.0
	v_bx = ((float(game.j_W) / float(2.0)) - (float(v_bw) / float(2.0)))
	J.setv(game.j_ctx, "globalAlpha", 0.4)
	game.f_rrect(J.add(v_bx, 3.0), J.add(v_yy, 4.0), v_bw, 116.0, 5.0, "#000")
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.f_rrect(v_bx, v_yy, v_bw, 116.0, 5.0, "#8e1c14")
	game.f_rrect(J.add(v_bx, 2.0), J.add(v_yy, 2.0), (v_bw - 4.0), 112.0, 4.0, J.getv(game.j_P, "ui0"))
	game.f_rrectOut(v_bx, v_yy, v_bw, 116.0, 5.0, J.getv(game.j_P, "au2"))
	J.setv(game.j_ctx, "globalAlpha", J.add(0.35, (0.3 * sin((v_t * 5.0)))))
	game.f_rrectOut((v_bx - 2.0), (v_yy - 2.0), J.add(v_bw, 4.0), 120.0, 6.0, J.getv(game.j_P, "au0"))
	J.setv(game.j_ctx, "globalAlpha", 1.0)
	game.text_draw.f_txt("BORÇ BİTTİ!", (float(game.j_W) / float(2.0)), J.add(v_yy, 12.0), J.getv(game.j_P, "red1"), {"align": "c", "sc": 2.0, "shadow": 1.0})
	if J.gt(J.getv(v_C, "t"), 0.5):
		game.text_draw.f_txt("Babanın borcunu son kuruşuna kadar ödedin.", (float(game.j_W) / float(2.0)), J.add(v_yy, 40.0), J.getv(game.j_P, "ink"), {"align": "c"})
	if J.gt(J.getv(v_C, "t"), 0.9):
		game.text_draw.f_txt("Dükkân artık tamamen senin.", (float(game.j_W) / float(2.0)), J.add(v_yy, 52.0), J.getv(game.j_P, "ink"), {"align": "c"})
	if J.gt(J.getv(v_C, "t"), 1.3):
		game.text_draw.f_txt(J.add("$", game.math_utils.f_fmtMoney(game.j_DEBT_START)), (float(game.j_W) / float(2.0)), J.add(v_yy, 66.0), J.getv(game.j_P, "ok"), {"align": "c", "sc": 1.0})
		game.text_draw.f_txt("ödendi", (float(game.j_W) / float(2.0)), J.add(v_yy, 80.0), J.getv(game.j_P, "ui3"), {"align": "c"})
	if J.gt(J.getv(v_C, "t"), 1.7):
		v_px2 = ((float(game.j_W) / float(2.0)) - 128.0)
		# 23. tur: portre eskiden metin satirlarinin yaninda (y+34) duruyordu; EN / DE / FR / ES / PT'de ilk iki satir portrenin altina giriyordu
		# (satirlar 215-261 px, portre bosluğu 238 px). Satirlar y+40 / y+52'de; portre onlarin ALTINA (y+62), DEVAM ET dugmesinin soluna indi
		v_py2 = J.add(v_yy, 62.0)
		game.f_rrect(v_px2, v_py2, 34.0, 40.0, 2.0, "#6d4a22")
		game.f_rrect(J.add(v_px2, 2.0), J.add(v_py2, 2.0), 30.0, 36.0, 2.0, "#c9a06a")
		game.f_rrect(J.add(v_px2, 3.0), J.add(v_py2, 3.0), 28.0, 28.0, 1.0, "#8aa8b8")
		v_fx2 = J.add(v_px2, 17.0)
		v_fy2 = J.add(v_py2, 20.0)
		game.f_ell(v_fx2, v_fy2, 7.0, 8.0, "#f0bd8a")
		game.f_fr((v_fx2 - 8.0), J.add(v_fy2, 6.0), 16.0, 8.0, "#c33c2c")
		game.f_fr((v_fx2 - 6.0), (v_fy2 - 9.0), 13.0, 6.0, J.getv(game.j_P, "red2"))
		game.f_fr((v_fx2 - 5.0), (v_fy2 - 9.0), 11.0, 5.0, J.getv(game.j_P, "red1"))
		game.f_fr((v_fx2 - 5.0), J.add(v_fy2, 2.0), 11.0, 2.0, "#efefe9")
		game.f_fr((v_fx2 - 4.0), (v_fy2 - 2.0), 3.0, 2.0, "#2b2018")
		game.f_fr(J.add(v_fx2, 2.0), (v_fy2 - 2.0), 3.0, 2.0, "#2b2018")
		game.text_draw.f_txt("BABA", J.add(v_px2, 17.0), J.add(v_py2, 32.0), "#5a3a1e", {"align": "c"})
		if J.truth(game.f_chance(0.1)):
			game.effects.f_part({"x": J.add(v_px2, game.math_utils.f_rnd(0.0, 34.0)), "y": J.add(v_py2, game.math_utils.f_rnd(0.0, 40.0)), "vx": game.math_utils.f_rnd((-J.n(8.0)), 8.0), "vy": game.math_utils.f_rnd((-J.n(18.0)), (-J.n(6.0))), "life": 0.8, "col": J.getv(game.j_P, "au0"), "g": (-J.n(6.0)), "sz": 1.0, "type": "star"})
	# 23. tur: hikaye bitti -> SERBEST MOD kilidi acildi (yalniz bu oturumda YENI acildiysa duyurulur; DEVAM ET'ten once gorunur, atlanamaz)
	if game.serbest_yeni and J.gt(J.getv(v_C, "t"), 2.0):
		var v_ka: float = clampf((float(J.getv(v_C, "t")) - 2.0) / 0.5, 0.0, 1.0)
		var v_dw: float = maxf(float(game.f_textW("SERBEST MOD AÇILDI")), float(game.f_textW("Başlık ekranından seçebilirsin."))) + 24.0
		J.setv(game.j_ctx, "globalAlpha", 0.72 * v_ka)
		game.f_rrect((float(game.j_W) / float(2.0)) - v_dw / 2.0, J.add(v_yy, 120.0), v_dw, 30.0, 4.0, "#140a06")   # arka plan (dukkan sahnesi karisik): okunurluk icin koyu zemin
		J.setv(game.j_ctx, "globalAlpha", v_ka)
		game.text_draw.f_txt("SERBEST MOD AÇILDI", (float(game.j_W) / float(2.0)), J.add(v_yy, 125.0), J.getv(game.j_P, "ok"), {"align": "c", "shadow": 1.0})
		game.text_draw.f_txt("Başlık ekranından seçebilirsin.", (float(game.j_W) / float(2.0)), J.add(v_yy, 138.0), "#e0d2b8", {"align": "c"})
		J.setv(game.j_ctx, "globalAlpha", 1.0)
	if (J.gt(J.getv(v_C, "t"), 2.4) and J.truth(game.f_button(((float(game.j_W) / float(2.0)) - 52.0), J.add(v_yy, 92.0), 104.0, 18.0, "DEVAM ET", "#3f8a4a", true))):
		J.setv(game.j_G, "celeb", null)
		game.serbest_yeni = false
		J.method(game.j_SFX, "ui", [])
		# BIRLESIK (6. tur): kutlamadan sonra kapanis hikayesi
		game.story_draw.f_epiStart()
	game.effects.f_psDraw()
	game.effects.f_ftDraw()
	return null

