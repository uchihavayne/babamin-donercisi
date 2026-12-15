# Cache original pixel sprites on the same 480 × 270 logical canvas as the game.
extends RefCounted

const Canvas = preload("res://scripts/pixel_canvas.gd")
const INK := Color("422331")
const WHITE := Color("fff6dc")
const GOLD := Color("ffd05c")
const RED := Color("b53438")
const GREEN := Color("12745f")
var _buffer: Canvas
var _cache := {}

func sprite(id: String, layers: Array, done: bool, ingredient := false) -> Canvas:
	var tag := ("bin:" if ingredient else "dish:") + id + str(done) + str(layers)
	if _cache.has(tag): return _cache[tag]
	_buffer = Canvas.new()
	_buffer.width = 72
	_buffer.height = 48
	_buffer.ensure()
	if ingredient: _ingredient(id)
	else: _dish(id,layers,done)
	_cache[tag] = _buffer
	return _buffer

func _rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	_buffer.image.fill_rect(Rect2i(roundi(x)+36,roundi(y)+24,roundi(w),roundi(h)),color)

func _cut(r: Rect2, c: Color, bevel: float = 3.0) -> void:
	var b := minf(bevel,minf(r.size.x,r.size.y)*0.5)
	_rect(r.position.x+b,r.position.y,r.size.x-2*b,r.size.y,c)
	_rect(r.position.x,r.position.y+b,r.size.x,r.size.y-2*b,c)

func _oval(x: float, y: float, w: int, h: int, c: Color) -> void:
	for dy in range(-h,h+1):
		var line := roundi(w*sqrt(1.0 - pow(dy/(h+0.38),2.0)))
		_rect(x-line,y+dy,2*line+1,1,c)

func _plate() -> void:
	_oval(0,7,33,12,INK)
	_oval(0,5,32,12,"648089")
	_oval(0,4,32,11,"c9dfdc")
	_oval(0,3,32,10,"fffbe9")
	_oval(0,3,28,8,"568191")
	_oval(0,3,27,7,"eee4c6")

func _meat(poultry: bool) -> void:
	for i in 10:
		var x := -16 + (i%5)*7 - (i/5)*2
		var y := -6 + (i/5)*4 + i%3
		var c := Color("d87831") if poultry else Color("9b4028")
		_cut(Rect2(x,y,11,6),"63302a",1)
		_cut(Rect2(x+1,y,9,5),c,1)
		_rect(x+2,y,6,1,GOLD if poultry else Color("e48043"))
		_rect(x+6,y+2,2,1,"742722")

func _leaves() -> void:
	for i in 8:
		var x := -18 + i*5
		var y := -5 + i*7%4
		_cut(Rect2(x,y,7,5),"19613a",1)
		_cut(Rect2(x+1,y-1,5,5),"71ad38",1)
		_rect(x+2,y,3,1,"c1e85d")
		if i%3 == 0:
			_cut(Rect2(x+2,y+1,6,4),"d4352c",1)
			_rect(x+4,y+1,3,1,"ff9360")

func _nuts(x: int, y: int) -> void:
	for i in 16:
		var xx := x + (i*7%13)-6
		var yy := y + (i*5%7)-3
		_rect(xx,yy,2,2,"677b1a" if i%3 else "384e28")
		_rect(xx,yy,1,1,"cfe764")

func _rice() -> void:
	_oval(1,2,23,8,"b27d48")
	_oval(0,0,23,8,"e9ca85")
	_oval(0,-3,21,7,"fff0c2")
	for i in 30:
		_rect((i*13)%32-16,(i*7)%11-7,2,1,"ddaf5c" if i%2 else "fffdf2")

func _ingredient(key: String) -> void:
	match key:
		"tavuk_et","dana": _meat(key=="tavuk_et")
		"salata": _leaves()
		"pirinc": _rice()
		"biber":
			for i in 3:
				_cut(Rect2(-13+i*10,-8,7,13),"782531",2)
				_cut(Rect2(-12+i*10,-8,5,12),"e44030",1)
				_rect(-12+i*10,-8,2,8,"ff8f52")
				_rect(-11+i*10,-11,3,4,"327840")
		"tursu","sogan":
			var onion := key == "sogan"
			for i in 4:
				var x := -13 + i*8
				var y := i%2*4-4
				_oval(x,y+1,6,5,"9f4478" if onion else "357440")
				_oval(x,y,6,4,"fee1f2" if onion else "c9d74f")
				_oval(x,y,4,3,"d97eb0" if onion else "8cbd46")
				_oval(x,y,3,2,"fff4ed" if onion else "e0f183")
		"patates","tel":
			for i in 12:
				var x := -18 + (i%4)*8 + i%3
				var y := -6 + (i/4)*4 - i%3
				_rect(x,y+1,12,3,"a14c21")
				_rect(x,y,11,3,"f6a82f")
				_rect(x,y,9,1,"ffe880")
		"kasar","peynir","yufka":
			for i in 3:
				var x := i*2-16
				var y := 2-i*3
				_cut(Rect2(x,y,28,6),"a96d32",1)
				_cut(Rect2(x,y-1,28,5),GOLD if key=="kasar" else WHITE,1)
				_rect(x+1,y-1,26,1,"fffbb0" if key=="kasar" else "fffbeb")
				if key=="kasar": _rect(x+5,y+1,4,2,"e98a21")
		"fistik":
			for i in 4: _nuts(i*7-10,i%2*4-4)
		"buz":
			for i in 3:
				var x := -15+i*10
				var y := -4-(i%2)*4
				_cut(Rect2(x,y,11,10),"4c93af",1)
				_cut(Rect2(x+1,y-1,9,9),"badff2",1)
				_rect(x+2,y,6,2,"fffef8")
				_rect(x+2,y+2,2,4,"fffef8")
		"nane": _leaves()
		"aci","sos","mor","su","serbet","tereyag":
			var color: Color = {"aci":RED,"sos":RED,"mor":Color("91164f"),"su":Color("88ceec"),"serbet":GOLD,"tereyag":Color("f3a427")}[key]
			for i in 3:
				var x := (i-1)*10
				_cut(Rect2(x-4,-8,9,16),INK,2)
				_cut(Rect2(x-3,-7,7,14),color,1)
				_rect(x-2,-10,5,4,WHITE)
				_rect(x-1,-13,3,4,color)
				_rect(x-2,-5,2,7,color.lightened(0.5))
		"havuc":
			for i in 5:
				_cut(Rect2(-15+i*6,-7+i%2,5,16),"8d134b",1)
				_rect(-14+i*6,-5,2,11,"f54f6d")
		"yogurt","kopuk":
			_oval(0,0,16,7,"749eaf")
			_oval(0,-3,16,6,"d1e6e5")
			_oval(0,-4,14,5,WHITE)
			_oval(1,-6,9,4,"ffffff")

func _wrap(kind: String) -> void:
	var spicy := kind=="hatay"
	var cheese := kind=="kasarli"
	var chick := kind in ["hatay","tavuk"]
	# Bread and paper wrap, open end facing the player.
	_cut(Rect2(-25,-11,48,21),INK,4)
	_cut(Rect2(-24,-10,46,19),"b45028" if spicy else "b67939",4)
	_cut(Rect2(-23,-10,44,16),"df7933" if spicy else "edb363",3)
	_cut(Rect2(-22,-9,40,11),"ef9d44" if spicy else "ffdc96",2)
	_rect(-20,-9,34,2,"ffebad")
	for i in 14:
		_rect((i*13)%26-11,(i*7)%12-6,2,1,"b76c32")
	for i in 3:
		for j in 5: _rect(-8+i*6+j,-8+j*2,2,2,"aa572c")
	_oval(18,0,8,9,"7f3c20")
	_oval(19,-1,7,8,"ffe2a2")
	_oval(19,-1,6,7,"713628")
	for i in 9:
		var x := 15 + (i*11)%9
		var y := -6 + (i*7)%11
		_cut(Rect2(x,y,5,4),"ea9d43" if chick else "ad5630",1)
		_rect(x+1,y,2,1,"ffca65" if chick else "e4904a")
	for i in 5:
		_rect(16+(i*7)%9, -5+(i*3)%9,4,2,"ffcf32" if cheese else ("e93f1f" if spicy else "86ad38"))
	_cut(Rect2(-26,-10,15,20),"dec4a6",2)
	_rect(-24,-9,13,15,WHITE)
	var stripe := RED if spicy else (Color("dc7822") if cheese else (GREEN if chick else Color("6a344d")))
	_rect(-22,-9,3,17,stripe)
	_rect(-17,-9,1,17,stripe)
	if cheese:
		for p in [17,20,22]:
			_rect(p,0,3,8 - p%3,"e89612")
			_rect(p,0,2,7 - p%3,"ffdb42")

func _bread(layers: Array, done: bool) -> void:
	_oval(0,4,23,7,"873c1a")
	_oval(0,3,23,6,"d97f32")
	_oval(0,2,22,5,"ffdf8a")
	if "dana" in layers: _meat(false)
	if "salata" in layers: _leaves()
	if not done and "tursu" in layers: _ingredient("tursu")
	if not done and "sogan" in layers: _ingredient("sogan")
	if done:
		_oval(0,-10,23,7,"9f4921")
		_oval(0,-11,23,7,"d98035")
		_oval(0,-12,21,6,"f6a743")
		_oval(-3,-14,16,3,"ffca5a")
		for i in 20: _rect(i*13%34-17,i*3%7-15,2,1,"fff1b0")

func _baklava(layers: Array) -> void:
	if layers.is_empty(): return
	for i in 3:
		var x := -23 + i*15
		var y := -4 - (i%2)*3
		_cut(Rect2(x,y,17,13),"8e3815",2)
		for j in 3:
			_rect(x+1,y+11-j*2,15,1,"ffbb3d")
		if "fistik" in layers:
			_rect(x+1,y+4,15,3,"618119")
		if "yufka" in layers:
			_cut(Rect2(x,y-4,17,8),"d5661c",2)
			_cut(Rect2(x+1,y-5,15,7),"ffae28" if "tereyag" in layers else "fff1bc",2)
			_rect(x+3,y-5,10,1,"ffe569")
		if "fistik" in layers: _nuts(x+8,y-2)

func _kunefe(layers: Array) -> void:
	_oval(0,3,28,10,"5a4950")
	_oval(0,1,28,10,"caa595")
	_oval(0,1,26,9,"745145")
	for x in [-33,26]:
		_cut(Rect2(x,-3,7,6),"875a38",1)
		_rect(x,-2,7,2,"ffc067")
	if layers.is_empty(): return
	_oval(0,0,25,9,"d76a19")
	_oval(0,-2,24,8,"e4952c")
	for j in 45:
		var xx := j*11%40-20
		var yy := j*7%11-7
		_rect(xx,yy,3,1,"ffc23f" if j%2 else "aa4b15")
	if "peynir" in layers and not "serbet" in layers: _ingredient("peynir")
	if "fistik" in layers: _nuts(0,-3)

func _cup(ayran: bool, layers: Array) -> void:
	var lip := Color("bbe8ee") if not ayran else Color("ffa658")
	var border := Color("598da4") if not ayran else Color("8c4127")
	if ayran:
		_cut(Rect2(5,-11,15,21),border,3)
		_cut(Rect2(6,-10,13,19),lip,3)
		_cut(Rect2(8,-8,9,14),border,2)
		_cut(Rect2(9,-7,7,12),"ffdca1",2)
	for y in range(-15,17):
		var w := 12 - (y+15)/11
		_rect(-w,y,w*2,1,border)
		_rect(1-w,y,w*2-2,1,lip)
		_rect(2-w,y,w*2-4,1,"97becc" if not ayran else "b96134")
	var level := 0.0
	if not ayran: level = 1.0 if "mor" in layers else 0.0
	elif "su" in layers: level = 1.0
	elif "yogurt" in layers: level = 0.4
	if level > 0.0:
		var y0 := 14-roundi(level*27.0)
		for y in range(y0,15):
			var w := 10 - (y+15)/11
			_rect(-w,y,w*2,1,"e7efea" if ayran else "801747")
			_rect(1-w,y,3,1,"ffffff" if ayran else "b32453")
		_oval(0,y0,9,2,"ffffff" if ayran else "c23e6a")
	_rect(-12,-16,24,2,lip)
	_rect(-10,15,20,2,lip)
	if "buz" in layers:
		for i in 4:
			var x := i*8%12-6
			var y := (8 if level<=0 else -12) + i%2*4
			_cut(Rect2(x,y,5,5),"faa2bd" if level>0 else "b6e5ff",1)
			_rect(x+1,y,3,1,WHITE)
	if "havuc" in layers:
		_rect(-10,-19,4,16,"c34864")
		_rect(-10,-19,2,15,"ef8890")
	if "nane" in layers:
		_oval(7,-15,5,3,GREEN)
		_rect(8,-17,3,2,"b1d457")
	if "kopuk" in layers:
		var bubbles := 12
		for i in bubbles:
			_oval(-10+(i*7)%22,-15-(i*11)%4,4,3,"69a1ae")
		for i in bubbles:
			var x := -10+(i*7)%22
			var height := -15-(i*11)%4
			_oval(x,height,3,2,"bedee4")
			_oval(x,height-1,3,2,"ffffff")
	if "aci" in layers:
		for i in 8: _rect(6+i,-13-i,4,3,"db342b")
		_rect(16,-23,2,3,"44843c")

func _dish(id: String, layers: Array, done: bool) -> void:
	_oval(0,15,27,4,Color(0.25,0.08,0.03,0.2))
	if id in ["salgam","ayran"]:
		_cup(id=="ayran",layers)
	else:
		_plate()
		match id:
			"tombik": _bread(layers,done)
			"pilav":
				if "pirinc" in layers: _rice()
				if "dana" in layers: _meat(false)
				if "biber" in layers:
					_cut(Rect2(-17,2,20,4),"429744",1)
					_rect(-16,2,16,1,"a3c849")
					_oval(14,3,4,3,"e83723")
				if "tereyag" in layers: _rect(3,-6,5,4,GOLD)
			"kunefe": _kunefe(layers)
			"baklava": _baklava(layers)
			_: _wrap(id)
		if "serbet" in layers:
			for i in 9: _rect(-18+i*4,-5+(i*3%8),2,2,"fff2ab")
