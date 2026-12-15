# 2× piksel örgüsünde çizilen sabit dükkân parçaları. Yalnızca seviye veya
# palet değişiminde yeniden üretilir. Tezgâh ve pencere iki ayrı katmandadır.
extends RefCounted

const PALETTES := [
	["4a281d", "6d3426", "9d5134", "c87a46", "ffc67f"],
	["132f36", "184348", "196161", "33847d", "99dfbb"],
	["40192b", "632039", "932c46", "c24b56", "ff9983"],
	["131831", "1c2d50", "253f70", "3d5a96", "93b8ea"]
]
var _map: Image
var _tile: Array[Color] = []
var _key := -1
var _tex: Texture2D

func texture(level: int, decor: int) -> Texture2D:
	var key := level * 4 + decor
	if key == _key: return _tex
	_key = key
	var choice := decor
	if decor == 0: choice = 0 if level == 1 else (1 if level <= 3 else (2 if level < 6 else 3))
	_tile.clear()
	for hex in PALETTES[choice]: _tile.append(Color(hex))
	_map = Image.create(960, 540, false, Image.FORMAT_RGBA8)
	_map.fill(Color.TRANSPARENT)
	_header(level, decor)
	_cabinets(level, decor)
	_tex = ImageTexture.create_from_image(_map)
	_map = null
	return _tex

func _p(x: float, y: float, w: float, h: float, color: Color) -> void:
	_map.fill_rect(Rect2i(roundi(2*x), roundi(2*y), roundi(2*w), roundi(2*h)), color)

func _header(level: int, decor: int) -> void:
	if level > 1 or decor != 0:
		# Sırlı çiniler ve girişe bakan bakır bordür.
		_p(0, 0, 480, 30, _tile[0])
		for row in 2:
			var y := row * 13
			for i in 30:
				var x := i * 16
				var light := _tile[3] if (i+row)%2 == 0 else _tile[2]
				_p(x, y, 15.5, 12.5, _tile[1])
				_p(x+0.5, y+0.5, 14.5, 11.5, light.darkened(0.20))
				_p(x+1, y+1, 13, 9.5, light.darkened(0.10))
				_p(x+0.5, y+0.5, 14, 0.5, light.lightened(0.12))
				_p(x+1, y+1, 1.5, 1, light.lightened(0.16))
				if level >= 5: _flower(x+7.5, y+6.5, false)
		_p(0, 26, 480, 0.5, Color("f4ba79"))
		_p(0, 27, 480, 1, Color("ae6a3e"))
		_p(0, 28, 480, 1, Color("342031"))
	else:
		_p(44, 26.5, 390, 2.5, Color("502b26"))
		_p(44, 27, 390, 1, Color("ac6841"))
		_p(44, 27, 390, 0.5, Color("df9e5a"))
	_bead(114,90)
	# Müşterilerin ve siparişlerin arkasında kalır.
	for side in [-1,1]:
		var x: float = 276+149*side
		_p(x-2, 30, 4, 99, _tile[0])
		_p(x-1, 30, 2, 99, _tile[2])
		_p(x-1, 30, 0.5, 99, _tile[4])
		for y in [32,121]:
			_p(x-2.5, y, 5, 5, Color("502f2b"))
			_p(x-2, y, 4, 4.5, Color("c47942"))
			_p(x-2, y+1, 4, 1, Color("ffcf76"))
			_p(x-1, y+3, 2, 0.5, Color("e7a052"))
		if level >= 3: _vine(x-side, side)
		if level >= 4: _lantern(x-side*11, 29)
	if level >= 5:
		# Çift dikişli, yuvarlak dilimli gölgelik.
		for i in 20:
			var x := 126+i*15
			var color := _tile[3] if i%2 == 0 else Color("e8c58e")
			if level >= 6 and i%2 == 0: color = _tile[2]
			_p(x, 29, 15, 8, Color("2c182b54"))
			_p(x, 29, 15, 5, color.darkened(0.27))
			_p(x+1, 30, 13, 5, color.darkened(0.12))
			_p(x+2, 32, 11, 4, color)
			_p(x+3, 36, 9, 0.5, Color("603c35"))
			_p(x+1, 33, 13, 0.5, color.lightened(0.28))
			_p(x+4, 34.5, 7, 0.5, color.darkened(0.18))
			_p(x+3, 30, 1, 2.5, color.lightened(0.08))
	if level == 6:
		_p(126, 28, 300, 1, Color("834527"))
		for i in 20:
			var x := 133+i*15
			_p(x-2, 27, 4, 3, Color("682b25"))
			_p(x-1.5, 27.5, 3, 2, Color("e8943b"))
			_p(x-1, 27.5, 2, 1.5, Color("fff3a5"))

# Kilimin altındaki el yapımı nazarlık. Üst ve alt püskül bakır boncuklarla biter.
func _bead(x: float, y: float) -> void:
	_p(x-0.5,y-14,1,10,Color("583128"))
	for i in 3:
		_p(x-1,y-12+i*2,2,1.5,Color("753623"))
		_p(x-1,y-12+i*2,1.5,1,Color("f2b555"))
		_p(x-0.5,y-12+i*2,0.5,0.5,Color("fff3b4"))
	_p(x-0.5,y+4,1,6,Color("4f1e22"))
	_p(x-1.5,y+6,3,1.5,Color("efaf50"))
	_p(x-1.5,y+9,3,4,Color("a82b29"))
	_p(x-1,y+10,1,4,Color("dd4733"))
	_p(x-1.5,y+9,0.5,3,Color("e57536"))
	var colors := [Color("181b3a"),Color("1854af"),Color("efeada"),Color("72bdda"),Color("121f46")]
	for i in colors.size():
		var r := 5.5-i
		_p(x-r,y-r*0.55,2*r,r*1.1,colors[i])
		_p(x-r*0.55,y-r,r*1.1,2*r,colors[i])
		_p(x-r*0.8,y-r*0.8,r*1.6,r*1.6,colors[i])
	_p(x-3.5,y-3.5,1.5,1,Color("b4deff"))
	_p(x-1,y-1,1,1,Color.WHITE)

func _flower(x: float, y: float, gilt: bool) -> void:
	var edge := Color("e5a557") if gilt else _tile[3]
	var mid := Color("ffdf90") if gilt else _tile[4].darkened(0.25)
	_p(x-0.5,y-4,1,8,edge)
	_p(x-4,y-0.5,8,1,edge)
	for i in [-1,1]:
		for j in [-1,1]:
			_p(x+i*2-0.5,y+j*2-0.5,1,1,edge)
			_p(x+i-0.5,y+j-0.5,1,1,mid)
	_p(x-0.5,y-0.5,1,1,Color("ffeda7") if gilt else _tile[2])

func _vine(x: float, side: int) -> void:
	for trail in 3:
		var length := 11-trail*3
		var center := x-side*trail*4.0
		for i in length:
			var y := 31+i*3
			var bend := roundf(sin(i+trail)*1.5)
			var ax := center+bend
			_p(ax-0.5, y-1, 1.5, 4, Color("263b2c"))
			for s in 2:
				var left := ax-4 if s == 0 else ax
				var top := y+s*1.5
				var leaf := Color("648c3c") if (i+s+trail)%3 else Color("91a542")
				_p(left, top, 4, 2, Color("203e2d"))
				_p(left+0.5, top, 3, 1.5, leaf)
				_p(left+(0 if s==0 else 2.5), top-0.5, 1.5, 1, leaf.lightened(0.22))
		_p(center, 30+length*3, 1, 3.5, Color("5e8629"))

func _lantern(x: float, y: float) -> void:
	var dark := Color("482025")
	var brass := Color("ce7942")
	_p(x-0.5,y,1,15,dark)
	for i in 4: _p(x-0.5,y+i*3+2,0.5,1,brass)
	y += 14
	for s in [-1,1]:
		_p(x-1,y+6*s-1,2,2,dark)
		_p(x-2.5,y+5*s-1,5,2,dark)
		_p(x-3.5,y+4*s-0.5,7,1.5,brass)
		_p(x-2.5,y+4*s,4,0.5,Color("ffe387"))
	_p(x-4.5,y-3.5,9,7,dark)
	_p(x-5.5,y-2,11,4,dark)
	_p(x-4.5,y-1.5,9,3,Color("df5b1d"))
	_p(x-3,y-3,6,6,Color("ff9a32"))
	_p(x-2,y-2.5,4,5,Color("ffe48a"))
	_p(x-1,y-2,2,3.5,Color("fffad9"))
	for s in [-1,1]:
		_p(x+3*s,y-3,0.5,6,Color("95301b"))
		_p(x+s,y-3.5,0.5,7,brass)
	_p(x-0.5,y+7,1,3,brass)
	_p(x-1,y+10,2,2,Color("b23325"))

func _cabinets(level: int, decor: int) -> void:
	# Dolapların aralıkları ve eski ahşaptaki kulpların pozisyonları korunur.
	for rect in [Vector2(44,54), Vector2(101,63), Vector2(168,63), Vector2(235,63), Vector2(302,34)]:
		var x: float = rect.x
		var w: float = rect.y
		if level > 1 or decor != 0:
			_p(x, 238, w, 27, _tile[0])
			_p(x+0.5, 238, w-1, 26.5, _tile[1])
			_p(x+1, 238.5, w-2, 25, _tile[2])
			_p(x+1, 238.5, w-2, 1, _tile[3])
			_p(x+1.5, 240, 0.5, 23, _tile[3])
			_p(x+3, 240.5, w-6, 22, _tile[3])
			_p(x+3, 240, w-6, 22, _tile[1])
			_p(x+3.5, 241, w-7, 20, _tile[2].darkened(0.07))
			for j in range(4, int(w)-4, 5):
				_p(x+j, 242+(j%4), 0.5, 8+(j%9), _tile[2])
			_p(x+w/2-6, 243, 12, 2.5, _tile[0])
			_p(x+w/2-5.5, 243, 11, 1.5, Color("b16e3e"))
			_p(x+w/2-5, 242.5, 10, 1, Color("f5c782"))
			_p(x+w/2-4, 242.5, 3, 0.5, Color("fff0b8"))
		if level == 1 and decor == 0:
			# Eski ahşabı koruyan oyma çerçeve.
			_p(x+2,240.5,w-4,0.5,Color("eabc7055"))
			_p(x+2,241,0.5,21,Color("eabc7044"))
			_p(x+w-2.5,241,0.5,21,Color("52281699"))
			_p(x+2,262,w-4,0.5,Color("52281699"))
			_flower(x+w*0.5,254.5,false)
		if level >= 3:
			_flower(x+w/2,253.5,level >= 5)
			for s in [-1,1]:
				var edge: float = x+w/2 + s*(w/2-7)
				var line := Color("d99445") if level >= 5 else _tile[3]
				_p(minf(edge,x+w/2+s*6),253,w/2-13,0.5,line)
				_p(edge-1,252.5,2,1.5,line)
				_p(edge-0.5,252,1,2.5,line)
		if level == 6:
			for s in [-1,1]:
				var edge := x+5 if s < 0 else x+w-5.5
				_p(edge,242,0.5,18,Color("d79349"))
				_p(edge-(3.0 if s>0 else 0.0),242,3.5,0.5,Color("efb468"))
				_p(edge-(3.0 if s>0 else 0.0),260,3.5,0.5,Color("efb468"))
	if level >= 4:
		_p(44,236,292,1,Color("965535"))
		_p(44,236,292,0.5,Color("ffda8c"))
		_p(44,237,292,1,Color("4b2123"))
