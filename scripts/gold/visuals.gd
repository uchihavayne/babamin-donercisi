# Gold katmanı yalnızca oyun durumunu okur. Görsel parçacıkların konumu
# oyun saatinden hesaplanır. Duraklatma, kayıt ve sipariş RNG'si bağımsızdır.
extends "res://scripts/core/game_module.gd"

const LEVELS := [0, 3, 9, 18, 30, 45]
var _shop := preload("res://scripts/gold/visual_shop.gd").new()
var _level := 1
var _detail := 2
var _decor := 0

func points() -> int:
	var score: int = int(game.j_G.get("branch", 0)) * 3
	for value in game.j_G.get("up", {}).values():
		score += maxi(0, int(value))
	return score

func tier() -> int:
	var total := points()
	var result := 1
	while result < LEVELS.size() and total >= LEVELS[result]: result += 1
	return result

func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	game.draw_context.rect_hd(x*2, y*2, w*2, h*2, color)

func _gleam(x: float, y: float, power: float) -> void:
	if power < 0.1: return
	var color := Color(1.0, 0.93, 0.66, power)
	_r(x-1.5*power, y, 3*power+0.5, 0.5, color)
	_r(x, y-2*power, 0.5, 4*power+0.5, color)
	_r(x, y, 0.5, 0.5, Color.WHITE)

func shop(t: float, dusk: float, shutter: float) -> void:
	_level = tier()
	_detail = clampi(int(game.get_meta("gold_detail", 2)), 0, 2)
	_decor = clampi(int(game.get_meta("gold_decor", 0)), 0, 3)
	if shutter <= 0.0 and game.j_G.scene == "play":
		_street(t, dusk, str(game.j_G.get("weather", "sun")))
	game.draw_context.texture_hd(_shop.texture(_level, _decor), Rect2(0,0,960,260), 0,0)
	if _detail == 0: return
	if _detail > 1: _gleam(111,87,maxf(0.0,sin(t*1.25)-0.88)*6)
	if _level >= 4:
		for x in [138,414]:
			var light := 0.45 + dusk*0.4 + 0.05*sin(t*6+x)
			for i in 6:
				var w := 6+i*1.5
				_r(x-w, 45-w, w*2, w*2-4, Color(1.0,0.61,0.18,light*0.055))
	if _level >= 6:
		var index := int(t*3.0)%38
		var x := 133 + 15*mini(index, 38-index)
		_gleam(x, 28.5, sin(fposmod(t*3.0, 1.0)*PI))

func cabinets() -> void:
	game.draw_context.texture_hd(_shop.texture(_level, _decor), Rect2(88,472,584,58), 44,238.5)

func _street(t: float, dusk: float, weather: String) -> void:
	var rain := weather == "rain"
	var snow := weather == "kar"
	var warm := weather == "sicak"
	var shade := 0.13 if rain else (0.06 if snow or warm else 0.0)
	if shade > 0:
		# Gökten vitrinlere doğru incelir. Yaya ve araçların renkleri korunur.
		var tint := Color("fba650") if warm else Color("6984b5")
		for i in 8:
			_r(130,32+i*4,292,4,Color(tint,shade*(1.0-i/8.0)))
	if dusk > 0.0:
		# Akşam soğuyan dış ortam ve altın rengi vitrin yansımaları.
		_r(130,32,292,95,Color(0.16,0.11,0.33,dusk*0.19))
	if _detail == 0: return
	if dusk > 0.0 or rain:
		for i in (8 if _detail == 2 else 4):
			var x := 146 + fposmod(i*83.5,259)
			var light := Color("fcb768") if i%3 != 1 else Color("93edfe")
			var lim := (0.28 if rain else 0.0) + dusk*0.45
			for row in 4:
				var w := 5.5-row*1.2
				var dx := sin(t*1.6+i+row*2.1)*0.65 if rain else 0.0
				_r(x+dx-w*0.5, 105+row*1.5, w, 1.0, Color(light,lim*(1-row*0.19)))
	if rain:
		# Geçici halkalar ve vitrin kenarındaki cam damlacıkları.
		for i in (12 if _detail == 2 else 5):
			var phase := fposmod(t*1.64+i*0.423,1.0)
			var x := 136+fposmod(i*49.74,276.0)
			var y := 106.0+fposmod(i*7.61,16.0)
			var tint := Color(0.86,0.94,1.0,(1-phase)*0.59)
			_r(x-3*phase,y,6*phase+0.5,0.5,tint)
			_r(x-phase,y-1.0,2*phase,0.5,tint)
			if _detail == 2:
				var edge := 132+fposmod(i*8.9,20.0)+(266 if i%2 == 0 else 0)
				var drop := fposmod(t*(0.14+0.04*(i%4))+i*0.718,1.0)
				var top := 38+84*drop*drop
				_r(edge,top-4*drop,0.5,4*drop+1.0,Color("e8f4ff39"))
				_r(edge,top,1,1,Color("c2d8f789"))
				_r(edge,top+0.5,0.5,0.5,Color("ffffffcc"))
	elif snow and _detail == 2:
		for i in 10:
			var x := 136 + i*30.1 + sin(t*1.2+i*1.3)*3
			var y := 37 + fposmod(t*(11.0+i*0.5)+i*31,85.0)
			_r(x,y,1.5,1.5,Color("edfaffad"))
			_r(x+0.5,y+0.5,0.5,0.5,Color.WHITE)

# Kısa buhar şeritleri. Buharın başlangıcı sıcakken görünür, yükselirken söner.
func _steam(x: float, y: float, t: float, power: float, height: float) -> void:
	if power <= 0.02 or _detail == 0: return
	var phase := fposmod(t*0.82+x*0.13,1.0)
	for i in (9 if _detail == 2 else 5):
		var k := phase - i*0.047
		if k <= 0: continue
		var w := 0.5 + k*1.3
		var dx := sin(k*7.0+t*3+x)*1.4 + k*k*2.0
		var alpha := sin(k*PI)*power*(1.0-i*0.09)
		_r(x+dx-w*0.5,y-k*height,w,1.5,Color(1.0,0.96,0.88,alpha))

func spit(sp: Dictionary, t: float) -> void:
	if _detail == 0: return
	var mass := clampf(float(sp.mass),0,1)
	var heat := clampf(float(sp.roast),0.1,1.0)
	var layout: Dictionary = game.j_LAY.spit
	var cx: float = layout.cx
	var top: float = layout.top+roundf(10*(1-mass))
	var h: float = layout.bot-layout.top-roundf(18*(1-mass))
	var radius := 19*(0.45+0.55*mass)
	_steam(cx+radius*0.8,top+13,t,0.26+heat*0.2,22)
	_steam(cx-radius*0.55,top+9,t+0.6,0.15+heat*0.15,18)
	if _detail < 2: return
	# Parlama koninin dönüşüyle ilerler. Isınan tabakanın üzerinde yağ süzülür.
	for i in 9:
		var u := fposmod(t*0.52+i*0.713,1.0)
		var pos := 0.08 + fposmod(i*0.226,0.59)+0.093*u*u
		var theta := fposmod(float(sp.rot)+i*2.407,TAU)
		if theta > PI: continue
		var x := cx+cos(theta)*radius*0.67
		var y := top+h*pos
		var intensity := sin(theta)*sin(u*PI)*(0.49+0.42*heat)
		_r(x,y-u*2,0.5,2.5*u,Color(1,0.62,0.14,intensity*0.65))
		_r(x-0.5,y,1.5,1,Color(1,0.84,0.34,intensity))
		_r(x,y,0.5,0.5,Color(1,1,0.81,intensity))
		if intensity > 0.76: _gleam(x,y, (intensity-0.76)*4.2)

func slices(t: float) -> void:
	if _detail == 0 or not game.has_method("serit_ilerleme"): return
	if float(game.j_G.meat) > 0:
		var tray: Dictionary = game.j_ST.meat
		_steam(tray.x+tray.w*0.6,tray.y+13,t,0.34,18)
	if _detail < 2: return
	var remaining := 6
	for f in game.j_G.flyMeat:
		if remaining <= 0: break
		var k: float = game.serit_ilerleme(f)
		if k < 0.0: continue
		remaining -= 1
		# Kesiciye yakın parıltı, uçarken dilimden ayrılan yağ ve kırıntılar.
		if k < 0.32: _gleam(f.x0,f.y0,sin(PI*k/0.32))
		var u := maxf(k-0.065,0.0)
		var x := lerpf(f.x0,f.x1,u)-sin(PI*u)*float(f.savrul)
		var y := lerpf(f.y0,f.y1,u)-sin(PI*u)*float(f.yay)
		var width := 1.0+sin(u*PI)
		_r(x-width,y-0.5,width,0.5,Color("ffce72bc"))
		_r(x+1,y+1+u*4,1,1,Color("954319ce"))
		_r(x+1,y+1+u*4,0.5,0.5,Color("ffbe5f"))

func fry(x: float, y: float, w: float, basket: Dictionary, t: float) -> void:
	if _detail == 0 or basket.state == "idle" or float(basket.get("load",0.0)) <= 0.0 or game.j_G.get("flyF") != null: return
	_steam(x+w*0.37,y+12,t,0.33,21)
	_steam(x+w*0.66,y+14,t+0.29,0.28,24)
	if basket.state != "fry" or _detail < 2: return
	var power := 1.0+2.4*float(basket.get("gir",0.0))
	for i in 9:
		var k := fposmod(t*(2.7+i*0.08)+i*0.356,1.0)
		var bx := x+9+fposmod(i*13.79,w-18)+sin(i*3)*2*k
		var by := y+13-4*k*(1-k)*(2+i%4)*power
		_r(bx,by,1,1.5,Color("e69828b8"))
		_r(bx,by,1,0.5,Color("fff9b3"))
		if k > 0.62: _r(bx-1,y+13,2,0.5,Color("fff8d096"))

func grill(state: Dictionary, t: float) -> void:
	if _detail == 0: return
	var slots: Array = state.slots
	for i in slots.size():
		var sx: float = game.grill_system.f_grillSlotX(i)
		var sy: float = game.grill_system.f_grillSlotY(i)
		var heat := 0.49 if slots[i].get("done",false) else 0.29
		_steam(sx,sy-4,t+i*0.23,heat,24)
		if _detail >= 2:
			_r(sx-2.5,sy+3,5,0.5,Color(1,0.42,0.18,heat+0.13*sin(t*5+i)))

func foam(x: float, y: float, drink: String, fill: float, t: float) -> void:
	if _detail == 0 or fill < 0.1: return
	var surface := y+9-roundf(14*fill)
	var tint := Color("efbe8e") if drink == "cola" else (Color("fff4c5") if drink != "ayran" else Color("b9dcf3"))
	for i in 6:
		var bx := x-4+i*1.4
		var h := 1.0+0.5*sin(t*5+i*2.6)
		_r(bx,surface-h,1.5,h+0.5,Color(tint,0.85))
		_r(bx,surface-h,1,0.5,Color("ffffffed"))
	if _detail >= 2 and fill > 0.8:
		var phase := fposmod(t*1.8+x,1.0)
		_r(x+sin(x+t*1.7)*3,surface-1-phase*5,1,1,Color(1,1,1,1-phase))

func sauce_progress(item: Dictionary) -> float:
	var sauce: Variant = item.get("sauce")
	if not sauce or _detail == 0 or item.get("roll",0) > 0.0: return 1.0
	var boards: Array = game.j_G.boards
	var active := int(game.j_G.act)
	if active < 0 or active >= boards.size() or not is_same(item,boards[active]): return 1.0
	var fx: Variant = game.j_G.sauceFx
	if not fx is Dictionary: return 1.0
	return 1.0-clampf(float(fx.get(sauce,0.0)),0,1)

func board(item: Dictionary, cx: float, cy: float, scale: float, t: float) -> void:
	if _detail == 0: return
	if float(item.get("meat", 0)) > 0.0:
		_steam(cx-6*scale,cy-4,t,0.32,16)
	var progress := sauce_progress(item)
	if progress < 1.0:
		var x := cx+(-18.0+36.0*progress)*scale
		var y := cy+(-5+sin(progress*TAU*3.0)*2.2)*scale
		var sauce := Color("cb291f") if item.sauce == "hot" else Color("f8f2cf")
		var shine := sauce.lightened(0.48)
		var h := 12*scale*sin(progress*PI)
		_r(x-0.5,y-h,1.5,h+0.5,sauce)
		_r(x-0.5,y-h,0.5,h,shine)
		_r(x-1.5,y,3,1,sauce)
		_r(x-1,y-0.5,1.5,0.5,shine)
		_r(x-1,y-h-2,2,3,Color("4f3031"))
		_r(x-2,y-h-3.5,4,2,Color("4f3031"))
		_r(x-2.5,y-h-6,5,3,sauce)
		_r(x-2,y-h-5,1,2.5,shine)
		return
	var roll := float(item.get("roll",0))
	if item.get("state") == "open" and roll > 0.0 and roll < 1.0:
		var y := cy+(11*(1-roll)-roll*3)*scale
		for side in [-1,1]:
			var x: float = cx+side*(17-2*roll)*scale
			_r(x-2,y,4,0.5,Color("fff6d196"))
			_r(x-1.5,y-0.5,2,0.5,Color("fff7e6aa"))
			var k := sin(roll*PI)
			_r(cx+side*(20.5+roll*2)*scale,cy+(8.5-5*k)*scale,1.5,1,Color(0.79,0.43,0.16,k))

# Servis saatinden üretilen baş hareketi gövde ve dokunma alanını değiştirmez.
func attention(c: Dictionary, t: float) -> Vector2:
	if _detail == 0 or game.j_G.scene != "play": return Vector2.ZERO
	if c.state == "served" and c.has("servedAt") and c.mood in ["happy","served"]:
		var age := float(c.t)-float(c.servedAt)
		return Vector2(0.0, 1.5*sin(clampf((age-0.29)/0.4,0,1)*PI))
	if c.state != "wait" or c.mood == "angry": return Vector2.ZERO
	var g: Dictionary = game.j_G
	var active := int(g.act)
	var focus := 0.0
	var target := 0.0
	if active >= 0 and active < g.boards.size() and g.boards[active] is Dictionary:
		var item: Dictionary = g.boards[active]
		focus = maxf(float(item.get("pop",0)),sin(float(item.get("roll",0))*PI))
		target = game.wrap_system.f_boardCX(active)
	elif g.spit is Dictionary:
		focus = float(g.spit.get("sliceT",0))
		target = game.j_LAY.spit.cx
	var anticipation := smoothstep(0.0,0.48,focus)*(0.73+0.27*sin(float(c.look.seed)+t*2))
	return Vector2(clampf((target-float(c.x))/70,-1,1)*1.5,1.25)*anticipation

func reaction(c: Dictionary, x: float, mouth: float, width: float, skin: Array, t: float) -> void:
	if _detail == 0 or game.j_G.scene != "play": return
	if c.state not in ["wait","served"]: return
	if c.state == "wait" and J.n(c.get("patience",1.0)) >= 0.55: return
	var color := Color(str(skin[1]))
	var shade := Color(str(skin[3]))
	var bright := Color(str(skin[0]))
	if c.state == "wait":
		var side := 1.0 if sin(float(c.look.seed)) < 0 else -1.0
		var hx := x+side*(width*0.5-3)
		_r(hx-3,137.5,7,4,shade)
		_r(hx-2.5,136.5,6,4,color)
		for i in 3:
			var up := 1.7*maxf(0.0,sin(t*10-i*1.6+x))
			_r(hx-2.5+i*2,136.5-up,1.5,3.5,bright)
		return
	if c.state != "served" or c.mood not in ["happy","served"] or not c.has("servedAt"): return
	if c.items.is_empty(): return
	var age := clampf(float(c.t)-float(c.servedAt),0.0,1.0)
	var lift := smoothstep(0.05,0.42,age)*(1.0-smoothstep(0.61,0.98,age))
	var hx := x+lerpf(10.0,2.0,lift)
	var y := lerpf(144.0,mouth+0.5,lift)
	var eaten := 2.0*smoothstep(0.46,0.59,age)
	# Avuç ve önkol tezgâhın arkasından kalkar.
	_r(hx+1,y+9,6,12,shade)
	_r(hx+1.5,y+8.5,4,12,color)
	var kind: String = c.items[0].kind
	if kind == "wrap":
		_r(hx-3.5,y+eaten,7,11-eaten,Color("673521"))
		_r(hx-2.5,y+eaten,5,8,Color("e2a854"))
		_r(hx-3,y+1+eaten,2,6,Color("ffdc97"))
		_r(hx-2,y+eaten,2,1.5,Color("913614"))
		_r(hx+1,y+eaten,1.5,1.5,Color("6e9b39"))
		_r(hx-3.5,y+6.5,7,6,Color("fcf2db"))
		_r(hx-3.5,y+8.5,7,1,Color("b33825"))
	elif kind == "drink":
		_r(hx-2,y,1,6,Color("fff7d6"))
		_r(hx-3,y+4,7,8,Color("dde6ed"))
		_r(hx-3,y+6,7,4,Color("a13327"))
	else:
		_r(hx,y+1,1.5,10,Color("616572"))
		_r(hx,y+1,0.5,10,Color("e8e6d6"))
		_r(hx-1,y+1,3.5,3,Color("cdd5d5"))
		if eaten < 0.5:
			_r(hx-2.5,y,5,3,Color("a34e26"))
			_r(hx-2,y,3.5,1,Color("efac54"))
	_r(hx-2.5,y+7,9,5.5,shade)
	_r(hx-2.5,y+6.5,8.5,5,color)
	for i in 3: _r(hx-2.5,y+6.5+i*1.5,4.5-i,1,bright)
	if age > 0.55 and _detail == 2:
		var k := (age-0.55)/0.45
		if kind != "drink":
			for i in 3:
				_r(x-1-k*(4+i),mouth+1+k*k*(6+i*4),1,1,Color(1.0,0.72,0.37,1-k))
		_gleam(x-12,mouth-6-3*k,sin(PI*k))
