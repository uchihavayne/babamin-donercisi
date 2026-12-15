# Dishes for the station prototype. Crop the original Blender assets once and
# compose in their pixel grid. The small ticket and the board share the art.
extends "res://scripts/core/game_module.gd"

const W := 152
const H := 68
var _atlas_images := {}
var _plates := {}
var _rice: Image
# Only the large worktop preview follows the ladle. Tickets stay complete.
var sauce_amount:=1.0

func draw(id: String, layers: Dictionary, x: float, y: float, t: float, big: bool=true) -> void:
	if id not in ["iskender","pilav","ayran"]: return
	var v := _portions(id,layers)
	var key := id+str(v)
	if not _plates.has(key): _plates[key]=_make(id,v)
	var dst := Vector2(126,56) if big else Vector2(40,18)
	if big and id=="iskender" and v[3]>0 and sauce_amount<1.0:
		var dry:=v.duplicate()
		dry[3]=0
		var plain_key:=id+str(dry)
		if not _plates.has(plain_key): _plates[plain_key]=_make(id,dry)
		_pour(_plates[plain_key],_plates[key],x,y,dst,clampf(sauce_amount,0.0,1.0))
	else:
		game.j_ctx.drawImage(_plates[key],x-dst.x/2.0,y-dst.y/2.0,dst.x,dst.y)
	if not big: return
	var alpha: float=game.j_ctx.globalAlpha
	if id=="ayran" and v[3]>0:
		for i in 3:
			var pulse := maxf(0.0,sin(t*2.1+i*2.4))
			game.j_ctx.globalAlpha=alpha*pulse
			game.f_fr(x-8+i*6,y-13+(i%2)*2,1,1,"#ffffff")
	elif id!="ayran" and v[1]>0:
		for i in 4:
			var f := fposmod(t*0.69+i*0.27,1.0)
			game.j_ctx.globalAlpha=alpha*0.38*sin(f*PI)
			var dx := x-24+i*15+sin(f*6.0+i)*1.8
			var dy := y-12-f*12
			game.f_fr(dx,dy,1,3,"#fff3ce")
			game.f_fr(dx-1,dy-2,1,2,"#fffaf0")
	game.j_ctx.globalAlpha=alpha

# Reuse the dry and sauced versions of the very same Blender render. Reveal
# its highlights gradually from the ladle's impact point, then down the pile.
# Clips stay on the source pixel grid (no new textures or frame-specific cache).
func _pour(plain:Canvas,sauced:Canvas,x:float,y:float,size:Vector2,amount:float) -> void:
	var ctx:Variant=game.j_ctx
	var left:=x-size.x*0.5
	var top:=y-size.y*0.5
	ctx.drawImage(plain,left,top,size.x,size.y)
	if amount<=0.0: return
	var radius:=sqrt(amount)
	var rx:=51.0*radius
	var ry:=28.0*radius
	# Offset the wet edge as it spreads across the uneven slices of meat.
	for j in range(-20,29,4):
		var dy:=(j+2.0)/ry
		if absf(dy)>=1.0: continue
		var reach:=roundi(rx*sqrt(1.0-dy*dy))
		if reach<1: continue
		var mid:=x-8.0+roundf(sin(j*0.72)*minf(2.0,rx*0.12))
		var start:=maxf(x-49.0,mid-reach)
		var end:=minf(x+39.0,mid+reach)
		if end<=start: continue
		ctx.save()
		ctx.beginPath()
		ctx.rect(start,y-6+j,end-start,4)
		ctx.clip()
		ctx.drawImage(sauced,left,top,size.x,size.y)
		ctx.restore()

# Ignore unrelated state and avoid allocating new textures for animated values.
func _portions(id: String, added: Dictionary) -> Array:
	var keys: Array
	match id:
		"iskender": keys=["pide","dana","yogurt","sos"]
		"pilav": keys=["pirinc","tavuk_et","biber","tereyag"]
		_: keys=["yogurt","su","nane","kopuk"]
	var portions := []
	for k in keys:
		var count := 4 if k in ["tavuk_et","dana","yogurt"] else 1
		portions.append(clampi(int(added.get(k,0)),0,count))
	return portions

func _part(atlas: String, name_: String) -> Image:
	var sheet: Dictionary=game.atlas(atlas)
	if sheet.is_empty() or not sheet.parca.has(name_): return null
	if not _atlas_images.has(atlas):
		var source: Image=sheet.tex.get_image()
		if source==null: return null
		if source.is_compressed() and source.decompress()!=OK: return null
		if source.get_format()!=Image.FORMAT_RGBA8: source.convert(Image.FORMAT_RGBA8)
		_atlas_images[atlas]=source
	var p: Array=sheet.parca[name_]
	return _atlas_images[atlas].get_region(Rect2i(p[0],p[1],p[2],p[3]))

func _paste(dest: Image, src: Image, x: int, y: int) -> void:
	if src==null: return
	dest.blend_rect(src,Rect2i(Vector2i.ZERO,src.get_size()),Vector2i(x,y))

func _oval(img: Image,x: int,y: int,rx: int,ry: int,c: Color) -> void:
	for dy in range(-ry,ry+1):
		var r := roundi(rx*sqrt(maxf(0.0,1.0-pow(float(dy)/(ry+0.28),2.0))))
		img.fill_rect(Rect2i(x-r,y+dy,2*r+1,1),c)

func _make(id: String, v: Array) -> Canvas:
	var sprite:=Canvas.new()
	sprite.width=W
	sprite.height=H
	sprite.ensure()
	var dst: Image=sprite.image
	if id=="ayran":
		_glass(dst,v)
		return sprite
	_oval(dst,78,39,72,28,Color(0.21,0.07,0.03,0.24))
	_oval(dst,77,39,69,28,Color(0.16,0.06,0.02,0.45))
	_oval(dst,76,37,71,30,"#676469")
	_oval(dst,76,36,71,30,"#95a6a9")
	# Pide, roast, buttered tomato sauce and strained yogurt were originally
	# rendered as a single Blender scene. Retain all its shadows and occlusion.
	if id=="iskender" and v[0]>0:
		var plate := _part("iskender","isk_%d_%d_%d_180"%[v[1],v[3],ceili(v[2]*0.75)])
		if plate!=null:
			_paste(dst,plate,3,66-plate.get_height())
			_crockery(dst)
			return sprite
	var ceramic := _part("yiyecek","tabak_180")
	if ceramic!=null: _paste(dst,ceramic,3,4)
	else:
		_oval(dst,76,34,72,31,"#97acb7")
		_oval(dst,76,33,70,29,"#fcf9f3")
		_oval(dst,76,33,65,26,"#d8e5ec")
		_oval(dst,76,33,62,24,"#f6f7f4")
	_crockery(dst)
	if id=="pilav": _pilav(dst,v)
	else: _before_bread(dst,v)
	return sprite

# Follow the native silhouette with a narrow hand-painted glaze stripe.
# The Blender meat pile extends above the back lip, so preserve that occlusion.
func _crockery(dst:Image) -> void:
	for y in range(4,66):
		for x in range(3,149):
			var xx:=(x-75.5)/72.5
			var yy:=(y-34.5)/30.5
			var r:=sqrt(xx*xx+yy*yy)
			if r<0.896 or r>1.005: continue
			var c:=dst.get_pixel(x,y)
			if c.a<0.96 or c.b<c.r*0.90 or c.g<0.50: continue
			var light:=clampf(0.54-xx*0.18-yy*0.22,0.0,1.0)
			if r>0.978:
				c=c.lerp(Color("38505e"),0.80-light*0.44)
			elif r>0.924 and r<0.962:
				c=Color("275366").lerp(Color("88c9c9"),light)
				if absf(xx+0.45)<0.10 or absf(xx-0.57)<0.06: c=c.lightened(0.42)
			elif r>0.904 and r<0.922 and y>38:
				c=c.lerp(Color("7e9ca8"),0.36)
			dst.set_pixel(x,y,c)

func _meat(dst: Image, count: int, cx: int, cy: int, chicken: bool) -> void:
	if count<=0: return
	var roast:=_part("dolgu180","d_%d_0_0"%count)
	if roast==null: return
	if chicken:
		# Keep every original charred edge and glint, lift warm midtones.
		for y in roast.get_height():
			for x in roast.get_width():
				var c:=roast.get_pixel(x,y)
				if c.a<0.97 or c.r<0.24: continue
				c.g=minf(1.0,c.g*1.10+c.r*0.11)
				c.b=minf(1.0,c.b+c.r*0.14)
				c.r=minf(1.0,c.r*1.08+0.04)
				roast.set_pixel(x,y,c)
	roast.resize(roundi(roast.get_width()*0.72),roundi(roast.get_height()*0.79),Image.INTERPOLATE_NEAREST)
	_paste(dst,roast,cx-roast.get_width()/2,cy-roast.get_height()/2)

func _before_bread(dst: Image, v: Array) -> void:
	# The bins are free-order. A topping placed first must never conjure bread.
	_meat(dst,v[1],67,34,false)
	if v[3]>0:
		var sauce:=_part("dolgu180","s_hot_%d"%v[1])
		if sauce!=null:
			sauce.resize(85,14,Image.INTERPOLATE_NEAREST)
			_paste(dst,sauce,24,24)
	if v[2]>0:
		var blank:=_part("iskender","isk_0_0_0_180")
		var cream:=_part("iskender","isk_0_0_%d_180"%ceili(v[2]*0.75))
		if blank!=null and cream!=null:
			# Isolate the original dollop, including its soft contact shadow.
			for y in mini(blank.get_height(),cream.get_height()):
				for x in range(92,mini(blank.get_width(),cream.get_width())):
					var c:=cream.get_pixel(x,y)
					if c!=blank.get_pixel(x,y) and c.a>0.8:
						dst.set_pixel(x+3,y+3,c)

func _pilav(dst: Image,v: Array) -> void:
	var rice: bool=v[0]>0
	if rice:
		if _rice==null: _rice=_rice_mound()
		_paste(dst,_rice,0,0)
	if rice and v[1]>0:
		# Preserve each grain under the roast. A fill with translucent color
		# would erase the rice and reveal the wood below the plate.
		for j in range(15,38):
			for u in range(29,121):
				var d:=pow((u-75)/46.0,2)+pow((j-26)/11.0,2)
				if d>=1.0: continue
				var base:=dst.get_pixel(u,j)
				dst.set_pixel(u,j,base.lerp(Color("6a351a"),(1.0-d)*0.41))
	_meat(dst,v[1],75,21 if rice else 34,true)
	if v[2]>0:
		var pepper:=_part("iskender","isk_bib_1_%d_180"%v[1])
		_paste(dst,pepper,29,35 if rice else 37)
	if v[3]>0:
		var x := 80 if v[1]>0 else 77
		var y := (16 if rice else 32) if v[1]>0 else (20 if rice else 33)
		# Melt into the hot grains. Keep their texture underneath the butter.
		for j in range(-1,10):
			for i in range(-14,15):
				var d:=pow(i/13.0,2)+pow((j-3)/4.5,2)
				if d>1.0+0.21*sin(i*2.0+j): continue
				var base:=dst.get_pixel(x+i,y+j)
				dst.set_pixel(x+i,y+j,base.lerp(Color("ffc318"),0.75-d*0.37))
		for j in range(-5,5):
			var shift:=roundi(j*0.35)
			var r:=6 if j in [-5,4] else 8
			dst.fill_rect(Rect2i(x+shift-r,y+j,2*r,1),"#fff391" if j<1 else "#ffc33c")
			dst.set_pixel(x+shift-r,y+j,"#f3a42c")
			dst.set_pixel(x+shift+r-1,y+j,"#ffe573")
		dst.fill_rect(Rect2i(x-7,y-5,11,1),"#ffffce")
		dst.fill_rect(Rect2i(x-6,y+1,9,1),"#ffdb46")
		dst.fill_rect(Rect2i(x+4,y+4,3,3),"#ffd247")
		dst.set_pixel(x+5,y+6,"#ffed91")

func _rice_mound() -> Image:
	# Private seed keeps the different stages aligned and cannot affect guests.
	var rng:=RandomNumberGenerator.new()
	rng.seed=31871
	var img:=Image.create(W,H,false,Image.FORMAT_RGBA8)
	_oval(img,76,39,55,20,Color(0.24,0.13,0.06,0.27))
	_oval(img,76,35,52,22,"#af7f43")
	_oval(img,76,32,51,23,"#d5a770")
	_oval(img,74,27,46,20,"#f4dfa5")
	_oval(img,73,20,37,13,"#fff5ce")
	# Stagger short grains along the front of the dome. A few toasted
	# vermicelli strands interrupt the cream shades of the rice.
	for row in range(-11,13):
		var radius := (50.5+row*0.43)*sqrt(maxf(0.0,1.0-pow((row-0.6)/12.3,2.0)))
		var rx := roundi(radius)
		for col in range(-rx,rx,4):
			var x:=76+col+rng.randi_range(-1,1)
			var y:=32+row*2+rng.randi_range(-1,1)
			var slope:=rng.randi_range(-1,1)
			var dark := clampf((row-1.0)*0.041+absf(col)*0.003+rng.randf_range(-0.1,0.12),0.0,1.0)
			var body:=Color("fff5d1").lerp(Color("b67a3e"),dark)
			if rng.randi_range(0,16)==0: body=Color("c17732")
			var hi:=body.lightened(0.63)
			img.fill_rect(Rect2i(x-1,y+1,4,1),body.darkened(0.20))
			img.fill_rect(Rect2i(x-1,y,4,1),body)
			img.fill_rect(Rect2i(x-1,y-1,3,1),hi)
			img.fill_rect(Rect2i(x+1,y+slope,2,1),hi)
			if slope<0: img.set_pixel(x+2,y-2,body)
	return img

func _glass(dst: Image,v: Array) -> void:
	var front:=_part("yiyecek","kupa_on_mavi")
	var back:=_part("yiyecek","kupa_arka")
	_oval(dst,76,61,23,5,Color(0.22,0.13,0.09,0.27))
	if back!=null:
		back.resize(40,45,Image.INTERPOLATE_NEAREST)
		_paste(dst,back,56,18)
	var portion: float=0.44*float(v[0])/4.0 + 0.47*v[1]
	var top:=58-roundi(40*portion)
	if portion>0.0:
		var milk: bool=v[0]>0
		for y in range(top,59):
			var r:=13+roundi((y-17)*0.12)
			var shade:=Color("e9eadf") if milk else Color("a5dae2")
			dst.fill_rect(Rect2i(76-r,y,r*2,1),shade)
			dst.fill_rect(Rect2i(76-r,y,3,1),shade.darkened(0.14))
			dst.fill_rect(Rect2i(73+r,y,3,1),shade.darkened(0.08))
			dst.fill_rect(Rect2i(80-r,y,3,1),shade.lightened(0.52))
		_oval(dst,76,top,13+roundi((top-17)*0.12),2,"#fffef4" if milk else "#e1f7ff")
	if front!=null:
		front.resize(40,61,Image.INTERPOLATE_NEAREST)
		_paste(dst,front,56,3)
	if v[3]>0:
		for i in 25:
			var x:=64+(i*13)%24
			var y:=top-1-(i*17)%7
			var r:=2+i%3
			_oval(dst,x,y,r,3,"#a4c8cb")
			_oval(dst,x,y-1,r,2,"#eef6ee")
			dst.fill_rect(Rect2i(x-1,y-2,2,1),"#ffffff")
	if v[2]>0:
		# Fresh mint sits on the rim even if it was chosen before the milk.
		for i in 8:
			var y:=21-i
			var r:=mini(i+1,8-i)
			dst.fill_rect(Rect2i(69-i-r,y,r*2,1),"#30764b")
			dst.fill_rect(Rect2i(69-i,y,r,1),"#8eb950")
			dst.fill_rect(Rect2i(68+i-r,y-1,r*2,1),"#1e5e40")
			dst.fill_rect(Rect2i(68+i,y-1,r,1),"#66a83e")
		for i in 6:
			dst.fill_rect(Rect2i(67+i*4,top-(3 if v[3]>0 else 0)-i%3,2,1),"#668c37")
