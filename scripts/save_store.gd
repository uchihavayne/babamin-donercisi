extends RefCounted
var path: String = "user://records.json"
var values: Dictionary = {}
var last_error: Error = OK

# Yedek (BIRLESIK 13. tur, yayin oncesi): her yazmadan once onceki SAGLAM kayit "<yol>.bak" olarak saklanir. Ana kayit okunamazsa
# (kesinti / depolama bozulmasi) son saglam yedekten donulur; ilerleme tamamen kaybolmaz. kurtarildi = yedekten okundu.
var kurtarildi := false
var disk_saglam := true   # diskteki ana kayit bizim yazdigimiz / okuyabildigimiz saglam kayit mi (bozuk dosya yedegin ustune kopyalanmaz)

static func _oku(yol: String) -> Variant:
	if not FileAccess.file_exists(yol): return null
	# 21. tur (kara kutu K-KAYIT): JSON.parse_string bozuk dosyada motor konsoluna "ERROR: Parse JSON failed" yazar (oyun toparlanir ama gunluk
	# dosyasi ve konsol hata dolar). JSON.new().parse() ayni sonucu sessizce verir.
	var ayrac := JSON.new()
	if ayrac.parse(FileAccess.get_file_as_string(yol)) != OK: return null
	return ayrac.data if ayrac.data is Dictionary else null

func _init() -> void:
	if path == "user://records.json" and (OS.has_feature("gold_demo") or "--gold-demo" in OS.get_cmdline_user_args()):
		path = "user://demo_records.json"
	# Gold+ has its own save directory. Never auto-import a previous edition.
	last_error = OK
	disk_saglam = true
	kurtarildi = false
	# If interruption removed the destination while replacing it, .tmp and .bak
	# identify an interrupted save. A lone backup is not an active save.
	if FileAccess.file_exists(path) or (FileAccess.file_exists(path + ".tmp") and FileAccess.file_exists(path + ".bak")):
		var parsed: Variant = _oku(path)
		if parsed is Dictionary: values = parsed
		else:
			disk_saglam = false
			var yedek: Variant = _oku(path + ".bak")
			if yedek is Dictionary:
				values = yedek
				kurtarildi = true
			else: last_error = ERR_FILE_CORRUPT

# BIRLESIK SURUM: kayit klasoru ayri (project.godot custom_user_dir), remake ve
# kebap-shop ayni "My Father's Kebab Shop" klasorunu paylasiyor. Ilk acilista
# oradaki kayit ve cihaz ayarlari SALT OKUNUR kopyalanir; eski klasore yazilmaz.
static func eski_kaydi_tasi() -> void:
	if "--test" in OS.get_cmdline_user_args(): return
	tasi_klasorden(OS.get_data_dir(), "user://")

# 21. tur (bagimsiz denetim C-06): Godot'un kullanici klasoru Windows / macOS'ta ".../Godot/app_userdata", Linux'ta ".../godot/app_userdata"
# (kucuk harf). Eskiden yalniz "Godot" denendigi icin Linux'ta (Steam Deck dahil) eski surumun kaydi hic bulunmazdi. Iki yazim da denenir.
static func eski_klasor_adaylari(veri_klasoru: String) -> Array[String]:
	var sonuc: Array[String] = []
	for kok in ["Godot", "godot"]:
		var yol: String = veri_klasoru.path_join(kok + "/app_userdata/My Father's Kebab Shop")
		if not yol in sonuc: sonuc.append(yol)
	return sonuc

# veri_klasoru altindaki eski klasorden hedef_klasor'e kopyalar; hedefte olan dosyaya dokunmaz. Doner: tasinan dosya sayisi.
static func tasi_klasorden(veri_klasoru: String, hedef_klasor: String) -> int:
	var tasinan := 0
	for ad in ["records.json", "device_settings.cfg"]:
		var hedef: String = hedef_klasor.path_join(ad)
		if FileAccess.file_exists(hedef): continue
		for eski in eski_klasor_adaylari(veri_klasoru):
			var kaynak: String = eski.path_join(ad)
			if not FileAccess.file_exists(kaynak): continue
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(hedef_klasor))
			if DirAccess.copy_absolute(kaynak, ProjectSettings.globalize_path(hedef)) == OK: tasinan += 1
			break
	return tasinan

func getItem(key: Variant) -> Variant:
	return values.get(str(key))

func setItem(key: Variant, value: Variant) -> Variant:
	var k := str(key)
	var existed := values.has(k)
	var previous: Variant = values.get(k)
	values[k] = value
	flush()
	if last_error != OK:
		if existed: values[k] = previous
		else: values.erase(k)
	return null

func removeItem(key: Variant) -> Variant:
	var k := str(key)
	var previous: Variant = values.get(k)
	if not values.erase(k): return null
	flush()
	if last_error != OK: values[k] = previous
	return null

# All writes use a fresh destination. A full disk can fail on flush/close,
# so compare the entire on-disk text before touching either healthy copy.
func _write_string(file: FileAccess, payload: String) -> bool:
	return file.store_string(payload)

func _verified_write(target: String, payload: String) -> Error:
	var file := FileAccess.open(target, FileAccess.WRITE)
	if file == null: return FileAccess.get_open_error()
	var written := _write_string(file, payload)
	file.flush()
	var err := file.get_error()
	file.close()
	if err != OK: return err
	if not written or FileAccess.get_file_as_string(target) != payload:
		return ERR_FILE_CANT_WRITE
	return OK

func _replace(src: String, dest: String) -> Error:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(src), ProjectSettings.globalize_path(dest))

func flush() -> void:
	var payload := JSON.stringify(values)
	last_error = _verified_write(path + ".tmp", payload)
	if last_error != OK: return
	if disk_saglam and FileAccess.file_exists(path):
		# Read and parse the source before promoting it to last good backup.
		# An illegible file must never overwrite a previously working backup.
		var previous := FileAccess.get_file_as_string(path)
		var check := JSON.new()
		if check.parse(previous) != OK or not check.data is Dictionary:
			last_error = ERR_FILE_CORRUPT
			return
		last_error = _verified_write(path + ".bak.tmp", previous)
		if last_error != OK: return
		last_error = _replace(path + ".bak.tmp", path + ".bak")
		if last_error != OK: return
	last_error = _replace(path + ".tmp", path)
	if last_error == OK: disk_saglam = true
