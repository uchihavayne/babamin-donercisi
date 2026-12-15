# One new counter, one memory, one dish. Practice owns its plate and never
# borrows the customer's order, shop inventory, shift clock or till.
extends "res://scripts/core/game_module.gd"

signal finished(station:int)

enum { STORY, PRACTICE, READY }
const READ := Rect2(203,176,202,31)
const OMIT := Rect2(70,176,109,31)
const SKIP := Rect2(399,8,72,29)
const DONE := Rect2(156,236,168,29)
const PAN_X := 148
const PAN_Y := 125
const INK := "#432930"
const PAPER := "#fff1ce"
const GOLD := "#ffd270"
const GREEN := "#19524e"
const RED := "#962e28"

var active:=false
var station:=0
var stage:=STORY
var layers:Dictionary={}
var _keys:Array=[]
var _dish:=""
var _clock:=0.0
var _splash:=0.0
var _scoop:=-1
var _pour:=0.0
var _from:=Vector2.ZERO
var _finger:=-2
var _origin:=Vector2.ZERO
var _pointer:=Vector2.ZERO
var _motion:=0.0
var _lifting:=false
var _chicken:Canvas

func start(n:int)->void:
	if n not in [1,2] or active: return
	cancel()
	game.kitchen.init_art()
	active=true
	station=n
	stage=STORY
	_dish=game.kitchen.DISH[n]
	_keys=game.food.DISHES[_dish][2]
	layers={}
	_clock=0.0
	_pour=0.0
	_splash=0.0
	_scoop=-1

func cancel()->void:
	_finger=-2
	_motion=0.0
	_lifting=false

func skip()->void:
	if not active: return
	cancel()
	active=false
	finished.emit(station)

func tick(dt:float)->void:
	if not active or game.suspended: return
	_clock+=dt
	_splash=maxf(_splash-dt,0.0)
	if _pour>0:
		_pour=maxf(0.0,_pour-dt)
		if _pour==0: _check()

func _check()->void:
	if stage==PRACTICE and _pour<=0 and game.food.complete(_dish,layers):
		stage=READY
		J.method(game.j_SFX,"ding",[])

func _next()->int:
	for i in _keys.size():
		if not layers.has(_keys[i]): return i
	return -1

func _add(i:int,p:Vector2)->void:
	if stage!=PRACTICE or i<0 or i>=_keys.size() or _pour>0: return
	var key:String=_keys[i]
	if layers.has(key): return
	if key=="sos":
		if not layers.has("pide"): return
		_from=p
		_pour=game.kitchen.LADLE_TIME
		_splash=0
	else:
		_scoop=i
		_splash=0.22
	layers[key]=game.food._need(key)
	J.method(game.j_SFX,"pour" if key in ["sos","tereyag","yogurt"] else "scoop",[])
	_check()

func _proceed()->void:
	match stage:
		STORY:
			stage=PRACTICE
			J.method(game.j_SFX,"ui",[])
		READY: skip()

func handle(e:InputEvent)->bool:
	if not active: return false
	if game.suspended:
		cancel()
		return true
	if e is InputEventKey:
		if not e.pressed or e.echo: return true
		var key:int=e.keycode if e.keycode!=0 else e.physical_keycode
		if key in [KEY_ESCAPE,KEY_BACK]: skip()
		elif _finger==-2:
			if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: _proceed()
			elif key>=KEY_1 and key<=KEY_4: _add(key-KEY_1,game.kitchen.LADLE_HOME)
		return true
	if e is InputEventJoypadButton:
		if e.pressed and e.button_index==JOY_BUTTON_B: skip()
		elif e.pressed and e.button_index==JOY_BUTTON_A and _finger==-2:
			if stage==PRACTICE: _add(_next(),game.kitchen.LADLE_HOME)
			else: _proceed()
		return true
	if e is InputEventScreenDrag or e is InputEventMouseMotion:
		var source:int=e.index if e is InputEventScreenDrag else -1
		if source==_finger:
			_pointer=e.position
			_motion=maxf(_motion,_origin.distance_to(_pointer))
		return true
	if not (e is InputEventScreenTouch or e is InputEventMouseButton): return true
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return true
	var touch:=e is InputEventScreenTouch
	var finger:int=e.index if touch else -1
	var p:Vector2=e.position
	if e.pressed:
		if _finger!=-2: return true
		_finger=finger
		_origin=p
		_pointer=p
		_lifting=stage==PRACTICE and station==1 and game.kitchen.at_pot(p) and layers.has("pide") and not layers.has("sos")
		if _lifting: J.method(game.j_SFX,"pick",[])
		return true
	if finger!=_finger: return true
	var had_ladle:=_lifting
	var distance:=maxf(_motion,_origin.distance_to(p))
	cancel()
	if touch and e.canceled: return true
	if had_ladle:
		if game.kitchen.over_plate(p): _add(3,p)
	elif distance<=14:
		match stage:
			STORY:
				if OMIT.has_point(_origin): skip()
				elif READ.has_point(_origin): _proceed()
			PRACTICE:
				if SKIP.has_point(_origin):
					skip()
				else:
					var step:=_spacing()
					if Rect2(PAN_X-2,PAN_Y-7,step*_count(),44).has_point(_origin):
						_add(int((_origin.x-PAN_X+2)/step),Vector2.ZERO)
			READY:
				if DONE.has_point(_origin) or game.kitchen.over_plate(_origin): _proceed()
	return true

func _spacing()->int:
	return 63 if station==1 else 47

func _count()->int:
	return 3 if station==1 else 4

func _text(s:String,x:int,y:int,c:String,limit:int,scale:int=1,align:String="c")->void:
	game.text_draw.f_txt(s,x,y,c,{"align":align,"sc":scale,"maxw":limit})

func _button(r:Rect2,s:String,c:String)->void:
	var press:=_finger!=-2 and r.has_point(_origin) and _motion<14
	var y:=int(r.position.y)+(2 if press else 0)
	var x:=int(r.position.x)
	var w:=int(r.size.x)
	var h:=int(r.size.y)-3
	game.f_rrect(x,r.position.y+3,w,h,3,INK)
	game.f_rrect(x,y,w,h,3,c)
	game.f_rrectOut(x,y,w,h,3,INK)
	game.f_hl(x+3,y+1,w-6,"#e3b76e")
	_text(s,x+w/2,y+(h-8)/2,PAPER,w-9)

func _story()->void:
	game.f_fr(0,0,480,270,"rgba(25,13,22,.53)")
	# Cloth-bound notebook and a strip of tape on the old shop photo.
	game.f_rrect(51,46,384,187,7,"rgba(28,13,18,.52)")
	game.f_rrect(49,41,382,187,6,INK)
	game.f_rrect(51,43,378,183,5,RED)
	game.f_rrect(54,45,372,178,4,"#c38d58")
	game.f_rrect(55,44,370,175,4,"#ecd4aa")
	game.f_rrect(57,44,131,173,3,"#f7e5ba")
	game.f_rrect(192,44,231,173,3,PAPER)
	game.f_fr(187,44,7,174,"#d4ae7d")
	game.f_vl(190,45,172,"#886049")
	game.f_vl(194,44,174,"#e9cd9c")
	for y in range(61,212,22):
		for x in [185,195]: game.f_disc(x,y,2,"#674535")
		game.f_fr(185,y-1,11,2,"#af8560")
		game.f_hl(185,y-1,10,"#fce3b5")
	game.f_fr(71,58,109,109,"#bb9360")
	game.f_fr(69,56,109,109,"#fffced")
	game.father_art.portrait(game,Rect2(73,60,100,96))
	game.f_fr(105,51,37,12,"rgba(219,192,127,.76)")
	_text(game.kitchen.counter_text("counter_notebook"),206,59,RED,182,1,"l")
	game.f_hl(206,72,195,"#d6aa74")
	_text("İskender" if station==1 else game.kitchen.counter_text("counter_rice"),206,81,INK,193,2,"l")
	var start_line:=0 if station==1 else 3
	for i in 3:
		var line_text:String=game.kitchen.counter_text("counter_story_"+str(start_line+i))
		game.f_hl(206,122+16*i,195,"#e5d2aa")
		_text(line_text,206,111+16*i,INK,195,1,"l")
	_button(OMIT,game.kitchen.counter_text("counter_skip"),"#745343")
	_button(READ,game.kitchen.counter_text("counter_prepare"),GREEN)

func _guide()->String:
	var n:=_next()
	if stage==READY: return game.kitchen.counter_text("counter_lesson_serve")
	if _pour>0 or n<0: return game.kitchen.counter_text("counter_soak")
	if _lifting: return game.kitchen.counter_text("counter_drop")
	if station==1:
		return [
			game.kitchen.counter_text("counter_tap_pita"),
			game.kitchen.counter_text("counter_beef"),
			game.kitchen.counter_text("counter_yogurt"),
			game.kitchen.counter_text("counter_sauce")
		][n]
	return [
		game.kitchen.counter_text("counter_tap_rice"),
		game.kitchen.counter_text("counter_chicken"),
		game.kitchen.counter_text("counter_pepper"),
		game.kitchen.counter_text("counter_butter")
	][n]

func _banner()->void:
	var name_:String="İskender" if station==1 else game.kitchen.counter_text("counter_rice")
	var title:String=game.kitchen.counter_text("counter_ready") if stage==READY else name_
	game.f_rrect(105,9,270,62,5,INK)
	game.f_rrect(107,9,266,59,4,GREEN)
	game.f_rrectOut(108,10,264,57,4,"#dcaf6c")
	for x in [117,362]:
		game.f_disc(x,19,2,"#a56f43")
		game.f_hl(x-1,18,2,GOLD)
	_text(title,240,17,GOLD,234,2)
	_text(_guide(),240,40,PAPER,250)
	for i in 4:
		var added:=layers.has(_keys[i]) and not (i==3 and _pour>0)
		game.f_fr(194+i*24,56,20,4,"#0e3236")
		game.f_fr(195+i*24,56,18,3,GOLD if added else "#718e84")
	if stage==READY:
		_button(DONE,game.kitchen.counter_text("counter_take"),GREEN)
	else:
		_button(SKIP,game.kitchen.counter_text("counter_skip"),"#603931")

func _arrow(x:int,y:int,t:float)->void:
	var yy:=y+roundi(2*sin(4*t))
	for i in 8:
		var w:=5 if i<3 else 11-i
		game.f_hl(x-w-1,yy+i,2*w+3,INK)
	game.f_hl(x-3,yy+8,7,INK)
	game.f_hl(x-2,yy+9,5,INK)
	game.f_hl(x-1,yy+10,3,INK)
	for i in 8:
		var w:=3 if i<3 else 9-i
		game.f_hl(x-w,yy+i+1,2*w+1,GOLD)
	game.f_hl(x-3,yy+1,7,PAPER)

# Practice trays are always stocked. Real food levels are untouched and may
# not exist yet when a save resumes in the shop before the next day starts.
func _pan(k:Variant,key:String,x:int,w:int,used:bool,t:float)->void:
	var left:=0.68 if used else 1.0
	if key=="dana":
		game.f_trayBase(x,PAN_Y,w,32)
		game.f_drawFill(x,PAN_Y,w,32,left,1.3,J.ref(game.f_meatStrip,5))
		game.f_trayInnerShade(x,PAN_Y,w,32)
	elif key=="yogurt":
		game.f_drawYogurtTray(x,PAN_Y,w,32,7 if used else 10,10,t,0)
	elif key=="tavuk_et":
		game.f_trayBase(x,PAN_Y,w,32)
		if _chicken==null: _chicken=k.pans._fill(key,w-6,27,6)
		game.j_ctx.drawImage(_chicken,x+3,PAN_Y+3)
		game.f_trayInnerShade(x,PAN_Y,w,32)
	else:
		k.pans.draw(key,x,PAN_Y,w,32,t,0,left)
	if used:
		game.f_disc(x+w-5,PAN_Y+3,4,"#20503c")
		game.icon_draw.f_drawCheck(x+w-5,PAN_Y+3,"#fff4ca")

func draw(t:float)->void:
	if not active: return
	var k:Variant=game.kitchen
	var room_state:bool=k.room.ladle_lifted
	k.room.ladle_lifted=_lifting or _pour>0
	k.room.draw(game,station,t)
	k.room.ladle_lifted=room_state
	if stage==STORY:
		_story()
		return
	var spacing:=_spacing()
	var next:=_next()
	k.worktop.rack(station,PAN_X,PAN_Y)
	for i in _count():
		var x:=PAN_X+i*spacing
		var key:String=_keys[i]
		_pan(k,key,x,spacing-3,layers.has(key),t)
		if next==i and not _lifting and _pour<=0:
			game.f_rrectOut(x-1,PAN_Y-1,spacing-1,34,2,INK)
			game.f_rrectOut(x,PAN_Y,spacing-3,32,2,GOLD)
			_arrow(x+(spacing-3)/2,PAN_Y-15,_clock)
	k.worktop.board(station,240,197,stage==READY)
	var phase:=1.0-_pour/float(k.LADLE_TIME)
	var amount:float=k.plated.sauce_amount
	if _pour>0: k.plated.sauce_amount=smoothstep(0.3,0.83,phase)
	k.plated.draw(_dish,layers,240,197,t,true)
	k.plated.sauce_amount=amount
	if _splash>0:
		var u:=1.0-_splash/0.22
		var start:=PAN_X+spacing*_scoop+(spacing-3)*0.5
		var x:=roundi(lerpf(start,240,u))
		var y:=roundi(lerpf(140,195,u)-sin(PI*u)*20)
		var colors:=["#da924c","#9b512d","#fff7db"] if station==1 else ["#f3cd86","#ab561e","#619332","#ffcd53"]
		game.f_ell(x,y,4,3,INK)
		game.f_ell(x,y-1,3,2,colors[_scoop])
	_banner()
	if _lifting:
		game.f_rrectOut(176,167,128,60,8,"#ffdf67")
		k.room.draw_ladle(game,_pointer.clamp(Vector2(18,52),Vector2(430,232)),-1.0,t)
	elif _pour>0:
		var pos:Vector2=_from.lerp(k.LADLE_TARGET,smoothstep(0,0.21,phase))
		pos=pos.lerp(k.LADLE_HOME,smoothstep(0.82,1.0,phase))
		k.room.draw_ladle(game,pos,clampf((phase-0.20)/0.63,0,1),t)
	elif station==1 and next==3:
		_arrow(95,77,_clock)

