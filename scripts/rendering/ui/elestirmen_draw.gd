# Elestirmen musteri gorunumu (birlesik surum, 16. tur): siparis balonunda mor cerceve + yildizli rozet; sag ustte (seri plakasinin
# altinda) kalan gun icin YORUM +%25 / -%25 plakasi. Mantik ve sabitler: systems/customers/elestirmen_system.gd.
extends "res://scripts/core/game_module.gd"

const MOR := "#9a5fe0"
const ACIK := "#c79bff"
const TOP := 39.0     # para plakasi y 4..20, seri plakasi 22..37; bunun hemen alti
const YUK := 13.0

var balon_say: int = 0   # kac balon cizildi (testler: elestirmen balonunun gercekten isaretlendigini dogrular)

# balon arka plani cizildikten sonra (order_draw.f_drawOrderBubble): mor cerceve + sol ust yildiz rozeti
func f_balon(r: Rect2, time: float) -> void:
	balon_say += 1
	game.f_rrectOut(r.position.x - 1.0, r.position.y - 1.0, r.size.x + 2.0, r.size.y + 2.0, 4.0, MOR if sin(time * 5.0) > -0.2 else ACIK)
	var bx: float = r.position.x + 6.0
	var by: float = r.position.y
	game.f_disc(bx, by, 6.0, "#2a1840")
	game.f_disc(bx, by, 5.0, MOR)
	game.tarif_draw.f_yildiz(bx - 3.0, by - 3.0, "#ffffff", 1.0)

# HUD: gun icinde yorum etkisi varsa "YORUM +25%" (yesil) / "YORUM -25%" (kirmizi); yalnizca oyun / mola sahnesinde
func f_hud(p_t: Variant, p_sag: Variant) -> void:
	var G: Variant = game.j_G
	if not (G is Dictionary) or not (str(G.get("scene", "")) in ["play", "pause"]): return
	var st: Variant = G.get("stat")
	var y: float = J.n(st.get("yorum", 0.0)) if st is Dictionary else 0.0
	if y == 0.0: return
	var iyi: bool = y > 0.0
	var yazi: String = str(game.localization.f_T("YORUM")) + " " + ("+" if iyi else "-") + str(int(floorf(absf(y) * 100.0 + 0.5))) + "%"
	var w: float = 4.0 + 7.0 + 3.0 + J.n(game.f_textW(yazi)) + 4.0
	var x: float = J.n(p_sag) - w
	var renk: String = "#7ddc6a" if iyi else "#ff6a56"
	game.f_rrect(x, TOP, w, YUK, 4.0, "rgba(30,20,16,.82)")
	game.f_rrectOut(x, TOP, w, YUK, 4.0, MOR)
	game.tarif_draw.f_yildiz(x + 4.0, TOP + 3.0, "#ffffff" if iyi else "#8a8a90", 1.0)
	game.text_draw.f_txt(yazi, x + 14.0, TOP + 3.0, renk)
