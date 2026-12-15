# Hand-drawn sprite layers. Source paths are in GoldFinal/Sanat/baba.gd.
extends RefCounted
const Canvas=preload("res://scripts/pixel_canvas.gd")
const SHIRT=preload("res://assets/gold/baba/gomlek.png")
const TOWEL=preload("res://assets/gold/baba/havlu.png")
const FACE=preload("res://assets/gold/baba/yuz.png")
const SMILE=preload("res://assets/gold/baba/bakis.png")
const PORTRAIT_FACE=preload("res://assets/gold/baba/portre.png")
const SPIT=preload("res://assets/gold/baba/ocak.png")
const HANDS=preload("res://assets/gold/baba/ikram.png")
const WORK=preload("res://assets/gold/baba/tezgah.png")
const LOOK_DOWN=preload("res://assets/gold/baba/egik.png")
const KITCHEN=preload("res://assets/gold/baba/mutfak.png")
const KEY_GRIP=preload("res://assets/gold/baba/anahtar.png")
const LEFT_HAND=preload("res://assets/gold/baba/sol.png")
const RIGHT_HAND=preload("res://assets/gold/baba/sag.png")
const WHOLE=Rect2(0,0,210,164)
const PORTRAIT=Rect2(61,0,126,121)
var _cpu:Dictionary={}

func layer(game:Node,tex:Texture2D,r:Rect2,src:Rect2=WHOLE)->void:
	var c:Variant=game.j_ctx
	if c.has_method("texture_hd_rect"):
		c.texture_hd_rect(tex,src,r.position.x,r.position.y,r.size.x,r.size.y)
	else:
		if not _cpu.has(tex):
			var sheet:=Canvas.new()
			sheet.width=tex.get_width()
			sheet.height=tex.get_height()
			sheet.image=tex.get_image()
			_cpu[tex]=sheet
		c.drawImage(_cpu[tex],src.position.x,src.position.y,src.size.x,src.size.y,r.position.x,r.position.y,r.size.x,r.size.y)

func pose(game:Node,r:Rect2,t:float,opening:=false)->void:
	var scale_:Vector2=r.size/WHOLE.size
	var offer:=smoothstep(0.68,2.15,t) if opening else 1.0
	var blink:=fposmod(t+1.2,4.65)<0.135 or (opening and t>0.84 and t<0.99)
	var nod:=sin(PI*offer)*2.0+0.65*sin(t*1.8)
	var lift:=Vector2(7.0,7.0)*(1.0-offer)+Vector2(0,0.55*sin(t*1.7))
	layer(game,SHIRT,r)
	layer(game,TOWEL,r)
	var head:=Rect2(r.position+(Vector2(-0.5*nod,nod)*scale_).round(),r.size)
	layer(game,SMILE if blink else (PORTRAIT_FACE if opening and t<1.14 else FACE),head)
	# Hands and filling stay in one rigid group during the offering.
	layer(game,HANDS,Rect2(r.position+(lift*scale_).round(),r.size))

func portrait(game:Node,r:Rect2)->void:
	var x:=r.position.x
	var y:=r.position.y
	var w:=r.size.x
	var h:=r.size.y
	game.f_fr(x,y,w,h,"#285254")
	if w>60:
		for row in range(0,6):
			var yy:=y+row*15
			game.f_hl(x,yy,w,"#41686a")
			for col in range(0,5): game.f_vl(x+col*21,yy,15,"#1b4248")
		game.f_fr(x,y+3,w,6,"#713e30")
		game.f_hl(x,y+3,w,"#c77443")
		game.f_fr(x,y+71,w,6,"#422932")
		game.f_hl(x,y+71,w,"#eb9b57")
		game.f_fr(x+2,y+59,10,12,"#a9482a")
		game.f_fr(x+3,y+56,8,4,"#f4ca74")
		game.f_fr(x+4,y+61,2,6,"#df7640")
		game.f_fr(x+83,y+55,12,16,"#1a3838")
		game.f_fr(x+86,y+47,5,12,"#1a3838")
		game.f_fr(x+86,y+46,6,4,"#e6ad5e")
		game.f_fr(x+85,y+58,8,9,"#f6d69d")
		game.f_fr(x+87,y+61,4,3,"#c15533")
	for tex in [SHIRT,TOWEL,PORTRAIT_FACE]:
		layer(game,tex,r,PORTRAIT)

func album(host:Control,r:Rect2,wide:bool,smiling:bool)->void:
	var box:=Rect2(173,69,50,39) if wide else Rect2(128,-4,200,156)
	var k:=r.size/Vector2(400,150)
	var dest:=Rect2(r.position+box.position*k,box.size*k)
	var src:=WHOLE
	if not wide:
		host.draw_texture_rect_region(SPIT,Rect2(r.position+Vector2(32,48)*k,Vector2(64,86)*k),Rect2(0,0,64,86))
		dest.position.y=r.position.y
		dest.size.y=r.size.y
		src=Rect2(0,4,210,158)
	for tex in ([SHIRT,TOWEL,LOOK_DOWN,WORK] if wide else [SHIRT,TOWEL,SMILE if smiling else FACE,HANDS]):
		host.draw_texture_rect_region(tex,dest,src)


# Keep both elbows behind the counter. Head and hands have independent timing.
func working(game:Node,r:Rect2,t:float)->void:
	var bob:=roundf((0.8*sin(t*1.6)+0.5)*r.size.y/82.0)
	var blink:=fposmod(t+0.6,4.9)<0.13
	layer(game,SHIRT,r)
	layer(game,TOWEL,r)
	layer(game,SMILE if blink else LOOK_DOWN,Rect2(r.position+Vector2(0,bob),r.size))
	layer(game,WORK,r)

# The sleeve crop always ends at the film gate, even during the lift.
func key(game:Node,t:float)->void:
	var dy:=roundf(26.0*(1.0-smoothstep(0.0,0.92,t))+1.35*sin(t*1.9))
	var dx:=roundf(12.0*(1.0-smoothstep(0.0,0.92,t))+sin(t*1.35))
	var r:=Rect2(277+dx,105+dy,117.6,91.84)
	var visible:=194.0-r.position.y
	layer(game,KEY_GRIP,Rect2(r.position,Vector2(r.size.x,visible)),Rect2(0,0,210,visible/0.56))
	var glint:=roundf(3.0*maxf(0.0,1.0-absf(t-1.20)*4.0))
	if glint>0:
		var g:=r.position+Vector2(33,32)
		game.f_fr(g.x-glint,g.y,glint*2+1,1,"#fff6ce")
		game.f_fr(g.x,g.y-glint,1,glint*2+1,"#fff6ce")

func debt(game:Node,t:float)->void:
	var sw:=roundf(sin(t*1.2))
	var paid:=bool(game.j_PRO.get("epi",false))
	var color:="#23634e" if paid else "#a42e27"
	var paper:="#fff2d3"
	# The thumbs sit outside the amount box. Sway the entire grip as one piece.
	game.f_fr(153+sw,73,180,91,"#221610")
	game.f_fr(150+sw,69,180,91,"#a78663")
	game.f_fr(151+sw,70,178,89,"#d9c4a1")
	game.f_fr(151+sw,70,177,87,paper)
	game.f_fr(151+sw,70,177,1,"#fffbe7")
	game.f_fr(159+sw,75,102,1,"#a28d6d")
	game.f_fr(159+sw,97,102,1,"#a28d6d")
	var lines:Array=game.proKurumSatirlari()
	for i in lines.size():
		game.text_draw.f_txt(lines[i],210+sw,(83 if lines.size()==1 else 78+i*10),"#443732",{"align":"c","maxw":102})
	for i in 3:
		var w:int=[90,98,69][i]
		game.f_fr(159+sw,103+i*5,w,1,"#b8a484")
	game.f_fr(266+sw,76,1,39,"#dfcba8")
	game.f_fr(168+sw,120,144,33,"#a48b6a")
	game.f_fr(169+sw,121,142,31,"#fff9e8")
	game.text_draw.f_txt("KALAN BORÇ" if paid else "TOPLAM BORÇ",240+sw,124,"#70402e",{"align":"c","maxw":139})
	game.text_draw.f_txt("$0" if paid else "$5.000.000",240+sw,135,color,{"align":"c","sc":2.0})
	var ink:=smoothstep(2.0,2.31,float(game.j_PRO.t))
	if ink>0.0:
		var x:=295+sw
		var y:=95-roundf(5.0*(1.0-ink))
		var ctx:Variant=game.j_ctx
		var opacity:float=ctx.globalAlpha
		ctx.globalAlpha=opacity*ink
		for rad in [20,19,15]:
			game.f_ring(x,y,rad,color)
		# Reserve a separate light strip so that the seal never crosses the type.
		ctx.globalAlpha=opacity
		game.f_fr(x-27,y-6,55,13,paper)
		ctx.globalAlpha=opacity*ink
		game.f_fr(x-27,y-6,55,1,color)
		game.f_fr(x-27,y+6,55,1,color)
		game.text_draw.f_txt("ÖDENDİ" if paid else "ÖDENMEDİ",x,y-3,color,{"align":"c","maxw":54})
		ctx.globalAlpha=opacity
	layer(game,LEFT_HAND,Rect2(108+sw,114,60,80),Rect2(0,0,120,160))
	layer(game,RIGHT_HAND,Rect2(312+sw,114,60,80),Rect2(0,0,120,160))

