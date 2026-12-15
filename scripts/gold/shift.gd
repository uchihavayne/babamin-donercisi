# Customer places are independent of the three worktops.
extends "res://scripts/core/game_module.gd"

const MEALS := ["wrap", "iskender", "pilav"]
const DRINKS := ["ayran", "cola", "fanta"]
const SEATS := 5
const WALK_TIME := 0.94
var rng := RandomNumberGenerator.new()
var number := 0
var elapsed := 0.0
var next_at := 0.0
var blocked := false
var last := ""
var sides := [{},{},{}]

func begin() -> void:
	rng.randomize()
	number=0
	elapsed=0.0
	blocked=false
	next_at=rng.randf_range(3.0,4.94)
	last=""
	sides=[{},{},{}]
	game.j_G.spawnT=next_at

func remaining(c:Dictionary) -> int:
	return c.done.find(false) if c.has("done") else -1

func key(c:Dictionary) -> String:
	var i:=remaining(c)
	if i<0: return ""
	var it:Dictionary=c.items[i]
	if it.kind=="drink": return it.type
	if game.food.is_dish(it): return game.food.dish(it)
	return it.kind

func station(c:Dictionary) -> int:
	return maxi(0,MEALS.find(key(c)))

func choose() -> String:
	# Keep the wrap counter available even with multiple open wrap orders.
	var pool:Array[String]=[]
	for i in 10: pool.append(MEALS[0])
	for n in [1,2]:
		if not game.kitchen.unlocked(n): continue
		var count:=0
		for c in game.j_G.customers:
			if c.state in ["wait","walkin"] and station(c)==n: count+=1
		if count>=2: continue
		for j in (3 if count or last==MEALS[n] else 6): pool.append(MEALS[n])
	last=pool[rng.randi_range(0,pool.size()-1)]
	return last

func order() -> Array:
	var what:=choose()
	if what==MEALS[0]: return game.recipe_system.f_makeOrder(game.j_G)
	return [game.food.item(what)]

func arrive(c:Dictionary) -> void:
	number+=1
	c.ticketNo=number
	# Use the same entry time for each seat. Otherwise two guests heading
	# towards opposite ends can finish their walk at almost the same instant.
	c.walkSpeed=(c.x-c.tx)/WALK_TIME
	c.patMax=maxf(35.0,c.patMax)
	c.foodLayers={}

# Space out door entries, not just arrivals at the counter. Reserve a tick
# at either end of the interval for 20 Hz play. No overdue tickets accumulate.
const GAP_MIN:=2.05
const GAP_MAX:=4.94

# cfg.rate already carries day, sign, city, difficulty and event effects.
# Weight the draw instead of multiplying the delay after sampling: even the
# busiest upgraded city cannot bypass the pause after a completed ticket.
func _weight(rate:float) -> float:
	return clampf(pow(3.6/maxf(0.1,rate),2.0),0.25,7.0)

func mean_gap(rate:float) -> float:
	return GAP_MIN+(GAP_MAX-GAP_MIN)/(1.0+_weight(rate))

func _gap() -> float:
	var g:Dictionary=game.j_G
	var rate:=float(g.cfg.rate)
	if game.gold.run.is_empty():
		rate*=1.75 if game.weather_system.f_isRain() else float(J.method(game.j_TUN,"havaGelis",[g]))
		if game.weather_system.f_macDalgada(): rate*=float(game.j_MAC_HIZ)
		if game.progression_system.f_fermanDunya("sokak"): rate*=1.9
		rate*=float(game.itibar_system.f_aralik())
	return lerpf(GAP_MIN,GAP_MAX,pow(rng.randf(),_weight(rate)))

func schedule(seconds:float) -> void:
	next_at=elapsed+seconds
	game.j_G.spawnT=seconds
	blocked=false

func service_finished() -> void:
	if not game.gold.active: return
	if game.gold.run.is_empty():
		schedule(_gap())
	elif game.gold.run=="lunch":
		game.j_G.spawnT=_gap()

func advance(dt:float) -> void:
	var g:Dictionary=game.j_G
	if g.timeLeft<=game.game_loop.SON_MUSTERI or game.gameplay_input.f_tutBusy(): return
	# The Leader reserves the counter from entry until the escort has left.
	if g.lider is Dictionary and g.lider.state!="bekle": return
	elapsed+=dt
	g.spawnT=maxf(0.0,next_at-elapsed)
	if g.spawnT>0.0: return
	if game.customer_system.bos_yerler().is_empty():
		blocked=true
		return
	if blocked:
		# Also covers seats cleared by a story event rather than a sale.
		schedule(_gap())
		return
	if game.customer_system.f_spawnCustomer(): schedule(_gap())

func waiting(c:Dictionary) -> bool:
	return c.state=="wait" and false in c.done

func guest(seat:int) -> Dictionary:
	for c in game.j_G.customers:
		if int(c.slot)==seat and waiting(c): return c
	return {}

func oldest(what:String) -> Dictionary:
	for c in game.j_G.customers:
		if waiting(c) and key(c)==what: return c
	return {}

func count_at(n:int) -> int:
	var count:=0
	for c in game.j_G.customers:
		if waiting(c) and station(c)==n: count+=1
	return count

func progress(c:Dictionary) -> float:
	if not waiting(c): return 0.0
	var g:Dictionary=game.j_G
	var what:=key(c)
	if not is_same(c,oldest(what)): return 0.0
	if what in DRINKS:
		if g.hand is Dictionary and g.hand.get("type","")==what: return 1.0
		var cup:Variant=g.cups.get(what)
		return float(cup.fill) if cup is Dictionary else 0.0
	var n:=station(c)
	if n==0: return float(c.done.count(true))/maxi(1,c.done.size())
	if game.food.dish(g.hand)==what: return 1.0
	var layers:Dictionary=sides[n]
	var fraction:=0.0
	for item in game.food.DISHES[what][2]:
		fraction+=float(layers.get(item,0))/float(game.food._need(item))
	return fraction/4.0

