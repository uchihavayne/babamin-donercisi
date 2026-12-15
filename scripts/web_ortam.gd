# Tarayicida (Web disa aktarimi) calisirken ortam bilgisi.
# Masaustu ve yerel mobil derlemelerde her sey "false" doner, JavaScriptBridge'e hic dokunulmaz.
# Neden: Godot'ta OS.has_feature("mobile") yalniz yerel Android / iOS'ta dogrudur; telefondaki TARAYICIDA
# false kalir. Bu yuzden oyun telefon tarayicisinda masaustu gibi (fare imleci, kucuk dugmeler, 60 FPS) acilirdi.
extends RefCounted

# Web disa aktarimi mi (tarayicida mi calisiyoruz)?
static func web() -> bool:
	return OS.has_feature("web")

# Birincil girdi parmak mi (telefon / tablet tarayicisi)? CSS "pointer: coarse" + en az bir dokunma noktasi.
# Dokunmatik ekranli dizustu bilgisayarlarin birincil girdisi fare / izleme dokunmatigi oldugundan "fine" doner:
# onlar masaustu kipinde acilir, ilk parmak dokunusunda oyun zaten dokunmatik kipe gecer (device_input.handle).
static func dokunmatik() -> bool:
	if not web(): return false
	var sonuc: Variant = JavaScriptBridge.eval("(window.matchMedia && window.matchMedia('(pointer: coarse)').matches && (navigator.maxTouchPoints || 0) > 0) ? 1 : 0", true)
	return int(sonuc if sonuc != null else 0) == 1

# Masaustunde calistirilabilir dosyanin yaninda "dev.txt" var mi? (macOS: .app paketinin yaninda da aranir.) yurutulebilir bos ise gercek yol (test icin verilebilir).
static func dev_isaret_var(yurutulebilir: String = "") -> bool:
	var yol: String = yurutulebilir if yurutulebilir != "" else OS.get_executable_path()
	var klasor := yol.get_base_dir()
	var adaylar: Array[String] = [klasor.path_join("dev.txt")]
	if klasor.ends_with(".app/Contents/MacOS"):
		adaylar.append(klasor.get_base_dir().get_base_dir().get_base_dir().path_join("dev.txt"))
	for a in adaylar:
		if FileAccess.file_exists(a): return true
	return false

# Gelistirici paneli (T tusu / ekranda "DEV" dugmesi) isteniyor mu? Yayin derlemesinde kapali; acmak icin:
#  - tarayicida adres cubugunda ?dev=1 (tarayici bunu hatirlar; ?dev=0 kapatir) ya da sayfada window.DONER_DEV = true
#    (tools/web_derle.sh --tek --dev ile uretilen babamin-donercisi-dev.html bunu kendisi koyar),
#  - masaustunde --dev komut satiri secenegi ya da calistirilabilir dosyanin yaninda "dev.txt" (22. tur: komut satiri gerekmeden cift tikla ac;
#    macOS'ta .app paketinin yaninda; paketle.sh ayri "-DEV" arsivleri uretir, yayin paketlerinde bu dosya YOK),
#  - editorden / debug derlemede zaten acik.
static func dev_istek(yurutulebilir: String = "") -> bool:   # yurutulebilir: yalniz testler icin (bos = gercek calistirilabilir dosya)
	if not web(): return "--dev" in OS.get_cmdline_user_args() or dev_isaret_var(yurutulebilir)
	var sonuc: Variant = JavaScriptBridge.eval("(function () { try { if (window.DONER_DEV === true) return 1; var p = new URLSearchParams(location.search).get('dev'); if (p === '1') { try { localStorage.setItem('doner_dev', '1'); } catch (e) {} return 1; } if (p === '0') { try { localStorage.removeItem('doner_dev'); } catch (e) {} return 0; } return localStorage.getItem('doner_dev') === '1' ? 1 : 0; } catch (e) { return 0; } })()", true)
	return int(sonuc if sonuc != null else 0) == 1

# AION acilis ekrani kapali mi? Tarayicida ?acilis=0 (QA / gomulu sayfa), masaustunde --acilissiz ya da ACILIS=0 ortam degiskeni
# (kalite kapisi / otomatik tarayici betikleri: tiklamalar dogrudan BASLA'ya ulassin). Varsayilan: acik.
static func acilis_kapali() -> bool:
	if not web(): return "--acilissiz" in OS.get_cmdline_user_args() or OS.get_environment("ACILIS") == "0"
	var sonuc: Variant = JavaScriptBridge.eval("(function () { try { return new URLSearchParams(location.search).get('acilis') === '0' ? 1 : 0; } catch (e) { return 0; } })()", true)
	return int(sonuc if sonuc != null else 0) == 1

# Tarayicida ilk acilis dili: adres cubugundaki ?dil=xx parametresi (gomulu sayfa dili sabitlemek icin), yoksa tarayici dili.
# Iki harfli kucuk harf kod doner ("tr", "en"...), web degilse "". Gecerli dil mi diye bakmak cagirana aittir.
static func dil() -> String:
	if not web(): return ""
	var sonuc: Variant = JavaScriptBridge.eval("(function () { var d = ''; try { d = new URLSearchParams(location.search).get('dil') || ''; } catch (e) {} if (!d) d = (navigator.languages && navigator.languages[0]) || navigator.language || ''; return String(d).toLowerCase().slice(0, 2); })()", true)
	return str(sonuc) if sonuc != null else ""
