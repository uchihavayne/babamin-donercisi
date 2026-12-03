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
const IZ_SAYI := 3              # bicagin hareket izi: en cok kac soluk onceki konum (yalniz HD)
const IZ_OMUR := 0.10           # iz konumunun omru (sn): bicak durunca iz hemen soner
const IZ_MESAFE := 3.0          # bicaga bu mesafeden yakin iz cizilmez (ust uste binip kalinlasmasin)
var cut_fx: Array[Dictionary] = []
var bicak_gecmis: Array[Vector3] = []   # (x, y, bicak_saat) onceki bicak ucu konumlari
var bicak_saat := 0.0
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
	if f_button(190,66,100,20,"DEVAM ET","#3f8a4a",true): j_G.scene = "play"
	if f_button(190,90,100,20,"SES AYARLARI","#3f6fbd"): j_SESP.open = true
	if f_button(190,114,100,20,localization.cift("KONTROLLER","CONTROLS"),"#86633e"):
		controls.help_requested.emit()
	if f_button(190,138,100,20,localization.cift("EKRAN","DISPLAY"),"#7a5aa0"):
		settings_requested.emit()
	if f_button(190,162,48,20,"REKOR","#3f6fbd"): j_STATS.open = true
	if f_button(242,162,48,20,"BAŞARIM","#b0862a"): j_BSP.open = true
	if f_button(190,186,100,20,"ANA MENÜ","#8a4a4a"):
		save_system.gunici_kaydet()   # Ana Menu'den Devam Et: gun kalinan yerden surer
		j_G.scene = "title"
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
	var result: Variant = super.f_drawPlay(time)
	yeni_alim_ciz(time)
	# Draw after the receipt, counter, flying food and other world objects.
	draw_cut_blade(time)
	if controls != null and controls.mode == "touch" and J.truth(j_G.hand):
		# Keep picked-up food visible above the finger until it is served/returned.
		food_draw.f_drawItem(j_G.hand,clampf(float(j_IN.x),20,460),clampf(float(j_IN.y)-20,45,237),time)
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

# ---------------------------------------------------------------- kesme animasyonu cilasi (salt gorsel)
# deterministik 0..1 sahte rastgele: oyunun rastgele ureticisine (random_unit) DOKUNMAZ, bot / test dizileri degismez
func fx_rnd() -> float:
	fx_sayac += 1
	return fposmod(sin(float(fx_sayac) * 12.9898 + 78.233) * 43758.5453, 1.0)

func fx_aralik(a: float, b: float) -> float:
	return a + (b - a) * fx_rnd()

# kesim noktasi (bicak ucu) x: fare = imlecin hemen solu (donerin icinde); dokunma / kumanda = donerin soluna sabit buyuk bicak
func kesim_ucu_x() -> float:
	var cx := float(j_LAY.spit.cx)
	if controls != null and controls.mode == "mouse": return clampf(float(j_IN.x) - 5.0, cx - 16.0, cx + 14.0)
	return cx - 8.0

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


func fx_ekle(p: Dictionary) -> void:
	p["yas"] = 0.0
	cut_fx.append(p)
	while cut_fx.size() > FX_TAVAN: cut_fx.pop_front()

# bir kesiste: buhar, yag kivilcimi, kirinti (bicagin degdigi noktadan)
func fx_kes(x: float, y: float) -> void:
	for i in 2:
		fx_ekle({"k": 0, "x": x + fx_aralik(-5.0, 5.0), "y": y - 2.0, "vx": fx_aralik(-3.0, 3.0), "vy": -fx_aralik(9.0, 17.0), "omur": fx_aralik(0.7, 1.0), "g": -4.0})
	for i in 4:
		fx_ekle({"k": 1, "x": x + fx_aralik(-3.0, 1.0), "y": y + fx_aralik(-3.0, 3.0), "vx": fx_aralik(-28.0, 14.0), "vy": -fx_aralik(8.0, 34.0), "omur": fx_aralik(0.22, 0.42), "g": 300.0})
	for i in 3:
		fx_ekle({"k": 2, "x": x + fx_aralik(-4.0, 2.0), "y": y + fx_aralik(-2.0, 4.0), "vx": fx_aralik(-14.0, 8.0), "vy": -fx_aralik(0.0, 16.0), "omur": fx_aralik(0.4, 0.62), "g": 260.0})

func fx_guncelle(dt: float) -> void:
	if cut_fx.is_empty(): return
	for p in cut_fx:
		p.yas = float(p.yas) + dt
		p.vy = float(p.vy) + float(p.g) * dt
		p.x = float(p.x) + float(p.vx) * dt
		p.y = float(p.y) + float(p.vy) * dt
	cut_fx.assign(cut_fx.filter(func(p: Dictionary) -> bool: return float(p.yas) < float(p.omur)))

# bicak egimi + hareket izi + kon titremesi: her karede (fare bicagi gorunurken egim / iz, aksi halde yavasca duzelir / silinir)
func bicak_guncelle(dt: float, gorunur: bool) -> void:
	var sliceT: float = float(J.n(j_G.spit.get("sliceT", 0.0))) if j_G != null and j_G.get("spit") is Dictionary else 0.0
	spit_titresim = sin(float(J.n(j_G.get("t", 0.0))) * 95.0) * 0.8 * sliceT * sliceT if j_G != null else 0.0
	bicak_saat += dt
	while not bicak_gecmis.is_empty() and bicak_saat - bicak_gecmis[0].z >= IZ_OMUR: bicak_gecmis.pop_front()
	if not gorunur or dt <= 0.0:
		bicak_aci = lerpf(bicak_aci, 0.0, clampf(dt * 10.0, 0.0, 1.0))
		bicak_son_y = -1.0
		bicak_gecmis.clear()
		return
	var y := float(j_IN.y)
	var vy: float = (y - bicak_son_y) / dt if bicak_son_y >= 0.0 else 0.0
	bicak_son_y = y
	bicak_aci = lerpf(bicak_aci, egim_hedefi(vy), clampf(dt * 14.0, 0.0, 1.0))
	var konum := Vector2(float(j_IN.x) - 5.0, bicak_y())
	if bicak_gecmis.is_empty() or Vector2(bicak_gecmis.back().x, bicak_gecmis.back().y).distance_to(konum) >= 2.5:
		bicak_gecmis.append(Vector3(konum.x, konum.y, bicak_saat))
		while bicak_gecmis.size() > IZ_SAYI + 1: bicak_gecmis.pop_front()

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

func f_updateShave(dt: Variant = null) -> Variant:
	for mark in cut_marks: mark.age += float(dt)
	cut_marks = cut_marks.filter(func(mark: Dictionary) -> bool: return mark.age < 0.38)
	fx_guncelle(float(dt))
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
	var result: Variant = super.f_doSlice()
	if j_G.meat <= before: return result
	mouse_cut_travel = 0.0
	var cut_y := clampf(float(j_IN.y), float(j_LAY.spit.top) + 14, float(j_LAY.spit.bot) - 20)
	var uc_x := kesim_ucu_x()
	cut_marks.append({"age": 0.0, "y": cut_y, "amount": int(j_G.meat - before), "x": uc_x})
	if cut_marks.size() > 3: cut_marks.pop_front()
	var uc_y := bicak_y()
	fx_kes(uc_x, uc_y)
	# Keep every strip readable; the base action owns stock and the single cut sound.
	var yeni_say: int = j_G.flyMeat.size() - flying_before
	for i in range(flying_before, j_G.flyMeat.size()):
		j_G.flyMeat[i].sz = maxf(0.95, float(j_G.flyMeat[i].sz) + 0.3)
		# dilimler bicagin degdigi noktadan cikar (eskiden donerin sol kenarindan, bicakla ilgisiz uciyordu); hedef / sayi / stok ayni
		j_G.flyMeat[i].x0 = uc_x + fx_aralik(-2.0, 2.0)
		j_G.flyMeat[i].y0 = uc_y + (float(i - flying_before) - float(yeni_say - 1) * 0.5) * 4.0
	return result

func hold_blade_visible() -> bool:
	return controls != null and controls.mode != "mouse" and f_hitST("spit") and can_manual_cut() and (controls.mode != "touch" or j_IN.down)

func f_drawSpitCutKnife(x: Variant = null, y: Variant = null, level: Variant = null) -> Variant:
	# The input blade replaces the old animation, so only one knife is visible.
	# Both mouse and assisted input draw their persistent blade last in f_drawPlay.
	if hold_blade_visible() or ((controls == null or controls.mode == "mouse") and f_hitST("spit")): return null
	return super.f_drawSpitCutKnife(x, y, level)

func f_drawShaveHint(time: Variant = null) -> Variant:
	# Only world effects here; the blade is drawn last by f_drawPlay.
	draw_cut_feedback()
	return null

# 19. tur: egimli bicak. HD'de sprite ucu etrafinda doner (remake_gorsel.f_hdBicakEgik); eski cizimde (HD kapali) egim yok, duz bicak.
func ciz_bicak(x: float, y: float, aci: float) -> void:
	var kademe: Variant = equipment_system.f_UV(j_G, "knife")
	# ~1.7 dereceden kucuk egimde duz (piksel-net) bicak: dondurulmus cizim dokuyu hafif yumusatir, bu kadar egim zaten gorunmez
	if absf(aci) > EGIM_ESIK and f_hdBicakEgik(x, y, aci, kademe): return
	f_drawKesimBicagi(x, y, -1.0, kademe)

func draw_cut_blade(time: Variant = null) -> void:
	var mouse_blade: bool = controls != null and controls.mode == "mouse" and f_hitST("spit")
	if mouse_blade:
		j_ctx.save()
		j_ctx.globalAlpha = 1.0
		var bx := float(j_IN.x) - 5.0 + bicak_itme()
		var by := bicak_y()
		# hareket izi (yalniz HD): bicak hizliyken en fazla IZ_SAYI soluk onceki konum, durunca hemen soner. f_drawKesimBicagi'ni
		# CAGIRMAZ: ekranda tek (opak) bicak kurali (tests/mouse_knife.gd) korunur
		var kademe: Variant = equipment_system.f_UV(j_G, "knife")
		for e in bicak_gecmis:
			var yas: float = bicak_saat - e.z
			if yas <= 0.0 or yas >= IZ_OMUR or Vector2(bx, by).distance_to(Vector2(e.x, e.y)) < IZ_MESAFE: continue
			f_hdBicakEgik(e.x, e.y, bicak_aci, kademe, 0.30 * (1.0 - yas / IZ_OMUR))
		j_ctx.globalAlpha = 1.0
		ciz_bicak(bx, by, bicak_aci)
		var progress := mouse_cut_travel / mouse_cut_distance()
		counter_draw.f_bar(j_LAY.spit.cx-19,j_LAY.spit.bot+8,38,4,progress,j_P.au1)
		if j_G.meat >= J.method(j_TUN,"meatCap",[]):
			text_draw.f_txt("TEPSİ DOLU" if j_LANG == "tr" else "TRAY FULL",j_LAY.spit.cx,j_ST.spit.y-13,j_P.warn,{"align":"c","outline":true})
		j_ctx.restore()
	elif hold_blade_visible():
		var cx: float = j_LAY.spit.cx
		var y := bicak_y()
		# Put a larger blade to the left of the finger, where it stays visible.
		j_ctx.save()
		j_ctx.translate(cx - 8 + bicak_itme(), y)
		j_ctx.scale(1.35, 1.35)
		f_drawKesimBicagi(0.0, 0.0, -1.0, equipment_system.f_UV(j_G, "knife"))
		j_ctx.restore()
		var progress: float = 1.0 - clampf(float(j_G.shave.cd) / float(J.method(j_TUN, "shaveCd", [j_G])), 0, 1)
		counter_draw.f_bar(cx - 19, float(j_LAY.spit.bot) + 8, 38.0, 5.0, progress, j_P.au1)
		if j_G.meat >= J.method(j_TUN, "meatCap", []):
			text_draw.f_txt("TEPSİ DOLU", cx, float(j_LAY.spit.top) - 12, j_P.warn, {"align":"c", "outline":true})
		elif not cut_hold_active:
			var prompts := {"tr":"BASILI TUT", "en":"HOLD TO CUT", "de":"GEDRÜCKT HALTEN", "fr":"MAINTENIR", "es":"MANTÉN PULSADO", "pt":"MANTÉM PREMIDO"}
			text_draw.f_txt(prompts.get(j_LANG, prompts.en), cx, float(j_LAY.spit.top) - 12, j_P.au0, {"align":"c", "outline":true})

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

func draw_cut_feedback() -> void:
	draw_cut_fx()
	if cut_marks.is_empty(): return
	j_ctx.save()
	var cx: float = j_LAY.spit.cx
	for mark in cut_marks:
		var fade := 1.0 - float(mark.age) / 0.38
		var y: float = mark.y
		var iz_x: float = float(mark.get("x", cx - 8.0))
		j_ctx.globalAlpha = fade * 0.8
		# A short warm slash with a bright edge, bounded to the spit area; 19. tur: bicagin degdigi noktadan baslar
		for i in 22:
			var u := float(i) / 21.0
			var px := iz_x - 22.0 + i * 2
			var py := y - 9 + u * 15 - sin(u * PI) * 4
			f_fr(px, py, 2.0, 4.0, "#b86f28")
			f_fr(px, py, 2.0, 2.0, "#fff2c9")
		# A few deterministic crumbs outside the finger's contact patch.
		for i in 3:
			var px := cx - 25 - float(mark.age) * (20 + i * 15)
			var py := y - i * 5 - float(mark.age) * 30 + float(mark.age) * float(mark.age) * 230
			f_fr(px, py, 3.0, 2.0, "#f1bc76" if i % 2 == 0 else "#b67538")
	var newest: Dictionary = cut_marks.back()
	var badge_y := float(newest.y) - 26 - float(newest.age) * 18
	j_ctx.globalAlpha = 1.0 - float(newest.age) / 0.38
	f_rrect(cx - 39, badge_y, 20.0, 12.0, 2.0, "#392416")
	text_draw.f_txt("+" + str(newest.amount), cx - 29, badge_y + 2, "#ffe6a3", {"align":"c"})
	j_ctx.restore()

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
	if hd_tus(event): return
	# BIRLESIK (7. tur): kabuk tuslari oyun eylemlerine cevirir; ham tus listesine
	# (effects.f_keyp) yazilmadigi icin T ile gelistirici paneli acilmiyordu.
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_T 			and not j_TEXTIN.active and J.truth(J.getv(j_window, "__DEV_BUILD")) and str(j_G.scene) in ["play", "shop", "pause"]:
		j_G.test = not J.truth(j_G.get("test"))
		J.method(j_SFX, "ui", [])
		return
	if controls != null and not suspended: controls.handle(event)

var gunici_t := 0.0

func advance(delta: float) -> void:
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
	# oynarken belirli aralikla gun ici kayit (test kipinde kapali: testler kendi kaydini yonetir)
	if not test_mode and j_G != null and j_G.scene == "play":
		gunici_t += delta
		if gunici_t >= save_system.GUNICI_ARALIK:
			gunici_t = 0.0
			save_system.gunici_kaydet()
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
	# Preserve the original progression save schema; a suspended in-memory day
	# stays paused. A terminated app reloads the last progression checkpoint.
	if j_G != null and j_G.scene in ["play", "pause", "shop", "dayend", "night"]: save_system.f_saveAll()
	# BIRLESIK (11. tur): devam eden gunun anlik goruntusu de saklanir (Devam Et'te
	# gun kalinan yerden surer); uygulama sistemce kapatilirsa gun kaybolmaz
	if j_G != null: save_system.gunici_kaydet()
	return super.f_appPause()
