# Gold+ campaign, independent afternoon sessions and offline scorebook.
extends "res://scripts/core/game_module.gd"

const KEYS = ["meat","pickle","yogurt","friesT"]
const DEFAULT = [KEY_1,KEY_2,KEY_3,KEY_4]
const FESTIVALS = ["students","derby","iftar","bayram","rain","festival","critic","banquet"]
const Difficulty = ["cozy","normal","expert"]
var active := false
var demo := false
var mode := 1
var shortcuts := DEFAULT.duplicate()
var decor := 0
var detail := 2
var assigned := -1
var run := ""
var backup := {}
var result := {}
var prompt := ""
var steam: Object
var confirmed := {}
var sync_clock := 0.0
var store_dir := "user://gold_preferences.cfg"
var scores := [0, 0, 0]
var best := 0

func setup() -> void:
	active = true
	demo = OS.has_feature("gold_demo") or "--gold-demo" in OS.get_cmdline_user_args()
	game.set_meta("gold_demo", demo)
	if demo: store_dir = "user://gold_demo_preferences.cfg"
	if game.test_mode: store_dir = "res://artifacts/gold-preview.cfg"
	var prefs := ConfigFile.new()
	if not game.test_mode and prefs.load(store_dir) == OK:
		mode = clampi(int(prefs.get_value("settings","mode",1)),0,2)
		decor = clampi(int(prefs.get_value("settings","decor",0)),0,3)
		detail = clampi(int(prefs.get_value("settings","detail",1 if OS.has_feature("mobile") else 2)),0,2)
		var bindings: Variant = prefs.get_value("settings","hotkeys",[])
		if bindings is Array and bindings.size() == 4:
			var tmp := []
			for v in bindings:
				if v is int and allowed(v) and not v in tmp: tmp.append(v)
			if tmp.size() == 4: shortcuts = tmp
		best = maxi(0,int(prefs.get_value("score","lunch",0)))
		for i in 3: scores[i] = maxi(0,int(prefs.get_value("score",str(i),0)))
	elif OS.has_feature("mobile"): detail = 1
	apply_preferences()
	if demo or game.test_mode or not Engine.has_singleton("Steam"): return
	steam = Engine.get_singleton("Steam")
	if steam.has_method("steamInitEx"):
		var init: Variant = steam.call("steamInitEx")
		if not (init is Dictionary) or int(init.get("status",-1)) != 0:
			steam = null
			return
	if not steam.has_method("setAchievement") or not steam.has_method("storeStats"): steam = null

func apply_preferences() -> void:
	game.set_meta("gold_detail",detail)
	game.set_meta("gold_decor",decor)

func save_prefs() -> void:
	apply_preferences()
	if game.test_mode: return
	var cfg := ConfigFile.new()
	cfg.set_value("settings","mode",mode)
	cfg.set_value("settings","decor",decor)
	cfg.set_value("settings","detail",detail)
	cfg.set_value("settings","hotkeys",shortcuts)
	cfg.set_value("score","lunch",best)
	for i in 3: cfg.set_value("score",str(i),scores[i])
	if cfg.save(store_dir) != OK: push_warning("Gold preferences could not be saved")

func tick(delta: float) -> void:
	if not active: return
	if not run.is_empty() and str(game.j_G.scene) == "title":
		restore_run()
	if steam == null: return
	if steam.has_method("run_callbacks"): steam.call("run_callbacks")
	sync_clock -= delta
	if sync_clock > 0.0 or run != "": return
	sync_clock = 12.0
	if steam.has_method("loggedOn") and not steam.call("loggedOn"): return
	var pending: Array = []
	if game.j_G.get("bs") is Dictionary:
		for id in game.j_G.bs:
			if confirmed.has(id): continue
			var def: Variant = game.achievement_system.f_basarimById(id)
			if def is Dictionary and steam.call("setAchievement", game.achievement_system.f_bsSteamId(def)): pending.append(id)
	if not pending.is_empty() and steam.call("storeStats"):
		for id in pending: confirmed[id] = true

func allowed(k: int) -> bool:
	if k == KEY_G or k == KEY_T: return false
	if not ((k >= KEY_A and k <= KEY_Z) or (k >= KEY_0 and k <= KEY_9)): return false
	for action in InputMap.get_actions():
		if not str(action).begins_with("game_"): continue
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey and (ev.keycode == k or ev.physical_keycode == k): return false
	return not k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_Q,KEY_R,KEY_E,KEY_M,KEY_P,KEY_F]

func keypress(ev: InputEventKey) -> bool:
	if game.kitchen.active and (game.kitchen.idx!=0 or game.kitchen.turn>0): return false
	var g: Dictionary = game.j_G
	if g.scene != "play" or game.suspended or game.overlay_open or game.j_TEXTIN.active: return false
	var key: int = ev.physical_keycode if ev.physical_keycode else ev.keycode
	var i := shortcuts.find(key)
	if i < 0 or ev.alt_pressed or ev.ctrl_pressed or ev.meta_pressed: return false
	if ev.echo or not ev.pressed: return true
	if g.crate.open or g.get("test",false) or not game.stations.available() or game.rival_system.f_bahisAcik(): return false
	if game.j_IN.down or game.controls.quick_cut_active or not game.stations.holding.is_empty(): return true
	game.controls.set_mode("keyboard")
	game.stations.refresh()
	game.stations.select(KEYS[i])
	game.stations.accept(true,"gold-key")
	game.stations.accept(false,"gold-key")
	return true

func occasion(day: int) -> String:
	if day < 4 or (day - 4) % 2 != 0: return ""
	return FESTIVALS[((day - 4) / 2) % FESTIVALS.size()]

func in_city() -> bool:
	return J.truth(game.progression_system.f_fermanSehri(game.j_G))

func start_day() -> void:
	if not active: return
	var g: Dictionary = game.j_G
	var st: Dictionary = g.stat
	st.goldTheme = ""
	if run != "":
		g.timeLeft = 90.0 if run == "lunch" else 120.0
		g.cfg.len = g.timeLeft
		g.cfg.slots = 3.0 if run == "lunch" else 1.0
		g.cfg.rate = 4.0
		g.tut = 99.0
		g.spawnT = 0.8
		g.weather = "sun"
		g.macGun = false
		g.shutT = 0.0
		g.stock.pickle = 16.0
		g.stock.yogurt = 16.0
		g.meat = 12.0
		g.friesTray = 12.0
		g.kesinti = null
		g.inspect = null
		g.kedi = null
		g.rakip = null
		return
	if not in_city():
		g.cfg.rate *= [1.16,1.0,0.84][mode]
		if mode == 0: g.timeLeft = minf(240.0,roundf(g.timeLeft*1.18))
		g.cfg.len = g.timeLeft
		st.goldTheme = occasion(int(g.day))
		match st.goldTheme:
			"students": g.cfg.rate *= 0.78
			"derby": g.macGun = true
			"iftar": g.stock.pickle = maxf(12.0,g.stock.pickle); g.stock.yogurt = maxf(12.0,g.stock.yogurt); g.friesTray = 8.0
			"bayram": g.luck = minf(float(game.j_LUCK_MAX),float(g.luck)+1)
			"rain":
				g.weather = "rain"
				g.phone.t = 4.0
			"festival": g.cfg.rate *= 0.86
			"critic": st.elestirmenBekle = 1.0
			"banquet": g.phone.t = 3.0
	if not st.goldTheme.is_empty():
		game.session_system.f_say(label(st.goldTheme))
		g.hintT = 2.4
	if game.controls != null: game.controls.set_mode(game.controls.mode)

func recipe_order(items: Array) -> Array:
	if not active: return items
	var g: Dictionary = game.j_G
	if run == "taste": return [game.tarif_system.f_siparisKalemi("acili")]
	if run == "lunch":
		var n: int = int(g.stat.get("rushIndex",0))
		g.stat.rushIndex = n+1
		var basic := {"kind":"wrap"}
		if n%4 in [1,3]: basic["sauce"]="hot"
		if n%4 >= 2: return [basic,{"kind":"drink","type":"cola"}]
		return [basic]
	if in_city() or g.stat.get("goldPinned",false): return items
	var pin := str(g.stats.get("goldPin","acili"))
	if pin.is_empty() or not game.tarif_system.f_bulundu(pin) or not game.tarif_system.f_yapilabilir(pin): return items
	g.stat.goldPinned = true
	var chosen := [game.tarif_system.f_siparisKalemi(pin)]
	chosen.append_array(game.tarif_system.f_ekKalemler(pin))
	return chosen

func label(key: String) -> String:
	return preload("res://scripts/gold/words.gd").get_text(key,str(game.j_LANG))

func daily_count(st: Dictionary) -> int:
	return maxi(0,int(st.get("musteri",0))-int(st.get("kusurlu",0)))

func target(day:int) -> int:
	return mini(12, 3 + day / 4)

func settle() -> void:
	if not active or run != "": return
	var g: Dictionary = game.j_G
	var st: Dictionary = g.stat
	var s: Dictionary = g.stats
	var good := daily_count(st)
	var score := maxi(0, good * 100 + int(st.get("seriEn",0)) * 20 - int(st.lost)*30)
	scores[mode] = maxi(scores[mode],score)
	s.goldScore = score
	s.goldProducts = game.food.main_count(st)
	s.goldAccurate = int(s.get("goldAccurate",0)) + good
	var today := str(st.get("goldTheme",""))
	var reward := 0
	if today != "" and not in_city() and good >= target(int(g.day)):
		if not s.get("goldSeals") is Dictionary: s.goldSeals = {}
		s.goldSeals[today] = int(s.goldSeals.get(today,0))+1
		reward = mini(180, 20 + good * 5)
		g.money += reward
		st.earned += reward
	s.goldReceipt = {"day":int(g.day), "good":good, "theme":today, "reward":reward,"mode":mode}
	save_prefs()


# Rush uses the real counter, but the campaign dictionary, save path and RNG are put aside.
func begin_run(which: String) -> void:
	if not active or run != "" or not which in ["lunch","taste"]: return
	var g: Dictionary = game.j_G
	if not g.scene in ["title","shop"]: return
	if which == "lunch" and g.scene != "title": return
	if which == "taste" and (g.scene != "shop" or int(g.day) < 3): return
	backup = {"G":g,"rng":game.random_state,"storage":game.storage,"queue":game.j_BSQ,
		"serbest":game.mod_serbest,"pin":game.chosen_order,"ft":game.j_FT}
	game.j_G = g.duplicate(true)
	game.j_FT = []
	game.j_BSQ = {"kuyruk":[], "t":0.0, "sesli":false}
	game.chosen_order = {}
	game.mod_serbest = false
	run = which
	result = {}
	game.random_state = 711283
	game.session_system.f_ilerlemeSifirla()
	var sim: Dictionary = game.j_G
	sim.day = 2.0
	sim.prologueSeen = true
	sim.up = {"knife":2.0,"pknife":2.0,"tongs":3.0,"fryer":2.0,"paper":1.0,"sauce":1.0}
	if which == "lunch": sim.up.merge({"board":1.0,"drink":1.0})
	else: sim.tarif.bulunan = ["acili"]
	game.f_startDay()
	game.j_BSQ.kuyruk.clear()
	game.session_system.f_say(label("guide_"+which))
	sim.hintT = 6.0

func complete_run() -> void:
	if run == "" or not result.is_empty(): return
	var g: Dictionary = game.j_G
	var st: Dictionary = g.stat
	var good := daily_count(st)
	var score := maxi(0,good*100 + int(st.get("seriEn",0))*20 - int(st.lost)*30)
	var passed := int(game.tarif_system.f_servis("acili"))>0
	result = {"good":good, "score":score, "chain":int(st.get("seriEn",0)), "passed":passed,"run":run,"earned":int(st.earned)}
	if run == "lunch" and score > best:
		best = score
		save_prefs()
	g.scene = "pause"
	prompt = "result"

func restore_run() -> void:
	if run == "": return
	var learned: bool = run == "taste" and result.get("passed",false)
	game.controls.release_all()
	game.j_G = backup.G
	game.random_state = backup.rng
	game.j_BSQ = backup.queue
	game.j_FT = backup.ft
	game.mod_serbest = backup.serbest
	game.chosen_order = backup.pin
	game.stations.reset()
	game.j_SHOP.bake = null
	game.ana_menu_onay = false
	backup.clear()
	run = ""
	prompt = ""
	if learned and game.j_G.scene == "shop":
		game.j_G.stats.goldTaste = true
		game.j_G.stats.goldPin = "acili"
		game.save_system.f_saveAll()

func before_spawn(c: Dictionary) -> void:
	if not active: return
	var g: Dictionary = game.j_G
	if run != "":
		c.patMax = 52.0 if run == "lunch" else 160.0
		return
	if not in_city():
		c.patMax *= [1.55,1.0,0.77][mode]
		var theme := str(g.stat.get("goldTheme",""))
		if theme == "festival": c.patMax *= 0.9
		if int(g.branch)>0 and int(g.stats.get("goldBranch",0))==1: c.patMax *= 1.18
		if theme == "iftar": c.patMax *= 1.20
		if theme == "critic" and game.elestirmen_system.f_uygun(c): game.elestirmen_system.f_yap(c)
	# Returning faces and recurring preferences, never personal side stories.
	if game.food.request(c)!="" or c.homeless or int(g.day)<3 or in_city() or c.get("elestirmen",false): return
	var n := int(g.stat.get("visits",0))+1
	g.stat.visits = n
	if n % 4 != 0 or c.items.is_empty() or c.items[0].get("kind") != "wrap" or c.items[0].has("tarif"): return
	var regular := (int(g.day)+n/4)%4
	c.look = game.appearance_system.f_newCustomerLook(327.0+regular*436.0)
	c["regular"] = regular
	if regular==0 and J.truth(J.method(game.j_TUN,"sauceOn",[g])): c.items[0]["sauce"]="hot"
	if regular==1:
		c.items[0].erase("sauce")
		c.items[0].erase("yok")
	if regular==2 and J.truth(J.method(game.j_TUN,"secimOn",[g])): c.items[0]["yok"]=["pickle"]
	if regular==3: c.patMax *= 1.25

func adjust_tip(tip: float,c: Dictionary) -> float:
	if not active or run != "" or c.get("mad",false): return tip
	var st: Dictionary = game.j_G.stat
	if mode == 2 and not in_city(): tip *= 1.18
	if st.get("goldTheme") == "bayram": tip *= 1.5
	if c.has("regular"): tip += 2.0
	return roundf(tip)

func gallery(data:Dictionary={}) -> Array:
	var g: Dictionary = game.j_G if data.is_empty() else data
	if not g.get("stats") is Dictionary: return [true,false,false,false,false,false,false]
	return [true,int(g.stats.get("days",0))>=1 or int(g.day)>1 or g.get("gunBitti",false),int(g.stats.get("goldFood",{}).get("count",0))>0,
		bool(g.stats.get("goldTaste",false)), int(g.get("branch",0))>0,not g.get("serbest",false) and float(g.get("debt",5000000))<=2500000,
		not g.get("serbest",false) and float(g.get("debt",5000000))<=0]


func branch_revenue(base:float) -> float:
	if not active or run != "" or base <= 0 or in_city(): return base
	var g: Dictionary = game.j_G
	match int(g.stats.get("goldBranch",0)):
		1: return base * 0.91
		2: return base * (1.22 if daily_count(g.stat)>=target(int(g.day)) else 0.82)
	return base
