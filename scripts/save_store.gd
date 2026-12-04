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
	eski_kaydi_tasi()
	if FileAccess.file_exists(path):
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
	values[str(key)] = value
	flush()
	return null

func removeItem(key: Variant) -> Variant:
	values.erase(str(key))
	flush()
	return null

func flush() -> void:
	# onceki saglam kayit yedek olur (yeni yazma yarida kalir ya da bozulursa donulecek nokta)
	if disk_saglam and FileAccess.file_exists(path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(path + ".bak"))
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		last_error = FileAccess.get_open_error()
		return
	file.store_string(JSON.stringify(values))
	file.close()
	last_error = DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))
	if last_error == OK: disk_saglam = true
