# DAYI OMUZ / KOL / EL ATLASI (24. tur). Kullanici: "omuz, kol ve el kotu". Kol katmanlari blender/models/dayi_hd.py'den uretilir (assets/remake/dayi +
# dayi82). Bu test atlasin YAPISINI kilitler (gorunum ekran goruntuleriyle dogrulanir; burada gorsel zevk degil tutarlilik denenir):
#  1) iki atlasta (1.0 ve 0.82 olcek) 40 kol parcasi ve govde / bacak / kafa var; hd = 2
#  2) omuz eklemi poz degisince ZIPLAMAZ: gunun kol pozlarinin (bosta, kesim, cay, jest, mutlu disi) ust kenari ayni omuz hizasinda
#     (eskiden sol kesim kolu 3 px asagidan basliyordu: kesim animasyonunda omuz sicriyordu)
#  3) omuz yelegin omuz egimine oturur: bosta kollarin dis kenari yelegin yan kenarindan ~3 px'den fazla tasmaz (eskiden ~4 px tasiyordu =
#     "basamak": kol topu yelegin disinda kalip ayri bir parca gibi duruyordu)
#  4) sol ve sag bosta kol aynalidir (merkezleri govde eksenine simetrik)
#  5) ardisik animasyon kareleri (jest / cay / kesim) ve bosta -> ilk kare gecisleri birbiriyle ortusur (omuzdan kopma / sicrama yok)
#   godot --headless --path . --script tests/dayi_kol.gd --quit-after 3000 -- --test
extends SceneTree

var failures: Array[String] = []
var checks := 0
const OLCEKLER := {"dayi": 1.0, "dayi82": 0.82}
const OMUZ_UST_MIN := 53.0
const OMUZ_UST_MAX := 54.0     # yeni model: 53.5 / 53.6 (eski sol kesim kolu: 57.0)
const GOVDE_EKSENI := 23.5

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func kol_adlari() -> Array[String]:
	var adlar: Array[String] = ["kol_sol_bosta", "kol_sag_bosta", "kol_sol_kesim", "kol_sol_mutlu", "kol_sag_mutlu"]
	for i in range(1, 9):
		adlar.append("kol_sag_jest_fes_%d" % i); adlar.append("kol_sag_jest_biyik_%d" % i); adlar.append("kol_sol_cay_%d" % i)
	for i in 11: adlar.append("kol_sag_kesim_%d" % i)
	return adlar

# parca dikdortgeni, modelin (olceksiz) mantik pikseli cinsinden: [x0, y0, x1, y1]
func kutu(atlas: Dictionary, ad: String, olcek: float) -> Rect2:
	var p: Array = atlas.parca[ad]
	var hd := float(atlas.hd)
	return Rect2(float(p[4]), float(p[5]), float(p[2]) / hd / olcek, float(p[3]) / hd / olcek)

func ortusme(a: Rect2, b: Rect2) -> float:
	var k := a.intersection(b)
	return 0.0 if k.size.x <= 0.0 or k.size.y <= 0.0 else k.get_area() / minf(a.get_area(), b.get_area())

func _initialize() -> void: call_deferred("run")

func run() -> void:
	for ad in OLCEKLER:
		var olcek: float = OLCEKLER[ad]
		var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/%s/atlas.json" % ad))
		check(atlas != null and int(atlas.hd) == 2, "%s: atlas okunur, hd = 2" % ad)
		if atlas == null: continue
		for p in kol_adlari() + ["govde", "bacak", "kafa", "fes", "boyun"]:
			check(atlas.parca.has(p), "%s: parca var: %s" % [ad, p])
		if failures.size() > 0 and not atlas.parca.has("kol_sol_bosta"): continue
		# 2) omuz ayni hizada (kaldirilan / ele uzanan pozlar haric: yalniz omuzdan baslayan sarkik pozlar)
		var omuz_pozlari: Array[String] = ["kol_sol_bosta", "kol_sag_bosta", "kol_sol_kesim", "kol_sol_cay_1", "kol_sag_jest_fes_1", "kol_sag_jest_biyik_1"]
		for i in 11: omuz_pozlari.append("kol_sag_kesim_%d" % i)
		for p in omuz_pozlari:
			var y0 := kutu(atlas, p, olcek).position.y
			check(y0 >= OMUZ_UST_MIN and y0 <= OMUZ_UST_MAX, "%s: %s omuz ust kenari %.1f (beklenen %.1f..%.1f: omuz poz degisince ziplamaz)" % [ad, p, y0, OMUZ_UST_MIN, OMUZ_UST_MAX])
		# 3) bosta kolun dis kenari yelegin yanindan fazla tasmaz (yelek x ~3.4 .. 43.6; cikinti + dirsek yayi + cizgi payi ~3 px)
		var sol := kutu(atlas, "kol_sol_bosta", olcek)
		var sag := kutu(atlas, "kol_sag_bosta", olcek)
		check(sol.position.x >= -1.8, "%s: sol bosta kol dis kenari %.1f >= -1.8 (omuz yelek egimine oturur, basamak yok)" % [ad, sol.position.x])
		check(sag.end.x <= 48.8, "%s: sag bosta kol dis kenari %.1f <= 48.8" % [ad, sag.end.x])
		# 4) ayna: merkezler govde eksenine simetrik, boyutlar benzer
		check(absf((sol.get_center().x + sag.get_center().x) * 0.5 - GOVDE_EKSENI) <= 1.0, "%s: sol / sag bosta kol govde eksenine simetrik" % ad)
		check(absf(sol.size.x - sag.size.x) <= 1.5 and absf(sol.size.y - sag.size.y) <= 2.5, "%s: sol / sag bosta kol boyutlari benzer" % ad)
		# 5) ardisik kareler birbiriyle ortusur; bosta -> ilk kare
		var diziler := {
			"kol_sag_jest_fes_%d": [1, 8], "kol_sag_jest_biyik_%d": [1, 8], "kol_sol_cay_%d": [1, 8], "kol_sag_kesim_%d": [0, 10]}
		for sablon in diziler:
			var ilk: int = diziler[sablon][0]
			var son: int = diziler[sablon][1]
			for i in range(ilk, son):
				var o := ortusme(kutu(atlas, sablon % i, olcek), kutu(atlas, sablon % (i + 1), olcek))
				check(o >= 0.5, "%s: %s -> %s ardisik kare ortusmesi %.2f >= 0.5" % [ad, sablon % i, sablon % (i + 1), o])
		for cift in [["kol_sol_bosta", "kol_sol_cay_1"], ["kol_sag_bosta", "kol_sag_jest_fes_1"], ["kol_sag_bosta", "kol_sag_jest_biyik_1"], ["kol_sag_bosta", "kol_sag_kesim_0"], ["kol_sol_bosta", "kol_sol_kesim"]]:
			var o2 := ortusme(kutu(atlas, cift[0], olcek), kutu(atlas, cift[1], olcek))
			check(o2 >= 0.5, "%s: %s -> %s ortusme %.2f >= 0.5 (pozlar arasi sicrama yok)" % [ad, cift[0], cift[1], o2])
	var output := {"checks": checks, "failures": failures}
	print("DAYI KOL ", JSON.stringify(output))
	quit(0 if failures.is_empty() else 1)
