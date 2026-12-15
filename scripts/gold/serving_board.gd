# The same butcher block as the front counter, adapted to a serving board.
# Draw in the original pixel grid once. Station changes only blit two canvases.
extends "res://scripts/core/game_module.gd"

var _wood: Canvas
var _rails:Dictionary={}

func rack(n:int,x:int,y:int) -> void:
	var count:=3 if n==1 else 4
	if not _rails.has(count): _rails[count]=_steel(count)
	game.j_ctx.drawImage(_rails[count],x-10,y-6)

func board(_n:int,x:int,y:int,ready:bool) -> void:
	if _wood==null: _wood=_block()
	game.j_ctx.drawImage(_wood,x-87,y-32)
	if ready:
		# Catch the light along the two brass handholds.
		for side in [-1,1]:
			var ax:int=x+side*72
			game.f_hl(ax-3,y-10,7,"#fff0a4")
			game.f_hl(ax-4,y-9,8,"#f5c35a")
			game.f_hl(ax-3,y+9,6,"#ffda71")
			game.f_vl(ax-4,y-8,17,"#ffc44d")
			game.f_vl(ax+4,y-8,17,"#ffe48a")
			game.f_hl(ax-1,y-10,3,"#ffffe2")

func _surface(w:int,h:int) -> Canvas:
	var buf:=Canvas.new()
	buf.width=w
	buf.height=h
	buf.ensure()
	return buf

func _bevel(img:Image,x:int,y:int,w:int,h:int,r:int,c:Color) -> void:
	for i in h:
		var d:=maxi(0,r-mini(i,h-i-1))
		img.fill_rect(Rect2i(x+d,y+i,w-d*2,1),c)

func _block() -> Canvas:
	var buf:=_surface(176,73)
	var im:Image=buf.image
	_bevel(im,7,11,165,61,5,Color(0.18,0.06,0.02,0.18))
	_bevel(im,7,9,163,61,4,Color(0.17,0.05,0.03,0.32))
	_bevel(im,6,5,162,63,4,"#512b21")
	_bevel(im,6,1,162,65,4,"#673821")
	_bevel(im,7,2,160,63,3,"#99502c")
	# Sample the original scored wood. Keep all of its little knife marks,
	# but shade the laminated strips individually so the end grain lines up.
	var atlas:Dictionary=game.atlas("tezgah2")
	var src:Image
	if atlas.get("parca",{}).has("tahta"):
		var p:Array=atlas.parca.tahta
		src=atlas.tex.get_image()
		if src!=null:
			if src.is_compressed(): src.decompress()
			src=src.get_region(Rect2i(p[0]+7,p[1]+5,286,72))
			src.resize(156,55,Image.INTERPOLATE_NEAREST)
	var widths:=[13,17,15,12,17,15,19,16,14,18]
	var left:=0
	for i in widths.size():
		var width:int=widths[i]
		var strength:=0.025+0.015*((i*7)%5)
		for j in width:
			var u:=left+j
			var wave:=sin((u*0.45)+i*9.0)
			for v in 55:
				var c:=src.get_pixel(u,v) if src!=null else Color("daab77")
				var grain:=sin(3.1*j+sin(v*0.18+i)*0.5+wave)
				c=c.lerp(Color("963f19"),strength+0.03*grain)
				if j==0: c=c.darkened(0.052)
				elif j==1: c=c.lightened(0.042)
				im.set_pixel(9+u,4+v,c)
			for v in 6:
				var ring:=sin(sqrt(pow(j-width*0.36,2)+pow(v+2.0,2))*2.8)
				var shade:=Color("a96331").lerp(Color("68341f"),strength+0.084*ring+v*0.067)
				if j==0: shade=shade.darkened(0.26)
				im.set_pixel(9+u,60+v,shade)
		left+=width
	# Chamfered edge with a shallow juice groove cut into the face.
	for row in [[2,11,152,"ffd48d"],[3,9,156,"e4ad66"],[6,14,146,"af6f3b"],[7,14,146,"f2c686"],[55,14,146,"b0733e"],[56,14,146,"f0bf7e"],[59,10,154,"f2b86c"],[60,11,153,"ad632c"]]:
		im.fill_rect(Rect2i(row[1],row[0],row[2],1),Color(row[3]))
	for side in [-1,1]:
		var x:int=87+side*72
		im.fill_rect(Rect2i(x+side*3,7,1,49),"#af713e")
		im.fill_rect(Rect2i(x+side*2,8,1,47),"#f1c37f")
		im.fill_rect(Rect2i(x+side*7,6,1,51),"#e9aa5d")
		_bevel(im,x-5,21,11,23,3,"#a46b39")
		_bevel(im,x-4,22,9,21,2,"#f2bb71")
		_bevel(im,x-3,23,7,18,2,"#784027")
		_bevel(im,x-2,24,5,16,1,"#502c1e")
		im.fill_rect(Rect2i(x-1,38,3,2),"#90532c")
		im.fill_rect(Rect2i(x-2,42,5,1),"#ffe1aa")
	return buf

func _steel(count:int) -> Canvas:
	var buf:=_surface(205,49)
	var im:Image=buf.image
	_bevel(im,3,8,201,40,4,Color(0.18,0.08,0.05,0.19))
	_bevel(im,4,7,198,40,3,Color(0.14,0.06,0.03,0.38))
	_bevel(im,4,1,197,44,3,"#352833")
	_bevel(im,5,2,195,41,2,"#535962")
	_bevel(im,5,2,195,38,2,"#aebbbc")
	_bevel(im,6,3,193,36,2,"#e3e5d7")
	var pan_width:=60 if count==3 else 44
	for i in count:
		var x:=10+i*(pan_width+3)
		_bevel(im,x-1,5,pan_width+2,36,2,"#59636b")
		im.fill_rect(Rect2i(x,5,pan_width-2,1),"#fffbe1")
		im.fill_rect(Rect2i(x+pan_width,7,1,31),"#657076")
		im.fill_rect(Rect2i(x+pan_width+1,8,1,30),"#bbc4c4")
	# The folded front apron reflects the wooden counter and overhead lamps.
	for j in 5:
		for u in 191:
			var p:=posmod(u-j*2,67)
			var c:=Color(["f6f4dc","818b91","59636a","737c7a","484438"][j])
			if p<10 or p in [14,15]: c=c.lightened(0.23)
			elif p>45 and p<57: c=c.darkened(0.13)
			im.set_pixel(7+u,39+j,c)
	var fasteners:=[9,69,132,194] if count==3 else [9,53,100,147,194]
	for u in fasteners:
		im.fill_rect(Rect2i(u,40,2,2),"#41474d")
		im.set_pixel(u,40,"#f4efda")
	return buf
