# The cross-platform entry point. Gameplay/art remain in the inherited scripts.
extends "res://scripts/order_flow.gd"
const DeviceInput = preload("res://scripts/device_input.gd")
const StationActions = preload("res://scripts/station_actions.gd")
signal settings_requested
var controls: RefCounted
var stations: RefCounted
var external_input := false
var overlay_open := false
var cut_marks: Array[Dictionary] = []
# 19. tur: doner kesme animasyonu cilasi (kullanici: "bütün dönerin kesme animasyonunu daha iyi yap, iyileştir"). SALT GORSEL: kesme kurali,
# hizi, stok ve oyunun rastgele sayi dizisi aynen kalir; parcaciklar kendi deterministik sayacini (fx_rnd) kullanir. Kaydedilmez.
const FX_TAVAN := 48            # ayni anda en cok parcacik (buhar / yag kivilcimi / kirinti)
const ITME_SURE := 0.16         # her kesiste bicagin doneri "itme" suresi (sn)
const ITME_PX := 2.5            # itme mesafesi (mantik px)
const EGIM_MAX := 0.24          # bicak egimi siniri (radyan, ~14 derece)
const EGIM_KATSAYI := 0.0009    # dikey hiz (px/sn) -> egim (radyan)
const EGIM_ESIK := 0.03         # bunun altinda bicak egimsiz (piksel-net) cizilir
# 20. tur: DONERIN TAMAMINI SOYMA animasyonu. Kullanici (19. turdan sonra, bicagin yukaridan asagi gectigi yeri isaretleyerek): "olmamis, kesme guzel
# degil, butun doneri kesme animasyonu kotu". Eski animasyon: bicak koninin YANINDAN hicbir seye degmeden suzuluyordu, ustune soluk cizgi, cubuk gibi
# dilimler, bicakla ilgisiz kivilcimlar biniyordu. Yeni animasyon TEK sey anlatir: bicak donerin YUZEYINE degerek gezer, GECTIGI yerde taze kesim
# yuzu acilir (kon shader'i: "kesim bandi") ve zamanla kapanir, yuzeyden kivrik et seritleri SOYULUR ve tepsiye ucar. Salt gorsel.
const KESIM_DERIN := 5.0        # taze yuzun en derin yeri (mantik px)
const KESIM_IYILESME := 0.34    # bir satirin taze yuzunun kapanma suresi (sn)
const KESIM_SUPURME := 0.30     # bicak gorunmeyen kesimde (otomatik kesici, kisayol) bicagin tum doner boyunca suzulme suresi (sn)
const KESIM_YOL := 0.10         # oyuncu bicagi: yol zaten alinmis; taze yuz bu surede acilir (sn)
const KESIM_UZUNLUK := 64.0     # oyuncu bicagi: taze yuzun tipik uzunlugu (hareket yonunde, bicagin ucuna kadar; mantik px)
const SERIT_ARALIK := 0.05      # oyuncu bicagi: uc serit bicak ucundan bu aralikla (sn) soyulur
var kesimler: Array[Dictionary] = []     # canli kesimler (en fazla 2): {ty0, ty1, t, sure, yon, derin, iyilesme, supurme, emit}
var kesim_bantlari: Array = []           # kon shader'ina giden bant listesi (remake_gorsel.f_sisHD okur)
var kesim_yon := 1.0                     # bicagin son dikey hareket yonu (+1 asagi)
var _yuk_img: Image = null
var _yuk_denendi := false
var cut_fx: Array[Dictionary] = []
var bicak_aci := 0.0            # yumusatilmis bicak egimi (radyan; + saat yonu)
var bicak_son_y := -1.0
var fx_sayac := 0
var spit_titresim := 0.0        # kesisten hemen sonra koninin kisa yatay titremesi (HD kon golgelendiricisi okur: remake_gorsel.f_sisHD)
var cut_hold_active := false
var cut_hold_elapsed := 0.0
var mouse_cut_point := Vector2.INF
var mouse_cut_contact := false
var mouse_cut_pending := 0.0
var mouse_cut_travel := 0.0
var mouse_in_game := true

func reset_mouse_cut() -> void:
	mouse_cut_point = Vector2.INF
	mouse_cut_contact = false
	mouse_cut_pending = 0.0
	mouse_cut_travel = 0.0

func mouse_cut_rect() -> Rect2:
	var s: Dictionary = j_ST.spit
	return Rect2(s.x,s.y,s.w,s.h)

func mouse_cut_contains(point: Vector2) -> bool:
	var area := mouse_cut_rect()
	if area.has_point(point): return true
	# Keep an established stroke attached at the edge, but never steal a
	# neighboring station. A fresh entry still starts on the spit itself.
	if not mouse_cut_contact or not area.grow_individual(6,9,8,10).has_point(point): return false
	for key in ["uncle","phone","bread","meat"]:
		var s: Dictionary = j_ST[key]
		if Rect2(s.x,s.y,s.w,s.h).has_point(point): return false
	return true

func record_mouse_cut(point: Vector2) -> void:
	mouse_in_game = true
	if not can_manual_cut(): reset_mouse_cut(); return
	var inside := mouse_cut_contains(point)
	if inside and mouse_cut_contact and mouse_cut_point.is_finite():
		# Accumulate the complete event path: an out-and-back stroke between
		# two rendered frames must not cancel itself out.
		mouse_cut_pending += mouse_cut_point.distance_to(point)
	elif not inside:
		mouse_cut_pending = 0.0
		mouse_cut_travel = 0.0
	mouse_cut_contact = inside
	mouse_cut_point = point

func mouse_cut_distance() -> float:
	return maxf(8.0,float(J.method(j_TUN,"shaveDist",[j_G]))*0.12)

func f_hitST(key: Variant = null) -> Variant:
	if key == "spit" and controls != null and controls.mode == "mouse":
		return mouse_in_game and can_manual_cut() and mouse_cut_contains(Vector2(j_IN.x,j_IN.y))
	return super.f_hitST(key)

func can_manual_cut() -> bool:
	if kitchen.active and (kitchen.idx!=0 or kitchen.turn>0.0): return false
	if j_G == null or j_G.scene != "play" or suspended or overlay_open: return false
	# 19. tur (kullanici: "dönere tıklayamıyorum, olmuyor"): fare ile ACIK depo kesmeyi engellemez (depo paneli sagda, doner solda; eskiden
	# depoyu acik birakinca doner SESSIZCE kesilmiyordu). Kumanda / klavye kisayolunda ve dokunmada acik depo yine engeller.
	var depo_engeller: bool = j_G.crate.open and not (controls != null and controls.mode == "mouse")
	if J.truth(j_G.get("hand")) or J.truth(j_G.get("drag")) or depo_engeller or J.truth(debug_draw.f_testPanelOpen()): return false
	for panel in [j_CUSTOM, j_PAYP, j_BRP, j_SESP, j_STATS, j_BSP, j_TARIFP]:
		if panel.get("open", false): return false
	return j_G.shave is Dictionary

func f_startDay() -> Variant:
	reset_mouse_cut()
	if stations != null: stations.reset()
	cut_marks.clear()
	# 20. tur: yeni gun onceki gunun yarim kalmis kesim bandi / parcaciklarini tasimaz (bunlar yalniz oyun sahnesinde ilerler)
	kesimler.clear()
	kesim_bantlari = []
	cut_fx.clear()
	cut_hold_active = false
	cut_hold_elapsed = 0
	if controls != null: controls.release_all()
	var result: Variant = super.f_startDay()
	if stations != null: stations.refresh()
	return result

func f_activeWrap(predicate: Variant = null) -> Variant:
	if stations != null and stations.recipe_board >= 0:
		return j_G.boards[stations.recipe_board]
	return super.f_activeWrap(predicate)

func f_updateCut(dt: Variant = null) -> Variant:
	if stations == null or stations.holding.get("id", "") != "chop": return super.f_updateCut(dt)
	var pointer_before := Vector2(j_IN.x,j_IN.y)
	var down_before: bool = j_IN.down
	pointer(Vector2(j_ST.cut.x+20,j_ST.cut.y+20))
	j_IN.down = true
	var result: Variant = super.f_updateCut(dt)
	j_IN.down = down_before
	pointer(pointer_before)
	return result

func f_drawPause(time: Variant = null) -> Variant:
	f_drawPlay(time)
	if j_BSP.open: achievement_draw.f_drawBasarimPanel(time); return null
	if j_STATS.open: achievement_draw.f_drawStatsPanel(time); return null
	if j_SESP.open: settings_draw.f_drawSesPanel(time); return null
	modal_fx.f_dim(0.62, "#140a06")   # karartma yumusak acilir / kapanir (rendering/ui/modal_fx.gd)
	modal_fx.f_basla("mola")
	interface_draw.f_panel(170,46,140,166,"MOLA")
	if ana_menu_onay:
		# 24. tur: ANA MENU gunun ortasindan cikis = o gun SAYILMAZ (kayit gunun basinda): kazara basmaya karsi onay
		var cx: float = 240.0
		text_draw.f_txt("DİKKAT!", cx, 68.0, j_P.red1, {"align": "c", "sc": 2.0})
		text_draw.f_txt("Çıkarsan bu gün", cx, 96.0, j_P.ink, {"align": "c"})
		text_draw.f_txt("sayılmaz; devam edince", cx, 108.0, j_P.ink, {"align": "c"})
		text_draw.f_txt("gün baştan başlar.", cx, 120.0, j_P.ink, {"align": "c"})
		if f_button(177,160,62,24,"VAZGEÇ","#3f8a4a",true):
			J.method(j_SFX, "uiBack", [])
			ana_menu_onay = false
		if f_button(241,160,62,24,"ÇIK","#8a4a4a"):
			ana_menu_onay = false
			session_system.f_gunuAt()   # yarim gun atilir: bellek son kayit noktasindan kurulur
			j_G.scene = "title"
		modal_fx.f_bitir()
		return null
	if f_button(190,66,100,20,"DEVAM ET","#3f8a4a",true): j_G.scene = "play"
	if f_button(190,90,100,20,"SES AYARLARI","#3f6fbd"): j_SESP.open = true
	if f_button(190,114,100,20,localization.cift("KONTROLLER","CONTROLS"),"#86633e"):
		controls.help_requested.emit()
	if f_button(190,138,100,20,localization.cift("EKRAN","DISPLAY"),"#7a5aa0"):
		settings_requested.emit()
	if f_button(190,162,48,20,"REKOR","#3f6fbd"): j_STATS.open = true
	if f_button(242,162,48,20,"BAŞARIM","#b0862a"): j_BSP.open = true
	if f_button(190,186,100,20,"ANA MENÜ","#8a4a4a"):
		ana_menu_onay = true   # gunun ortasi: onay iste (yarim gun sayilmaz)
	modal_fx.f_bitir()
	return null

func f_drawHoverHint(time: Variant = null) -> Variant:
	if controls != null and controls.station_mode():
		# Reuse original transient messages, but suppress the duplicate mouse tooltip.
		var touch_before: bool = j_TOUCH
		var down_before: bool = j_IN.down
		j_TOUCH = true
		j_IN.down = false
		var result: Variant = super.f_drawHoverHint(time)
		j_TOUCH = touch_before
		j_IN.down = down_before
		return result
	return super.f_drawHoverHint(time)

func f_drawCursor(x: Variant = null, y: Variant = null, mode: Variant = null, held_item: Variant = null, time: Variant = null) -> Variant:
	if controls != null and controls.mode == "mouse" and not mouse_in_game: return null
	if controls != null and controls.station_mode() and not J.truth(held_item): return null
	return super.f_drawCursor(x,y,mode,held_item,time)

# BIRLESIK (6. tur, madde 13): dukkanda alinanlar gunun ilk saniyelerinde
const YENI_SURE := 6.0
func yeni_alim_ciz(time: Variant) -> void:
	var T := float(J.n(time))
	if j_G.get("yeniAlim") is Array and not (j_G.yeniAlim as Array).is_empty() and J.eq(j_G.scene, "play"):
		j_G.yeniGoster = {"liste": j_G.yeniAlim, "bas": T}
		j_G.yeniAlim = []
	var Y: Variant = j_G.get("yeniGoster")
	if not (Y is Dictionary): return
	var gecen := T - float(Y.bas)
	if gecen < 0.0 or gecen > YENI_SURE:
		j_G.yeniGoster = null
		return
	var a := clampf(gecen / 0.3, 0.0, 1.0) * clampf((YENI_SURE - gecen) / 0.8, 0.0, 1.0)
	var liste: Array = Y.liste
	var goruldu := {}
	for e in liste:
		var st: Variant = (j_ST as Dictionary).get(e.st)
		if not (st is Dictionary) or goruldu.has(e.st): continue
		goruldu[e.st] = true
		j_ctx.globalAlpha = a * (0.5 + 0.4 * sin(T * 7.0))
		f_rrectOut(float(st.x) - 2.0, float(st.y) - 2.0, float(st.w) + 4.0, float(st.h) + 4.0, 3.0, "#ffd75e")
		f_rrectOut(float(st.x) - 3.0, float(st.y) - 3.0, float(st.w) + 6.0, float(st.h) + 6.0, 4.0, "#fff2b0")
	j_ctx.globalAlpha = a
	var satirlar: Array = []
	for e in liste.slice(0, 3):
		satirlar.append(str(e.ad) + ("  " + str(e.ozet) if str(e.ozet) != "" else ""))
	if liste.size() > 3: satirlar.append("+%d" % (liste.size() - 3))
	var gen := 0.0
	for s in satirlar: gen = maxf(gen, float(J.n(f_textW(s))))
	gen += 38.0
	var x := floorf(240.0 - gen / 2.0)
	var y := float(J.n(j_VIEW.top)) + 26.0
	var h := 6.0 + satirlar.size() * 11.0
	f_rrect(x, y, gen, h, 3.0, "rgba(20,14,12,.9)")
	f_rrectOut(x, y, gen, h, 3.0, "#b08a3a")
	f_rrect(x + 4.0, y + 4.0, 26.0, 9.0, 2.0, "#3f8a4a")
	text_draw.f_txt("YENİ", x + 17.0, y + 5.0, "#fff2b0", {"align": "c"})
	for i in satirlar.size():
		text_draw.f_txt(satirlar[i], x + 34.0, y + 5.0 + i * 11.0, j_P.ui0)
	j_ctx.globalAlpha = 1.0

func f_drawPlay(time: Variant = null) -> Variant:
	if kitchen.active:
		kitchen.draw(time)
		return null
	return draw_original_play(time)

func draw_original_play(time: Variant = null) -> Variant:
	var result: Variant = super.f_drawPlay(time)
	yeni_alim_ciz(time)
	# Draw after the receipt, counter, flying food and other world objects.
	draw_cut_blade(time)
	if controls != null and controls.mode == "touch" and J.truth(j_G.hand):
		# Keep picked-up food visible above the finger until it is served/returned.
		var pos:=Vector2(clampf(float(j_IN.x),20,460),clampf(float(j_IN.y)-20,45,237))
		if kitchen.active and pos.y<145:
			# The four receipts must remain legible if a delivery misses.
			pos=Vector2(240,206)
		food_draw.f_drawItem(j_G.hand,pos.x,pos.y,time)
	if controls != null and controls.draw_sauce_picker(): return result
	if stations == null or not stations.available() or controls.mode == "mouse" or controls.quick_cut_active: return result
	if controls.mode != "touch" and not controls.station_mode(): return result
	var target: Dictionary = stations.target()
	if target.is_empty() or target.id == "spit": return result
	var r: Rect2 = target.rect.grow(1)
	j_ctx.save()
	# Small pixel brackets leave the object, food and animations unobstructed.
	for corner in [r.position,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y),r.end]:
		var dx := 1.0 if corner.x == r.position.x else -1.0
		var dy := 1.0 if corner.y == r.position.y else -1.0
		f_fr(minf(corner.x,corner.x+dx*5),corner.y,6,1,"#ffe6a3")
		f_fr(corner.x,minf(corner.y,corner.y+dy*5),1,6,"#ffe6a3")
	if target.group == "ingredient" and int(stations.tun("boards")) > 1:
		var bx: float = wrap_system.f_boardCX(j_G.act)
		text_draw.f_txt(str(int(j_G.act)+1),bx,j_ST.board.y+2,"#ffe6a3",{"align":"c","outline":true})
	var a: Dictionary = stations.primary()
	if not a.is_empty() and controls.mode != "touch" and stations.hint_time > 0:
		var label: String = stations.prompt()
		var width: float = f_textW(label)+21
		var x := clampf(r.get_center().x-width/2,2,478-width)
		var y := maxf(32,r.position.y-15)
		var color := "#ffe6a3" if a.enabled else "#ab9b88"
		f_rrect(x,y,width,12,2,"#241a12")
		f_ring(x+7,y+6,4,color)
		var glyph := "A" if controls.mode == "controller" else "E"
		# A cross glyph is used for PlayStation pads; keyboard uses a return arrow.
		var pad_name := Input.get_joy_name(controls.device).to_lower() if controls.device >= 0 else ""
		if "sony" in pad_name or "playstation" in pad_name or "dualsense" in pad_name or "dualshock" in pad_name: glyph = "X"
		if controls.mode == "keyboard": glyph = ">"
		text_draw.f_txt(glyph,x+7,y+3,color,{"align":"c"})
		text_draw.f_txt(label,x+15,y+3,color)
		if a.hold: f_fr(x+15,y+10,width-18,1,color)
	if not stations.holding.is_empty() and stations.holding.id in ["roll","paper","chop","discard"]:
		var progress: float = j_G.cut.prog if stations.holding.id == "chop" else stations.holding.time / (stations.DISCARD_HOLD if stations.holding.id == "discard" else (0.28 if stations.holding.id == "roll" else float(stations.tun("paperTime"))))
		counter_draw.f_bar(r.get_center().x-18,r.end.y-5,36,4,clampf(progress,0,1),"#ffe6a3")
	j_ctx.restore()
	return result

# 19. tur: elde urun varken doner uzerinde fare gezdirilirse nedenini soyle (eskiden imlec bicak olmuyor, hicbir sey de yazmiyordu)
var el_ipucu_nokta := Vector2.INF
func el_dolu_ipucu() -> void:
	if controls == null or controls.mode != "mouse" or not mouse_in_game or j_G.scene != "play" or suspended or overlay_open: return
	var p := Vector2(float(j_IN.x), float(j_IN.y))
	var oynadi: bool = el_ipucu_nokta.is_finite() and p.distance_to(el_ipucu_nokta) > 4.0
	el_ipucu_nokta = p
	if not J.truth(j_G.get("hand")) or J.truth(j_G.get("drag")) or not oynadi or not mouse_cut_rect().has_point(p): return
	if float(j_G.get("hintT", 0.0)) > 0.0: return
	session_system.f_say("Elin dolu — kesmek için önce bırak")

# ---------------------------------------------------------------- kesme animasyonu: yardimcilar (salt gorsel)
# deterministik 0..1 sahte rastgele: oyunun rastgele ureticisine (random_unit) DOKUNMAZ, bot / test dizileri degismez
func fx_rnd() -> float:
	fx_sayac += 1
	return fposmod(sin(float(fx_sayac) * 12.9898 + 78.233) * 43758.5453, 1.0)

func fx_aralik(a: float, b: float) -> float:
	return a + (b - a) * fx_rnd()

# kesisten sonraki ITME_SURE icinde 0 -> ITME_PX -> 0 (yumusak): bicak doneri iter
func bicak_itme() -> float:
	if cut_marks.is_empty(): return 0.0
	var yas: float = float(cut_marks.back().age)
	if yas >= ITME_SURE or yas < 0.0: return 0.0
	return ITME_PX * sin(PI * yas / ITME_SURE)

# dikey hiza (px/sn) gore bicak egimi: asagi cekerken sap onde gider, uc etin direncinden geride kalir (aci < 0: sap uctan ASAGIDA);
# yukari cekerken tersi. Sinir EGIM_MAX (~14 derece): hareket hissi, bicagi okunmaz yapmaz.
static func egim_hedefi(vy: float) -> float:
	return clampf(-vy * EGIM_KATSAYI, -EGIM_MAX, EGIM_MAX)

# ---------------------------------------------------------------- koni geometrisi (kon shader'i ve spit_draw ile ayni)
func koni_geo() -> Dictionary:
	var sp: Dictionary = j_G.spit
	var kutle := clampf(float(J.n(sp.get("mass", 1.0))), 0.0, 1.0)
	var ust := float(j_LAY.spit.top)
	var h0 := float(j_LAY.spit.bot) - ust
	return {"cx": float(j_LAY.spit.cx), "top": ust + floorf((1.0 - kutle) * 10.0 + 0.5), "h": h0 - floorf((1.0 - kutle) * 18.0 + 0.5), "olcek": 0.45 + 0.55 * kutle}

# kon yuzeyinin yukseklik haritasi (kon shader'inin okudugu ayni doku): silüetin donusle birlikte oynayan sol kenari icin
func yuk_ornek(u: float, v: float) -> float:
	if _yuk_img == null and not _yuk_denendi:
		_yuk_denendi = true
		var yol := "res://assets/remake/sis/sis_yukseklik.png"
		if ResourceLoader.exists(yol):
			var tex: Texture2D = load(yol)
			if tex != null: _yuk_img = tex.get_image()
	if _yuk_img == null: return 0.5
	var w := _yuk_img.get_width()
	var h := _yuk_img.get_height()
	return _yuk_img.get_pixel(clampi(int(floorf(fposmod(u, 1.0) * float(w))), 0, w - 1), clampi(int(floorf(clampf(v, 0.0, 0.999) * float(h))), 0, h - 1)).r

# donerin sol (silinmemis) kenari: kon shader'indaki silüet formulunun ayni (profil + donusle oynayan yuzey yuksekligi)
func koni_sol_x(y: float) -> float:
	var g := koni_geo()
	var ty := clampf((y - float(g.top)) / float(g.h), 0.02, 0.98)
	var r0 := 19.0 * float(g.olcek) * float(f_coneProfile(ty))
	var donus := fposmod(float(J.n(j_G.spit.get("rot", 0.0))), TAU)
	var hl := (yuk_ornek((-PI * 0.5 + donus) / TAU, ty) - 0.5) * 3.0
	return float(g.cx) - maxf(0.5, r0 + 0.9 * hl * (r0 / 19.0))

# ---------------------------------------------------------------- kesim bandi (taze kesim yuzu)
# bir kesimin ty satirindaki (0..1) taze yuz derinligi: shaders/sis.gdshader'daki bant_kes ile AYNI formul
func kesim_derin(k: Dictionary, ty: float) -> float:
	var aralik := maxf(float(k.ty1) - float(k.ty0), 0.001)
	var s := (ty - float(k.ty0)) / aralik
	if float(k.yon) < 0.0: s = 1.0 - s
	if s < 0.0 or s > 1.0: return 0.0
	var gecis := float(k.t) - s * float(k.sure)      # bicak bu satirdan gececeli ne kadar oldu
	if gecis < 0.0: return 0.0                       # bicak henuz gelmedi
	var f := clampf(1.0 - gecis / float(k.iyilesme), 0.0, 1.0)
	return float(k.derin) * f * (0.35 + 0.65 * sin(s * PI))

# y (mantik px) satirinin guncel taze yuz derinligi (tum canli kesimlerin en derini; shader gibi tam piksele yuvarlanir)
func kesim_derin_y(y: float) -> float:
	var g := koni_geo()
	var ty := (y - float(g.top)) / float(g.h)
	var d := 0.0
	for k in kesimler: d = maxf(d, kesim_derin(k, ty))
	return floorf(d + 0.5)

# yeni kesim: gorunen oyuncu bicagi varsa (fare / basili tutma) taze yuz BICAGIN ucuna kadar KESIM_UZUNLUK boyunca ve kisa surede acilir;
# yoksa (otomatik kesici, kisayol) bicak tum doner boyunca yukaridan asagi suzulur ve yuz arkasindan acilir
func kesim_baslat(gorunur: bool) -> Dictionary:
	var g := koni_geo()
	var ust := float(g.top)
	var h := float(g.h)
	var k: Dictionary
	if gorunur:
		var y := bicak_y()
		var yon := kesim_yon
		var y_bas := y - yon * KESIM_UZUNLUK
		var ya := clampf(minf(y_bas, y), ust + 5.0, ust + h - 10.0)
		var yb := clampf(maxf(y_bas, y), ust + 5.0, ust + h - 10.0)
		# (en ustte asagi / en altta yukari cekiste bicagin arkasinda yer kalmaz: yuz kisa kalir; bicagin ONUNDE yuz acilmaz)
		k = {"ty0": (ya - ust) / h, "ty1": (yb - ust) / h, "t": KESIM_YOL, "sure": KESIM_YOL, "yon": yon, "supurme": false}
	else:
		k = {"ty0": 8.0 / h, "ty1": (h - 14.0) / h, "t": 0.0, "sure": KESIM_SUPURME, "yon": 1.0, "supurme": true}
	k["derin"] = KESIM_DERIN
	k["iyilesme"] = KESIM_IYILESME
	k["emit"] = 0.0
	kesimler.append(k)
	while kesimler.size() > 2: kesimler.pop_front()
	kesim_bantlari_guncelle()
	return k

func kesim_bantlari_guncelle() -> void:
	kesim_bantlari = []
	for k in kesimler:
		kesim_bantlari.append({"ty0": k.ty0, "ty1": k.ty1, "t": k.t, "sure": k.sure, "derin": k.derin, "iyilesme": k.iyilesme, "yon": k.yon})

# suzulen bicagin (bicak gorunmeyen kesimler) o anki y'si: tum yol boyunca sabit hiz (shader'daki bant gecisi ile ayni)
func kesim_supurme_y(k: Dictionary) -> float:
	var g := koni_geo()
	var u := clampf(float(k.t) / float(k.sure), 0.0, 1.0)
	var ya := float(g.top) + float(k.ty0) * float(g.h)
	var yb := float(g.top) + float(k.ty1) * float(g.h)
	return lerpf(ya, yb, u) if float(k.yon) >= 0.0 else lerpf(yb, ya, u)

func kesim_guncelle(dt: float) -> void:
	if kesimler.is_empty():
		if not kesim_bantlari.is_empty(): kesim_bantlari = []
		return
	for k in kesimler:
		k.t = float(k.t) + dt
		if bool(k.supurme) and float(k.t) < float(k.sure):
			k.emit = float(k.emit) + dt
			if float(k.emit) >= 0.045:
				k.emit = 0.0
				var y := kesim_supurme_y(k)
				fx_kivilcim(koni_sol_x(y) + kesim_derin_y(y), y)
	kesimler.assign(kesimler.filter(func(k: Dictionary) -> bool: return float(k.t) < float(k.sure) + float(k.iyilesme) + 0.05))
	kesim_bantlari_guncelle()

# ---------------------------------------------------------------- parcaciklar (buhar / yag kivilcimi / kirinti)
func fx_ekle(p: Dictionary) -> void:
	p["yas"] = 0.0
	cut_fx.append(p)
	while cut_fx.size() > FX_TAVAN: cut_fx.pop_front()

# oyuncu bicagi bir kesim yapti: buhar taze yuzun ustunden (bicagin arkasi), kivilcim ve kirinti bicagin ucundan DISARI (sola) ve yukari
func fx_kes(x: float, y: float, yon: float = 1.0) -> void:
	for i in 3:
		fx_ekle({"k": 0, "x": x + fx_aralik(0.0, 3.0), "y": y - yon * fx_aralik(0.0, KESIM_UZUNLUK * 0.8) - 2.0, "vx": fx_aralik(-5.0, 1.0), "vy": -fx_aralik(10.0, 20.0), "omur": fx_aralik(0.8, 1.2), "g": -4.0})
	for i in 4:
		fx_ekle({"k": 1, "x": x - fx_aralik(0.0, 2.0), "y": y + fx_aralik(-2.0, 2.0), "vx": -fx_aralik(10.0, 40.0), "vy": -fx_aralik(6.0, 32.0), "omur": fx_aralik(0.22, 0.42), "g": 300.0})
	for i in 3:
		fx_ekle({"k": 2, "x": x - fx_aralik(0.0, 2.0), "y": y + fx_aralik(-1.0, 3.0), "vx": -fx_aralik(4.0, 22.0), "vy": -fx_aralik(0.0, 14.0), "omur": fx_aralik(0.4, 0.62), "g": 260.0})

# suzulen bicagin yolu boyunca: ara ara bir kivilcim + kirinti, ara ara buhar
func fx_kivilcim(x: float, y: float) -> void:
	fx_ekle({"k": 1, "x": x - fx_aralik(0.0, 2.0), "y": y + fx_aralik(-2.0, 2.0), "vx": -fx_aralik(10.0, 36.0), "vy": -fx_aralik(4.0, 26.0), "omur": fx_aralik(0.2, 0.38), "g": 300.0})
	fx_ekle({"k": 2, "x": x - fx_aralik(0.0, 2.0), "y": y + fx_aralik(-1.0, 2.0), "vx": -fx_aralik(4.0, 18.0), "vy": -fx_aralik(0.0, 10.0), "omur": fx_aralik(0.35, 0.55), "g": 260.0})
	if fx_rnd() < 0.34:
		fx_ekle({"k": 0, "x": x + fx_aralik(0.0, 3.0), "y": y - 2.0, "vx": fx_aralik(-5.0, 1.0), "vy": -fx_aralik(10.0, 20.0), "omur": fx_aralik(0.7, 1.1), "g": -4.0})

func fx_guncelle(dt: float) -> void:
	if cut_fx.is_empty(): return
	for p in cut_fx:
		p.yas = float(p.yas) + dt
		p.vy = float(p.vy) + float(p.g) * dt
		p.x = float(p.x) + float(p.vx) * dt
		p.y = float(p.y) + float(p.vy) * dt
	cut_fx.assign(cut_fx.filter(func(p: Dictionary) -> bool: return float(p.yas) < float(p.omur)))

# ---------------------------------------------------------------- bicak: egim, hareket izi, yuzeye degen uc
# her karede: fare bicagi gorunurken egim / iz, aksi halde egim yavasca duzelir / iz silinir; kon titremesi
func bicak_guncelle(dt: float, gorunur: bool) -> void:
	var sliceT: float = float(J.n(j_G.spit.get("sliceT", 0.0))) if j_G != null and j_G.get("spit") is Dictionary else 0.0
	spit_titresim = sin(float(J.n(j_G.get("t", 0.0))) * 95.0) * 0.8 * sliceT * sliceT if j_G != null else 0.0
	if not gorunur or dt <= 0.0:
		bicak_aci = lerpf(bicak_aci, 0.0, clampf(dt * 10.0, 0.0, 1.0))
		bicak_son_y = -1.0
		return
	var y := float(j_IN.y)
	var vy: float = (y - bicak_son_y) / dt if bicak_son_y >= 0.0 else 0.0
	if bicak_son_y >= 0.0 and absf(y - bicak_son_y) > 0.5: kesim_yon = 1.0 if y > bicak_son_y else -1.0
	bicak_son_y = y
	bicak_aci = lerpf(bicak_aci, egim_hedefi(vy), clampf(dt * 14.0, 0.0, 1.0))

# ekranda cizilen bicagin ucu (y): fare = imlec; dokunma / kumanda = parmak (basili tutunca +-18 px salinim)
func bicak_y() -> float:
	var ust := float(j_LAY.spit.top)
	var alt := float(j_LAY.spit.bot)
	if controls != null and controls.mode == "mouse": return clampf(float(j_IN.y), ust + 8.0, alt - 12.0)
	var y := clampf(float(j_IN.y), ust + 12.0, alt - 18.0)
	if cut_hold_active:
		var period: float = J.method(j_TUN, "shaveCd", [j_G])
		y = clampf(y + sin(cut_hold_elapsed / period * TAU) * 18.0, ust + 12.0, alt - 18.0)
	return y

# ekranda cizilecek TEK bicak ve ucunun yeri: ucu donerin YUZEYINE (kesim varsa taze yuzun dibine) degen nokta.
# "tur": "fare" (imlec donerin ustunde) / "tut" (dokunma - kumanda, basili tutma) / "supurme" (gorunmeyen kesimde suzulen bicak) / "" (yok)
func bicak_durumu() -> Dictionary:
	if j_G == null or j_G.scene != "play" or not (j_G.get("spit") is Dictionary): return {}
	if controls != null and controls.mode == "mouse" and f_hitST("spit"):
		var y := bicak_y()
		var sx := koni_sol_x(y)
		var bastir := clampf((float(j_IN.x) - sx - 6.0) * 0.2, 0.0, 3.0)    # imlec koninin icine girdikce bicak biraz bastirir
		return {"tur": "fare", "x": sx + maxf(1.0, kesim_derin_y(y)) + bastir + bicak_itme(), "y": y, "aci": bicak_aci, "alfa": 1.0}
	if hold_blade_visible():
		var y2 := bicak_y()
		var sx2 := koni_sol_x(y2)
		return {"tur": "tut", "x": sx2 + maxf(1.0, kesim_derin_y(y2)) + 1.0 + bicak_itme(), "y": y2, "aci": 0.0, "alfa": 1.0}
	for k in kesimler:
		if bool(k.supurme) and float(k.t) < float(k.sure) + 0.10:
			var y3 := kesim_supurme_y(k)
			var sx3 := koni_sol_x(y3)
			var alfa := 1.0 - clampf((float(k.t) - float(k.sure)) / 0.10, 0.0, 1.0)
			return {"tur": "supurme", "x": sx3 + maxf(1.0, kesim_derin_y(y3)), "y": y3, "aci": -0.10 * float(k.yon), "alfa": alfa}
	return {}

# bicagin ucu (yoksa Vector2.INF): testler ve iz icin
func bicak_ucu() -> Vector2:
	var d := bicak_durumu()
	return Vector2(float(d.x), float(d.y)) if not d.is_empty() else Vector2.INF

func f_updateShave(dt: Variant = null) -> Variant:
	for mark in cut_marks: mark.age += float(dt)
	cut_marks = cut_marks.filter(func(mark: Dictionary) -> bool: return mark.age < 0.38)
	fx_guncelle(float(dt))
	kesim_guncelle(float(dt))
	if controls == null: return super.f_updateShave(dt)
	bicak_guncelle(float(dt), controls.mode == "mouse" and f_hitST("spit"))
	el_dolu_ipucu()
	var allowed := can_manual_cut()
	var over: bool = f_hitST("spit")
	var assisted: bool = allowed and (controls.quick_cut_active or (controls.mode in ["touch", "controller", "keyboard"] and j_IN.down and over))
	var was_holding := cut_hold_active
	cut_hold_active = assisted and j_G.meat < J.method(j_TUN, "meatCap", [])
	cut_hold_elapsed = cut_hold_elapsed + float(dt) if cut_hold_active else 0.0
	if assisted:
		# The existing knife cooldown remains the only rate limit. No extra
		# slices or inventory grants occur in the input handler.
		j_G.shave.travel = J.method(j_TUN, "shaveDist", [j_G])
		j_G.shave.lastY = j_IN.y
		j_G.shave.act = 0.3
	elif controls.mode == "mouse":
		var moved := mouse_cut_pending > 0.01
		var need := mouse_cut_distance()
		mouse_cut_travel = minf(need,mouse_cut_travel+mouse_cut_pending)
		mouse_cut_pending = 0.0
		# Suppress legacy vertical-only sampling and queued cuts after stopping.
		j_G.shave.lastY = j_IN.y
		j_G.shave.travel = 0.0
		if allowed and over:
			if j_G.meat >= J.method(j_TUN,"meatCap",[]): mouse_cut_travel = 0.0
			elif moved:
				j_G.shave.act = 0.25
				if mouse_cut_travel >= need: j_G.shave.travel = J.method(j_TUN,"shaveDist",[j_G])
		else: reset_mouse_cut()
	elif was_holding:
		j_G.shave.travel = 0.0
		j_G.shave.lastY = j_IN.y
	var block_hover: bool = not allowed or (controls.mode == "touch" and not j_IN.down)
	var original_x: float = j_IN.x
	if block_hover:
		j_IN.x = -100.0
		j_G.shave.lastY = -1.0
		j_G.shave.travel = 0.0
	var result: Variant = super.f_updateShave(dt)
	j_IN.x = original_x
	return result

func f_doSlice() -> Variant:
	var before: float = j_G.meat
	var flying_before: int = j_G.flyMeat.size()
	var ps_before: int = j_PS.size()
	var gorunur: bool = bicak_durumu().get("tur", "") in ["fare", "tut"]       # oyuncunun bicagi gorunuyor mu (yoksa bicak suzulur)
	var result: Variant = super.f_doSlice()
	if j_G.meat <= before: return result
	mouse_cut_travel = 0.0
	var k := kesim_baslat(gorunur)
	var uc := bicak_ucu() if gorunur else Vector2(koni_sol_x(kesim_supurme_y(k)) + 1.0, kesim_supurme_y(k))
	var cut_y := clampf(float(j_IN.y) if gorunur else uc.y, float(j_LAY.spit.top) + 14, float(j_LAY.spit.bot) - 20)   # 21. tur (B-12): suzulen bicakta rozet bicagin yuksekliginde (imlecin degil)
	cut_marks.append({"age": 0.0, "y": cut_y, "amount": int(j_G.meat - before), "x": uc.x})
	if cut_marks.size() > 3: cut_marks.pop_front()
	# temel kesim 5 parcacigi (et kivrimi / kirinti / kivilcim) donerin ORTASINDAN (cx - 12) atar: bicakla ilgisiz bir yerden cikip seritlerle
	# ust uste biniyordu (cop gibi bir yigin). Rastgele sayi tuketimi zaten oldu; parcaciklar silinir, yerine kendi parcaciklarimiz gelir
	j_PS.resize(ps_before)
	if gorunur: fx_kes(uc.x, uc.y, float(k.yon))
	kesim_seritleri(k, flying_before, uc)
	return result

# oyunun kesimde uctugu 3 et seridi: BICAGIN degdigi yuzeyden soyulur (eskiden donerin sol kenarindan, bicakla ilgisiz). Oyuncu bicaginda uc serit
# ucta art arda; suzulen bicakta yol boyunca. Hedef / sayi / stok ayni; yalniz baslangic yeri, zamani, boyutu ve ucus hizi
func kesim_seritleri(k: Dictionary, ilk: int, uc: Vector2) -> void:
	var n: int = j_G.flyMeat.size() - ilk
	if n <= 0: return
	var g := koni_geo()
	var ya := float(g.top) + float(k.ty0) * float(g.h)
	var yb := float(g.top) + float(k.ty1) * float(g.h)
	for i in range(n):
		var f: Dictionary = j_G.flyMeat[ilk + i]
		var gecikme := 0.0
		var x := uc.x
		var y := uc.y + (float(i) - float(n - 1) * 0.5) * 6.0              # uc serit ust uste yigilmasin: yuzeyde 6 px arayla soyulur
		if bool(k.supurme):
			var u := (float(i) + 0.5) / float(n)
			gecikme = float(k.sure) * (0.12 + 0.62 * u)
			y = lerpf(ya, yb, u * 0.62 + 0.12) if float(k.yon) >= 0.0 else lerpf(yb, ya, u * 0.62 + 0.12)
			x = koni_sol_x(y) + KESIM_DERIN * (0.35 + 0.65 * sin((u * 0.62 + 0.12) * PI)) + 1.0
		else:
			gecikme = float(i) * SERIT_ARALIK
		f.sz = fx_aralik(1.35, 1.75)                      # eskiden 0,35-0,95 (+0,3): 4-5 px'lik cubuklar; simdi okunur et seritleri
		f.x0 = x + fx_aralik(-1.0, 1.0)
		f.y0 = y
		f.yay = fx_aralik(16.0, 26.0)
		# DOKUNULMAZ: t ve sp. Ucus suresi / INIS ANI oyunun zaman cizelgesidir: inista tepsi parlamasi + ses + patlama (oyunun rastgele sayisini tuketir)
		# olur; zamani kayarsa tohumlu oyunlar / botlar farkli gider (bu tur ilk yazista tam bu yuzden bot sonuclari 19. turdan ayrildi).
		# Gecikme yalniz GORSEL: serit ucus zaman cizelgesinin ilk `baslat` kesrinde cizilmez (henuz soyulmadi), sonra kalan surede ayni inis aninda ucar.
		f.baslat = clampf(gecikme * float(f.sp), 0.0, 0.5)

func hold_blade_visible() -> bool:
	return controls != null and controls.mode != "mouse" and f_hitST("spit") and can_manual_cut() and (controls.mode != "touch" or j_IN.down)

func f_drawSpitCutKnife(x: Variant = null, y: Variant = null, level: Variant = null) -> Variant:
	# 20. tur: eski suzulen bicak (her kesiste donerin YANINDAN hicbir seye degmeden yukaridan asagi gecerdi) kalkti. Tek bicagi
	# draw_cut_blade cizer ve ucu donerin yuzeyine degerek gezer.
	return null

func f_drawShaveHint(time: Variant = null) -> Variant:
	# Only world effects here; the blade is drawn last by f_drawPlay.
	draw_cut_feedback()
	return null

# 19. tur: egimli bicak. HD'de sprite ucu etrafinda doner (remake_gorsel.f_hdBicakEgik); eski cizimde (HD kapali) egim yok, duz bicak.
# 21. tur: bicak HER SEYIN USTUNDE cizilir (Baba'nin portresi dahil; 20. turdaki "portrenin arkasindan cikar" kirpmasi kalkti: kullanici
# "bicak arkada kaliyor, layer olarak yukarda olmasi lazim" dedi). Cizim sirasi: f_drawPlay'in EN SONU (draw_cut_blade).
func ciz_bicak(x: float, y: float, aci: float) -> void:
	var kademe: Variant = equipment_system.f_UV(j_G, "knife")
	# ~1.7 dereceden kucuk egimde duz (piksel-net) bicak: dondurulmus cizim dokuyu hafif yumusatir, bu kadar egim zaten gorunmez
	if absf(aci) > EGIM_ESIK and f_hdBicakEgik(x, y, aci, kademe): return
	f_drawKesimBicagi(x, y, -1.0, kademe)

func draw_cut_blade(time: Variant = null) -> void:
	var d := bicak_durumu()
	if d.is_empty(): return
	match str(d.tur):
		"fare":
			j_ctx.save()
			j_ctx.globalAlpha = 1.0
			var bx := float(d.x)
			var by := float(d.y)
			# (19. turdaki soluk "hareket izi" hayaletleri kalkti: cam gibi acik bir dikdortgen ve doner uzerinde koyu leke birakiyordu)
			ciz_bicak(bx, by, bicak_aci)
			var progress := mouse_cut_travel / mouse_cut_distance()
			counter_draw.f_bar(j_LAY.spit.cx-19,j_LAY.spit.bot+8,38,4,progress,j_P.au1)
			if j_G.meat >= J.method(j_TUN,"meatCap",[]):
				text_draw.f_txt("TEPSİ DOLU" if j_LANG == "tr" else "TRAY FULL",j_LAY.spit.cx,j_ST.spit.y-13,j_P.warn,{"align":"c","outline":true})
			j_ctx.restore()
		"tut":
			var cx: float = j_LAY.spit.cx
			# Put a larger blade at the doner's surface, where it stays visible above the finger.
			j_ctx.save()
			var kademe_t: Variant = equipment_system.f_UV(j_G, "knife")
			# HD: 1,35x buyutulmus HD sprite (olcekli piksel baglaminda HD kapali kalir, kaba bir cubuk cikardi); HD yoksa eski olcekli cizim
			if not f_hdBicakEgik(float(d.x), float(d.y), 0.0, kademe_t, 1.0, 1.35):
				j_ctx.translate(float(d.x), float(d.y))
				j_ctx.scale(1.35, 1.35)
				f_drawKesimBicagi(0.0, 0.0, -1.0, kademe_t)
			j_ctx.restore()
			var progress2: float = 1.0 - clampf(float(j_G.shave.cd) / float(J.method(j_TUN, "shaveCd", [j_G])), 0, 1)
			counter_draw.f_bar(cx - 19, float(j_LAY.spit.bot) + 8, 38.0, 5.0, progress2, j_P.au1)
			if j_G.meat >= J.method(j_TUN, "meatCap", []):
				text_draw.f_txt("TEPSİ DOLU", cx, float(j_LAY.spit.top) - 12, j_P.warn, {"align":"c", "outline":true})
			elif not cut_hold_active:
				var prompts := {"tr":"BASILI TUT", "en":"HOLD TO CUT", "de":"GEDRÜCKT HALTEN", "fr":"MAINTENIR", "es":"MANTÉN PULSADO", "pt":"MANTÉM PREMIDO"}
				text_draw.f_txt(prompts.get(j_LANG, prompts.en), cx, float(j_LAY.spit.top) - 12, j_P.au0, {"align":"c", "outline":true})
		"supurme":
			j_ctx.save()
			j_ctx.globalAlpha = float(d.alfa)
			ciz_bicak(float(d.x), float(d.y), float(d.aci))
			j_ctx.restore()

# 19. tur: buhar / yag kivilcimi / kirinti parcaciklari (kesisten dogar; salt gorsel)
func draw_cut_fx() -> void:
	if cut_fx.is_empty(): return
	j_ctx.save()
	for p in cut_fx:
		var u: float = float(p.yas) / float(p.omur)
		var x := roundf(float(p.x))
		var y := roundf(float(p.y))
		match int(p.k):
			0:   # buhar: acik, buyuyup solan kabarcik (3 px ve ustunde koseleri kirik: kare degil yuvarlakimsi)
				j_ctx.globalAlpha = 0.42 * (1.0 - u)
				var sz := 2.0 + floorf(u * 3.0)
				var x0 := x - floorf(sz / 2.0)
				var y0 := y - floorf(sz / 2.0)
				if sz < 3.0:
					f_fr(x0, y0, sz, sz, "#f4eee2")
				else:
					f_fr(x0 + 1.0, y0, sz - 2.0, sz, "#f4eee2")
					f_fr(x0, y0 + 1.0, sz, sz - 2.0, "#f4eee2")
			1:   # yag kivilcimi: parlak turuncu -> koyu
				j_ctx.globalAlpha = 1.0 - u * 0.6
				f_fr(x, y, 1.0, 1.0, "#ffd27a" if u < 0.5 else "#e08a2a")
			_:   # kirinti
				j_ctx.globalAlpha = 1.0 - u * 0.5
				f_fr(x, y, 2.0, 1.0, "#b67538" if int(x) % 2 == 0 else "#f1bc76")
	j_ctx.restore()

# kesimin geri bildirimi: parcaciklar + "+N" rozeti. 20. tur: eski soluk "kesim cizgisi" (bicagin ucundan bagimsiz diyagonal cizgi) KALKTI;
# kesimi artik taze kesim yuzu (kon shader'i), bicak ve soyulan seritler anlatir.
func draw_cut_feedback() -> void:
	draw_cut_fx()
	if cut_marks.is_empty(): return
	j_ctx.save()
	var cx: float = j_LAY.spit.cx
	var newest: Dictionary = cut_marks.back()
	# alttaki kesimlerde rozet Baba'nin portre cercevesinin ustune binmesin (cerceve y >= uncle.y; rozet 12 px yuksek)
	var badge_y := minf(float(newest.y) - 26 - float(newest.age) * 18, float(j_ST.uncle.y) - 14.0)
	j_ctx.globalAlpha = 1.0 - float(newest.age) / 0.38
	f_rrect(cx - 39, badge_y, 20.0, 12.0, 2.0, "#392416")
	text_draw.f_txt("+" + str(newest.amount), cx - 29, badge_y + 2, "#ffe6a3", {"align":"c"})
	j_ctx.restore()

# soyulan seridin GORSEL ucus ilerlemesi (0..1); henuz soyulmadiysa (t < baslat) -1. Oyunun zaman cizelgesi (t, sp) aynen: INIS ANI degismez,
# gecikmeli serit yalniz daha az sureye siktirilmis ucar (baslat 0 ise eski cizimle birebir ayni: kk = t)
static func serit_ilerleme(f: Dictionary) -> float:
	var b := clampf(float(f.get("baslat", 0.0)), 0.0, 0.9)
	var t := float(f.get("t", 0.0))
	if t < b: return -1.0
	return clampf((t - b) / (1.0 - b), 0.0, 1.0)

# 20. tur: HD'de ucan et dilimleri (rendering/game_draw.f_drawFlyMeat bu kancayi once dener; true = cizildi). Henuz soyulmamis serit
# (serit_ilerleme < 0) cizilmez. Her dilim doner / devrilir, soyulurken buyur; yolu ve inis zamani oyunun kendi hesabidir
# (x0, y0 -> x1, y1, yay, savrul). HD kapaliyken false doner: eski cizim (orada da henuz soyulmamis serit elenir).
func f_ucanEtHD(time: Variant = null) -> bool:
	if not hd("ucan_et"): return false
	for f in j_G.flyMeat:
		var kk := serit_ilerleme(f)
		if kk < 0.0: continue
		# inecegi yerdeki golge (eski cizimle ayni)
		j_ctx.globalAlpha = 0.1 + kk * 0.22
		f_ell(f.x1, float(f.y1) + 2.0, 3.0 + kk * 2.0, 1.0, "#2a1808")
		j_ctx.globalAlpha = 1.0
		var don := float(f.don)
		var aci := sin(don) * 0.8
		var dik := 0.72 + 0.28 * absf(cos(don * 0.6))           # devrilirken en cok %28 ezilir (eskiden %70: igne gibi incelip kayboluyordu)
		var kv: float = [0.5, 0.9, 1.3][int(float(f_hash1(float(f.k) * 1.7)) * 2.999)]
		var px := lerpf(float(f.x0), float(f.x1), kk) - sin(kk * PI) * float(f.savrul)
		var py := lerpf(float(f.y0), float(f.y1), kk) - sin(kk * PI) * float(f.yay)
		var olcek := 0.6 + 0.4 * clampf(kk / 0.14, 0.0, 1.0)      # soyulurken buyur
		f_hdEtDilimiDonuk(px, py, kv, f.k, float(f.sz), aci, dik, olcek, 1.0)
	return true

func _ready() -> void:
	super._ready()
	stations = StationActions.new(self)
	controls = DeviceInput.new(self)
	# Preserve each mouse segment; coalescing an out-and-back motion into one
	# frame otherwise discards the distance used by the slicing gesture.
	Input.use_accumulated_input = false
	Input.joy_connection_changed.connect(_joy_connection_changed)
	if external_input: set_process_input(false)

func _input(event: InputEvent) -> void:
	if kitchen.handle(event): return
	if hd_tus(event): return
	# BIRLESIK (7. tur): kabuk tuslari oyun eylemlerine cevirir; ham tus listesine
	# (effects.f_keyp) yazilmadigi icin T ile gelistirici paneli acilmiyordu.
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_T 			and not j_TEXTIN.active and J.truth(J.getv(j_window, "__DEV_BUILD")) and str(j_G.scene) in ["play", "shop", "pause"]:
		j_G.test = not J.truth(j_G.get("test"))
		J.method(j_SFX, "ui", [])
		return
	if controls != null and not suspended: controls.handle(event)

# Mola > ANA MENU onay ekrani acik mi (24. tur); mola sahnesine her girisinde kapali baslar
var ana_menu_onay := false
var _onceki_sahne := ""

func advance(delta: float) -> void:
	kitchen.tick(delta)
	haptics.tick(delta)   # cok darbeli titresim desenleri (core/haptics.gd)
	# Baba'nin Defteri yalniz dukkanda acik kalabilir: sahne degisince (gun baslar, gun biter, mola) kapanir
	if j_TARIFP != null and j_TARIFP.open and j_G != null and j_G.scene != "shop": j_TARIFP.open = false
	if stations != null:
		stations.refresh()
		stations.tick(delta)
	if controls != null:
		if not overlay_open: controls.tick(delta)
		controls.begin_targets()
	super.advance(delta)
	# mola sahnesine her giriste ANA MENU onayi kapali baslar (onay acikken geri tusu / DEVAM ET ile cikilsa da takili kalmasin)
	if j_G != null:
		var sahne := str(j_G.scene)
		if sahne != _onceki_sahne:
			if sahne == "pause": ana_menu_onay = false
			_onceki_sahne = sahne
	if stations != null and stations.available() and controls.mode == "mouse":
		var selected_target: Dictionary = stations.target()
		if selected_target.get("group", "") == "board" and selected_target.index != int(j_G.act): stations.select("board:"+str(int(j_G.act)),false)
	if controls != null: controls.end_targets()

func f_button(x: Variant = null, y: Variant = null, w: Variant = null, h: Variant = null, label: Variant = null, col: Variant = null, hot: Variant = null) -> Variant:
	if controls != null: controls.add_target(Rect2(x, y, w, h), str(label))
	return super.f_button(x, y, w, h, label, col, hot)

func f_tinyBtn(x: Variant = null, y: Variant = null, w: Variant = null, h: Variant = null, label: Variant = null, col: Variant = null) -> Variant:
	if controls != null: controls.add_target(Rect2(x, y, w, h), str(label))
	return super.f_tinyBtn(x, y, w, h, label, col)

func f_volSlider(x: Variant = null, y: Variant = null, w: Variant = null, value: Variant = null, id: Variant = null, col: Variant = null, t: Variant = null) -> Variant:
	if controls != null: controls.add_target(Rect2(x, y - 5, w, 18), str(id))
	return super.f_volSlider(x, y, w, value, id, col, t)

func f_langButtons(x: Variant = null, y: Variant = null) -> Variant:
	if controls != null:
		controls.add_target(Rect2(x, y, 15, 34), "language previous")
		controls.add_target(Rect2(x + 157, y, 15, 34), "language next")
	return super.f_langButtons(x, y)

func _joy_connection_changed(id: int, connected: bool) -> void:
	if controls != null and not connected: controls.disconnected(id)

func _notification(what: int) -> void:
	if game == null or game.j_G == null or test_mode: return
	match what:
		NOTIFICATION_APPLICATION_PAUSED: f_appPause()
		NOTIFICATION_APPLICATION_RESUMED: f_appResume()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if controls != null and not external_input: controls.back()
		NOTIFICATION_WM_CLOSE_REQUEST: f_appPause()

func f_appPause() -> Variant:
	haptics.sustur()   # arka plana giderken bekleyen titresimler iptal
	if controls != null: controls.release_all()
	# Dukkanda / gun sonu ekraninda ilerleme kaydedilir; GUNUN ORTASINDA (play / pause) hicbir sey yazilmaz (24. tur: kullanici karari, yarim gun
	# sayilmaz). Arka plandaki gun bellekte duraklatilir ve geri gelince surer; uygulama sistemce kapatilirsa / pencere kapanirsa gun kaybolur,
	# Devam Et son kayit noktasindan (gunun basi) kurar.
	if j_G != null and j_G.scene in ["shop", "dayend", "night"]: save_system.f_saveAll()
	return super.f_appPause()
