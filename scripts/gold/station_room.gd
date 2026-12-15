# Two original 480×270 room paintings. The GPU canvas uploads each once.
extends RefCounted
const Canvas = preload("res://scripts/pixel_canvas.gd")
const PANE := Rect2(275,38,205,69)
const INK := "342a2a"
const CHOC := "582c30"
const MILK := "fff4d2"
const HONEY := "ffd070"
const COPPER := ["613526","893c25","b25b31","dc8345","f8ad62","ffde98","fff3c2"]
const BLUE := ["263949","32557b","377787","60a6ad","b8d4c9","f3edd4","fff9df"]
var _rng := RandomNumberGenerator.new()
var _rooms := {}
var _harbours := {}
var _img: Image

# Keep the spoon separate from the room texture. Negative frames are the
# submerged and lifted poses. The remaining frames describe one pouring arc.
const SPOON_ANCHOR := Vector2i(16,49)
const SPOON_STEPS := 24
var ladle_lifted := false
var _spoons := {}

func _spoon_pose(frame:int) -> Canvas:
	if _spoons.has(frame): return _spoons[frame]
	var surface := Canvas.new()
	surface.width = 56
	surface.height = 64
	surface.ensure()
	var previous := _img
	_img = surface.image
	var p := maxf(0.0,float(frame)/SPOON_STEPS)
	var tilt := 0.54*smoothstep(0.0,0.35,p)*(1.0-smoothstep(0.76,1.0,p))
	var empty := smoothstep(0.13,0.76,p)
	var a := SPOON_ANCHOR+Vector2i(Vector2(6,-1).rotated(-tilt).round())
	var b := SPOON_ANCHOR+Vector2i(Vector2(33,-28).rotated(-tilt).round())
	var grip := a+Vector2i(Vector2(b-a).normalized()*23.0)
	_line(a.x-2,a.y-2,b.x-2,b.y-2,5,INK)
	_line(a.x-1,a.y-1,b.x-1,b.y-1,3,"83949c")
	_line(a.x-1,a.y-1,b.x-1,b.y-1,1,"fff9da")
	_line(grip.x-3,grip.y-3,b.x-3,b.y-3,7,INK)
	_line(grip.x-2,grip.y-2,b.x-2,b.y-2,5,"853f2e")
	_line(grip.x-2,grip.y-2,b.x-2,b.y-2,2,"df8b4f")
	_r(b.x-1,b.y-1,3,3,INK)
	_r(b.x,b.y-1,1,1,"f4c585")
	_r(grip.x-1,grip.y-1,3,2,"ffd479")
	# Inverse sampling keeps the silver lip one pixel wide at any angle.
	for j in range(-10,12):
		for i in range(-12,13):
			var v := Vector2(i,j).rotated(tilt)
			var x := v.x
			var y := v.y
			var rim := x*x/121.0+y*y/25.0
			var body := x*x/110.0+y*y/83.0
			if rim>1.0 and (body>1.0 or y<0.0): continue
			if frame==-2 and j>3: continue
			var col := INK
			if body<0.78 and y>=0:
				col = "566573" if x>2 else "acbabd"
				if x < -5 or x>6: col="72848e"
				if x > -5 and x < -2: col="fff5d2"
			if rim<0.95: col="d8e1d7" if y<0 or x<0 else "9eafb0"
			if rim<0.84 and y<0: col="ffffe4"
			if x*x/85.0+y*y/11.0<1.0:
				col="465661" if y<0 else "768e98"
				if y>1.7: col="9eafaf"
				if x < 10.0-empty*20.0:
					col="8b211e" if y< -1.7 else "c7321b"
					if y>0.5: col="ea4a1c"
					if (i==-4 or i==-3 or i==-2) and j==1: col="ffb14c"
					if i==3 and j==0: col="ffa139"
			_img.set_pixel(SPOON_ANCHOR.x+i,SPOON_ANCHOR.y+j,Color(col))
	_img = previous
	_spoons[frame] = surface
	return surface

func _drop(ctx:Variant,x:int,y:int) -> void:
	ctx.fillStyle="#892418"
	ctx.fillRect(x-1,y-1,3,4)
	ctx.fillRect(x,y-3,1,7)
	ctx.fillStyle="#f2531d"
	ctx.fillRect(x,y-1,1,3)
	ctx.fillStyle="#ffbb5c"
	ctx.fillRect(x,y,1,1)

func draw_ladle(game:Variant,pos:Vector2,pour:float,t:float) -> void:
	var ctx:Variant=game.j_ctx
	var x := roundi(pos.x)
	var y := roundi(pos.y)
	var p := clampf(pour,0.0,1.0)
	var frame := -1 if pour<0 else roundi(p*SPOON_STEPS)
	ctx.save()
	ctx.drawImage(_spoon_pose(frame),x-SPOON_ANCHOR.x,y-SPOON_ANCHOR.y)
	if pour<0.0:
		_drop(ctx,x-8,y+5+roundi(sin(t*5)))
	elif p>0.08 and p<0.96:
		var lip_x := x-9
		var lip_y := y+4
		var length := maxi(0,193-lip_y)
		var front := smoothstep(0.08,0.33,p)
		var tail := smoothstep(0.65,0.81,p)
		var width := 1+roundi(1.7*sin(PI*clampf((p-0.08)/0.69,0,1)))
		for i in range(roundi(length*tail),roundi(length*front)):
			var u := i/float(length)
			var sx := lip_x-roundi(2.0*sin(u*PI*0.7)+0.4*sin(t*22.0-i*0.4))
			ctx.fillStyle="#942318"
			ctx.fillRect(sx-width,lip_y+i,width*2,1)
			ctx.fillStyle="#e74117"
			ctx.fillRect(sx-width,lip_y+i,maxi(width,2*width-1),1)
			if sin(t*22.0-i*0.5)>0.2:
				ctx.fillStyle="#ff8f32"
				ctx.fillRect(sx-1,lip_y+i,1,1)
		if p>0.28 and p<0.82:
			ctx.fillStyle="#b12c12"
			ctx.fillRect(lip_x-6,192,11,2)
			ctx.fillStyle="#fc6924"
			ctx.fillRect(lip_x-5,191,6,2)
			ctx.fillRect(lip_x-8,188+roundi(sin(20*t)),2,2)
			ctx.fillRect(lip_x+4,189+roundi(cos(18*t)),1,2)
		for i in 2:
			var fall := (p-0.69-i*0.1)/0.16
			if fall>=0.0 and fall<1.0:
				_drop(ctx,lip_x+i-1,lip_y+roundi(length*fall*fall))
	ctx.restore()

func draw(game: Variant, idx: int, t: float) -> void:
	if idx < 1 or idx > 2: return
	if not _rooms.has(idx):
		var surface := Canvas.new()
		surface.width = 480
		surface.height = 270
		surface.ensure()
		_img = surface.image
		_kitchen(idx)
		_rooms[idx] = surface
		_img = null
	var ctx: Variant = game.j_ctx
	if idx == 2: _window_view(game,ctx,t)
	ctx.drawImage(_rooms[idx],0,0)
	ctx.save()
	if idx == 1:
		if not ladle_lifted:
			ctx.drawImage(_spoon_pose(-2),77-SPOON_ANCHOR.x,118-SPOON_ANCHOR.y)
		_steam(ctx,53,118,t)
		_steam(ctx,81,117,t+0.62)
		for i in 8:
			ctx.globalAlpha = 0.6+0.38*sin(t*5+i*7)
			ctx.fillStyle = "#ffaf52"
			ctx.fillRect(44+i*7,117+sin(i*12+t*3)*3,2,1)
	else:
		_steam(ctx,90,103,t)
		ctx.fillStyle = "#fff097"
		ctx.globalAlpha = 0.53+0.38*sin(t*3)
		ctx.fillRect(83,145,4,2)
	ctx.restore()

func _window_view(game:Variant,ctx:Variant,t:float) -> void:
	# Keep the main counter's pixel scale. Its right-hand pane contains
	# the landmark and the travelling customers. Respect the camera pan.
	var glass:Dictionary=game.j_LAY.glass
	var serving:bool=game.j_G.scene in ["play","pause"]
	var rain:bool=serving and game.weather_system.f_isRain()
	var dusk:float=game.street_draw.dusk()
	var home:=int(game.j_G.get("city",-1))<0
	ctx.save()
	ctx.beginPath()
	ctx.rect(PANE.position.x,PANE.position.y,PANE.size.x,PANE.size.y)
	ctx.clip()
	if home:
		var cloudy:bool=serving and game.weather_system.f_isSoguk()
		ctx.drawImage(_harbours[cloudy],PANE.position.x,PANE.position.y)
		if not cloudy:
			ctx.fillStyle = "#fff4cd"
			for i in 6:
				ctx.globalAlpha = maxf(0.0,0.75*cos(t*3.0+i*2.4))*(1.0-dusk)
				ctx.fillRect(416+i*3,87+(i*5)%17,3+i%3,1)
			ctx.globalAlpha = 1.0
	# The last ticket ends at x=386. Keep the skyline visible beside it.
	ctx.translate(PANE.position.x-glass.x-minf(56.0,glass.w-PANE.size.x),PANE.position.y-glass.y)
	if home:
		if serving:
			var metrics:Dictionary=game.street_background.f_stM()
			game.street_draw.window_light(metrics,dusk,rain)
			game.street_draw.precipitation(metrics,t,rain)
	else:
		if game.j_BG!=null and not game.shop_background.f_bgBayat():
			ctx.drawImage(game.j_BG,0,0)
		else:
			game.street_background.f_bakeStreet()
		if serving:
			game.street_draw.f_drawStreet(t,dusk,rain,null,false)
		else:
			game.street_draw.f_drawStreetProps(t,false)
	ctx.restore()

func _steam(ctx: Variant,x: int,y: int,t: float) -> void:
	ctx.fillStyle = "#fffbdc"
	for i in 12:
		var k := fposmod(t*0.66+x*0.13,1.0)-i*0.042
		if k <= 0: break
		ctx.globalAlpha = sin(k*PI)*(0.44-i*0.028)
		ctx.fillRect(x+sin(k*7+t*3)*2.2+k*4,y-31*k,1+k*2,2)
	ctx.globalAlpha = 1.0

func _r(x: float,y: float,w: float,h: float,c: Color) -> void:
	var box := Rect2i(roundi(x),roundi(y),roundi(w),roundi(h)).intersection(Rect2i(0,0,480,270))
	if box.has_area(): _img.fill_rect(box,c)

func _oval(x: int,y: int,rx: int,ry: int,c: Color) -> void:
	for i in range(-ry,ry+1):
		var w := roundi(rx*sqrt(1.0-pow(i/(ry+0.38),2)))
		_r(x-w,y+i,w*2+1,1,c)

func _box(x: int,y: int,w: int,h: int,c: Color,b: int=2) -> void:
	_r(x+b,y,w-2*b,h,c)
	_r(x,y+b,w,h-2*b,c)
	if b > 1: _r(x+1,y+1,w-2,h-2,c)

func _frame(x: int,y: int,w: int,h: int,c: Color) -> void:
	_box(x,y,w,h,INK)
	_box(x+1,y+1,w-2,h-2,c,1)

func _line(x: int,y: int,ex: int,ey: int,w: int,c: Color) -> void:
	var n := maxi(1,maxi(absi(ex-x),absi(ey-y)))
	for i in n+1:
		_r(x+(ex-x)*float(i)/n,y+(ey-y)*float(i)/n,w,w,c)

func _pick(lo:int,hi:int) -> int:
	return _rng.randi_range(lo,hi)

func _shade(x:int,y:int,w:int,h:int,c:Color,end:Color) -> void:
	for i in h: _r(x,y+i,w,1,c.lerp(end,i/float(h)))

# Baked contact shadows keep nearby grain and scratches visible.
func _shadow(x:int,y:int,rx:int,ry:int,amount:float=0.28) -> void:
	for j in range(-ry,ry+1):
		var w := roundi(rx*sqrt(1.0-pow(j/(ry+0.38),2)))
		for i in range(maxi(x-w,0),mini(x+w,480)):
			_img.set_pixel(i,y+j,_img.get_pixel(i,y+j).lerp(Color("311c21"),amount))

func _kitchen(k:int) -> void:
	_rng.seed = k*145
	var hot := k==1
	_wall(hot)
	_counter(hot)
	if hot:
		_pans()
		_sauce()
		_bread()
		_reflection(97,121,39,23,"f98029",0.12)
	else:
		_window()
		_cooker()
		_reflection(410,119,82,50,"ffedba",0.11)

func _reflection(x:int,y:int,w:int,h:int,tone:Color,amount:float) -> void:
	for i in range(maxi(0,x-w),mini(480,x+w)):
		var u := float(i-x)/w
		for j in range(y-h,y+h):
			var v := float(j-y)/h
			var a := 1-u*u-v*v
			if a<=0: continue
			var c := _img.get_pixel(i,j)
			_img.set_pixel(i,j,c.lerp(tone,amount*a*a))

func _wall(hot:bool) -> void:
	_img.fill(Color("603b31" if hot else "326363"))
	for row in 9:
		for col in range(-1,32):
			var brick := hot and row<6
			var w := 32 if brick else 16
			var x := col*w+(16 if brick and row%2 else 0)
			if x>479: break
			var y := row*15-2
			var c := Color("ac6344" if brick else "418584")
			c = c.lightened(_rng.randf_range(-0.12,0.08)).darkened(0.25*absf(x-228)/270.0)
			_r(x,y,w-1,14,c.darkened(0.26))
			_box(x,y,w-2,13,c,1)
			_r(x+2,y,w-6,1,c.lightened(0.25))
			_r(x+1,y+1,1,9,c.lightened(0.13))
			if brick:
				for i in 6: _r(x+_pick(2,24),y+_pick(2,11),_pick(1,4),1,c.darkened(_rng.randf_range(-0.13,0.14)))
			elif row==6:
				_box(x,y,15,14,"b9c5ae")
				for a in [-1,1]:
					for b in [-1,1]:
						_oval(x+7+a*3,y+6+b*3,2,2,"36797a")
						_r(x+7+a*4,y+6+b*4,1,1,"30536e")
				_oval(x+7,y+6,2,2,"30536e")
				_r(x+7,y+6,1,1,HONEY)
			else:
				_r(x+2,y+1,4,1,c.lightened(0.31))
	for y in [28,111]:
		_r(0,y,480,7,INK)
		_r(0,y+1,480,4,"734632" if hot else "396063")
		_r(0,y+1,480,1,"dda865" if hot else "8dc4b4")
		_r(0,y+6,480,1,"482f29")
	if hot:
		_r(0,85,480,3,"623d2f")
		_r(0,86,480,1,"d7a573")
		_plates(166,112)
		_plates(203,112,3)
		_bottle(302,112,16,"8f8b38")
		_bottle(315,112,12,"a6402f")
		_herbs(337,110)

func _counter(hot:bool) -> void:
	var c := Color("998f84" if hot else "d2bf9d")
	_shade(0,118,480,118,c.darkened(0.06),c.lightened(0.08))
	_shade(0,118,480,11,c.darkened(0.24),c.darkened(0.03))
	_r(0,119,480,2,"dbb482" if hot else "f7e0b2")
	for i in (380 if hot else 810):
		var x := _pick(0,479)
		var y := _pick(124,234)
		var p := _img.get_pixel(x,y).lightened(_rng.randf_range(-0.095,0.11))
		_r(x,y,_pick(3,18) if hot else _pick(1,3),1,p)
	for y in [233,237]:
		_r(0,y,480,2,"54483d")
		_r(0,y-1,480,1,"efdbc3")
	_r(0,235,480,2,"aea695")
	_r(0,239,480,31,"352e2c")
	for i in 5:
		var x := 1+i*96
		for j in 4:
			_r(x+j,240+j,93-2*j,30-2*j,["6d5442","164444","267271","1e5958"][j])
		_r(x+4,244,85,24,"1a5253")
		_frame(x+37,244,18,4,"99512d")
		_r(x+38,244,16,1,HONEY)
		_r(x+39,245,10,1,"f4be6c")

func _plates(x:int,y:int,n:int=5) -> void:
	for i in n:
		var xx := x+_pick(-1,1)
		var yy := y-i*4
		_oval(xx,yy-1,15,3,"4a4341")
		_oval(xx,yy-2,16,3,"9daea9")
		_r(xx-12,yy-1,25,1,"486989")
		_oval(xx,yy-3,17,2,MILK)
		_oval(xx,yy-3,13,1,"d2c6ae")

func _bottle(x:int,y:int,h:int,c:Color) -> void:
	_frame(x-3,y-h-8,7,11,"8c8c56")
	_frame(x-6,y-h,13,h,"bcc69e")
	_r(x-5,y-h+3,11,h-5,c)
	_r(x-3,y-h+6,9,4,"f5e1b8")
	_r(x-4,y-h+2,1,h-5,MILK)
	_r(x-3,y-h-9,7,4,"67442d")
	_r(x-3,y-h-9,6,1,HONEY)

func _herbs(x: int,y: int) -> void:
	_frame(x-7,y-9,15,12,"af5338")
	_r(x-8,y-9,17,3,"f09551")
	_r(x-5,y-5,2,6,"e97c49")
	for i in 12:
		var dx := (i*7)%23-11
		var dy := (i*3)%9+12
		_line(x,y-9,x+dx,y-dy,1,"285447")
		_oval(x+dx,y-dy,3,3,"254739")
		_oval(x+dx-1,y-dy-1,2,2,"4e903e" if i%2 else "96b847")
		_r(x+dx-1,y-dy-2,2,1,"bfd466")

# Curved polished vessel with different reflected light on each side.
func _vessel(x:int,y:int,w:int,h:int,p:Array) -> void:
	for i in range(-w,w+1):
		var k := float(i)/w
		var curve := roundi(7*sqrt(1.0-k*k))
		var j := 3
		if k < -0.92 or k>0.94: j=1
		elif k < -0.78 or k>0.56: j=2
		elif k < -0.65: j=5
		elif k < -0.54 or (k>-0.49 and k<0.04): j=4
		elif k>0.25: j=2
		if k>0.77 and k<0.86: j=3
		_r(x+i,y,1,h+curve,INK)
		if absi(i)==w: continue
		_r(x+i,y,1,h+curve-2,p[0])
		_r(x+i,y,1,h+curve-4,p[j])
		_r(x+i,y+5+curve,1,2,p[maxi(1,j-1)])
		_r(x+i,y+h+curve-5,1,1,p[maxi(1,j-1)])
	_oval(x,y,w+1,8,INK)
	_oval(x,y-1,w,7,p[5])
	_oval(x,y-1,w-2,6,p[1])

func _pans() -> void:
	# An old copper skillet, a steel skimmer and a string of dried peppers.
	_r(0,39,138,5,CHOC)
	_r(0,40,137,2,"a46337")
	_r(0,40,137,1,"f4b457")
	for x in [42,78,96,116,134]:
		_frame(x-2,38,5,8,"754c36")
		_r(x-1,39,2,2,"eed489")
	_frame(49,41,8,28,"733a26")
	_r(50,43,2,18,"cd7949")
	_r(51,44,2,3,INK)
	_oval(55,76,18,17,"673625")
	for i in 8:
		_oval(53,73,17-i,17-i,[INK,"ffc270","854327","bd6231","d4783d","8c4126","743b27","e49251"][i])
	_oval(53,73,9,9,"a74e2d")
	_oval(52,72,8,8,"c96837")
	_oval(50,70,6,5,"db8043")
	_r(46,68,5,2,"ffbb62")
	for i in 42:
		var a := i*TAU/42
		_r(53+13*cos(a),73+13*sin(a),1,1,"fcbe69" if i%3 else "a4492a")
	_frame(76,42,5,29,"7c7169")
	_r(77,47,1,22,"ffe0ae")
	_oval(78,75,7,9,INK)
	_oval(78,75,6,8,"928d83")
	_oval(77,73,5,6,"d7d2bd")
	for i in 3:
		for j in 3: _r(75+i*3,70+j*4,1,2,"5b5b58")
	_frame(93,42,6,38,"ba6837")
	_r(94,45,1,29,"efad66")
	_oval(96,80,6,9,CHOC)
	_oval(96,80,5,8,"e0a265")
	_oval(96,79,4,6,"a75833")
	_r(115,39,1,30,"edc186")
	for i in 6:
		var x := 115+(1 if i%2 else -1)*_pick(3,5)
		var s := 1 if i%2 else -1
		var y := 44+4*i
		_line(115,y-3,x,y+2,2,"637240")
		_oval(x,y+4,4,5,"672e24")
		_line(x-1,y+5,x+s*4,y+11,3,"672e24")
		_oval(x,y+4,3,4,"c33f23" if i%2 else "a13226")
		_line(x,y+5,x+s*4,y+10,2,"e54d21")
		_r(x-2,y+2,2,3,"ff9850")

func _sauce() -> void:
	_shadow(71,171,61,9)
	_shadow(69,170,52,7)
	# Sloping rear edge, burner grate and low blue flames.
	for i in 22:
		var s := i/3
		_r(27-s,133+i,84+s*2,2,INK)
		_r(29-s,134+i,80+s*2,1,"767273")
		_r(33-s,134+i,72+s*2,1,"b9b7a6")
	_r(22,151,94,3,"938f8a")
	_frame(20,153,98,18,"47444a")
	_r(22,155,94,11,"696569")
	_r(22,155,94,1,"bcc2b9")
	_r(26,171,13,3,INK)
	_r(99,171,13,3,INK)
	for i in 2:
		var x := 35+i*66
		_oval(x+1,162,6,5,INK)
		_oval(x,161,5,5,"c69c77")
		_oval(x,161,4,4,"6f4b40")
		_line(x+(3 if i else -3),158,x,161,1,"fff1cc")
	_frame(48,158,40,8,"343137")
	for i in 10: _r(50+4*i,159,1,5,"756365")
	_r(87,160,3,2,"281f1a")
	_r(87,160,2,1,"f69c3a")
	_oval(69,147,36,7,"3f3733")
	for i in 15:
		_oval(40+4*i,147,2,4,"4495c2")
		_r(40+4*i,145,1,4,"b6e9db")
	for x in [32,98]: _frame(x,142,8,10,"55433b")
	# Brass bail handles fixed through the copper body.
	_frame(18,121,103,11,"ae572f")
	_r(20,122,98,2,"f3ad5a")
	_r(22,125,95,4,"6a4d40")
	_vessel(69,119,36,24,COPPER)
	for i in 52:
		var x := _pick(37,100)
		var y := _pick(130,141)
		var c := _img.get_pixel(x,y)
		_r(x,y,1,1,c.darkened(0.25))
		_r(x,y+1,1,1,c.lightened(0.16))
	for x in [39,99]:
		_oval(x,128,2,2,"683526")
		_oval(x,127,1,1,HONEY)
	_oval(69,118,33,5,"852222")
	_oval(68,118,31,4,"ac2b20")
	_oval(63,117,24,3,"d83e21")
	for i in 35:
		var x := _pick(42,94)
		var y := _pick(116,120)
		_r(x,y,_pick(1,3),1,["f86a24","8a2620","ff9a38","a6351a"][i%4])

func _cloth(x:int,y:int,w:int,h:int,c:Color) -> void:
	_box(x+2,y+3,w,h,"634639")
	_box(x,y,w,h,"e9d6ac")
	for i in range(0,w,9):
		_r(x+i,y,3,h,c.lightened(0.24))
		_r(x+i+1,y,1,h,c)
	for j in range(0,h,8):
		_r(x,y+j,w,2,c.lightened(0.23))
		for i in range(0,w,9): _r(x+i,y+j,3,2,c.darkened(0.1))
	for i in range(0,w-3,4): _r(x+i+1,y+h,2,2,"f2dfb1")

func _bread() -> void:
	# Stacked loaves peeking out of a cloth-lined wicker basket.
	_shadow(66,223,56,7)
	_oval(63,208,48,15,"704125")
	_r(15,201,97,10,"8d4d2c")
	_oval(63,201,48,13,"6f3d28")
	_oval(63,200,47,12,"d69a56")
	_oval(63,200,44,11,"563227")
	_cloth(23,190,81,20,"b34937")
	for i in 3:
		var x := 61+_pick(-4,4)
		var y := 204-i*7
		_oval(x,y+2,35,9,"843e1f")
		_oval(x,y,35,9,"ca7a31")
		_oval(x,y-1,35,8,"eeb460")
		_oval(x,y-2,33,7,"f6ca7d")
		for j in 62:
			var u := _pick(-29,29)
			var v := _pick(-6,6)
			if (u*u+18*v*v)>850: continue
			_r(x+u,y-2+v,_pick(1,3),1,"bf6826" if j%2 else "fff1be")
	for i in [-2,-1,0,1,2]:
		_line((55+i*12),184,(55+i*12)+11,193,1,"d78d40")
		_line((55+i*12)+11,184,(55+i*12),193,1,"d78d40")
	for i in range(-47,48):
		var curve := roundi(12*sqrt(1.0-i*i/2304.0))
		for j in 4:
			var x := 63+i
			var y := 202+curve+j*3
			_r(x,y,1,3,"854627")
			_r(x,y,1,2,"d99448" if posmod(i+4*j,9)<6 else "b66e33")
	_cloth(76,206,27,17,"ba4d37")

func _harbour(cloudy:bool) -> void:
	# Skylight looking from the kitchen to the harbour. Keep the brightest
	# silhouettes to the right of the order rail.
	if cloudy:
		_shade(274,36,206,48,"586f88","b1c5d0")
		_shade(274,83,206,27,"435f76","789cae")
	else:
		_shade(274,36,206,48,"6ca3c1","f7d0a0")
		_shade(274,83,206,27,"5a8a9a","83bbbd")
	for i in 25:
		var x := _pick(281,470)
		var y := _pick(42,65)
		var width:=_pick(3,10)
		if cloudy:
			_oval(x,y,width+6,2,"8199ad")
			_r(x-width,y+2,width+5,1,"9bb1c0")
		else:
			_oval(x,y,width,1,"f7e5c4")
			_r(x+9,y,6,1,"ffe9cd")
	if not cloudy: _oval(418,60,10,10,"ffebbc")
	for i in range(274,480):
		var y := 68+int(3*sin(i*0.06)+2*sin(i*0.12))
		_r(i,y,1,82-y,"7e94a4")
	for i in 35:
		var x := 274+i*6
		var y := _pick(69,77)
		_r(x,y,6,83-y,["6a8191","a98d7e","c59b7d","a59a8c"][i%4])
		_r(x,y,6,2,"96594a")
		_r(x+1,y+3,1,2,"535f69")
		_r(x+4,y+3,1,2,"535f69")
	_oval(379,72,10,9,"586c79")
	_oval(380,72,9,9,"75818a")
	_r(367,72,25,8,"d3aa88")
	_r(378,59,1,6,"8b756a")
	for x in [365,393]:
		_r(x-1,56,3,22,"827972")
		_r(x+1,56,1,22,"e6c49f")
		_r(x-2,60,5,2,"685e5b")
		_r(x,47,1,10,"5d6568")
		_r(x-1,53,3,4,"5d6568")
	for i in 6: _r(369+i*4,74,2,4,"616976")
	for i in 92:
		_r(_pick(275,476),_pick(84,108),_pick(2,8),1,["93c6c9","528a99","679daa"][i%3])
	for i in 20: _r(_pick(402,426),_pick(86,108),_pick(1,5),1,"7492a1" if cloudy else "e4cba7")
	for i in range(0 if cloudy else 4):
		var x: int = [351,401,431,388][i]
		var y: int = [57,63,48,44][i]
		_line(x-3,y-1,x,y+1,1,"4d6270")
		_line(x,y+1,x+3,y-1,1,"4d6270")
	# A small commuter ferry with a yellow funnel.
	_oval(403,96,25,1,"52838d")
	for i in 4: _r(382+i,92+i,40-i*2,1,"434957")
	_r(386,87,31,5,"efebd3")
	_r(392,83,20,5,"fff4cf")
	_r(400,79,4,5,"db9930")
	_r(400,79,4,1,"403f4a")
	for i in 7: _r(388+i*4,88,2,2,"45505a")
	for i in 4: _r(394+i*4,84,2,2,"45505a")
	_r(382,92,40,1,"aa502e")

func _window() -> void:
	_r(267,29,213,86,"46352e")
	_r(269,31,211,81,"94654a")
	# Reuse the city silhouette in both paintings. Only cache the actual pane.
	var seed_state := _rng.state
	for cloudy in [false,true]:
		_rng.state = seed_state
		_harbour(cloudy)
		var view := Canvas.new()
		view.width = PANE.size.x
		view.height = PANE.size.y
		view.image = _img.get_region(Rect2i(PANE))
		_harbours[cloudy] = view
	_img.fill_rect(Rect2i(PANE),Color.TRANSPARENT)
	_r(274,36,206,2,"4c3f35")
	_r(272,36,3,74,"4c3f35")
	for x in [343,463]:
		_r(x,34,7,76,"4c3f35")
		_r(x+1,34,4,74,"9a6544")
		_r(x+1,34,1,74,"e9b26f")
	_r(263,107,217,7,"694031")
	_r(263,108,217,2,"d1935b")
	_r(263,108,217,1,"ffd191")
	# Open pantry shelf on the opposite wall.
	_frame(0,71,148,7,"80513d")
	_r(0,72,146,2,"f7b86b")
	for x in [34,129]:
		_line(x,86,x+10,77,3,"563a2a")
		_r(x,78,3,10,"8b5e3a")
	_jar(49,71,22,"a5632b","f1bc58")
	_jar(73,71,30,"bbb299","fff4cd")
	_herbs(103,68)
	_plates(151,111,4)
	_bottle(180,111,15,"778132")
	_bottle(195,111,10,"c14921")
	_herbs(324,105)
	_herbs(459,105)

func _jar(x:int,y:int,h:int,c:Color,glint:Color) -> void:
	_frame(x-10,y-h,21,h,"86aba9")
	_box(x-8,y-h+2,17,h-4,"bad3ba")
	_r(x-8,y-h+5,17,h-7,c)
	for i in 42:
		var u := x+_pick(-7,7)
		var v := y-_pick(4,h-5)
		_r(u,v,2,2,glint)
		_r(u,v+1,2,1,c.lightened(0.23))
	_r(x-7,y-h+2,2,h-6,"fbf2d7")
	_r(x+6,y-h+3,1,h-8,"eee2b5")
	_frame(x-10,y-h-3,21,6,"965536")
	_r(x-8,y-h-2,16,1,"eeb777")
	_r(x-5,y-13,11,7,"fff3cd")
	_r(x-3,y-10,6,1,"a9855d")

func _cooker() -> void:
	_shadow(70,169,61,10)
	_shadow(69,167,48,8)
	# Cord, plug, rubber feet and bakelite side handles.
	_frame(4,90,17,19,"e4d7b9")
	_frame(8,95,9,9,"505351")
	_line(11,99,10,144,3,INK)
	_line(10,144,15,149,3,INK)
	_line(15,149,47,149,3,INK)
	for x in [37,83]: _frame(x,161,13,10,"3f4447")
	_frame(15,121,107,13,"334348")
	_r(18,122,101,3,"748481")
	_r(18,122,97,1,"adbbb2")
	_vessel(68,119,39,40,["254043","326967","4c938b","66b4a6","93d3bb","c4ebca","f2fdd5"])
	# Cream enamel face and a little flower transfer.
	_frame(45,129,47,25,"c2b895")
	_frame(46,129,45,23,"faf0cc")
	_r(49,130,38,1,"fffde0")
	_oval(57,140,7,7,"465154")
	_oval(57,139,6,6,"8d9994")
	_oval(57,138,5,5,"3c4e4f")
	_line(57,138,60,135,1,"fbde99")
	_oval(57,138,1,1,"f5d386")
	_frame(68,135,18,6,"394945")
	_r(70,137,6,1,"c6eab0")
	_r(79,137,5,1,"8acd99")
	_frame(69,144,10,5,"ba5430")
	_r(70,145,8,1,"f98944")
	_r(83,145,4,2,"d68826")
	_oval(68,118,42,9,INK)
	_oval(68,116,41,9,"455c61")
	_oval(68,115,40,9,"8baba4")
	_oval(68,113,39,9,"eee9ce")
	_oval(68,111,38,10,"44686e")
	_oval(68,109,37,11,"a8c9c8")
	_oval(65,108,32,10,"c5dfd2")
	_oval(61,106,25,8,"f1edd0")
	_oval(54,105,13,5,"fffde0")
	_oval(68,103,17,3,"87a299")
	_frame(54,92,28,12,"273e42")
	_frame(59,97,18,8,"c9d5c2")
	_r(60,103,16,3,"ccdeca")
	_r(56,93,23,2,"50716b")
	_oval(90,107,5,3,INK)
	_frame(87,102,7,6,"748685")
	_r(87,102,6,2,MILK)
	_r(34,135,1,19,"e3f5cc")
	_r(36,141,1,7,"e3f5cc")
	_line(98,144,98,151,1,"30675f")
	_line(95,147,98,150,1,"30675f")
	_line(101,147,98,150,1,"30675f")
	_oval(98,143,2,2,"285c60")
	_r(97,140,1,3,"285c60")
	_r(99,140,1,3,"285c60")
	_r(98,143,1,1,"f6cb69")
