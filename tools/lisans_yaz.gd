# Godot motorunun lisans / telif bildirimini düz metin olarak yazar (dağıtım paketine eklenir).
# Neden: Godot (MIT) ve içindeki üçüncü taraf bileşenler, ikili dağıtımda lisans metninin yanında bulunmasını ister.
# Metinler motorun KENDİSİNDEN okunur (Engine.get_license_text / get_license_info / get_copyright_info); elle yazılmaz.
#
#   godot --headless --path . --script tools/lisans_yaz.gd -- --cikti THIRD_PARTY_NOTICES.txt           (kısa: oyun + Godot MIT metni)
#   godot --headless --path . --script tools/lisans_yaz.gd -- --cikti exports/LICENSES-FULL.txt --tam    (uzun: tüm üçüncü taraf lisans metinleri)
extends SceneTree

func arg(a: String, v: String = "") -> String:
	var u := OS.get_cmdline_user_args()
	var i := u.find(a)
	return u[i + 1] if i >= 0 and i + 1 < u.size() else v

func _initialize() -> void:
	call_deferred("calis")

func calis() -> void:
	var cikti := arg("--cikti", "THIRD_PARTY_NOTICES.txt")
	var tam := "--tam" in OS.get_cmdline_user_args()
	var s := ""
	s += "THIRD-PARTY NOTICES / ÜÇÜNCÜ TARAF BİLDİRİMLERİ\n"
	s += "My Father's Kebab Shop (Babamın Dönercisi)\n"
	s += "==================================================\n\n"
	s += "This game is built with the Godot Engine (https://godotengine.org), version %s,\n" % Engine.get_version_info().get("string", "?")
	s += "which is distributed under the MIT license reproduced below.\n"
	s += "Bu oyun Godot Engine ile yapılmıştır; aşağıdaki MIT lisansı geçerlidir.\n\n"
	s += "--------------------------------------------------\n"
	s += "GODOT ENGINE LICENSE (MIT)\n"
	s += "--------------------------------------------------\n\n"
	s += Engine.get_license_text().strip_edges() + "\n\n"
	if tam:
		s += "--------------------------------------------------\n"
		s += "THIRD-PARTY COMPONENTS BUNDLED WITH THE GODOT ENGINE\n"
		s += "--------------------------------------------------\n\n"
		for parca: Dictionary in Engine.get_copyright_info():
			s += "## %s\n" % str(parca.get("name", "?"))
			for p: Dictionary in parca.get("parts", []):
				for dosya in p.get("files", []):
					s += "  Files: %s\n" % str(dosya)
				for tel in p.get("copyright", []):
					s += "  Copyright: %s\n" % str(tel)
				s += "  License: %s\n" % str(p.get("license", "?"))
			s += "\n"
		s += "--------------------------------------------------\n"
		s += "LICENSE TEXTS\n"
		s += "--------------------------------------------------\n\n"
		var bilgi := Engine.get_license_info()
		var adlar: Array = bilgi.keys()
		adlar.sort()
		for ad in adlar:
			s += "### %s\n\n%s\n\n" % [str(ad), str(bilgi[ad]).strip_edges()]
	else:
		s += "Full third-party component notices ship with release packages (LICENSES-FULL.txt).\n"
		s += "Tam üçüncü taraf bileşen bildirimleri yayın paketleriyle birlikte verilir (LICENSES-FULL.txt).\n\n"
		s += "--------------------------------------------------\n"
		s += "GAME ASSETS / OYUN VARLIKLARI\n"
		s += "--------------------------------------------------\n\n"
		s += "Artwork, code and text: the game's own. Audio files under assets/audio/: provenance and license\n"
		s += "must be confirmed by the publisher before release (see YAYIN.md section 4).\n"
		s += "Çizimler, kod ve metinler oyunun kendisine aittir. assets/audio/ altındaki ses dosyalarının kaynağı ve\n"
		s += "lisansı yayından önce yayıncı tarafından doğrulanmalıdır (YAYIN.md bölüm 4).\n"
	s += pixelfx_bildirimi()
	var f := FileAccess.open(ProjectSettings.globalize_path(cikti) if cikti.begins_with("res://") else cikti, FileAccess.WRITE)
	if f == null:
		print("HATA: yazılamadı: ", cikti)
		quit(1)
		return
	f.store_string(s)
	f.close()
	print("LISANS bildirimi yazildi: ", cikti, " (", s.length(), " karakter, ", "tam" if tam else "kisa", ")")
	quit(0)

# 25. tur: altin toplama patlamasi ve konfeti efektleri pixelfx'ten (MIT) pisirilmis karelerdir (assets/remake/pixelfx, tools/pixelfx_pisir.py)
func pixelfx_bildirimi() -> String:
	var t := ""
	t += "\n--------------------------------------------------\n"
	t += "PIXEL ART EFFECTS / PIKSEL SANAT EFEKTLERI (pixelfx)\n"
	t += "--------------------------------------------------\n\n"
	t += "The reward effects (gold collect burst, confetti) are frames baked from pixelfx (https://github.com/patch-gg/pixelfx),\n"
	t += "MIT License, Copyright (c) 2026 Patch, Copyright (c) 2026 Hugo Duprez. Parts of pixelfx adapt Sprite Fusion's open-source\n"
	t += "pixel art VFX (https://www.spritefusion.com/pixel-art-vfx), MIT License, Copyright (c) 2026 Hugo Duprez.\n"
	t += "Odul efektleri (altin toplama patlamasi, konfeti) pixelfx'ten pisirilmis karelerdir; MIT lisansi asagidadir.\n\n"
	t += "MIT License\n\n"
	t += "Copyright (c) 2026 Patch\n"
	t += "Copyright (c) 2026 Hugo Duprez\n\n"
	t += "Permission is hereby granted, free of charge, to any person obtaining a copy\n"
	t += "of this software and associated documentation files (the \"Software\"), to deal\n"
	t += "in the Software without restriction, including without limitation the rights\n"
	t += "to use, copy, modify, merge, publish, distribute, sublicense, and/or sell\n"
	t += "copies of the Software, and to permit persons to whom the Software is\n"
	t += "furnished to do so, subject to the following conditions:\n\n"
	t += "The above copyright notice and this permission notice shall be included in all\n"
	t += "copies or substantial portions of the Software.\n\n"
	t += "THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR\n"
	t += "IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,\n"
	t += "FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE\n"
	t += "AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER\n"
	t += "LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,\n"
	t += "OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE\n"
	t += "SOFTWARE.\n"
	return t
