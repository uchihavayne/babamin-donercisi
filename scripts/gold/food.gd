# The four permanent trays have the same contents for every recipe.
# Special orders can add ingredients from the drawers below the board.
extends "res://scripts/core/game_module.gd"

const BINS := ["meat","pickle","yogurt","friesT"]
const STOCK_BINS := {"dana":"meat","tavuk_et":"meat","tursu":"pickle","yogurt":"yogurt","patates":"friesT"}
const WRAPS := ["et","hatay","kasarli"]
const LANG := ["tr","en","de","fr","es","pt"]
# First day, price, four physical bins. Each ingredient can be added independently.
const DISHES := {
	"salgam":[2,15,["buz","mor","havuc","aci"]],
	"et":[3,27,["dana","sogan","salata","biber"]],
	"tombik":[4,26,["dana","tursu","salata","sogan"]],
	"ayran":[5,16,["yogurt","su","nane","kopuk"]],
	"hatay":[6,31,["tavuk_et","tursu","sos","patates"]],
	"pilav":[8,32,["pirinc","tavuk_et","biber","tereyag"]],
	"iskender":[1,34,["pide","dana","yogurt","sos"]],
	"kasarli":[10,32,["dana","kasar","salata","biber"]],
	"kunefe":[12,23,["tel","peynir","serbet","fistik"]],
	"baklava":[15,25,["yufka","fistik","tereyag","serbet"]]
}
const WORDS := {
	"pide":"Pide|Pita|Pita|Pide|Pita|Pita",
	"iskender":"İskender|İskender|İskender|İskender|İskender|İskender",
	"wrap":"Dürüm|Wrap|Dürüm|Durum|Durum|Durum",
	"et":"Et döner|Beef döner|Rind|Bœuf|Ternera|Carne",
	"tombik":"Tombik|Pita döner|Pita|Pita|Pita|Pita",
	"ayran":"Ayran|Mint ayran|Minzayran|Ayran|Ayran|Ayran",
	"hatay":"Hatay|Hatay|Hatay|Hatay|Hatay|Hatay",
	"pilav":"Pilav üstü|Rice döner|Reisdöner|Riz döner|Con arroz|Com arroz",
	"kasarli":"Kaşarlı|Cheese|Käse|Fromage|Con queso|Com queijo",
	"tavuk_et":"Tavuk|Chicken|Huhn|Poulet|Pollo|Frango",
	"dana":"Dana|Beef|Rind|Bœuf|Carne|Carne",
	"salata":"Salata|Salad|Salat|Salade|Salada|Salada",
	"sogan":"Soğan|Onion|Zwiebel|Oignon|Cebolla|Cebola",
	"tursu":"Turşu|Pickle|Gurke|Pickle|Pepino|Picles",
	"yogurt":"Yoğurt|Yogurt|Joghurt|Yaourt|Yogur|Iogurte",
	"patates":"Patates|Fries|Pommes|Frites|Papas|Batata",
	"kasar":"Kaşar|Cheese|Käse|Fromage|Queso|Queijo",
	"pirinc":"Pilav|Rice|Reis|Riz|Arroz|Arroz",
	"biber":"Biber|Pepper|Paprika|Piment|Chile|Pimenta",
	"buz":"Buz|Ice|Eis|Glace|Hielo|Gelo",
	"mor":"Şalgam","salgam":"Şalgam","baklava":"Baklava","kunefe":"Künefe",
	"tel":"Kadayıf|Kataifi|Kadayıf|Kadaïf|Kataifi|Kataifi",
	"peynir":"Peynir|Curd|Käse|Fromage|Queso|Queijo",
	"fistik":"Fıstık|Nuts|Nüsse|Noix|Nueces|Nozes",
	"yufka":"Yufka|Filo|Filo|Filo|Filo|Filo",
	"su":"Su|Water|Wasser|Eau|Agua|Água",
	"nane":"Nane|Mint|Minze|Menthe|Menta|Hortelã",
	"kopuk":"Köpük|Foam|Schaum|Mousse|Espuma|Espuma",
	"aci":"Acı|Spice|Scharf|Épices|Picante|Picante",
	"havuc":"Havuç|Carrot|Karotte|Carotte|Raíz|Cenoura",
	"serbet":"Şerbet|Syrup|Sirup|Sirop|Jarabe|Calda",
	"tereyag":"Tereyağı|Butter|Butter|Beurre|Manteca|Manteiga",
	"sos":"Acı sos|Sauce|Soße|Sauce|Salsa|Molho",
	"bread":"Lavaş|Bread|Brot|Pain|Pan|Pão",
	"open":"Lavaş al|Take bread|Brot nehmen|Prends du pain|Toma pan|Pega no pão",
	"add":"Ekle|Add|Dazu|Ajoute|Añade|Junta",
	"roll":"Sar|Roll|Rollen|Roule|Enrolla|Enrola",
	"grill":"Izgara|Grill|Grill|Gril|Asar|Grelha",
	"paper":"Kâğıtla|Paper|Papier|Papier|Papel|Papel",
	"sheet_drag":"Kâğıdı sürükle|Drag the paper|Papier ziehen|Glisse le papier|Arrastra el papel|Arraste o papel",
	"sheet_hold":"Basılı tut|Hold|Halten|Maintiens|Mantén pulsado|Segure",
	"take":"Al|Take|Nimm|Prends|Toma|Pega",
	"pick":"Siparişe dokun|Tap the order|Bestellung wählen|Touche la commande|Toca el pedido|Toca no pedido",
	"stock":"Depodan doldur|Refill from stock|Vorrat auffüllen|Remplis le bac|Rellena la bandeja|Reabastece",
	"cut":"Önce dönerden kes|Slice meat first|Fleisch schneiden|Coupe la viande|Corta la carne|Corta a carne",
	"fries":"Önce patates kızart|Fry potatoes first|Erst frittieren|Prépare des frites|Fríe las patatas|Frita batatas",
	"free":"Tahtada yer aç|Clear a board|Brett freimachen|Libère une planche|Libera una tabla|Liberta uma tábua",
	"wrong":"Diğer siparişi seç|Choose the other order|Andere Bestellung wählen|Choisis une autre commande|Elige otro pedido|Escolhe outro pedido"
}
var pans: Variant
var toppings: Variant
var art := preload("res://scripts/gold/food_art.gd").new()

func word(key: String) -> String:
	var value: String = WORDS.get(key,key)
	var i := LANG.find(str(game.j_LANG))
	return value.get_slice("|",i if i>=0 else 1) if "|" in value else value

func dish(item: Variant) -> String:
	if not item is Dictionary: return ""
	var id := str(item.get("goldDish",""))
	return id if id in DISHES else ""

func is_dish(item: Variant) -> bool:
	return dish(item)!=""

func request(c: Dictionary) -> String:
	var items: Array = c.get("items",[])
	return dish(items[0]) if items.size()==1 else ""

func item(id: String) -> Dictionary:
	return {"kind":"food_"+id,"goldDish":id}

func make_order(items: Array) -> Array:
	if not game.gold.active or not game.gold.run.is_empty() or game.gold.in_city(): return items
	var g: Dictionary = game.j_G
	if g.scene!="play" or g.tut < game.j_TUT.size() or items.is_empty() or items[0].has("tarif"): return items
	if int(g.day)<=1 or g.up.is_empty(): return items
	# Keep original combos, exclusions and sauces. Never replace a second item.
	if items.size()!=1 or items[0].kind!="wrap" or items[0].has("sauce") or items[0].has("yok"): return items
	if game.kitchen.shift.rng.randf()>=0.25: return items
	for customer in g.customers:
		if customer.state in ["walkin","wait"] and request(customer)!="": return items
	var day := mini(int(g.day),3) if game.gold.demo else int(g.day)
	var available := []
	for id in DISHES:
		if id in ["iskender","pilav","ayran"]: continue
		if id=="salgam" and not g.up.get("drink",0): continue
		if id in ["baklava","kunefe"] and not g.up.get("sweet",0): continue
		if day>=DISHES[id][0]: available.append(id)
	if available.is_empty(): return items
	return [item(available[game.kitchen.shift.rng.randi_range(0,available.size()-1)])]

func price(it: Dictionary, g: Variant) -> float:
	var state: Dictionary = g if g is Dictionary else game.j_G
	var value: float = DISHES[dish(it)][1]
	if it.get("grilled",false): value += float(game.j_PRICE.grillBonus)
	return floorf(value*float(J.method(game.j_TUN,"priceMul",[state]))+0.5)

func record(it: Dictionary) -> void:
	var stats: Dictionary = game.j_G.stats
	if not stats.get("goldFood") is Dictionary: stats.goldFood = {}
	var book: Dictionary = stats.goldFood
	if not book.get("served") is Dictionary: book.served = {}
	var id := dish(it)
	book.served[id] = int(J.n(book.served.get(id,0))) + 1
	book.count = int(J.n(book.get("count",0))) + 1
	var stat: Dictionary = game.j_G.stat
	var key := "wraps"
	match id:
		"ayran", "salgam": key = "drinks"
		"kunefe", "baklava": key = "sweets"
		"iskender": key = "isk"
		"pilav": key = "pilav"
	stat[key] = float(stat.get(key,0)) + 1.0

func plate_count(stat: Dictionary) -> int:
	return int(stat.get("isk", 0)) + int(stat.get("pilav", 0))

func main_count(stat: Dictionary) -> int:
	return int(stat.get("wraps", 0)) + int(stat.get("boxes", 0)) + plate_count(stat)

func _say(key: String) -> void:
	game.session_system.f_say(word(key))

func _sound(key: String) -> void:
	J.method(game.j_SFX,key,[])

func active() -> Dictionary:
	var c: Dictionary = game.chosen_order
	if c.is_empty() or not c.has("foodBoard") or not game.order_system.order_live(c) or request(c)=="": return {}
	if c.done[0] or game.j_G.hand!=null or game.j_G.drag!=null: return {}
	var slot := int(c.foodBoard)
	if slot<0 or slot>=game.j_G.boards.size(): return {}
	var w: Variant = game.j_G.boards[slot]
	if w!=null and dish(w)!=request(c): return {}
	if w==null and request(c) in WRAPS:
		for grill_slot in game.j_G.grill.slots:
			if dish(grill_slot.w)==request(c): return {}
	return c

func _customer_for_board(index: int) -> Dictionary:
	var id := dish(game.j_G.boards[index])
	if id!="":
		for guest in game.j_G.customers:
			if guest.state=="wait" and request(guest)==id and not guest.done[0]: return guest
	return {}

# If the customer leaves, keep the real meat, pickles and fries on the bread.
# The player can still finish that wrap for an ordinary order.
func reconcile() -> void:
	var g: Dictionary = game.j_G
	for i in g.boards.size():
		var w: Variant = g.boards[i]
		if not is_dish(w): continue
		var guest := _customer_for_board(i)
		if guest.is_empty():
			w.erase("goldDish")
			w.erase("foodLayers")
		elif is_same(game.chosen_order,guest):
			guest.foodBoard=i
	for slot in g.grill.slots:
		_clear_missing(slot.w)
	_clear_missing(g.hand)

func _clear_missing(w: Variant) -> void:
	if not is_dish(w) or w.kind!="wrap": return
	for guest in game.j_G.customers:
		if guest.state=="wait" and request(guest)==dish(w) and not guest.done[0]: return
	w.erase("goldDish")
	w.erase("foodLayers")

func _select(c: Dictionary) -> void:
	if request(c) in ["iskender","pilav"]:
		if not c.is_empty() and c.has("slot"): game.kitchen.choose_ticket(int(c.slot))
		return
	var id := request(c)
	if id=="" or game.j_G.hand!=null or game.j_G.drag!=null: return
	if is_same(active(),c):
		game.chosen_order = {}
		_sound("uiBack")
		return
	var board: int = game.wrap_system.f_emptyBoard()
	for i in game.j_G.boards.size():
		var w: Variant = game.j_G.boards[i]
		if dish(w)==id:
			board=i
			break
		if board<0 and not is_dish(w) and id in WRAPS and w is Dictionary and w.kind=="wrap" and w.state=="open" and not game.recipe_system.f_wrapAny(w):
			board=i
			_mark(w,id)
	if board<0:
		_say("free")
		return
	game.chosen_order = c
	game.j_G.act = board
	c.foodBoard = board
	if not c.get("foodLayers") is Dictionary: c.foodLayers={}
	_sound("pick")
	game.j_G.hintT=0.0

func _mark(w: Dictionary,id: String) -> void:
	for key in ["_order_recipe","_order_owner","_order_index","_order_mark"]: w.erase(key)
	w.goldDish = id
	w.foodLayers = {}

func _need(key: String) -> int:
	return 4 if key in ["tavuk_et","dana","tursu","yogurt","patates"] else 1

func _layers(c: Dictionary) -> Dictionary:
	var w: Variant = game.j_G.boards[c.foodBoard]
	return w.get("foodLayers",{}) if w!=null else c.foodLayers

func complete(id: String, added: Dictionary) -> bool:
	for key in DISHES[id][2]:
		if int(added.get(key,0)) < _need(key): return false
	return true

func _action(c: Dictionary) -> String:
	var id := request(c)
	var w: Variant = game.j_G.boards[c.foodBoard]
	if w==null and id in WRAPS: return "open"
	if not complete(id,_layers(c)): return "add"
	if w==null or w.state=="ready": return "take"
	if w.state=="rolled":
		return "grill" if game.recipe_system.f_wrapNeedsGrill(w) else "paper"
	return "roll"

# Display, hit testing and the flying ingredient use the same source.
func _source(id:String,i:int) -> Dictionary:
	var keys:Array=DISHES[id][2]
	var k:String=keys[i]
	if STOCK_BINS.has(k): return game.j_ST[STOCK_BINS[k]]
	var extra:int=0
	var slot:int=0
	for j in keys.size():
		if STOCK_BINS.has(keys[j]): continue
		if j<i: slot+=1
		extra+=1
	var board:Dictionary=game.j_ST.board
	return {"x":board.x+board.w*0.5-extra*22+slot*44,"y":238,"w":44,"h":30}

func extra_targets(stations:RefCounted) -> void:
	var c:=active()
	if c.is_empty() or game.j_G.crate.open or _action(c) not in ["open","add"]: return
	var id:=request(c)
	var keys:Array=DISHES[id][2]
	for i in keys.size():
		var key:String=keys[i]
		if STOCK_BINS.has(key): continue
		var src:=_source(id,i)
		stations.add("extra:"+key,word(key),Rect2(src.x,src.y,src.w,src.h),"extra",i)

func _ingredient(id:String,target:Dictionary) -> int:
	var keys:Array=DISHES[id][2]
	for i in keys.size():
		if STOCK_BINS.get(keys[i],"extra:"+str(keys[i]))==target.id: return i
	return -1

func action(t: Dictionary) -> String:
	if game.j_G.hand!=null or game.j_G.drag!=null or t.is_empty(): return ""
	if t.group=="customer" and request(t.object)!="": return "pick"
	if t.group=="board" and is_dish(game.j_G.boards[t.index]) and active().is_empty() and not _customer_for_board(t.index).is_empty(): return "pick"
	var c := active()
	if c.is_empty(): return ""
	var step := _action(c)
	if step=="paper" and game.controls.mode in ["controller","keyboard"]:
		return "" # keep the normal hold-to-wrap control for non-pointer input
	if t.group=="board" and t.index==c.foodBoard: return step
	if t.id in ["bread","pide"] and step=="open": return "open"
	if (t.id in BINS or t.group=="extra") and step in ["open","add"]: return step
	if t.id=="paper" and step=="paper": return "paper"
	return ""

func use(t: Dictionary) -> void:
	if t.group=="customer":
		_select(t.object)
		return
	if t.group=="board" and active().is_empty():
		_select(_customer_for_board(t.index))
		return
	var c := active()
	if c.is_empty(): return
	var g: Dictionary = game.j_G
	var id := request(c)
	var idx := int(c.foodBoard)
	g.act = idx
	var step := _action(c)
	if t.id in BINS or t.group=="extra":
		var i:=_ingredient(id,t)
		if step=="add" and i>=0: _add(c,i)
		elif step=="open": _say("open")
		else: _sound("uiBack")
		return
	match step:
		"open":
			game.wrap_system.f_newWrap(idx)
			if g.boards[idx]!=null:
				_mark(g.boards[idx],id)
				g.hintT=0.0
		"add":
			for key in DISHES[id][2]:
				if _layers(c).get(key,0)<_need(key):
					_say(key)
					break
		"roll": game.f_finishRoll(idx)
		"grill":
			if game.grill_system.f_grillDolu(): _say("grill")
			else: game.grill_system.f_grillPut(idx)
		"paper":
			if t.id=="paper" or game.equipment_system.f_UV(g,"paper")==0:
				game.paper_system.f_paperClick()
			elif g.paper.busy<=0: game.session_system.f_say(game.kitchen.tr2("Kâğıt makinesine dokun","Tap the paper machine"))
		"take":
			if id in WRAPS:
				g.hand=g.boards[idx]
				g.boards[idx]=null
			else:
				g.hand=item(id)
				g.hand.foodLayers=c.foodLayers
				c.foodLayers={}
			game.chosen_order={}
			_sound("pick")

func _add(c: Dictionary, bin: int) -> void:
	var id := request(c)
	var key: String = DISHES[id][2][bin]
	var added := _layers(c)
	var need := _need(key)
	var old := int(added.get(key,0))
	if old>=need:
		_sound("tick")
		return
	var g: Dictionary = game.j_G
	var amount := mini(need-old,maxi(1,int(J.method(game.j_TUN,"meatPerClick",[g]))))
	var empty := "stock"
	match key:
		"tavuk_et","dana":
			amount=mini(amount,int(g.meat))
			g.meat-=amount
			empty="cut"
		"tursu","yogurt":
			var stock := "pickle" if key=="tursu" else "yogurt"
			amount=mini(amount,int(g.stock[stock]))
			g.stock[stock]-=amount
		"patates":
			amount=mini(amount,int(g.friesTray))
			g.friesTray-=amount
			empty="fries"
	if amount<=0:
		_sound("bad")
		_say(empty)
		return
	added[key]=old+amount
	g.hintT=0.0
	var w: Variant = g.boards[c.foodBoard]
	if w is Dictionary:
		w.pop=1.0
		match key:
			"tavuk_et","dana": w.meat=added[key]
			"tursu": w.pickleN=added[key]
			"yogurt": w.yogurtN=added[key]
			"patates": w.friesN=added[key]
			"sos": w.sauce="hot"
		if STOCK_BINS.has(key): g.fxTray["fries" if key=="patates" else STOCK_BINS[key]]=1.0
	var st:=_source(id,bin)
	game.assembly_system.f_flyTo(st.x+st.w/2,st.y+9,game.wrap_system.f_boardCX(c.foodBoard),game.wrap_system.f_boardCY(),["#bf6432","#84ab3d","#f6cb68","#ffd58c"][bin],4.0)
	_sound("ding" if complete(id,added) else ("pour" if key in ["mor","su","serbet","tereyag","sos"] else "scoop"))
	game.equipment_system.f_checkAuto()

func return_item(it: Dictionary) -> bool:
	if not is_dish(it) or it.kind=="wrap": return false
	if dish(it) in ["iskender","pilav"]: return game.kitchen.put_back(it)
	for c in game.j_G.customers:
		if c.state=="wait" and request(c)==dish(it) and not c.done[0]:
			c.foodLayers=it.foodLayers
			game.chosen_order=c
			return true
	return false

# Native wraps can be grilled, picked up and returned normally. Only a matching
# finished special changes kind briefly, so the normal till pays it exactly once.
func deliver(c: Dictionary, it: Dictionary) -> void:
	var id := dish(it)
	if c.state!="wait" or request(c)!=id or not complete(id,it.get("foodLayers",{})):
		_sound("bad")
		_say("wrong")
		return
	if id in WRAPS and (it.state!="ready" or not it.paper or it.get("burnt",false) or game.recipe_system.f_wrapNeedsGrill(it)):
		_say("grill" if game.recipe_system.f_wrapNeedsGrill(it) else "paper")
		_sound("bad")
		return
	var sold := item(id)
	sold.grilled=it.get("grilled",false)
	game.j_G.hand=sold
	game.customer_system.f_deliver(c)
	if is_same(game.j_G.hand,sold): game.j_G.hand=it

func _draw(id: String, layers: Array, done: bool, x: float, y: float, zoom: float, ingredient:=false) -> void:
	game.j_ctx.drawImage(art.sprite(id,layers,done,ingredient),x-36*zoom,y-24*zoom,72*zoom,48*zoom)

func icon(it: Dictionary, x: float, y: float, zoom:=0.47) -> void:
	var id := dish(it)
	if id in ["iskender","pilav"] and game.kitchen.active:
		game.kitchen.draw_finished(id,x,y)
		return
	if id in WRAPS:
		var roll:Dictionary={"kind":"wrap","paper":true,"kizarma":0.42,"meat":4,"pickleN":4,"yogurtN":4,"friesN":0}
		game.wrap_draw.f_drawWrapRolled(x,y,roll,game.j_G.t,1.0)
		return
	if id=="ayran" or id=="baklava":
		var base: String = "ayran" if id=="ayran" else "sweet"
		if not game.f_hdIkon(("sip_" if zoom<0.6 else "")+base,x,y):
			game.icon_draw.f_icon(base,x,y,game.j_G.t)
		return
	_draw(id,DISHES[id][2],true,x,y,zoom)

func _label(text: String,x: float,y: float,w: float,color: String) -> void:
	game.text_draw.f_txt(game.text_draw.kisalt(text,w),roundf(x),roundf(y),color,{"align":"c"})

func ticket(c: Dictionary, r: Rect2) -> void:
	var id := request(c)
	var cx := r.get_center().x
	_label(word(id),cx,r.end.y-14,r.size.x-5,"#602b21")

func wrap_toppings(w: Dictionary, x: float, y: float) -> void:
	if toppings==null: toppings=preload("res://scripts/gold/board_toppings.gd").new(game)
	toppings.draw(w,x,y)

func _draw_extra(id:String,labels:Array,added:Dictionary) -> void:
	if game.j_G.crate.open: return
	for i in labels.size():
		var key:String=labels[i]
		if STOCK_BINS.has(key): continue
		if pans==null: pans=preload("res://scripts/gold/pans.gd").new(game)
		var s:=_source(id,i)
		game.f_fr(s.x-1,s.y-1,s.w+2,s.h+2,"#463027")
		pans.draw(key,s.x,s.y,s.w,s.h,game.j_G.t,0.0,0.74 if added.has(key) else 1.0)
		game.f_fr(s.x+2,s.y+s.h-11,s.w-4,10,"#352620")
		_label(word(key),s.x+22,s.y+s.h-10,s.w-5,"#ffedbd")

func draw_counter() -> bool:
	var c := active()
	if c.is_empty(): return false
	var id := request(c)
	var step := _action(c)
	var added := _layers(c)
	var labels: Array = DISHES[id][2]
	var layers := []
	if step in ["open","add"]: _draw_extra(id,labels,added)
	for i in labels.size():
		var key: String = labels[i]
		var have := int(added.get(key,0))
		var need := _need(key)
		if have>0: layers.append(key)
		if step not in ["open","add"]: continue
		var st:=_source(id,i)
		var cx: float = st.x+st.w/2.0
		if have>=need:
			game.f_disc(st.x+st.w-5,st.y+3,4,"#2e593f")
			game.icon_draw.f_drawCheck(st.x+st.w-5,st.y+3,"#fff4c5")
		elif have>0:
			game.f_fr(cx-need*2-1,st.y+st.h-4,need*4+1,4,"#3e3425")
			for n in need: game.f_fr(cx-need*2+n*4,st.y+st.h-3,3,2,"#f8cf69" if n<have else "#856e4c")
	var board: Dictionary = game.j_ST.board
	var width: float = board.w/float(J.method(game.j_TUN,"boards",[game.j_G]))
	var x: float = game.wrap_system.f_boardCX(c.foodBoard)
	var y: float = game.wrap_system.f_boardCY()
	if id not in WRAPS:
		_draw(id,layers,step=="take",x,y-5,minf(0.84,(width-4)/72.0))
	elif step=="open":
		var bread: Dictionary = game.j_ST.bread
		game.f_rrectOut(bread.x,bread.y,bread.w,bread.h,2,"#ffe585")
	if step=="paper":
		var paper: Dictionary = game.j_ST.paper
		if game.j_G.paper.busy<=0: game.f_rrectOut(paper.x, paper.y, paper.w, paper.h,2,"#ffe585")
		if game.j_G.drag!=null or game.j_G.paper.busy>0: return true
		if game.equipment_system.f_UV(game.j_G,"paper")==0:
			step="sheet_hold" if game.controls.mode in ["controller","keyboard"] else "sheet_drag"
	if step=="add": return true
	var label := word(step)
	var label_w := minf(width-3,float(game.f_textW(label,1.0))+10.0)
	game.f_rrect(x-label_w/2,board.y+board.h-7,label_w,12,2,"#275842" if step=="take" else "#492a23")
	_label(label,x,board.y+board.h-5,label_w-4,"#ffe19a")
	return true
