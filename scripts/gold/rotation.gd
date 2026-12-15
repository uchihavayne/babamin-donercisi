# Shift navigation and progress in the campaign.
extends "res://scripts/core/game_module.gd"

const Shift = preload("res://scripts/gold/shift.gd")
const DISH := Shift.MEALS
const SEATS := Shift.SEATS
const ARROW_Y := 65
const HOLD_TIME := 0.52
var shift:Shift
var lesson:Variant
var market:=false

func _init(owner_game:Node) -> void:
	super(owner_game)
	shift=Shift.new(owner_game)
	lesson=preload("res://scripts/gold/station_lesson.gd").new(owner_game)
	lesson.finished.connect(_lesson_finished)

var worktop:Variant
var held_ticket:Dictionary={}
var held_coin:Dictionary={}
var dwell:=0.0
var motion:=0.0
var hint_dir:=0
var point_time_arrow:=0.0
var point_drink := ""
var point_time := 0.0
const PAN_X := 148
const PAN_Y := 125
const PAN_D := 47
const PAN_TIME := 0.26
const HANDLE := Rect2(175,167,130,66)
func station_name(n:int) -> String:
	if n==0: return counter_text("counter_main")
	return "İskender" if n==1 else counter_text("counter_rice")

var active := false
var idx := 0
var from := 0
var direction := 1
var turn := 0.0
var room := preload("res://scripts/gold/station_room.gd").new()
var pans:Variant
var plated:Variant
var flashes := [0.0,0.0,0.0,0.0]
var flight := 0.0
var scoop := 0
var click := false
var finger := -2
var start_pos := Vector2.ZERO
var tip := ""
var tip_until := 0.0
var hold_tickets := false
# The sauce comes from the pot. There is no fourth pan in this room.
const LADLE_TIME:=0.65
const LADLE_HOME:=Vector2(77,118)
const LADLE_TARGET:=Vector2(239,158)
var lifting:=false
var ladle_pos:=LADLE_HOME
var pour_start:=LADLE_HOME
var pouring:=0.0
var take_after_pour:=false
func counter_text(key:String) -> String:
	return preload("res://scripts/gold/words.gd").get_text(key,str(game.j_LANG))

func tr2(tr_:String,en_:String) -> String:
	match tr_:
		"İSTASYONLAR": return tr_ if game.j_LANG=="tr" else counter_text("counter_stations").to_upper()
		"Kâğıt makinesine dokun": return counter_text("counter_paper")
		"Tabak": return counter_text("counter_plates")
	return tr_ if game.j_LANG=="tr" else en_

func init_art() -> void:
	if worktop==null: worktop=preload("res://scripts/gold/serving_board.gd").new(game)
	if pans==null: pans=preload("res://scripts/gold/pans.gd").new(game)
	if plated==null: plated=preload("res://scripts/gold/plated.gd").new(game)

func unlocked(n:int) -> bool:
	if n==0: return true
	return n in [1,2] and int(game.j_G.up.get(DISH[n],0))>0

func reset() -> void:
	cancel()
	lesson.active=false
	market=false
	active=false
	idx=0
	from=0
	turn=0.0
	tip_until=0.0
	flight=0.0
	point_time=0.0
	point_time_arrow=0.0
	pouring=0.0
	take_after_pour=false
	flashes.fill(0.0)

func start() -> void:
	reset()
	if not game.gold.run.is_empty(): return
	shift.begin()
	active=unlocked(1) or unlocked(2)
	if active:
		init_art()
		hold_tickets=bool(game.j_G.stats.get("holdTickets",0))
		# The new counter contributes one portion to the shared trays at opening.
		var g:Dictionary=game.j_G
		g.meat=maxf(g.meat,4.0)
		if unlocked(1):
			g.stock.yogurt=maxf(g.stock.yogurt,4.0)
			g.stockAnim.yogurt=g.stock.yogurt

func finish() -> void:
	if active: game.controls.release_all()
	reset()

func neighbor(dir:int) -> int:
	for hops in range(1,DISH.size()):
		var n:=posmod(idx+hops*dir,DISH.size())
		if unlocked(n): return n
	return idx

func modal() -> bool:
	return game.j_G.get("scene","")=="shop" and (market or lesson.active)

func back() -> bool:
	if not modal(): return false
	if lesson.active: lesson.skip()
	else: market=false
	return true

func open_market() -> void:
	if game.j_G.scene!="shop" or lesson.active: return
	market=true
	game.j_SHOP.sec=null
	game.j_IN.pressed=false
	hold_tickets=bool(game.j_G.stats.get("holdTickets",0))
	init_art()

func resume_lesson() -> void:
	if game.j_G.scene!="shop" or lesson.active: return
	for n in [1,2]:
		if unlocked(n) and (int(game.j_G.stats.get("stationLessons",0)) & (1 << (n-1)))==0:
			market=false
			game.controls.release_all()
			game.j_IN.pressed=false
			lesson.start(n)
			return

func _lesson_finished(n:int) -> void:
	var stats:Dictionary=game.j_G.stats
	stats.stationLessons=int(stats.get("stationLessons",0)) | (1 << (n-1))
	game.j_IN.pressed=false
	game.save_system.f_saveAll()
	resume_lesson()

func guest(i:int) -> Dictionary:
	return shift.guest(i)

func tick(dt:float) -> void:
	if lesson.active and game.j_G.scene=="shop": lesson.tick(dt)
	if not active: return
	var g:Dictionary=game.j_G
	if g.scene=="pause":
		cancel()
		return
	if g.scene!="play":
		active=false
		cancel()
		return
	turn=maxf(turn-dt,0.0)
	if pouring>0:
		pouring=maxf(0.0,pouring-dt)
		if pouring<=0:
			var collect_now:=take_after_pour and idx==1
			take_after_pour=false
			if collect_now: take()
	point_time=maxf(0.0,point_time-dt)
	flight=maxf(flight-dt,0.0)
	tip_until=maxf(0.0,tip_until-dt)
	for i in 4: flashes[i]=maxf(0,flashes[i]-dt*4.5)
	point_time_arrow=maxf(0.0,point_time_arrow-dt)
	if click and hold_tickets and motion<=6.0 and not held_ticket.is_empty():
		if g.hand!=null or not shift.waiting(held_ticket) or not held_coin.is_empty(): return
		dwell+=dt
		if dwell>=HOLD_TIME:
			var target:=shift.station(held_ticket)
			var number:=int(held_ticket.slot)
			cancel()
			go(target)
			if target==0: choose_ticket(number)

func notice(msg:String,seconds:=1.6) -> void:
	tip=msg
	tip_until=seconds

func cancel() -> void:
	if lesson!=null and lesson.active: lesson.cancel()
	lifting=false
	click=false
	finger=-2
	held_ticket={}
	held_coin={}
	dwell=0.0
	motion=0.0

func drink_name(kind:String) -> String:
	match kind:
		"ayran": return "Ayran"
		"cola": return counter_text("counter_cola")
		_: return "Fanta"

func choose_ticket(slot:int) -> void:
	var c:=guest(slot)
	if c.is_empty(): return
	var target:=shift.station(c)
	var what:=shift.key(c)
	if target!=idx:
		hint_dir=1 if posmod(target-idx,DISH.size())==1 else -1
		point_time_arrow=1.7
		notice(station_name(target))
	elif what in Shift.DRINKS:
		point_drink=what
		point_time=1.7
		notice(drink_name(what))
	else:
		notice(game.food.word(what))

func coin_at(p:Vector2) -> Dictionary:
	var best:Dictionary={}
	var limit:=12.0
	for coin in game.j_G.coins:
		if not coin.landed: continue
		var distance:=p.distance_to(Vector2(coin.x,coin.y))
		if distance<limit:
			limit=distance
			best=coin
	return best

func ticket_at(p:Vector2) -> Dictionary:
	if idx==0:
		for i in SEATS:
			var c:=guest(i)
			if not c.is_empty() and game.order_bubble_rect(c).has_point(p): return c
	else:
		for i in SEATS:
			if receipt(i).has_point(p): return guest(i)
	return {}

func go(target:int,dir:=0) -> void:
	if not active or not unlocked(target): return
	if game.j_G.hand!=null and target!=0:
		notice(counter_text("counter_hands"))
		return
	if idx==target: return
	point_time_arrow=0.0
	point_time=0.0
	game.controls.clear_navigation()
	game.reset_mouse_cut()
	game.pointer(Vector2(240,198) if game.j_G.hand!=null else Vector2(240,100))
	from=idx
	idx=target
	direction=dir if dir!=0 else (1 if posmod(idx-from,DISH.size())==1 else -1)
	turn=PAN_TIME
	tip_until=0.0
	flight=0.0
	flashes.fill(0.0)
	J.method(game.j_SFX,"ui",[])

func at_pot(p:Vector2) -> bool:
	return Rect2(18,108,103,43).has_point(p) or Rect2(75,82,44,39).has_point(p)

func over_plate(p:Vector2) -> bool:
	return ((p-Vector2(240,197))/Vector2(66,34)).length_squared()<=1.0

func pour_sauce(origin:Vector2) -> void:
	var layers:Dictionary=shift.sides[1]
	if layers.has("sos") or pouring>0: return
	if not layers.has("pide"):
		notice(counter_text("counter_pita_first"))
		return
	layers.sos=game.food._need("sos")
	pour_start=origin
	pouring=LADLE_TIME
	tip_until=0.0
	flight=0.0
	J.method(game.j_SFX,"pour",[])

func ladle_hint() -> String:
	return counter_text("counter_drag")

func step(dir:int) -> void:
	go(neighbor(dir),dir)

func _phone_navigation() -> bool:
	# Once a phone is available, reserve the left edge for calls and
	# receipts. Keep the same navigation positions throughout the shift.
	return J.truth(J.method(game.j_TUN,"phoneOn",[game.j_G])) and not game.phone_system.f_fermanKuryeYasak()

func arrow(p:Vector2) -> int:
	if _phone_navigation():
		if p.x<448 or p.y<31 or p.y>=92: return 0
		return -1 if p.y<61 else 1
	if absf(p.y-ARROW_Y)>18: return 0
	if p.x<=32: return -1
	if p.x>=448: return 1
	return 0

func receipt(i:int) -> Rect2:
	var count:=clampi(int(game.j_G.cfg.slots),1,SEATS)
	var who:=guest(i)
	var height:=43
	if not who.is_empty() and ticket_details(who):
		var details:int=who.items[shift.remaining(who)].get("yok",[]).size()+who.done.count(false)-1
		height+=36 if details>3 else 18
	return Rect2(roundi(242-count*29.5)+i*59,37,55,height)

func ticket_details(who:Dictionary) -> bool:
	var first:=shift.remaining(who)
	if first<0: return false
	return not who.items[first].get("yok",[]).is_empty() or who.done.count(false)>1

func draw_ticket_details(who:Dictionary,x:int,y:int,t:float) -> void:
	var first:=shift.remaining(who)
	var omit:Array=who.items[first].get("yok",[])
	var extra:Array=[]
	for j in range(first+1,who.items.size()):
		if not who.done[j]: extra.append(who.items[j])
	# Keep actual side dishes visible even with two excluded ingredients.
	var split:=extra.size()+omit.size()>3
	var slots:=omit.size()+(0 if split else extra.size())
	var left:=x+27-(slots-1)*8
	game.f_hl(x+4,y+35,47,"#cba273")
	for j in omit.size():
		game.order_draw.order_badge(omit[j],left+j*16,y+44,true)
	left+=omit.size()*16
	if split:
		left=x+27-(extra.size()-1)*8
	for j in extra.size():
		game.order_draw.order_icon(extra[j],left+j*16,y+(62 if split else 44),t)

func at_counter(p:Vector2) -> int:
	for i in SEATS:
		var c:=guest(i)
		if c.is_empty(): continue
		var r:Rect2=game.order_bubble_rect(c)
		if r.merge(Rect2(c.x-18,c.y-51,36,40)).has_point(p): return i
	return -1

func handle(e:InputEvent) -> bool:
	if modal():
		if lesson.active: return lesson.handle(e)
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_BACK]: return back()
		if e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B: return back()
		return false
	if not active or game.j_G.scene!="play" or game.suspended or game.overlay_open:
		cancel()
		return false
	var g:Dictionary=game.j_G
	if g.crate.open or g.drag!=null or not game.stations.counter_input_allowed(): return false
	if e is InputEventKey:
		var key:int=e.keycode if e.keycode!=0 else e.physical_keycode
		if key in [KEY_LEFT,KEY_RIGHT]:
			if e.pressed and not e.echo and turn<=0 and not click: step(1 if key==KEY_RIGHT else -1)
			return true
		if idx!=0 and key in [KEY_ESCAPE,KEY_BACK,KEY_P,KEY_F11]: return false
		if turn>0 and key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: return true
		if idx!=0 and e.pressed and not e.echo and turn<=0 and not click:
			if key in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
				take()
				return true
			elif idx==1 and key==KEY_4: pour_sauce(LADLE_HOME)
			elif key>=KEY_1 and key<=KEY_4: add(key-KEY_1)
		return idx!=0
	if e is InputEventJoypadButton:
		if e.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			if e.pressed and turn<=0 and not click:
				game.controls.set_mode("controller")
				step(1 if e.button_index==JOY_BUTTON_RIGHT_SHOULDER else -1)
			return true
		if idx!=0 or turn>0:
			if e.button_index==JOY_BUTTON_START: return false
			if e.pressed and not click and turn<=0:
				game.controls.set_mode("controller")
				if e.button_index==JOY_BUTTON_B: go(0)
				elif e.button_index==JOY_BUTTON_A: pad_action()
			return true
	if (idx!=0 or turn>0) and e is InputEventJoypadMotion: return true
	# A press on the pause menu may resume on the down edge. Its release
	# belongs to DeviceInput even if the current view is now a side station.
	if not click and (game.controls.touch_id>=0 or game.controls.mouse_station or not game.controls.press_sources.is_empty()):
		return false
	if e is InputEventScreenDrag or e is InputEventMouseMotion:
		if click or idx!=0 or turn>0.0:
			if click:
				if e is InputEventScreenDrag and e.index!=finger: return true
				if e is InputEventMouseMotion and finger!=-1: return true
				motion=maxf(motion,start_pos.distance_to(e.position))
				if lifting: ladle_pos=e.position
			game.pointer(e.position)
			return true
		return false
	if not (e is InputEventScreenTouch or e is InputEventMouseButton): return false
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return idx!=0
	var p:Vector2=e.position
	var touch:=e is InputEventScreenTouch
	var id:int=e.index if touch else -1
	if e.pressed:
		if turn>0 or click: return true
		if idx==0:
			# Keep the entire dispenser available to the original pour / pickup logic.
			var machine:Dictionary=game.j_ST.drinkM
			if Rect2(machine.x,machine.y,machine.w,machine.h).has_point(p):
				point_time=0.0
				return false
			if arrow(p)==0 and coin_at(p).is_empty():
				var slot:=at_counter(p)
				if slot<0 or shift.station(guest(slot))==0: return false
		if game.controls.touch_id>=0 or game.controls.mouse_station: return true
		game.controls.set_mode("touch" if touch else "mouse")
		start_pos=p
		if idx==1 and at_pot(p) and ticket_at(p).is_empty() and not shift.sides[1].has("sos"):
			lifting=true
			ladle_pos=p
			tip_until=0
			J.method(game.j_SFX,"pick",[])
		held_coin=coin_at(p) if idx==0 else {}
		held_ticket=ticket_at(p) if hold_tickets and held_coin.is_empty() and g.hand==null else {}
		dwell=0.0
		motion=0.0
		finger=id
		click=true
		game.pointer(p)
		return true
	if not click: return idx!=0 or turn>0
	if id!=finger: return true
	var ladle:=lifting
	var coin:=held_coin
	var distance:=maxf(motion,p.distance_to(start_pos))
	cancel()
	if touch and e.canceled: return true
	if ladle:
		if over_plate(p): pour_sauce(p)
		else: notice(ladle_hint())
		return true
	# A release cannot transfer an input from the till to navigation.
	if not coin.is_empty():
		if distance<=22.0:
			for n in g.coins.size():
				if is_same(g.coins[n],coin):
					game.payment_system.f_collectCoin(n,false)
					break
		return true
	var ar:=arrow(start_pos)
	if ar!=0:
		if distance<=12.0 and arrow(p)==ar: step(ar)
	elif distance<=16.0:
		tap(start_pos)
	return true

func pad_action() -> void:
	var keys:Array=game.food.DISHES[DISH[idx]][2]
	for i in keys.size():
		if shift.sides[idx].has(keys[i]): continue
		if idx==1 and i==3: pour_sauce(LADLE_HOME)
		else: add(i)
		return
	take()

func tap(p:Vector2) -> void:
	var g:Dictionary=game.j_G
	if idx==0:
		var seat_id:=at_counter(p)
		if seat_id>=0:
			var c:=guest(seat_id)
			if g.hand!=null:
				var delivered:int=c.done.count(true)
				game.f_deliver(c)
				if g.hand==null and c.done.count(true)>delivered and false not in c.done and not c.get("mad",false):
					notice(counter_text("counter_enjoy"),1.0)
			else: choose_ticket(seat_id)
		return
	if p.x>=441 and p.y<=30:
		game.controls.release_all()
		g.scene="pause"
		return
	for i in SEATS:
		if receipt(i).grow(2).has_point(p):
			choose_ticket(i)
			return
	var spacing:=63 if idx==1 else PAN_D
	var count:=3 if idx==1 else 4
	if p.y>=PAN_Y-7 and p.y<PAN_Y+37 and p.x>=PAN_X-2 and p.x<PAN_X+spacing*count-2:
		add(int((p.x-PAN_X+2)/spacing))
	elif HANDLE.has_point(p): take()

func add(i:int) -> void:
	if idx<=0 or i<0 or i>3 or (idx==1 and i==3): return
	var id:String=DISH[idx]
	var layers:Dictionary=shift.sides[idx]
	var key:String=game.food.DISHES[id][2][i]
	var need:int=game.food._need(key)
	if layers.has(key): return
	var g:Dictionary=game.j_G
	if key in ["dana","tavuk_et"]:
		if g.meat<need:
			notice(counter_text("counter_cut"))
			return
		g.meat-=need
	if key=="yogurt":
		if g.stock.yogurt<need:
			notice(counter_text("counter_stock"))
			return
		g.stock.yogurt-=need
	layers[key]=need
	flashes[i]=1.0
	scoop=i
	flight=0.20
	tip_until=0
	J.method(game.j_SFX,"ding" if game.food.complete(id,layers) else ("pour" if key in ["sos","su","yogurt","tereyag"] else "scoop"),[])

func take() -> void:
	if idx<=0 or game.j_G.hand!=null: return
	var id:String=DISH[idx]
	var layers:Dictionary=shift.sides[idx]
	if idx==1 and pouring>0:
		take_after_pour=game.food.complete(id,layers)
		return
	if not game.food.complete(id,layers):
		for key in game.food.DISHES[id][2]:
			if not layers.has(key):
				notice(ladle_hint() if idx==1 and key=="sos" else game.food.word(key))
				return
	if shift.oldest(id).is_empty():
		notice(counter_text("counter_wait_plate"))
		return
	var it:Dictionary=game.food.item(id)
	it.foodLayers=layers
	shift.sides[idx]={}
	game.j_G.hand=it
	go(0)
	notice(counter_text("counter_serve"))

func put_back(it:Dictionary) -> bool:
	var n:=DISH.find(game.food.dish(it))
	if n<=0 or not shift.sides[n].is_empty(): return false
	shift.sides[n]=it.foodLayers
	return true

func draw_finished(id:String,x:float,y:float) -> void:
	init_art()
	var layers:Dictionary={}
	for key in game.food.DISHES[id][2]: layers[key]=game.food._need(key)
	plated.draw(id,layers,x,y,game.j_G.t,false)

func label(s:String,x:float,y:float,c:String,w:int=100) -> void:
	game.text_draw.f_txt(game.text_draw.kisalt(s,w),roundf(x),y,c,{"align":"c"})

func draw(t:float) -> void:
	var ctx:Variant=game.j_ctx
	if turn>0.0:
		var k:=smoothstep(0.0,1.0,1.0-turn/PAN_TIME)
		var offset:=roundi(480*direction*k)
		for a in 2:
			ctx.save()
			ctx.translate(-offset+480*a*direction,0.0)
			paint(from if a==0 else idx,t)
			ctx.restore()
	else: paint(idx,t)
	if idx!=0 or turn>0: game.hud_draw.f_drawHUD(t)
	if game.j_G.crate.open: return
	var phone_nav:=_phone_navigation()
	for sign_ in [-1,1]:
		var cx:=16 if sign_<0 and not phone_nav else 464
		var cy:=ARROW_Y
		if phone_nav: cy=45 if sign_<0 else 76
		var target:=neighbor(sign_)
		var waiting:=shift.count_at(target)
		# With just two counters, both arrows lead to the same place.
		if sign_<0 and target==neighbor(1): waiting=0
		if hint_dir==sign_ and point_time_arrow>0: cx+=roundi(sign_*1.8*sin(t*14))
		var hover:bool=arrow(Vector2(game.j_IN.x,game.j_IN.y))==sign_ and not game.j_TOUCH
		game.f_rrect(cx-11,cy-13,23,29,4,"#2e1921")
		game.f_rrect(cx-10,cy-12,21,25,3,"#f4bc6b")
		game.f_rrect(cx-9,cy-11,19,23,3,"#c95233" if hover else "#8d3224")
		for a in range(-6,7):
			var xp:int=cx+sign_*(3-absi(a))-1
			game.f_fr(xp,cy+a+1,3,1,"#4c271e")
			game.f_fr(xp,cy+a,3,1,"#fff3c5")
		if waiting>0:
			game.f_disc(cx+sign_*7,cy-12,6,"#43272a")
			game.f_disc(cx+sign_*7,cy-13,5,"#f8cd75")
			label(str(waiting),cx+sign_*7,cy-17,"#42211c",10)
		if point_time_arrow>0 and hint_dir==sign_:
			game.f_rrectOut(cx-12,cy-14,25,30,4,"#ffe586")
	if dwell>0 and not held_ticket.is_empty():
		var r:Rect2=receipt(int(held_ticket.slot)) if idx!=0 else game.order_bubble_rect(held_ticket)
		game.f_fr(r.position.x+3,r.position.y+2,(r.size.x-6)*minf(dwell/HOLD_TIME,1),2,"#bd472d")
	# The counter shares the lower edge with the game’s own service hints.
	if idx==0 and game.j_G.hintT>0.0: return
	var cap:=tip if tip_until>0.0 else ""
	if idx==1 and (lifting or pouring>0): return
	if cap.is_empty() and game.controls.mode!="controller" and idx==1 and shift.sides[1].size()==3 and not shift.sides[1].has("sos"):
		cap=ladle_hint()
	if cap.is_empty() and idx!=0 and game.food.complete(DISH[idx],shift.sides[idx]):
		cap=counter_text("counter_ready") if not shift.oldest(DISH[idx]).is_empty() else counter_text("counter_wait")
	if cap.is_empty() and idx!=0 and game.controls.mode=="controller":
		for item in game.food.DISHES[DISH[idx]][2]:
			if not shift.sides[idx].has(item):
				cap="A   "+game.food.word(item)
				break
	if cap.is_empty() and idx!=0: cap=station_name(idx)
	if cap.is_empty(): return
	var width:=maxi(84,int(game.f_textW(cap,1))+14)
	game.f_rrect(240-width*0.5,247,width,16,3,"#372327")
	game.f_rrectOut(240-width*0.5,247,width,16,3,"#cd8951")
	label(cap,240,251,"#ffeab2",width-6)

func paint(n:int,t:float) -> void:
	if n==0:
		game.draw_original_play(t)
		if point_time>0 and idx==0 and not game.j_G.crate.open:
			var pos:Array=game.drink_system.f_cupPos(point_drink)
			var ty:float=game.j_ST.drinkM.y-7+roundf(1.5*sin(t*12))
			for j in 5:
				game.f_fr(pos[0]-5+j,ty+j,11-j*2,2,"#563220")
				game.f_fr(pos[0]-4+j,ty+j,9-j*2,1,"#ffdc72")
		return
	room.ladle_lifted=n==1 and (lifting or pouring>0)
	room.draw(game,n,t)
	var id:String=DISH[n]
	var layers:Dictionary=shift.sides[n]
	_draw_tickets(n,t)
	worktop.rack(n,PAN_X,PAN_Y)
	var spacing:=63 if n==1 else PAN_D
	var count:=3 if n==1 else 4
	for i in count:
		var key:String=game.food.DISHES[id][2][i]
		var x:=PAN_X+i*spacing
		var has:=layers.has(key)
		pans.draw(key,x,PAN_Y,spacing-3,32,t,flashes[i] if idx==n else 0.0,0.68 if has else 1.0)
		if has:
			game.f_disc(x+spacing-8,PAN_Y+3,4,"#20503c")
			game.icon_draw.f_drawCheck(x+spacing-8,PAN_Y+3,"#fff4ca")
	worktop.board(n,240,197,game.food.complete(id,layers))
	var pouring_here:=n==1 and pouring>0
	var phase:=1.0-pouring/LADLE_TIME
	if pouring_here: plated.sauce_amount=smoothstep(0.3,0.83,phase)
	plated.draw(id,layers,240,197,t,true)
	plated.sauce_amount=1.0
	if n==1:
		if lifting:
			var pos:=ladle_pos.clamp(Vector2(18,52),Vector2(430,232))
			room.draw_ladle(game,pos,-1.0,t)
		elif pouring_here:
			var pos:=pour_start.lerp(LADLE_TARGET,smoothstep(0,0.21,phase))
			pos=pos.lerp(LADLE_HOME,smoothstep(0.82,1.0,phase))
			room.draw_ladle(game,pos,clampf((phase-0.20)/0.63,0,1),t)
	if n==idx and flight>0:
		var k:=1.0-flight/0.2
		var xx:=lerpf(PAN_X+(spacing-3)*0.5+scoop*spacing,240,k)
		var yy:=lerpf(140,195,k)-sin(k*PI)*23
		var key:String=game.food.DISHES[id][2][scoop]
		game.f_ell(xx,yy,3,1,"#664133")
		var colors:Dictionary={"dana":"#91401f","sos":"#d13919","pirinc":"#f1d399","tavuk_et":"#ce7b38","biber":"#6b9629","tereyag":"#f8bd36","nane":"#6b9631","su":"#9ed6e2","pide":"#da924c"}
		game.f_ell(xx,yy-1,3,2,colors.get(key,"#fff7db"))


# Empty places leave just the clip on the rail. The oldest matching
# ticket shows the work in progress when multiple guests order the same dish.
func _draw_tickets(n:int,t:float) -> void:
	for i in mini(SEATS,int(game.j_G.cfg.slots)):
		var r:=receipt(i)
		var who:=guest(i)
		var x:=roundi(r.position.x)
		var y:=roundi(r.position.y)
		if not who.is_empty():
			var here:=n==shift.station(who)
			y+=roundi(3.0*(1.0-who.bubble))-(2 if here else 0)
			var more:=int(r.size.y)-43
			game.f_fr(x+2,y+3,54,41+more,"#4f302a")
			game.f_fr(x,y,55,42+more,"#663e29")
			game.f_fr(x+1,y+1,53,39+more,"#fff1ce" if here else "#ead4ae")
			for j in 11: game.f_fr(x+2+j*5,y+40+more,3,1,"#ffedc0")
			game.f_fr(x+1,y+1,53,3,"#b74028" if here else "#b3875c")
			game.f_hl(x+4,y+5,47,"#daac79")
			var what:=shift.key(who)
			game.order_draw.order_icon(who.items[shift.remaining(who)],x+27,y+16,t,what=="wrap")
			var title:String=game.food.word(what)
			match what:
				"wrap": title=game.food.word("wrap")
				"fbox": title=counter_text("counter_fries")
				"sweet": title=counter_text("counter_dessert")
				"cola","ayran","fanta": title=drink_name(what)
			label(title,x+27,y+26,"#572c1e",51)
			if more>0: draw_ticket_details(who,x,y,t)
			var progress:=shift.progress(who)
			for j in 4:
				game.f_fr(x+8+10*j,y+36+more,8,2,"#277b5c" if progress>j*0.25 else "#bd9264")
			if who.patience<0.3: game.f_fr(x+1,y+4,2,35+more,"#c83520")
		else: y=33
		game.f_fr(x+23,29,9,y-23,"#38282a")
		game.f_fr(x+24,30,7,y-25,"#898586")
		game.f_fr(x+25,30,2,y-26,"#e4d4b9")

func draw_shop(t:float) -> void:
	if lesson.active:
		lesson.draw(t)
		return
	# The counter ledger shares the binding and paper of the two memories.
	game.f_fr(0,0,480,270,"#234743")
	for x in range(0,480,32):
		game.f_vl(x,0,270,"#173836")
		game.f_vl(x+1,0,270,"#305552")
	for i in 20: game.f_fr(i*24,0,24,5,"#9c3324" if i%2 else "#ffebc6")
	game.text_draw.f_txt(counter_text("counter_stations"),27,17,"#ffedc4",{"sc":2})
	label(counter_text("counter_cash")+str(int(game.j_G.money)),322,21,"#ffda80",121)
	if game.f_button(394,11,66,26,counter_text("counter_back"),"#993730",false):
		market=false
		return
	game.f_rrect(19,47,446,181,6,"#112b2b")
	game.f_rrect(16,42,448,181,6,"#462324")
	game.f_rrect(18,44,444,176,5,"#ae4134")
	game.f_rrect(22,47,436,169,4,"#cd9255")
	game.f_rrect(22,47,436,165,4,"#fff0cb")
	game.f_fr(235,47,10,165,"#ebc892")
	game.f_vl(240,47,165,"#b27c4b")
	for yy in range(61,209,23):
		for x in [233,247]: game.f_disc(x,yy,2,"#5b3a2c")
		game.f_fr(233,yy-1,15,3,"#936136")
		game.f_hl(233,yy-1,15,"#f9db96")
	for n in [1,2]:
		var x:int=129 if n==1 else 351
		var id:String=DISH[n]
		var cost:Variant=game.upgrade_system.price(game.equipment_system.f_upgById(id))
		var owned:=unlocked(n)
		var can_buy:bool=not owned and cost!=null and game.j_G.money>=cost
		var title:= "İskender" if n==1 else counter_text("counter_rice")
		game.text_draw.f_txt(title,x,58,"#522a24",{"sc":2,"align":"c","maxw":192})
		game.f_hl(x-83,81,166,"#d4ac75")
		var layers:Dictionary={}
		for key in game.food.DISHES[id][2]: layers[key]=game.food._need(key)
		plated.draw(id,layers,x,116,t,true)
		var desc:=counter_text("counter_pita_desc") if n==1 else counter_text("counter_rice_desc")
		label(desc,x,149,"#683f2e",192)
		if owned:
			game.icon_draw.f_drawCheck(x-48,186,"#236453")
			label(counter_text("counter_open"),x+6,182,"#19524e",138)
		elif can_buy:
			if game.f_button(x-84,169,168,32,counter_text("counter_buy")+str(cost),"#146659",false):
				if game.upgrade_system.buy(id):
					J.method(game.j_SFX,"ding",[])
					return
		else:
			game.f_rrect(x-84,169,168,32,3,"#735946")
			label("$"+str(cost)+"   /   "+counter_text("counter_poor"),x,181,"#ffe6b8",159)
	label(counter_text("counter_switch"),109,240,"#ffedc4",163)
	var mode:=counter_text("counter_hold") if hold_tickets else counter_text("counter_arrows")
	if game.f_button(204,230,246,28,mode,"#36665f",false):
		hold_tickets=not hold_tickets
		game.j_G.stats.holdTickets=int(hold_tickets)
		game.save_system.f_saveAll()

