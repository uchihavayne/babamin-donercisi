# ESKI KAYIT TASIMA (birlesik surum, 21. tur, bagimsiz denetim C-06): Linux'ta Godot kullanici klasoru kucuk harfli "godot"; eski kod
# yalniz "Godot" ariyordu, bu yuzden eski surumun kaydi Linux'ta (Steam Deck dahil) hic bulunmuyordu.
#   godot --headless --path . --script tests/kayit_tasi.gd --quit-after 3000 -- --test
extends SceneTree
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func yaz(yol: String, metin: String) -> void:
	DirAccess.make_dir_recursive_absolute(yol.get_base_dir())
	var f := FileAccess.open(yol, FileAccess.WRITE)
	f.store_string(metin)
	f.close()

func oku(yol: String) -> String:
	if not FileAccess.file_exists(yol): return ""
	return FileAccess.get_file_as_string(yol)

func temizle(klasor: String) -> void:
	if not DirAccess.dir_exists_absolute(klasor): return
	for dosya in DirAccess.get_files_at(klasor): DirAccess.remove_absolute(klasor.path_join(dosya))
	for alt in DirAccess.get_directories_at(klasor):
		temizle(klasor.path_join(alt))
		DirAccess.remove_absolute(klasor.path_join(alt))

func run() -> void:
	var taban := ProjectSettings.globalize_path("res://artifacts/kayit_tasi")
	temizle(taban)
	var ad: Array[String] = Store.eski_klasor_adaylari("/x")
	check(ad.size() == 2 and "/x/Godot/app_userdata/My Father's Kebab Shop" in ad and "/x/godot/app_userdata/My Father's Kebab Shop" in ad, "adaylar: Godot ve godot yazimi (%s)" % [ad])
	# Linux yazimi (kucuk harf): bulunur ve tasinir
	var veri := taban.path_join("linux_veri")
	yaz(veri.path_join("godot/app_userdata/My Father's Kebab Shop/records.json"), "{\"day\":7}")
	yaz(veri.path_join("godot/app_userdata/My Father's Kebab Shop/device_settings.cfg"), "[a]\nb=1\n")
	var hedef := taban.path_join("hedef_linux")
	check(Store.tasi_klasorden(veri, hedef) == 2, "kucuk harfli godot klasorunden iki dosya tasinir")
	check(oku(hedef.path_join("records.json")) == "{\"day\":7}", "records.json icerigi aynen tasindi")
	# ikinci cagri: hedefte olan dosyaya dokunmaz
	yaz(hedef.path_join("records.json"), "{\"day\":99}")
	check(Store.tasi_klasorden(veri, hedef) == 0 and oku(hedef.path_join("records.json")) == "{\"day\":99}", "var olan hedef kaydi ezilmez")
	# Windows / macOS yazimi (buyuk harf)
	var veri2 := taban.path_join("win_veri")
	yaz(veri2.path_join("Godot/app_userdata/My Father's Kebab Shop/records.json"), "{\"day\":3}")
	var hedef2 := taban.path_join("hedef_win")
	check(Store.tasi_klasorden(veri2, hedef2) == 1 and oku(hedef2.path_join("records.json")) == "{\"day\":3}", "buyuk harfli Godot klasorunden tasinir")
	# hicbiri yok
	check(Store.tasi_klasorden(taban.path_join("bos_veri"), taban.path_join("hedef_bos")) == 0, "eski klasor yoksa sessizce 0")
	temizle(taban)
	print("KAYIT TASI ", checks, " kontrol, ", failures.size(), " hata")
	for f in failures: print("  HATA: ", f)
	quit(0 if failures.is_empty() else 1)
