# Ozel karakter tanismasi (birlesik surum, 16. tur): bes ozel musteri (kuzeyli, kimyager, cirak, kralice, bilge; her biri en cok gunde bir,
# birkac gunde bir gelir) tezgaha ilk kez ulastiginda esprili repligi BIR KEZ gosterilir. Eskiden j_KALIP_REPLIK satirlari hic gorunmuyordu
# (musteri repliklerini ciziyor olan tek kod, kullanilmayan legacy_order_draw'taydi). Kayit: kalici stats.tanisilan {kalip: 1};
# gizli basarim "Tanidik Yuzler" bes karakterin hepsini gormeyi ister.
extends "res://scripts/core/game_module.gd"

# musteri tezgaha ulasti (customer_system.f_updateCustomers, walkin -> wait). Yeni bir ozel karaktersek replik ipucu + kucuk parilti.
func f_geldi(c: Variant) -> void:
	var look: Variant = J.getv(c, "look")
	var tablo: Variant = game.get("j_KALIP_REPLIK")
	if not (look is Dictionary) or not (tablo is Dictionary): return
	var k: String = str(look.get("kalip", ""))
	if k == "" or not (tablo.get(k) is String): return
	var S: Variant = game.j_G.get("stats")
	if not (S is Dictionary): return
	if not (S.get("tanisilan") is Dictionary): S["tanisilan"] = {}
	if S["tanisilan"].has(k): return
	S["tanisilan"][k] = 1.0
	game.session_system.f_say("\"" + str(game.localization.f_T(tablo[k])) + "\"")
	J.setv(game.j_G, "hintT", 3.6)
	game.effects.f_burst(J.getv(c, "x"), J.n(J.getv(c, "y")) - 40.0, 8.0, [J.getv(game.j_P, "au0"), J.getv(game.j_P, "au1"), "#fff"], {"spMax": 60.0, "up": 25.0, "type": "star", "sz": 2.0})

# tanisilan ozel karakter sayisi (basarim sayaci)
func f_sayi() -> int:
	var S: Variant = game.j_G.get("stats")
	return (S.get("tanisilan") as Dictionary).size() if S is Dictionary and S.get("tanisilan") is Dictionary else 0
