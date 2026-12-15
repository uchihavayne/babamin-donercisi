# Original storefront drawn on the same 480 × 270 grid as the playable scenes.
# Only the moving parts are drawn per frame. Use the chef rig and spit shader
# from the shop, and leave the open waterfront available to the menu controls.
extends "res://scripts/core/game_module.gd"

const TITLE = {
	"tr": preload("res://assets/remake/logo/on_tr.png"),
	"en": preload("res://assets/remake/logo/on_en.png"),
	"de": preload("res://assets/remake/logo/on_de.png"),
	"fr": preload("res://assets/remake/logo/on_fr.png"),
	"es": preload("res://assets/remake/logo/on_es.png"),
	"pt": preload("res://assets/remake/logo/on_pt.png")}
var back: ImageTexture
var front: ImageTexture
var img: Image
var rng := RandomNumberGenerator.new()
const DARK := "21172a"
const WALL := "824342"
const TRIM := "db8850"
const CREAM := "ffe3a1"
const WOOD := "512d35"

func r(x:int,y:int,w:int,h:int,c:String) -> void:
	var area := Rect2i(x,y,w,h).intersection(Rect2i(0,0,238,270))
	if area.has_area(): img.fill_rect(area,Color(c))

func frame(x:int,y:int,w:int,h:int,c:String,edge:String=DARK) -> void:
	r(x,y,w,h,edge)
	r(x+1,y+1,w-2,h-2,c)

func steps(x:int,y:int,w:int,h:int,c:String) -> void:
	r(x+2,y,w-4,h,c)
	r(x,y+2,w,h-4,c)
	r(x+1,y+1,w-2,h-2,c)

func window(x:int) -> void:
	frame(x-4,-4,40,38,"522e33")
	frame(x-2,-4,36,36,"8e4f39")
	frame(x,0,32,30,"f29c54")
	for off in [1,17]:
		r(x+off,0,14,13,"d97543")
		r(x+off,16,14,12,"ffcc75")
		r(x+off,18,14,10,"ffdc8d")
		r(x+off+4,0,1,26,"ffe2a3")
		r(x+off+3,0,1,26,"ffe2a3")
	r(x+15,0,2,29,WOOD)
	r(x,12,32,2,WOOD)
	r(x,25,32,2,"b25f40")
	for i in 6:
		r(x+i+1,0,1,22-i*2,"ffebb3")
		r(x+30-i,0,1,22-i*2,"ffebb3")
	frame(x-5,28,42,4,TRIM)
	frame(x+4,24,24,6,"994234")
	for i in 12:
		var p:=x+4+i*2
		var y:=rng.randi_range(18,22)
		r(p,y,2,25-y,"256757")
		r(p-1,y,3,2,"5e9143")
		if i%3==0: r(p,y-2,2,2,"cd4146")

func lamp(x:int) -> void:
	r(x-1,94,2,14,DARK)
	steps(x-7,105,15,9,DARK)
	r(x-6,109,13,3,"975139")
	steps(x-4,112,9,7,"e87534")
	r(x-3,112,7,6,"ffba4a")
	r(x-2,112,5,5,"ffed9d")
	r(x-8,111,17,1,TRIM)

func bake() -> void:
	rng.seed=841
	img=Image.create(238,270,false,Image.FORMAT_RGBA8)
	# Narrow timber building, three upstairs lights and a hanging cloth flag.
	r(0,0,226,245,DARK)
	r(0,0,221,230,"5e3939")
	for i in 6:
		r(0,i*6,220,5,"774542")
		r(0,i*6,220,1,"955345")
	for x in [6,65,149,211]: frame(x,0,7,38,"51323a")
	for x in [21,80,165]: window(x)
	for x in [81,97]:
		r(x,0,14,12,"423150")
		r(x,14,14,6,"694760")
		r(x+5,0,1,12,"644660")
		r(x+2,16,2,1,"d69554")
	frame(126,-2,18,30,"b42438")
	for y in 11:
		var n:=roundi(sqrt(maxf(0,25.0-(y-5)*(y-5))))
		var m:=roundi(sqrt(maxf(0,18.0-(y-5)*(y-5))))
		r(134-n,y+6,2*n,1,"ffe5c6")
		r(136-m,y+6,2*m,1,"b42438")
	r(139,10,1,3,CREAM)
	r(138,11,3,1,CREAM)
	frame(0,32,230,6,"935643")
	frame(223,0,8,37,"5e343a")
	r(225,0,2,36,"895144")
	r(0,246,12,4,"302940")
	r(0,33,228,1,TRIM)
	# Dark fascia leaves the hand-lettered sign to the selected language.
	frame(1,38,223,42,"522e33")
	for i in 10: r(2+i*22,39,2,41,"693532")
	for x in [8,204]:
		frame(x,41,13,32,"2d5155")
		for y in [43,55,67]:
			r(x+5,y,3,5,"d1924f")
			r(x+4,y+1,5,3,"ffcc74")
	# Tiled kitchen.
	r(6,96,210,120,"532032")
	for i in 10:
		for j in 20:
			r(9+j*10,104+i*10,9,9,["8b4840","945042","81423d"][rng.randi_range(0,2)])
			r(9+j*10,104+i*10,9,1,"ac6045")
	r(10,105,205,9,"361c2d")
	for x in [2,209]:
		frame(x,86,15,144,"743b30")
		r(x+2,86,2,141,"ba663b")
		r(x+8,86,3,141,"4c2d31")
	for y in [134,155]:
		frame(78,y,86,5,"ad5c37")
		r(79,y,84,1,"e79a57")
		for i in 8:
			var x:=81+i*10
			var h:=rng.randi_range(9,14)
			frame(x,y-h,8,h,["e6a54a","ae452e","687341","d87530"][i%4])
			r(x+1,y-h,6,2,"ffd482")
			r(x+2,y-h+3,1,4,CREAM)
			r(x+1,y-6,6,3,"ffd592")
	# Stainless heater, rails and collector.
	frame(20,106,55,88,"775052")
	r(23,110,46,80,"42272e")
	frame(58,112,16,73,"513435")
	for i in 6:
		steps(60,115+i*11,11,9,"e05b23")
		r(61,117+i*11,9,5,"ff9d30")
		for j in 3: r(62+3*j,118+i*11,1,3,"ffe185")
	r(42,102,3,87,"e4cc97")
	r(43,102,1,87,"fff3c6")
	frame(22,184,55,7,"868486")
	r(24,185,51,1,"f3cf9e")
	# Glass drinks cooler with a milk-white enamel top.
	frame(166,116,41,77,"4a3944")
	frame(168,118,37,74,"f0c492")
	frame(170,128,33,61,"345060")
	r(170,119,33,7,"b73d32")
	for i in 3:
		var y:=146+i*18
		r(171,y,31,2,"c7c5a4")
		for j in 4:
			var x:=173+j*7
			r(x+1,y-13,3,13,"f5d98a")
			r(x,y-10,5,10,["bc442c","743039","ebb650","faf1b8"][j])
			r(x,y-8,5,3,"fff0c7")
			r(x+1,y-13,3,2,"954038")
	r(171,129,1,58,"9ec4bc")
	for x in [83,152]: lamp(x)
	# Canvas awning, stepped scallops.
	frame(0,78,229,6,TRIM)
	for i in 16:
		var x:=i*14
		var red:=i%2==0
		var tone: String="bd3437" if red else "f6d39a"
		r(x,81,14,17,tone)
		r(x,82,14,2,"e15b42" if red else "ffe1a7")
		r(x,93,14,2,"8d2635" if red else "cd986a")
		steps(x,94,14,11,DARK)
		steps(x,94,14,9,"a42d32" if red else "d7a677")
		r(x+1,95,12,3,tone)
		r(x+2,101,10,1,"de5f3b" if red else "f6c88d")
	# Projecting navy trim and hanging lamp on the street side.
	r(225,86,3,161,DARK)
	r(222,47,13,3,DARK)
	r(232,48,2,9,DARK)
	steps(228,55,10,19,DARK)
	r(230,57,6,14,"e39642")
	r(231,59,4,10,"ffea99")
	r(230,62,6,1,"a75f37")
	back=ImageTexture.create_from_image(img)
	img=Image.create(238,270,false,Image.FORMAT_RGBA8)
	# Service sill and repeating tulip tiles.
	frame(0,186,226,61,"194850")
	for i in 14:
		var x:=5+i*15
		for j in 2:
			var y:=197+j*18
			frame(x,y,15,18,"1e6b68","18454a")
			r(x+7,y+7,1,8,"ffd285")
			r(x+4,y+4,7,3,"ffcf74")
			r(x+5,y+6,5,3,"ebb451")
			r(x+5,y+3,1,3,"ffce71")
			r(x+9,y+3,1,3,"ffce71")
			r(x+6,y+5,3,2,"cf5635")
			for h in 3:
				r(x+3+h,y+10+h,2,2,"79ac74")
				r(x+10-h,y+10+h,2,2,"79ac74")
	frame(0,186,228,11,"914933")
	r(0,187,227,2,"ffba68")
	r(0,191,227,3,"5c3030")
	frame(0,233,226,13,"703036")
	r(1,235,224,2,"b66139")
	r(0,242,227,4,DARK)
	# Onions, salad, peppers, pickles.
	for i in 4:
		var x:=75+i*23
		frame(x,176,23,11,"a87953")
		frame(x+1,177,21,7,"563638")
		r(x+1,184,21,2,"dbb489")
		for k in 26:
			var col: String = [["fff6c3","c28670"],["8ab351","578342"],["ec5236","b23130"],["aab34c","6c8326"]][i][k%2]
			r(x+rng.randi_range(2,18),rng.randi_range(175,181),3,2,col)
	# The local grocer's wooden tomato box, with parsley.
	for i in 3:
		frame(6,208+i*15,40,16,"874737")
		r(8,209+i*15,36,2,"c27140")
		r(11,214+i*15,30,2,"422330")
		r(10,218+i*15,32,2,"ae6034")
	for i in 16:
		var x:=rng.randi_range(7,38)
		var y:=rng.randi_range(198,204)
		steps(x,y,7,7,"9a2b34")
		steps(x,y,6,5,"da3e2e")
		r(x+1,y+1,2,1,"ffb551")
		r(x+2,y-1,3,2,"538741")
	# Street stool with tea glass on a saucer.
	for x in [117,192]:
		r(x,245,32,3,"2c1e32")
		frame(x+6,224,5,21,WOOD)
		frame(x+21,224,5,21,WOOD)
		frame(x+3,222,25,8,"9e4930")
		frame(x,219,32,6,"c2703d")
		r(x+1,220,30,1,"f5af5c")
	var tx:=208
	r(tx-7,218,14,2,"d9bc97")
	r(tx-5,219,10,1,"81635e")
	r(tx-3,209,6,9,"e19760")
	r(tx-4,208,8,2,CREAM)
	steps(tx-4,212,8,6,"f4cf95")
	r(tx-2,211,4,5,"9e3030")
	r(tx-3,214,6,3,"ad4229")
	r(tx-3,213,1,3,"fff4c4")
	front=ImageTexture.create_from_image(img)
	img=null

func draw(t:float) -> void:
	if back==null: bake()
	var c: Variant=game.draw_context
	c.save()
	c.globalAlpha=1.0
	c.texture_hd_rect(back,Rect2(0,0,238,270),0,0,238,270)
	var logo: Texture2D=TITLE.get(game.j_LANG,TITLE.en)
	c.texture_hd_rect(logo,Rect2(Vector2.ZERO,logo.get_size()),23,39,180,37)
	c.save()
	c.clip_rect=Rect2i(0,97,220,92)
	game.father_art.working(game,Rect2(60,99,105,82),t)
	game.f_sisHD({"rot":t*0.69,"roast":0.92,"mass":1.0,"cutDepth":0},43,110,70)
	game.f_hdLavas(157,157,42,42,"")
	c.restore()
	c.texture_hd_rect(front,Rect2(0,0,238,270),0,0,238,270)
	if int(game.get_meta("gold_detail",2))>0:
		# A pair of gulls above the Bosphorus. They pass behind the building.
		for i in 2:
			var gx := floorf(510.0-fposmod(t*7.5+i*17,382.0))
			var gy := floorf(47.0+sin(t*0.7+i)*4.0+i*10)
			if gx<244.0 or gx>486.0: continue
			var wing := roundf(sin(t*4.3+i))
			for side in [-1,1]:
				game.f_fr(gx+side,gy,2,1,"#ffc99d")
				game.f_fr(gx+side*3,gy+wing,2,1,"#ce9eaf")
				game.f_fr(gx+side*5,gy+wing*2,2,1,"#ce9eaf")
		for j in 3:
			var age := fposmod(t*0.55+j*0.3333,1.0)
			c.globalAlpha=sin(age*PI)*0.54
			for i in 4:
				var px:=roundf(207+3*sin(t*2.2+j+age*4+i*0.6))
				game.f_fr(px,roundf(206-age*14-i),1.0,1.0,"#ffeacf")
		for j in 7:
			c.globalAlpha=0.23+0.32*sin(t*3.6+j*0.3)
			game.f_fr(62,117+j*11,7,2,"#ffcf58")
	c.restore()

