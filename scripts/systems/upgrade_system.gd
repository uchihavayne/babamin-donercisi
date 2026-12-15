# Upgrade rules and a preview derived from the actual tuning callbacks.
extends "res://scripts/core/game_module.gd"

const SPEED := {
	"knife":"shaveCd", "pknife":"cutTime", "fryer":"fryTime",
	"paper":"paperTime", "grill":"grillTime", "drink":"pourTime",
	"fbox":"fboxTime", "phone":"courierTime", "hand":"handStep",
	"jenerator":"kesintiSure",
}
const CAPACITY := {
	"tongs":"meatPerClick", "pknife":"cutYield", "fryer":"fryCap",
	"grill":"grillCap", "ayran":"ayranMax", "sweet":"sweetMax",
	"garnish":"garnishMax", "board":"boards", "store":"stockMax",
	"uncle":"uncleUses", "expand":"slots", "secim":"secimEnCok",
}

func price(upgrade: Dictionary) -> Variant:
	var level := int(game.j_G.up.get(upgrade.id, 0))
	if level < 0 or level >= upgrade.lv.size(): return null
	return int(upgrade.lv[level].p)

func buy(id: String) -> bool:
	if game.j_G.scene != "shop" or game.kitchen.lesson.active or not game.gold.run.is_empty(): return false
	var upgrade: Variant = game.equipment_system.f_upgById(id)
	if not upgrade is Dictionary: return false
	if upgrade.has("gerek") and int(game.j_G.up.get(upgrade.gerek, 0)) <= 0: return false
	var cost: Variant = price(upgrade)
	if cost == null or game.j_G.money < cost: return false
	if id in ["iskender","pilav"]:
		game.j_G.money -= cost
		game.j_G.up[id] = 1
		game.j_G.gunBitti = true
		game.j_SHOP.bake = null
		game.save_system.f_saveAll()
		game.kitchen.resume_lesson()
		return true
	# BIRLESIK (6. tur, madde 13): ertesi gunun basinda istasyon parlar ve
	# "YENI: Fritoz 6.5sn > 4.8sn" bildirimi cikar (ne degistigi oyunda gorunsun)
	var ozet := preview(upgrade)
	if not (game.j_G.get("yeniAlim") is Array): game.j_G.yeniAlim = []
	game.j_G.yeniAlim.append({"id": id, "st": upgrade.get("st", ""), "ad": game.localization.f_T(upgrade.name), "ozet": ozet})
	game.j_G.money -= cost
	game.j_G.up[id] = int(game.j_G.up.get(id, 0)) + 1
	game.j_SHOP.bake = null
	game.j_G.best = maxf(game.j_G.best, game.j_G.day)
	game.save_system.f_saveAll()
	return true

func tune(key: String, state: Dictionary) -> float:
	return float(J.method(game.j_TUN, key, [state]))

func number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".")

func transition(key: String, before: Dictionary, after: Dictionary, unit: String) -> String:
	var previous := tune(key, before)
	var next := tune(key, after)
	# A newly unlocked machine has no previous operating speed/capacity.
	if previous <= 0: return number(next) + unit
	return number(previous) + unit + " > " + number(next) + unit

# Both levels 1 and 2 need two taps for a four-unit portion. Level 2
# reaches the final unit faster on hold, on every input device.
func hold_delay(state: Dictionary) -> float:
	return 0.11 if int(state.up.get("tongs", 0)) >= 2 else 0.24

func shop_preview(upgrade: Dictionary) -> String:
	var units := preview(upgrade)
	if upgrade.id == "jenerator":
		if price(upgrade) == null: return game.localization.f_T(upgrade.lvName.back())
		var outage: String = {"tr":"Kesinti","en":"Power cut","de":"Stromausfall","fr":"Coupure","es":"Apagón","pt":"Queda de luz"}.get(game.j_LANG,"Power cut")
		return outage + " " + units
	if upgrade.id != "tongs" or price(upgrade) == null: return units
	var level := int(game.j_G.up.get("tongs", 0))
	var taps: String = {"tr":"Dürüm başına tık","en":"WRAP TAPS","de":"Tipps pro Wrap","fr":"PRESSIONS","es":"TOQUES","pt":"TOQUES"}.get(game.j_LANG,"WRAP TAPS")
	var current := 4 * ceili(4.0 / float(level + 1))
	var next := 4 * ceili(4.0 / float(level + 2))
	var taps_text := "%s %d > %d" % [taps, current, next]
	if level != 1: return "%s / %s" % [units, taps_text]
	var label: String = {"tr":"TUT","en":"HOLD","de":"HALTEN","fr":"APPUI","es":"PULSAR","pt":"SEGURAR"}.get(game.j_LANG,"HOLD")
	return "%s / %s %d > %d ms" % [taps_text, label, roundi(hold_delay(game.j_G) * 1000.0), roundi(hold_delay({"up":{"tongs":2}}) * 1000.0)]

func installment_preview(cost: float) -> Dictionary:
	if not game.icra_system.f_aktif() or game.icra_system.f_birikim() <= 0.0: return {}
	var cash: float = float(game.j_G.money) - cost
	var due: float = game.icra_system.f_birikim()
	var amount := cash - due
	var label: String = {"tr":"Taksit sonrası","en":"After dues","de":"Nach Rate","fr":"Après paiement","es":"Tras cuota","pt":"Após parcela"}.get(game.j_LANG,"After dues")
	var value := str(game.math_utils.f_fmtMoney(absf(amount)))
	return {"text": "%s %s$%s" % [label, "-" if amount < 0.0 else "", value], "cash":amount, "short":-amount > maxf(1.0, due * game.icra_system.TOLERANS)}

func preview(upgrade: Dictionary) -> String:
	if price(upgrade) == null: return game.localization.f_T(upgrade.desc)
	var id: String = upgrade.id
	var before: Dictionary = game.j_G
	var after: Dictionary = before.duplicate()
	after.up = before.up.duplicate()
	after.up[id] = int(before.up.get(id, 0)) + 1
	var parts: Array[String] = []
	# Yardimci El'in ilk seviyesi bir hiz degil yetenek acar: aciklama gosterilir, ikinci seviyede 0,3sn > 0,14sn
	if id == "hand" and int(before.up.get(id, 0)) == 0: return game.localization.f_T(upgrade.desc)
	if SPEED.has(id): parts.append(transition(SPEED[id], before, after, "sn" if game.j_LANG == "tr" else "s"))
	if CAPACITY.has(id):
		var label: String = {"tr":"ADET ","en":"QTY ","de":"ANZ. ","fr":"QTÉ ","es":"CANT. ","pt":"QTD. "}.get(game.j_LANG,"QTY ")
		parts.append(label + transition(CAPACITY[id], before, after, ""))
	if parts.is_empty(): return game.localization.f_T(upgrade.desc)
	return " / ".join(parts)

func action_label(upgrade: Dictionary) -> String:
	if int(game.j_G.up.get(upgrade.id, 0)) == 0: return game.localization.f_T("SATIN AL")
	return {"tr":"GELİŞTİR","en":"UPGRADE","de":"VERBESSERN","fr":"AMÉLIORER","es":"MEJORAR","pt":"MELHORAR"}.get(game.j_LANG,"UPGRADE")
