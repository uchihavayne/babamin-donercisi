# KAYIT YEDEGI (birlesik surum, 13. tur, yayin oncesi): her yazmadan once onceki saglam kayit "<yol>.bak" olur; ana kayit
# bozulursa son saglam yedekten donulur; bozuk dosya yedegin ustune kopyalanmaz; ana kayit hic yoksa yedek canlanmaz.
#   godot --headless --path . --script tests/kayit_yedek.gd --quit-after 3000 -- --test
extends SceneTree
const Depo = preload("res://scripts/save_store.gd")
const YOL := "res://artifacts/kayit-yedek-test.json"
var checks := 0
var failures: Array[String] = []

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)

func sil() -> void:
	for ek in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(YOL + ek): DirAccess.remove_absolute(ProjectSettings.globalize_path(YOL + ek))

func yaz(yol: String, metin: String) -> void:
	var f := FileAccess.open(yol, FileAccess.WRITE)
	f.store_string(metin)
	f.close()

func depo() -> RefCounted:
	var d: RefCounted = Depo.new()
	return d

func ac() -> RefCounted:
	var d: RefCounted = Depo.new()
	d.path = YOL
	d.values = {}
	# _init varsayilan yolu okumus olabilir; testte yolu degistirip yeniden oku
	d._init()
	return d

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	# 1) iki yazma: yedek bir onceki sagliam kaydi tutar
	sil()
	var d: RefCounted = Depo.new()
	d.path = YOL
	d.setItem("a", 1)
	check(not FileAccess.file_exists(YOL + ".bak"), "the first write has no previous record, so no backup")
	d.setItem("a", 2)
	check(FileAccess.file_exists(YOL + ".bak"), "the second write leaves a backup of the first")
	var yedek: Variant = JSON.parse_string(FileAccess.get_file_as_string(YOL + ".bak"))
	var ana: Variant = JSON.parse_string(FileAccess.get_file_as_string(YOL))
	check(yedek is Dictionary and int(yedek.get("a", -1)) == 1 and ana is Dictionary and int(ana.get("a", -1)) == 2, "backup holds the previous good state, main the latest (%s / %s)" % [str(yedek), str(ana)])
	# 2) ana kayit saglamken kurtarma yok
	d = ac()
	check(int(d.values.get("a", -1)) == 2 and not d.kurtarildi and d.last_error == OK, "a good main record loads normally, no recovery")
	# 3) ana kayit bozuk: yedekten donulur
	yaz(YOL, "{\"a\": 3, \"bozuk")
	d = ac()
	check(d.kurtarildi and int(d.values.get("a", -1)) == 1 and d.last_error == OK, "a corrupt main record is replaced by the last good backup (%s)" % str(d.values))
	# 4) kurtarmadan sonra ilk yazma yedegin ustune BOZUK dosyayi kopyalamaz
	d.setItem("b", 5)
	var yedek2: Variant = JSON.parse_string(FileAccess.get_file_as_string(YOL + ".bak"))
	check(yedek2 is Dictionary and int(yedek2.get("a", -1)) == 1 and not yedek2.has("b"), "the first write after recovery does not overwrite the backup with the corrupt file (%s)" % str(yedek2))
	var ana2: Variant = JSON.parse_string(FileAccess.get_file_as_string(YOL))
	check(ana2 is Dictionary and int(ana2.get("a", -1)) == 1 and int(ana2.get("b", -1)) == 5, "after recovery the main record is whole again (%s)" % str(ana2))
	# 4b) kurtarmadan sonra yedek yeniden canlanir: ikinci yazma yedege "onceki saglam" (b=5) koyar
	d.setItem("c", 6)
	var yedek3: Variant = JSON.parse_string(FileAccess.get_file_as_string(YOL + ".bak"))
	check(yedek3 is Dictionary and int(yedek3.get("b", -1)) == 5 and not yedek3.has("c"), "after recovery the backup follows the writes again (%s)" % str(yedek3))
	# 5) ikisi de bozuk: bos + hata
	yaz(YOL, "xx")
	yaz(YOL + ".bak", "yy")
	d = ac()
	check(d.values.is_empty() and d.last_error == ERR_FILE_CORRUPT and not d.kurtarildi, "both corrupt: empty store and an error, as before")
	# 6) ana kayit hic yok (kullanici sildi): yedek canlanmaz
	sil()
	yaz(YOL + ".bak", "{\"a\": 9}")
	d = ac()
	check(d.values.is_empty() and not d.kurtarildi, "no main record at all: the backup is not resurrected")
	# 7) bozuk ana kayit + yedek bozuk degil ama sozluk degil (dizi): yedek sayilmaz
	yaz(YOL, "{kirik")
	yaz(YOL + ".bak", "[1, 2, 3]")
	d = ac()
	check(d.values.is_empty() and d.last_error == ERR_FILE_CORRUPT, "a backup that is not a dictionary is not accepted")
	sil()
	print("KAYIT YEDEK ", JSON.stringify({"checks": checks, "failures": failures}))
	quit(0 if failures.is_empty() else 1)
