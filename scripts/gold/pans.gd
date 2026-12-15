# Preserve the game's original Blender pans. A bin is a supply, not an item icon.
extends "res://scripts/core/game_module.gd"

var fills := {}
const GLAZES := {
	"sos":["73211a","b7331b","ec5125","ff9951"],"aci":["661a1f","aa2518","e63518","fe8751"],
	"tereyag":["bd7520","f1ac39","ffe55a","fff8b4"],"serbet":["af5e22","dc8a27","ffbd5f","ffe59b"],
	"su":["4989a3","77abbd","a6ced2","ebfbff"],"mor":["4b1633","7b2141","b73556","f79b98"],
	"kopuk":["a1b6bb","d2dcd7","fff9e5","ffffff"]}
const PIECES := {
	"salata":["214018","447220","76a531","b6d64b","e6eb8e"],
	"nane":["153b2b","196044","378552","75ae54","b4e482"],
	"sogan":["723653","af5775","d88da1","fae6d7","fff4dd"],
	"kasar":["b7751c","d18b26","efb63a","ffda67","fff395"],
	"peynir":["ad835d","d0a977","e8cc9b","ffe9bb","fff8e3"],
	"pirinc":["aa7747","bb9359","e1bd84","f6dda7","fff3d2"],
	"biber":["492b17","7c351a","bd3519","ed5624","ffa246"],
	"fistik":["48401c","6b621d","8c9430","b5c455","e0e879"],
	"havuc":["59112d","811839","aa2245","d04159","e86c79"],
	"yufka":["995829","bd7735","e39e4d","f8cf80","fff0ba"],
	"tel":["8d5025","b66c26","d98832","e8af4b","ffdc75"],
	"buz":["47788c","6c95aa","97bace","bfdfe3","f6ffff"],
	"pide":["7d411d","995523","ce8a4b","edb975","ffe1a2"]}

func draw(key:String,x:float,y:float,w:float,h:float,t:float,fx:float=0.0,remaining:float=1.0) -> void:
	var g:Dictionary=game.j_G
	if int(w)==60 and int(h)==32 and key in ["pide","dana","yogurt"]:
		_wide(key,x,y,fx,remaining)
		return
	match key:
		"dana":
			game.ingredient_draw.f_drawMeatTray(x,y,w,h,g.meat,t,fx)
		"tursu":
			game.ingredient_draw.f_drawPickleTray(x,y,w,h,g.stockAnim.pickle,game.session_system.f_stMax(),t,fx)
		"yogurt":
			game.f_drawYogurtTray(x,y,w,h,g.stockAnim.yogurt,game.session_system.f_stMax(),t,fx)
		"patates":
			game.ingredient_draw.f_drawFriesTray(x,y,w,h,g.friesTray,J.method(game.j_TUN,"friesCap",[]),t,fx)
		_:
			game.f_trayBase(x,y,w,h)
			if remaining>0.0:
				if key=="tavuk_et":
					remaining=minf(remaining,float(g.meat)/maxf(1.0,float(game.stations.tun("meatCap"))))
				if remaining<=0:
					game.f_trayInnerShade(x,y,w,h)
					game.f_trayFlash(x,y,w,h,fx)
					return
				var level:=clampi(roundi(remaining*6.0),1,6)
				var tag:=key+str(Vector3i(int(w),int(h),level))
				if not fills.has(tag): fills[tag]=_fill(key,int(w)-6,int(h)-5,level)
				game.j_ctx.drawImage(fills[tag],x+3,y+3-roundf(sin(fx*PI)))
			game.f_trayInnerShade(x,y,w,h)
			game.f_trayFlash(x,y,w,h,fx)

# İskender has three wider wells. The native 44 px steel frame is extended
# only through its flat middle so that the folded edges stay as sharp as before.
func _wide(key:String,x:float,y:float,fx:float,remaining:float) -> void:
	var g:Dictionary=game.j_G
	var ctx:Variant=game.j_ctx
	var bump:=roundf(sin(fx*PI)*2.0)
	# Keep the stock and the flash in sync with the main counter. The two
	# outer slices extend beyond the ends of the centre section by 8px.
	for i in 3:
		var start:=0 if i==0 else (15 if i==1 else 45)
		var origin:=x+8*i
		ctx.save()
		ctx.beginPath()
		ctx.rect(x+start,y-4,30 if i==1 else 15,40)
		ctx.clip()
		if key=="yogurt":
			game.f_drawYogurtTray(origin,y,44,32,g.stockAnim.yogurt,game.session_system.f_stMax(),g.t,fx)
		else:
			game.f_trayBase(origin,y,44,32)
		ctx.restore()
	if key=="yogurt": return
	if key=="dana" and g.meat>0:
		var fill:=clampf(float(g.meat)/maxf(1.0,float(game.stations.tun("meatCap"))),0.0,1.0)
		game.f_drawFill(x,y-bump,60,32,fill,1.3,J.ref(game.f_meatStrip,5))
	elif key=="pide" and remaining>0:
		var level:=clampi(roundi(remaining*6.0),1,6)
		var tag:="pide60_"+str(level)
		if not fills.has(tag): fills[tag]=_fill("pide",54,27,level)
		ctx.drawImage(fills[tag],x+3,y+3-roundf(sin(fx*PI)))
	for i in 2:
		ctx.save()
		ctx.beginPath()
		ctx.rect(x+i*30,y,30,35)
		ctx.clip()
		game.f_trayInnerShade(x+i*16,y,44,32)
		ctx.restore()
	game.f_trayFlash(x,y,60,32,fx)

func _fill(key:String,w:int,h:int,level:int) -> Canvas:
	var buf:=Canvas.new()
	buf.width=w
	buf.height=h
	buf.ensure()
	var im:Image=buf.image
	var rng:=RandomNumberGenerator.new()
	rng.seed=abs(key.hash())
	var top:=int((h-4)*(1-level/6.0))+2
	if key in ["pirinc","pide","biber","tavuk_et","sos","tereyag"]:
		_special(im,key,w,h,top,rng)
		return buf
	if key in GLAZES:
		var colors:Array=GLAZES[key]
		top+=3
		im.fill_rect(Rect2i(0,top,w,h-top), Color(colors[1]))
		im.fill_rect(Rect2i(1,top+1,w-2,maxi(1,h-top-2)),Color(colors[2]))
		for i in 18:
			var a:=rng.randi_range(1,w-5)
			var b:=rng.randi_range(top+1,h-2)
			im.fill_rect(Rect2i(a,b,mini(w-a,rng.randi_range(1,6)),1),Color(colors[3 if i%3==0 else 1]).lerp(Color(colors[2]),0.46))
		im.fill_rect(Rect2i(1,top,w-4,1),Color(colors[3]))
		im.fill_rect(Rect2i(0,top+1,1,h-top-1),Color(colors[0]))
		return buf
	var palette:Array=PIECES.get(key,PIECES.pide)
	var grain:=key in ["pirinc","fistik","tel"]
	var stride:=2 if grain else 4
	im.fill_rect(Rect2i(0,top+1,w,h-top-1),Color(palette[1]))
	for j in range(top,h+2,stride-1):
		for i in range(-2,w+2,stride):
			var xx:=i+rng.randi_range(-2,1)
			var yy:=j+rng.randi_range(-1,1)
			var v:=rng.randi_range(0,99)
			var colors:Array=palette
			if key=="salata":
				if v<22: colors=PIECES.biber
				elif v<36: colors=PIECES.nane
				elif v<42: colors=PIECES.sogan
			var light:=rng.randf_range(.83,1.07)*(0.8 if j<=top else 1.0)
			var p:=[]
			for c in colors:
				var col:=Color(c)
				p.append(Color(col.r*light,col.g*light,col.b*light))
			var tilt:=1 if (v&1)==1 else -1
			if grain or key in ["kasar","peynir","havuc","yufka"]:
				var n:=rng.randi_range(2,4) if grain and key!="tel" else rng.randi_range(5,11)
				for k in n:
					var z:=yy+int(tilt*k*0.52)
					im.fill_rect(Rect2i(xx+k,z+1,1,1 if grain else 3),p[1])
					im.fill_rect(Rect2i(xx+k,z,1,1 if grain else 2),p[4 if k<n-1 else 3])
			elif key=="sogan":
				for k in 11:
					var z:=yy+roundi((k-5)*(k-5)*.13)
					im.fill_rect(Rect2i(xx+k,z,1,4),p[1])
					im.fill_rect(Rect2i(xx+k,z,1,2),p[4])
			elif key in ["buz","pide"]:
				im.fill_rect(Rect2i(xx-1,yy,6,6),p[0])
				im.fill_rect(Rect2i(xx,yy-1,5,6),p[2])
				im.fill_rect(Rect2i(xx,yy-1,4,4),p[3])
				im.fill_rect(Rect2i(xx+1,yy-1,3,1),p[4])
			else:
				# Irregular folded leaves with a lit edge and shaded underside.
				for k in 7:
					var z:=yy+int((k-3)*tilt*0.54)+rng.randi_range(0,1)
					var thick:=5-absi(k-3)
					im.fill_rect(Rect2i(xx+k,z,1,thick+1),p[0])
					im.fill_rect(Rect2i(xx+k,z-1,1,thick),p[1 if k>4 else 2])
					im.fill_rect(Rect2i(xx+k,z-1,1,1),p[4 if k<3 else 3])
					if k in [2,3]: im.fill_rect(Rect2i(xx+k,z,1,1),p[3])
	return buf

# Keep native Game atlas detail and occlusion. Only the prepared variants live
# here. Side-station biber is a roasted green pepper, not red pepper flakes.
var _parts:Dictionary={}
func _part(sheet:String,key:String,w:int,h:int) -> Image:
	var tag:=key+str(w)
	if _parts.has(tag): return _parts[tag]
	var a:Dictionary=game.atlas(sheet)
	if not a.get("parca",{}).has(key): return null
	var im:Image=a.tex.get_image()
	if im==null: return null
	if im.is_compressed(): im.decompress()
	if im.get_format()!=Image.FORMAT_RGBA8: im.convert(Image.FORMAT_RGBA8)
	var p:Array=a.parca[key]
	im=im.get_region(Rect2i(p[0],p[1],p[2],p[3]))
	if sheet=="dolgu180" or (sheet=="tepsi" and key.begins_with("et_")):
		for j in im.get_height():
			for i in im.get_width():
				var c:=im.get_pixel(i,j)
				if c.a>0.9 and c.r>0.25:
					im.set_pixel(i,j,Color(minf(1,c.r*1.05+0.06),minf(1,c.g*1.1+c.r*0.12),minf(1,c.b+c.r*0.20),c.a))
	im.resize(w,h,Image.INTERPOLATE_NEAREST)
	_parts[tag]=im
	return im

func _special(im:Image,key:String,w:int,h:int,top:int,rng:RandomNumberGenerator) -> void:
	top=mini(top+2,h-5)
	var colors:Dictionary={"pirinc":"b8905a","pide":"a04e20","tavuk_et":"883f19","biber":"47541b","tereyag":"d79939","sos":"922518"}
	im.fill_rect(Rect2i(0,top+1,w,h-top-1),Color(colors[key]))
	if key in ["sos","tereyag"]:
		var sauce:=key=="sos"
		var mid:=Color("d33012") if sauce else Color("ffcf43")
		var light:=Color("ff9160") if sauce else Color("fff8b5")
		im.fill_rect(Rect2i(1,top+1,w-2,h-top-2),mid)
		for i in 47:
			var x:=rng.randi_range(2,w-4)
			var y:=rng.randi_range(top+1,h-3)
			var body:=mid.lerp(light,0.28) if i%3 else mid.darkened(0.14)
			im.fill_rect(Rect2i(x,y,rng.randi_range(1,4),1),body)
		im.fill_rect(Rect2i(2,top+1,w-6,1),light)
		for i in 5:
			var u:=rng.randi_range(3,w-7)
			var v:=rng.randi_range(top+2,h-3)
			im.fill_rect(Rect2i(u,v,3,2),mid.darkened(0.10))
			im.fill_rect(Rect2i(u,v-1,2,1),light)
		if not sauce:
			for i in 3:
				var x:=5+i*10
				var y:=top+3+(i*4)%(h-top-3)
				im.fill_rect(Rect2i(x,y,8,5),"#efad30")
				im.fill_rect(Rect2i(x-1,y-1,8,4),"#ffe463")
				im.fill_rect(Rect2i(x-1,y-2,7,2),"#fff7b5")
		return
	if key=="pirinc":
		for j in range(top,h,2):
			for i in range(0,w,3):
				var x:=i+rng.randi_range(-1,1)
				var y:=j+rng.randi_range(0,1)
				var tint:=Color("f7e3b1").lerp(Color("b67724"),rng.randf()*0.33)
				if rng.randi()%15==0: tint=Color("c88133")
				im.fill_rect(Rect2i(x-1,y,4,1),tint.darkened(0.14))
				im.fill_rect(Rect2i(x,y-1,3,1),tint)
				im.fill_rect(Rect2i(x+1,y-rng.randi_range(0,2),2,1),tint.lightened(0.61))
		return
	if key=="biber":
		# Stagger glossy curved peppers in the same orientation as the plate.
		for j in range(top,h,4):
			var pepper:=_part("iskender","isk_bib_1_4_180",rng.randi_range(21,29),7)
			if pepper==null: return
			var x:=rng.randi_range(-3,13)
			for pos in [x-21,x,x+22]:
				var piece:Image=pepper.duplicate()
				if rng.randi()%2==0: piece.flip_x()
				if rng.randi()%2==0: piece.flip_y()
				im.blend_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),Vector2i(pos,j+rng.randi_range(-2,1)))
		return
	if key=="tavuk_et":
		var roast:=_part("dolgu180","d_4_0_0",46,14)
		if roast!=null:
			for j in range(top,h,7):
				var piece:Image=roast.duplicate()
				if rng.randi()%2==0: piece.flip_x()
				im.blend_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),Vector2i(rng.randi_range(-7,0),j-2))
			return
	var step:=Vector2i(10,6) if key=="pide" else Vector2i(9,4)
	for j in range(top,h,step.y):
		for i in range(-3,w,step.x):
			var piece:Image
			match key:
				"pide": piece=_part("pide","pide_kup_%d_180"%rng.randi_range(0,4),12,15)
				_: piece=_part("tepsi",["et_katli_12","et_tiknaz_7","et_kivrik_13"][rng.randi_range(0,2)],13,7)
			if piece==null: continue
			var p:=Vector2i(i+rng.randi_range(-1,2),j+rng.randi_range(-1,1))
			if (rng.randi()%2)==0:
				piece=piece.duplicate()
				piece.flip_x()
			im.blend_rect(piece,Rect2i(Vector2i.ZERO,piece.get_size()),p)

