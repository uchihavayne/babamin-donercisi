# Gold+ lives on the host canvas. No panel sits over the playable counter.
extends Control

const ART = preload("res://assets/remake/prolog/atlas.png")
const BG = preload("res://assets/remake/acilis/arka.png")
const J = preload("res://scripts/js_compat.gd")
const BASE := Vector2(960,540)
const PAPER := Color("fff0cc")
const INK := Color("3c2330")
const PLUM := Color("291c30")
const GOLD := Color("ffce67")
const HONEY := Color("e99a40")
const TEAL := Color("106759")
const WINE := Color("992c38")
const NAVY := Color("36355a")
const SAND := Color("e7bf87")
const SHADOW := Color("1e1326")
const TABS := ["overview","recipes","album","setup"]

var shell
var game
var gold
var panel := ""
var tab := 0
var recipe := 0
var memory := 0
var focus := -1
var hover := ""
var capture := ""
var pointer := -3
var targets := []
var prev_process := false
var cache := ""
var saved := {}
var atlas: Dictionary = {}
var was_scene := ""
var snapshot := ""
var table := ""
var heard := false

func setup(s: Node) -> void:
	shell = s
	game = s.game
	gold = game.gold
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	size = BASE
	atlas = JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/prolog/atlas.json")).parca
	_sync()

func _sync() -> void:
	position = shell.game_rect.position
	scale = shell.game_rect.size / BASE

func t(k:String) -> String:
	return gold.label(k)

func busy() -> bool: return not panel.is_empty()

func _available() -> bool:
	if game.kitchen.modal(): return false
	if shell.modal.visible or game.suspended or game.overlay_open or gold.run != "": return false
	var g: Dictionary = game.j_G
	if not g.scene in ["title","shop"] or g.get("test",false) or game.j_TEXTIN.active: return false
	for obj in [game.j_CUSTOM,game.j_STATS,game.j_SESP,game.j_BSP,game.j_BRP,game.j_PAYP,game.j_TARIFP]:
		if obj is Dictionary and obj.get("open",false): return false
	if g.scene == "title":
		return not game.title_draw.yeni_onay and not game.acilis_draw.f_aktif() and g.sceneT>0.22
	return not g.get("ders") and not game.icra_system.f_kartAcik() and not game.j_SHOP.get("kartAcik",false)

func _process(dt:float) -> void:
	if game==null: return
	if shell.game_rect.position != position or shell.game_rect.size != scale*BASE: _sync()
	gold.tick(dt)
	var g: Dictionary = game.j_G
	if not shell.modal.visible and not busy() and gold.prompt != "":
		var request: String = gold.prompt
		gold.prompt = ""
		open(request)
	if g.scene != was_scene:
		cache = ""
		was_scene = g.scene
		focus = -1
		hover = ""
	var avail := _available()
	if not busy() and not avail:
		if visible:
			hide()
			targets.clear()
			capture = ""
		return
	if not visible:
		show()
		snapshot = ""
	if not busy() and g.scene == "title":
		var id := str(game.mod_serbest)+str(game.j_SAVEKEY)
		if id != cache:
			cache = id
			var data: Variant = game.f_loadGame()
			saved = data if data is Dictionary else {}
	var key := str([g.scene,game.j_LANG,g.day,cache,panel,tab,gold.assigned,gold.mode,game.controls.mode,g.get("branch",0),g.stats.get("goldTaste",false),shell.mobile])
	if key != snapshot:
		snapshot=key
		queue_redraw()

func open(kind:String="book",page:int=0) -> void:
	if busy() or shell.modal.visible: return
	prev_process = game.is_processing()
	game.set_process(false)
	shell.cancel_capture()
	game.controls.release_all()
	game.overlay_open = true
	game.j_IN.pressed=false
	game.j_IN.released=false
	game.j_IN.down=false
	gold.assigned=-1
	tab=page
	focus=-1
	panel=kind
	show()
	targets.clear()
	hover=""
	var pics: Array = gold.gallery()
	memory = maxi(0,pics.rfind(true))
	if game.j_G.scene=="shop":
		for i in game.j_TARIF.size():
			if game.j_TARIF[i].id==game.j_G.stats.get("goldPin","acili"): recipe=i
	queue_redraw()

func close() -> void:
	if not busy(): return
	var old := panel
	panel = ""
	gold.assigned=-1
	game.overlay_open=false
	if old=="result": gold.restore_run()
	game.set_process(prev_process)
	game.j_IN.pressed=false
	game.j_IN.released=false
	game.j_IN.down=false
	capture=""
	focus=-1
	hover=""
	targets.clear()
	cache=""
	queue_redraw()

func back() -> bool:
	if not busy(): return false
	if gold.assigned>=0:
		gold.assigned=-1
		queue_redraw()
	else: close()
	return true

func _hit(p:Vector2) -> String:
	for x in targets:
		if x.r.has_point(p): return x.id
	return ""

func _step(by:int) -> void:
	if targets.is_empty(): return
	focus = posmod(focus+by,targets.size()) if focus>=0 else 0
	hover = ""
	queue_redraw()

func handle(e:InputEvent) -> bool:
	if game==null or shell.modal.visible or game.suspended or game.kitchen.modal(): return false
	if e is InputEventKey and gold.keypress(e): return true
	if not busy() and not _available(): return false
	if e is InputEventKey and e.pressed and not e.echo and not e.alt_pressed and not e.ctrl_pressed and not e.meta_pressed:
		var k: int = e.physical_keycode if e.physical_keycode else e.keycode
		if gold.assigned>=0:
			if k==KEY_ESCAPE: gold.assigned=-1
			elif gold.allowed(k):
				var other: int = gold.shortcuts.find(k)
				if other>=0: gold.shortcuts[other]=gold.shortcuts[gold.assigned]
				gold.shortcuts[gold.assigned]=k
				gold.assigned=-1
				gold.save_prefs()
			queue_redraw()
			return true
		if k==KEY_G:
			if busy(): back()
			else: open()
			return true
		if not busy() and game.j_G.scene=="shop" and k==KEY_F5:
			open("book",1)
			return true
	if not busy() and e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_BACK:
		open()
		return true
	if busy() and (e is InputEventJoypadButton or e is InputEventKey):
		if e.is_action_pressed("ui_cancel") or e.is_action_pressed("game_cancel"): back()
		elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up"): _step(-1)
		elif e.is_action_pressed("ui_right") or e.is_action_pressed("ui_down") or e.is_action_pressed("ui_focus_next"): _step(1)
		elif e.is_action_pressed("ui_accept") or e.is_action_pressed("game_accept"):
			if focus>=0 and focus<targets.size(): _act(targets[focus].id)
			else: _step(1)
		return true
	if e is InputEventMouseMotion:
		var h := _hit((e.position-position)/scale)
		if h!=hover or focus>=0:
			focus=-1
			hover=h
			queue_redraw()
		return busy() or not capture.is_empty()
	if e is InputEventScreenDrag: return busy() or e.index==pointer
	if (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch:
		var id: int = e.index if e is InputEventScreenTouch else -1
		var at := _hit((e.position-position)/scale)
		if e.pressed:
			if not capture.is_empty(): return true
			if at.is_empty(): return busy()
			if shell.mouse_capture or shell.touch_capture>=0: return busy()
			capture=at
			pointer=id
			hover=at
			queue_redraw()
			return true
		if id==pointer and not capture.is_empty():
			var held := capture
			capture=""
			pointer=-3
			hover=""
			if held==at and not e.canceled: _act(at)
			queue_redraw()
			return true
	return busy()

func _act(id:String) -> void:
	if not game.j_MUTED: J.method(game.j_SFX,"ui",[])
	var g: Dictionary = game.j_G
	var n := id.right(1).to_int()
	match id:
		"menu","menu_event": open()
		"book_go": tab=1
		"book": open("book",1)
		"close": close()
		"title":
			close()
			game.session_system.f_bellegiKayittanKur()
			g.scene = "title"
			g.sceneT = 0.0
		"lunch","taste","retry":
			var which: String = gold.run if id=="retry" else id
			close()
			gold.begin_run(which)
		"prev","next": recipe=posmod(recipe+(-1 if id=="prev" else 1),game.j_TARIF.size())
		"pin":
			if g.scene!="shop": return
			var pick: String = game.j_TARIF[recipe].id
			if game.tarif_system.f_bulundu(pick):
				g.stats.goldPin="" if g.stats.get("goldPin","acili")==pick else pick
				game.save_system.f_saveAll()
		"reset":
			gold.shortcuts=gold.DEFAULT.duplicate()
			gold.assigned=-1
			gold.save_prefs()
		_:
			if id.begins_with("tab"):
				tab=n
				gold.assigned=-1
				focus=-1
			elif id.begins_with("photo"): memory=n
			elif id.begins_with("mode"): gold.mode=n
			elif id.begins_with("decor"): gold.decor=n
			elif id.begins_with("level"): gold.detail=n
			elif id.begins_with("key"): gold.assigned=n if gold.assigned!=n else -1
			elif id.begins_with("branch") and g.scene=="shop" and int(g.branch)>0:
				g.stats.goldBranch=n
				game.save_system.f_saveAll()
			gold.save_prefs()
	queue_redraw()

func block(r:Rect2,color:Color,edge:Color=INK,thick:=3) -> void:
	draw_rect(Rect2(r.position+Vector2(0,5),r.size),Color("18091c9c"))
	draw_rect(r,edge)
	draw_rect(r.grow(-thick),color)
	draw_rect(Rect2(r.position+Vector2(thick,thick),Vector2(r.size.x-thick*2,2)),Color(1,1,1,0.23))

func textline(s:String,r:Rect2,px:int=20,c:Color=PAPER,align:=HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font: Font = ThemeDB.fallback_font
	var fs:=px
	while fs>9 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>r.size.x-6: fs-=1
	var baseline:=r.position.y+(r.size.y-font.get_height(fs))/2+font.get_ascent(fs)
	draw_string(font,Vector2(r.position.x+3,roundf(baseline)),s,align,r.size.x-6,fs,c)

func button(id:String,s:String,r:Rect2,color:Color=NAVY,lit:bool=false,fs:int=20) -> void:
	var active: bool = hover==id or (focus==targets.size() and focus>=0)
	targets.append({"r":r,"id":id})
	if capture==id: r.position.y+=3
	if active: draw_rect(r.grow(3),PAPER)
	block(r,(color.lightened(0.15) if active else color) if not lit else GOLD, HONEY if lit or active else SHADOW)
	textline(s,r,fs,INK if lit else PAPER)

func _draw() -> void:
	targets.clear()
	if game==null or shell.modal.visible: return
	var g: Dictionary = game.j_G
	if not busy():
		if not _available(): return
		var key := "GOLD+" if shell.mobile else "GOLD+   [G]"
		var tag := t("free") if gold.demo else key
		if g.scene=="title":
			targets.append({"r":Rect2(750,130,156,48),"id":"menu"})
			game.set_meta("gold_hover",hover=="menu")
			if not saved.is_empty():
				var info := t("day")+" %d   •   "%int(saved.get("day",1))+t("shop" if saved.get("gunBitti",false) else "resume")
				block(Rect2(710,181,235,30),PLUM,INK,2)
				textline(info,Rect2(712,181,231,30),16,GOLD)
		else:
			var py := 477 if game.j_VIEW.top==0 else 68
			button("menu",tag,Rect2(18,py,145,48),TEAL,true,19)
			if int(g.day)>=3 and not g.stats.get("goldTaste",false):
				button("book",t("taste"),Rect2(172,py,349,48),TEAL,false,19)
			elif gold.occasion(int(g.day)+1)!="" and not gold.in_city() and not gold.demo:
				var nxt: String = gold.occasion(int(g.day)+1)
				button("menu_event","%s %d   •   %s"%[t("day"),int(g.day)+1,t(nxt)],Rect2(172,py,315,48),NAVY,false,18)
		return
	draw_texture_rect(BG,Rect2(Vector2.ZERO,BASE),false)
	draw_rect(Rect2(Vector2.ZERO,BASE),Color("100922ce"))
	if panel!="book":
		_draw_result()
		return
	block(Rect2(27,23,906,493),PLUM,HONEY,3)
	for i in 22:
		var x:=33+40*i
		draw_rect(Rect2(x,29,40,9),WINE if i%2==0 else PAPER)
	for i in 4: button("tab"+str(i),t(TABS[i]),Rect2(47+198*i,52,189,51),NAVY,i==tab,21)
	button("close","×",Rect2(849,52,63,51),WINE,false,30)
	match tab:
		0: _draw_desk()
		1: _draw_recipes()
		2: _draw_album()
		3: _draw_options()

func _draw_desk() -> void:
	var g: Dictionary = game.j_G
	var shop: bool = g.scene=="shop"
	var s: Dictionary = g.stats if shop else saved.get("stats",{})
	var d := int(g.day)+1 if shop else int(saved.get("day",1))+int(bool(saved.get("gunBitti",false)))
	var nxt := maxi(4,d)
	if nxt%2: nxt+=1
	var theme: String = gold.occasion(nxt)
	block(Rect2(47,121,424,373),PAPER,SAND)
	textline(t("mode"),Rect2(65,130,388,40),22,INK)
	for i in 3:
		button("mode"+str(i),t(gold.Difficulty[i]),Rect2(63+132*i,178,126,51),TEAL,gold.mode==i)
	textline(t(gold.Difficulty[gold.mode]+"1"),Rect2(60,236,397,41),18,INK)
	draw_dashed_line(Vector2(68,286),Vector2(448,286),SAND,2,7)
	textline(t("best")+"   %d"%gold.scores[gold.mode],Rect2(66,293,386,34),21,WINE)
	if not shop:
		textline(t("guide_lunch"),Rect2(60,331,397,33),18,INK)
		textline(t("rush_rule"),Rect2(60,363,397,33),17,INK)
		button("lunch",t("lunch")+"   /   90 s     •    "+str(gold.best),Rect2(67,410,384,63),TEAL,false,21)
	else:
		textline(t("today")+"   •   "+t("score")+" "+str(int(s.get("goldScore",0)))+"   •   "+t("products")+" "+str(int(s.get("goldProducts",0))),Rect2(66,330,386,38),18,INK)
		var receipt: Dictionary = s.get("goldReceipt",{})
		textline(t("clean")+"  %d      +$%d"%[int(receipt.get("good",0)),int(receipt.get("reward",0))],Rect2(64,370,390,31),19,INK)
		button("book_go",t("recipes")+"   ›",Rect2(67,412,384,61),TEAL)
	block(Rect2(484,121,428,373),Color("174246"),INK)
	textline(t("special")+"     /     "+t("day")+" "+str(nxt),Rect2(498,137,400,34),19,PAPER)
	textline(t(theme),Rect2(498,174,400,51),28,GOLD)
	textline(t(theme+"1"),Rect2(498,231,400,32),18,PAPER)
	textline(t("clean")+"   ×%d      •      "%gold.target(nxt)+t("badges")+"  %d/8"%s.get("goldSeals",{}).size(),Rect2(498,266,400,32),18,GOLD)
	for i in 8:
		var q := Vector2(533+47*i,321)
		var got: bool = s.get("goldSeals",{}).has(gold.FESTIVALS[i])
		draw_circle(q,13,Color("0e2b33"))
		draw_circle(q,10,GOLD if got else Color("326367"))
		if got: textline("★",Rect2(q.x-12,q.y-13,24,26),15,INK)
	draw_dashed_line(Vector2(510,350),Vector2(883,350),Color("447c76"),2,7)
	if shop and int(g.branch)>0:
		var branch := int(s.get("goldBranch",0))
		textline(t("branch")+"   •   "+t("clean")+" ×"+str(gold.target(d)),Rect2(496,354,402,30),17)
		for i in 3:
			button("branch"+str(i),t("b"+str(i)),Rect2(497+135*i,390,128,47),NAVY,i==branch,17)
		textline(t("b%dx"%branch),Rect2(496,445,401,36),17)
	else:
		textline(t("note"),Rect2(505,376,387,42),23,GOLD)
		textline(t("promise" if int(s.get("fed",0))>0 else "vow"),Rect2(502,423,390,39),18)

func _draw_recipes() -> void:
	var g: Dictionary = game.j_G
	var shop: bool = g.scene=="shop"
	var item: Dictionary = game.j_TARIF[recipe]
	var unlocked: bool = shop and game.tarif_system.f_bulundu(item.id)
	var ispin: bool = g.stats.get("goldPin","acili")==item.id
	block(Rect2(47,123,866,367),PAPER,SAND)
	var title: String = str(game.localization.f_T(item.ad)) if unlocked else t("day")+"   "+str(int(item.gun))+"   •   ?"
	button("prev","‹",Rect2(70,147,65,58),WINE,false,32)
	button("next","›",Rect2(824,147,65,58),WINE,false,32)
	textline("%02d / %02d"%[recipe+1,game.j_TARIF.size()],Rect2(151,135,658,31),17,WINE)
	textline(title,Rect2(151,165,658,51),30,INK)
	draw_dashed_line(Vector2(95,229),Vector2(865,229),SAND,2,7)
	if unlocked:
		textline(str(game.localization.f_T(item.mesaj)),Rect2(81,243,798,43),21,INK)
		var needed: Array = game.tarif_system.f_eksikler(item.id)
		var help := t("focus") if needed.is_empty() else t("need")+"  /  "+", ".join(needed)
		textline(help,Rect2(81,291,798,35),19,WINE)
		button("pin",("★   "+t("pinned")+"   /   "+t("off")) if ispin else t("pin"),Rect2(229,336,502,58),TEAL,ispin)
	else:
		textline(t("town") if not shop else t("taste_day") if int(g.day)<3 else t("day")+" "+str(int(item.gun)),Rect2(69,258,821,45),23,INK)
	if shop and int(g.day)>=3:
		button("taste",t("taste"),Rect2(229,410,502,58),WINE)
	else: textline(t("guide_taste"),Rect2(84,411,790,55),21,INK)

# The album uses the same stage coordinates as the framed 400 x 150 prologue.
func _photo_box(frame:Rect2,stage:Rect2) -> Rect2:
	var scale_:Vector2=frame.size/Vector2(400,150)
	return Rect2(frame.position+(stage.position-Vector2(40,44))*scale_,stage.size*scale_)

func _debt_photo(frame:Rect2) -> void:
	var a:Array=atlas["p4_kagit"]
	var paper:=_photo_box(frame,Rect2(150,69,180,91))
	draw_rect(Rect2(paper.position+Vector2(2,4),paper.size),Color("20151280"))
	draw_texture_rect_region(ART,paper,Rect2(a[0],a[1],a[2],a[3]))
	textline(game.localization.f_T("İCRA VE İFLAS MÜDÜRLÜĞÜ"),_photo_box(frame,Rect2(185,72,138,17)),15,Color("4a4438"))
	textline(game.localization.f_T("KALAN BORÇ"),_photo_box(frame,Rect2(181,125,114,10)),13,Color("7a3428"))
	textline("$2.500.000",_photo_box(frame,Rect2(181,135,114,18)),24,Color("a8201a"))
	draw_texture_rect(game.father_art.LEFT_HAND,_photo_box(frame,Rect2(108,114,60,80)),false)
	draw_texture_rect(game.father_art.RIGHT_HAND,_photo_box(frame,Rect2(312,114,60,80)),false)

func picture(keys:Array,rect:Rect2) -> void:
	for id in keys:
		if id in ["father","father_smile","father_shop"]:
			game.father_art.album(self,rect,id=="father_shop",id=="father_smile")
			continue
		if id=="sign":
			var sign_box:=_photo_box(rect,Rect2(154,76,172,13))
			textline("BABAMIN DÖNERCİSİ",Rect2(sign_box.position+Vector2(1,1),sign_box.size),16,Color("701911"))
			textline("BABAMIN DÖNERCİSİ",sign_box,16,Color("ffe4a0"))
			continue
		if id=="debt":
			_debt_photo(rect)
			continue
		if id=="kitchen":
			draw_texture_rect(game.father_art.KITCHEN,_photo_box(rect,Rect2(104,109,272,54)),false)
			continue
		if id=="key":
			# Clip the sleeve to the bottom of the photo without stretching the grip.
			var grip:=Rect2(277,105,117.6,91.84)
			var crop:=grip.intersection(Rect2(40,44,400,150))
			draw_texture_rect_region(game.father_art.KEY_GRIP,_photo_box(rect,crop),Rect2(Vector2.ZERO,Vector2(210,164)*crop.size/grip.size))
			continue
		var a: Array = atlas[id]
		var src := Rect2(a[0],a[1],a[2],a[3])
		var ratio := rect.size/Vector2(800,300)
		draw_texture_rect_region(ART,Rect2(rect.position+Vector2(a[4],a[5])*2*ratio,src.size*ratio),src)

func _draw_album() -> void:
	var pages := [
		["p2_arka","p2_hale","p2_ocak_arka","father","p2_ocak_on","p2_atmosfer"],
		["p1_arka","father_shop","p1_tezgah","p1_on","p1_lamba","p1_lamba_isik","sign"],
		["p5_arka","p5_tezgah","kitchen","p5_cerceve","p5_on","sign"],
		["p2_arka","p2_hale","p2_ocak_arka","father_smile","p2_ocak_on"],
		["p1_arka","p1_on","p1_tezgah","p1_kisi_0","p1_kisi_1","p1_lamba","p1_lamba_isik","sign"],
		["p4_arka","p4_koni","p4_lamba","debt","p4_vinyet"],
		["p5_arka","p5_tezgah","kitchen","p5_cerceve","p5_on","sign","key"]]
	var pics: Array = gold.gallery()
	if game.j_G.scene=="title" and not saved.is_empty():
		pics=gold.gallery(saved)
	var seen: bool = pics[memory]
	block(Rect2(126,120,708,297),PAPER,SAND)
	if seen:
		picture(pages[memory],Rect2(137,131,686,236))
	else:
		draw_rect(Rect2(137,131,686,236),NAVY)
		textline("?",Rect2(140,133,680,230),70,GOLD)
	var caption := t("m"+str(memory)) if seen else t("h"+str(memory))
	if memory==6 and seen: caption=t("ending")
	textline(caption,Rect2(139,367,682,46),21,INK)
	for i in 7:
		button("photo"+str(i),str(i+1) if pics[i] else "?",Rect2(154+94*i,434,86,56),TEAL if pics[i] else NAVY,i==memory)

func _draw_options() -> void:
	block(Rect2(48,122,864,370),PAPER,SAND)
	textline(t("theme"),Rect2(68,146,176,60),20,INK,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 4:
		button("decor"+str(i),t(["auto","teal","red","blue"][i]),Rect2(252+161*i,148,151,55),[NAVY,TEAL,WINE,Color("273873")][i],gold.decor==i,18)
	textline(t("quality"),Rect2(68,216,175,60),20,INK,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 3:
		button("level"+str(i),t(["low","mid","high"][i]),Rect2(252+214*i,218,204,55),NAVY,gold.detail==i)
	draw_dashed_line(Vector2(76,298),Vector2(883,298),SAND,2,6)
	textline(t("key" if gold.assigned>=0 else "keys"),Rect2(76,309,809,42),21,INK)
	for i in 4:
		var key := OS.get_keycode_string(int(gold.shortcuts[i]))
		button("key"+str(i),t(gold.KEYS[i])+"    ["+key+"]",Rect2(72+206*i,358,196,53),TEAL,gold.assigned==i,19)
	button("reset",t("reset"),Rect2(356,428,248,46),WINE,false,18)

func _draw_result() -> void:
	block(Rect2(101,101,758,338),PAPER,GOLD)
	var demo := panel=="demo"
	var report: Dictionary = gold.result
	var taste: bool = gold.run=="taste"
	var title := t("demo") if demo else t("lunch")
	if taste: title=t("taste_ok" if report.get("passed",false) else "taste_no")
	textline(title,Rect2(135,129,690,58),33,WINE)
	draw_dashed_line(Vector2(133,200),Vector2(828,200),SAND,2,6)
	if demo or taste:
		textline(t("full" if demo else "guide_taste"),Rect2(129,220,702,86),22,INK)
	else:
		textline(t("score")+"   %d       /       "%report.score+t("best")+"   %d"%gold.best,Rect2(130,212,700,57),29,TEAL)
		textline(t("clean")+"   %d           "%report.good+t("chain")+"   %d"%report.chain,Rect2(131,271,698,52),21,INK)
	button("close",t("back"),Rect2(151,343,315,61),NAVY)
	button("title" if demo else "retry",t("title" if demo else "retry"),Rect2(494,343,315,61),TEAL)

