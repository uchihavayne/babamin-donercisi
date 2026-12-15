# Acele musteri gorunumu (birlesik surum, 15. tur): siparis balonunda turuncu nabiz cercevesi + "!" rozeti + sabir cubugunda yarim
# isareti (oncesi: hizli odul bolgesi); gun sonu kartinda sol ustte "ACELE n/m". Mantik ve sabitler: systems/customers/acele_system.gd.
extends "res://scripts/core/game_module.gd"

const TURUNCU := "#e8782a"
const ACIK := "#ffb060"
const ALTIN := "#e8b030"

# balon arka plani cizildikten sonra (order_draw.f_drawOrderBubble): nabiz cercevesi + sol ust rozet
func f_balon(r: Rect2, time: float) -> void:
	var nabiz: bool = sin(time * 9.0) > -0.2
	game.f_rrectOut(r.position.x - 1.0, r.position.y - 1.0, r.size.x + 2.0, r.size.y + 2.0, 4.0, TURUNCU if nabiz else ACIK)
	var bx: float = r.position.x + 5.0
	var by: float = r.position.y
	game.f_disc(bx, by, 5.0, "#40291c")
	game.f_disc(bx, by, 4.0, "#e2482a")
	game.text_draw.f_txt("!", bx, by - 3.0, "#fff6df", {"align": "c"})

# sabir cubugu rengi: kalan sabir >= yarim iken altin (hizli odul), sonra turuncu, < 0.3 kirmizi
func f_cubukRenk(patience: float) -> String:
	if patience < 0.3: return "#b33028"
	return ALTIN if patience >= game.acele_system.HIZLI_ESIK else TURUNCU

# cubuk uzerinde yarim isareti (bx, by = cubugun sol ust kosesi, bw = genisligi)
func f_cubukIsaret(bx: float, by: float, bw: float) -> void:
	game.f_fr(bx + floorf(bw * game.acele_system.HIZLI_ESIK), by - 1.0, 1.0, 4.0, "#fff1cf")

# gun sonu kartinda panelin sol ust kosesi: "ACELE n/m" (n servis edilen, m gelen); hic acele gelmediyse ya da baslik levhasina
# binecekse cizilmez. (x, y) = etiketin sol ust kosesi; baslik: levhadaki yazi (genislik olcusu)
func f_gunSonu(p_x: Variant, p_y: Variant, p_sceneT: Variant, baslik: String) -> void:
	var st: Variant = game.j_G.get("stat")
	if not (st is Dictionary): return
	var m: int = int(J.n(st.get("aceleVar", 0.0)))
	var k: float = clampf((J.n(p_sceneT) - 1.2) / 0.3, 0.0, 1.0)
	if m <= 0 or k <= 0.0: return
	var n: int = int(J.n(st.get("aceleOk", 0.0)))
	var yazi: String = str(game.localization.f_T("ACELE")) + " " + str(n) + "/" + str(m)
	var w: float = J.n(game.f_textW(yazi)) + 15.0
	var x: float = J.n(p_x)
	var y: float = J.n(p_y)
	var levha_sol: float = float(game.j_W) / 2.0 - (J.n(game.f_textW(baslik)) + 12.0) / 2.0
	if x + w + 4.0 > levha_sol: return
	var renk: String = "#7ddc6a" if n >= m else TURUNCU
	J.setv(game.j_ctx, "globalAlpha", k)
	game.f_rrect(x - 1.0, y - 1.0, w + 2.0, 16.0, 4.0, renk)
	game.f_rrect(x, y, w, 14.0, 3.0, "#241a14")
	game.f_disc(x + 6.0, y + 7.0, 3.0, "#e2482a")
	game.text_draw.f_txt(yazi, x + 12.0, y + 3.0, renk)
	J.setv(game.j_ctx, "globalAlpha", 1.0)
