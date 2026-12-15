# The bread and the combined Blender filling (meat × fries × pickles) are
# already under this pass. Call from f_drawWrapOpen just BEFORE its yogurt.
# The original sauce, yogurt, rolling clip and pop transform stay in charge.
extends "res://scripts/core/game_module.gd"

const SCALES := [180,122,90,100]
var _layers := {}
var _sources := {}

func draw(w: Dictionary, x: float, y: float) -> void:
	var added: Dictionary = w.get("foodLayers",{})
	if added.is_empty(): return
	var chicken := added.has("tavuk_et")
	var salad := added.has("salata")
	var onion := added.has("sogan")
	var cheese := added.has("kasar")
	var pepper := added.has("biber")
	if not (chicken or salad or onion or cheese or pepper): return
	var scale_id := -1
	if game.hd_gpu() and game.hd_olcekli("sargi"):
		scale_id = game._durum_olcek(SCALES)
	if scale_id<0:
		_low_res(added,x,y)
		return
	var meat: int = game._sargi_kademe(w.get("meat",0),game.j_MEAT_NEED)
	var chips: int = game._sargi_kademe(w.get("friesN",0),game.j_FRIES_NEED)
	var pickles: int = game._sargi_kademe(w.get("pickleN",0),game.j_PICKLE_NEED)
	var filling := "d_%d_%d_%d"%[meat,chips,pickles]
	var flags := int(chicken)+2*int(salad)+4*int(onion)+8*int(cheese)+16*int(pepper)
	var key := "%d_%s_%d"%[scale_id,filling,flags]
	if not _layers.has(key):
		_layers[key]=_compose(scale_id,filling,added,meat)
	var tex: Texture2D = _layers[key]
	# Match the exact subpixel alignment of hd_ciz for every board scale.
	# Its anchor is the cropped filling, not the full 48 × 22 work area.
	var anchor := Vector2(-24,-11)
	var atlas: Dictionary = game.atlas("dolgu%d"%scale_id)
	if not atlas.is_empty() and atlas.parca.has(filling):
		var info: Array = atlas.parca[filling]
		var original := Vector2(info[4],info[5])
		var density := scale_id/50.0
		anchor = original - ((original-anchor)*density).round()/density
	game.draw_context.texture_hd(tex,Rect2(Vector2.ZERO,tex.get_size()),x+anchor.x,y+anchor.y)

# Only read back the project's own original atlases once per visited scale.
func _sheet(name_: String) -> Image:
	if _sources.has(name_): return _sources[name_]
	var a: Dictionary = game.atlas(name_)
	if a.is_empty(): return null
	var source: Image = a.tex.get_image()
	if source==null: return null
	if source.is_compressed() and source.decompress()!=OK: return null
	if source.get_format()!=Image.FORMAT_RGBA8: source.convert(Image.FORMAT_RGBA8)
	_sources[name_]=source
	return source

func _piece(name_: String, part: String) -> Image:
	var sheet := _sheet(name_)
	if sheet==null: return null
	var p: Array = game.atlas(name_).parca.get(part,[])
	if p.is_empty(): return null
	return sheet.get_region(Rect2i(p[0],p[1],p[2],p[3]))

func _compose(o: int, filling: String, added: Dictionary, meat: int) -> Texture2D:
	var zoom := float(o)/50.0
	var size := Vector2i(ceili(48*zoom),ceili(22*zoom))
	var canvas := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	var depth := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	var atlas_name := "dolgu%d"%o
	var base := _piece(atlas_name,filling)
	if base!=null:
		var p: Array = game.atlas(atlas_name).parca[filling]
		var offset := Vector2i(roundi((24+p[4])*zoom),roundi((11+p[5])*zoom))
		depth.blit_rect(base,Rect2i(Vector2i.ZERO,base.get_size()),offset)
		if added.has("tavuk_et"):
			# Lighten only opaque roast values. Original highlights, shadow,
			# gherkin edges and fries remain at the exact Blender coordinates.
			for iy in base.get_height():
				for ix in base.get_width():
					var col := base.get_pixel(ix,iy)
					if col.a<0.98 or col.r<0.31 or col.g>=col.r*0.76 or col.g<col.r*0.34: continue
					var dst := offset+Vector2i(ix,iy)
					canvas.set_pixelv(dst,col.lerp(Color("ffcf82"),0.18+0.11*col.r))
	var rise := float(meat)*0.34
	if added.has("salata"):
		# A handful of small shreds split over the near and far sides.
		for i in 20:
			var dx := float((i*11)%31)-15.0
			var back := i%3==0
			var dy := (-4.6-rise if back else 0.45) + sin(i*3.8)*1.15 + absf(dx)*0.052
			var tone := Color("8eb445") if i%2 else Color("688e31")
			_shred(canvas,depth,zoom,Vector2(dx,dy),2.3+0.38*(i%4),sin(i*5.6)*0.55,tone,back)
		var tomato := _piece("tepsi","domates_6")
		if tomato!=null:
			_garnish(canvas,depth,tomato,zoom,Vector2(-9,-3.8-rise),4.8,2.7,true)
			_garnish(canvas,depth,tomato,zoom,Vector2(5,0.9),4.2,2.5,false)
			_garnish(canvas,depth,tomato,zoom,Vector2(13,-2),3.5,2.0,true)
	if added.has("sogan"):
		for i in 6:
			var dx := -13.0+5.0*i
			for j in 6:
				var angle := (0.2+j*0.52)*(1 if i%2 else -1)
				var pos := Vector2(dx+2.6*cos(angle),-1.1-rise+1.1*sin(angle)+sin(float(i)*1.3))
				_shred(canvas,depth,zoom,pos,1.25,-0.3*cos(angle),Color("e1adbd"),false)
	if added.has("kasar"):
		for i in 12:
			var pos := Vector2(-12+2.1*i,-1.6-rise+1.6*sin(i*2.3))
			_shred(canvas,depth,zoom,pos,3.5+float(i%3),sin(i*0.8)*0.65,Color("f1bc4e"),false)
	if added.has("biber"):
		# Use the native roasted pepper, rendered at the matching meat height.
		var grilled := _piece("iskender","isk_bib_1_%d_%d"%[meat,o])
		if grilled!=null:
			_garnish(canvas,depth,grilled,zoom,Vector2(2,-3.3-rise),14.0,3.8,false)
	return ImageTexture.create_from_image(canvas)

func _garnish(canvas: Image, depth: Image, source: Image, zoom: float, pos: Vector2, w: float, h: float, behind: bool) -> void:
	var cut := source.duplicate() as Image
	cut.resize(maxi(2,roundi(w*zoom)),maxi(2,roundi(h*zoom)),Image.INTERPOLATE_NEAREST)
	var top := Vector2i(((Vector2(24,11)+pos-Vector2(w,h)*0.5)*zoom).round())
	if behind:
		for y in cut.get_height():
			for x in cut.get_width():
				if depth.get_pixelv(top+Vector2i(x,y)).a>0.85:
					cut.set_pixel(x,y,Color.TRANSPARENT)
	canvas.blend_rect(cut,Rect2i(Vector2i.ZERO,cut.get_size()),top)

func _shred(canvas: Image, depth: Image, zoom: float, pos: Vector2, length: float, tilt: float, color: Color, back: bool) -> void:
	var width := maxi(2,roundi(length*zoom))
	var height := maxi(1,roundi(zoom*0.64))
	var origin := Vector2i(((Vector2(24,11)+pos)*zoom).round())
	for ix in width:
		var dx := ix-width/2
		var dy := roundi(tilt*dx+0.6*sin(ix*0.7))
		for iy in range(-1,height+1):
			var pixel := origin+Vector2i(dx,dy+iy)
			if back and depth.get_pixelv(pixel).a>0.88: continue
			var tone := color
			if iy<0: tone=color.lightened(0.38)
			elif iy==height or ix==0 or ix==width-1: tone=color.darkened(0.47)
			canvas.set_pixelv(pixel,tone)

func _low_res(added: Dictionary,x: float,y: float) -> void:
	# CPU renderer uses the native game pixel primitives at logical scale.
	if added.has("salata"):
		for i in 13:
			var px := x-14+i*2.25
			var py := y+sin(i*2.4)*1.5
			game.f_fr(px,py,3,1,"#456726")
			game.f_fr(px,py-1,2,1,"#a5c14c")
		for dx in [-9,7]: game.f_ell(x+dx,y-2,2,1,"#cf472b")
	if added.has("sogan") or added.has("kasar"):
		for i in 8:
			game.f_fr(x-12+i*3,y-3+sin(i*2),3,1,"#f1bc4e" if added.has("kasar") else "#e6c0cf")
	if added.has("biber"):
		game.f_ell(x+2,y-4,7,1,"#466325")
		game.f_hl(x,y-5,5,"#b1c253")
