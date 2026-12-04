# ET DILIMI + PATATES DOKULARI (22. tur). Kullanici: "ucan et parcalari hic ete benzemiyor, cip gibiler" ve "patates goruntusu hic patates gibi degil,
# uclari cok sivri". Ikisi de salt gorsel (oyun mantigi / rastgele sayi degismez); bu test dokularin KENDISINI olcer (GPU gerekmez):
#  1) DONER ETI SERIDI (remake_gorsel._serit_uret, havada ucan dilim): koyu kizilimsi-kahve (eski: acik sari-altin, kizarmis patates cubugu gibi),
#     pismis koyu kabuk kenari var, parlak "sari-altin" piksel orani dusuk, tel gibi ince degil; ayni anahtar ayni doku; oyunun rastgele sayisini tuketmez.
#  2) PATATES SPRITE'LARI (assets/remake/tezgah patates_2..11, tezgah2 patates_butun; tools/patates_yenile.py): iki ucu SIVRI degil, yumurta gibi yuvarlak
#     (siluetin uctan %8 iceride kalinligi, en kalin yerin en az yarisi; eski limon / rugby topu bicimi ~%30-40'ti), parcanin dikdortgenini dolduruyor,
#     atlas.json dikdortgenleri degismemis.
#   godot --headless --path . --script tests/et_patates_doku.gd --quit-after 3000 -- --test
extends SceneTree
var g: Node
var checks := 0
var failures: Array[String] = []
var olc := {}

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func lum(c: Color) -> float: return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b

# ------------------------------------------------------------------ 1) et seridi
func serit_testi() -> void:
	var onceki: int = int(g.random_state)
	var en_yuksek_acik := 0.0
	var en_dusuk_koyu := 1.0
	var en_yuksek_lum := 0.0
	var en_ince := 100.0
	var kirmizi_kahve := true
	var sayi := 0
	for boy in [8, 12, 16, 20]:
		for egri in [0.0, 1.0, 2.0]:
			for vary in 4:
				var e: Array = g._serit_uret(boy, egri, vary)
				var img: Image = (e[0] as ImageTexture).get_image()
				var n := 0
				var top := 0.0
				var koyu := 0
				var acik := 0
				var sr := 0.0
				var sg := 0.0
				var sb := 0.0
				for y in img.get_height():
					for x in img.get_width():
						var c := img.get_pixel(x, y)
						if c.a < 0.5: continue
						n += 1
						var l := lum(c)
						top += l; sr += c.r; sg += c.g; sb += c.b
						if l < 0.2: koyu += 1
						if l > 0.62: acik += 1
				sayi += 1
				en_yuksek_lum = maxf(en_yuksek_lum, top / n)
				en_yuksek_acik = maxf(en_yuksek_acik, float(acik) / n)
				en_dusuk_koyu = minf(en_dusuk_koyu, float(koyu) / n)
				en_ince = minf(en_ince, float(n) / float(boy * 2))
				var r := sr / n
				var gg := sg / n
				var b := sb / n
				if not (r > gg and gg > b and r >= 0.40 and r <= 0.62 and b <= 0.20): kirmizi_kahve = false
	olc["serit"] = [sayi, snappedf(en_yuksek_lum, 0.001), snappedf(en_yuksek_acik, 0.001), snappedf(en_dusuk_koyu, 0.001), snappedf(en_ince, 0.01)]
	check(en_yuksek_lum <= 0.42, "et seridi koyu (ortalama parlaklik en cok 0,42; eski acik sari-altin ~0,57): en yuksek %.3f" % en_yuksek_lum)
	check(en_yuksek_acik <= 0.12, "et seridinde parlak sari-altin (cip) tonlari az (en cok %%12; eski ~%%37): en yuksek %.3f" % en_yuksek_acik)
	check(en_dusuk_koyu >= 0.15, "et seridinin pismis koyu kabuk kenari var (en az %%15 koyu piksel; eski 0): en dusuk %.3f" % en_dusuk_koyu)
	check(kirmizi_kahve, "et seridi kizilimsi kahve (r > g > b, r 0,40-0,62, b <= 0,20)")
	check(en_ince >= 5.0, "et seridi tel gibi ince degil (sutun basina ortalama >= 5 HD piksel): en ince %.2f" % en_ince)
	var a1: Array = g._serit_uret(12, 1.0, 2)
	var a2: Array = g._serit_uret(12, 1.0, 2)
	check((a1[0] as ImageTexture).get_image().get_data() == (a2[0] as ImageTexture).get_image().get_data(), "ayni anahtar ayni doku (sabit tohum, rastgele yok)")
	check(int(g.random_state) == onceki, "et dokusu uretmek oyunun rastgele sayisini tuketmez")

# ------------------------------------------------------------------ 2) patates sprite'lari
func atlas_oku(ad: String) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/remake/%s/atlas.png" % ad))
	var js: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/remake/%s/atlas.json" % ad))
	return [img, js.parca]

# siluet (alfa > 40): [sol uc, sag uc, en kalin sutun, sutun yuksekliklerinin dizisi]
func siluet(img: Image, r: Array) -> Dictionary:
	var x0 := int(r[0])
	var y0 := int(r[1])
	var w := int(r[2])
	var h := int(r[3])
	var cols: Array = []
	for x in w:
		var n := 0
		for y in h:
			if img.get_pixel(x0 + x, y0 + y).a * 255.0 > 40.0: n += 1
		cols.append(n)
	var c0 := -1
	var c1 := -1
	var mx := 0
	for x in w:
		if int(cols[x]) > 0:
			if c0 < 0: c0 = x
			c1 = x
		mx = maxi(mx, int(cols[x]))
	return {"c0": c0, "c1": c1, "mx": mx, "cols": cols}

func uc_orani(s: Dictionary, sol: bool) -> float:
	var n: int = int(s.c1) - int(s.c0) + 1
	var k := int(roundf(0.08 * float(n)))
	return float(s.cols[int(s.c0) + k if sol else int(s.c1) - k]) / float(maxi(1, int(s.mx)))

func patates_testi() -> void:
	var tez := atlas_oku("tezgah")
	var tez2 := atlas_oku("tezgah2")
	var tum := []
	for i in range(2, 12): tum.append(["tezgah", "patates_%d" % i, tez[0], tez[1]])
	tum.append(["tezgah2", "patates_butun", tez2[0], tez2[1]])
	var en_dusuk_sol := 1.0
	var en_dusuk_tam := 1.0
	for e in tum:
		var ad: String = e[1]
		check(e[3].has(ad), "atlas parcasi var: %s/%s" % [e[0], ad])
		if not e[3].has(ad): continue
		var r: Array = e[3][ad]
		var s := siluet(e[2], r)
		check(int(s.c0) >= 0, "%s: bos degil" % ad)
		if int(s.c0) < 0: continue
		var gen: int = int(s.c1) - int(s.c0) + 1
		check(gen >= int(r[2]) - 3 and int(s.mx) >= int(r[3]) - 3, "%s: parcanin dikdortgenini dolduruyor (genislik %d/%d, yukseklik %d/%d)" % [ad, gen, int(r[2]), int(s.mx), int(r[3])])
		var sol := uc_orani(s, true)
		en_dusuk_sol = minf(en_dusuk_sol, sol)
		check(sol >= 0.48, "%s: sol (kesilmemis) uc sivri degil, yuvarlak: uctan %%8 iceride kalinlik %.2f (>= 0,48; eski limon bicimi 0,28-0,42)" % [ad, sol])
		if ad == "patates_11" or ad == "patates_butun":      # butun patates: iki ucu da yuvarlak
			var sag := uc_orani(s, false)
			en_dusuk_tam = minf(en_dusuk_tam, minf(sol, sag))
			check(sag >= 0.52 and sol >= 0.52, "%s: butun patates, iki ucu da yuvarlak: sol %.2f sag %.2f (>= 0,52; eski 0,33-0,42)" % [ad, sol, sag])
	olc["patates"] = [snappedf(en_dusuk_sol, 0.01), snappedf(en_dusuk_tam, 0.01)]
	# atlas.json dikdortgenleri degismemis (patates_yenile.py ayni dikdortgenlerde yeniden cizer): bilinen boyutlar
	var beklenen := {"patates_2": [18, 20], "patates_3": [23, 24], "patates_4": [27, 28], "patates_5": [31, 29], "patates_6": [34, 30], "patates_7": [37, 30], "patates_8": [40, 30], "patates_9": [43, 30], "patates_10": [46, 30], "patates_11": [48, 30]}
	for ad in beklenen:
		var r: Array = tez[1][ad]
		check(int(r[2]) == beklenen[ad][0] and int(r[3]) == beklenen[ad][1], "%s boyutu degismemis (%dx%d)" % [ad, int(r[2]), int(r[3])])

func run() -> void:
	g = load("res://scripts/platform_game.gd").new()
	g.storage.path = "res://artifacts/et-patates-doku.json"
	g.storage.values = {}
	root.add_child(g)
	g.set_process(false)
	g.j_MUTED = true
	serit_testi()
	patates_testi()
	print("OLCUM ", JSON.stringify(olc))
	for f in failures: push_error(f)
	print("ET PATATES DOKU ", JSON.stringify({"checks": checks, "failures": failures}))
	g.free()
	quit(0 if failures.is_empty() else 1)
