#!/bin/sh
# Tum testler: ayristirma + tabanin mantik testleri + gercek kare dongusu + gorsel testler (GPU).
# Kullanim (proje kokunden): sh tests/hepsi.sh   -> her test icin bir satir, sonda "HEPSI GECTI" ya da "KALAN: ..." (cikis 1)
#   GODOT=/godot/yolu            Godot 4.7.2 (varsayilan: yazarin Windows yolu; yoksa PATH'teki godot)
#   LOG_KLASORU=/kayit/klasoru   her testin ham ciktisi (varsayilan: bu kosuya ozel gecici klasor; onceki kosunun kayitlari karismaz)
# Linux'ta ekran yoksa gorsel testler xvfb-run ile sanal ekranda kosar (xvfb-run kuruluysa).
GODOT="${GODOT:-/c/Users/uchih/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
[ -x "$GODOT" ] || { command -v godot > /dev/null 2>&1 && GODOT="godot"; }
LOG="${LOG_KLASORU:-$(mktemp -d 2> /dev/null || echo "${TMPDIR:-/tmp}/hepsi_$$")}"
mkdir -p "$LOG"
echo "kayit klasoru: $LOG"
kalan=""
# her test icin saniye siniri (TEST_ZAMAN_ASIMI ile degisir). Varsayilan 900: eski 300 sn yavas / paylasimli makinede yazi_tasma(es / pt) testlerini yarida kesiyordu (cikis 124)
ZAMAN_ASIMI="${TEST_ZAMAN_ASIMI:-900}"

# degerlendir AD KOD: bir testin sonucunu yazar, basarisizsa 'kalan'a ekler. Cikis kodu 0 olsa bile (a) "SCRIPT ERROR" ya da (b) motor basligindan
# baska HICBIR cikti yoksa (test hic calismamis / --quit-after ile erken bitmis olabilir) basarisiz sayilir: eski surum bunlari gecmis sayiyordu.
degerlendir() {
	ad="$1"; kod="$2"
	if [ "$kod" -ne 0 ]; then kalan="$kalan $ad"; echo "KALDI  $ad (cikis $kod)"
	elif grep -q "SCRIPT ERROR" "$LOG/$ad.log"; then kalan="$kalan $ad(hata)"; echo "HATA   $ad (SCRIPT ERROR)"
	elif [ -z "$(grep -v -e '^Godot Engine' -e '^[[:space:]]*$' -e '^WARNING' -e '^[[:space:]]*at:' "$LOG/$ad.log")" ]; then kalan="$kalan $ad(cikti-yok)"; echo "CIKTI YOK  $ad (test hic calismamis olabilir)"
	else echo "ok     $ad"; fi
}
# kos AD [godot argumanlari...]: bir testi kosar ve degerlendirir
kos() {
	ad="$1"; shift
	timeout "$ZAMAN_ASIMI" "$GODOT" "$@" > "$LOG/$ad.log" 2>&1
	degerlendir "$ad" $?
}
# gorsel testler: ekran yoksa (Linux / CI) sanal ekranda
kos_gpu() {
	ad="$1"; shift
	if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ] && [ "$(uname -s)" = "Linux" ] && command -v xvfb-run > /dev/null 2>&1; then
		timeout "$ZAMAN_ASIMI" xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" "$@" > "$LOG/$ad.log" 2>&1
		degerlendir "$ad" $?
	else kos "$ad" "$@"; fi
}

# acilis_uretim: baslik sahnesi / dugme / logo resimleri KODDAN uretilir (art/acilis_taslak/sahne_ciz.py); depodaki resimler koddan sapmasin.
# python3 + numpy + Pillow yoksa atlanir (yalniz bilgi satiri). Ayni kod her kosuda bayt bayt ayni resmi uretir.
if command -v python3 > /dev/null 2>&1 && python3 -c "import numpy, PIL" > /dev/null 2>&1; then
	rm -rf "$LOG/acilis_uretim"
	if python3 art/acilis_taslak/sahne_ciz.py "$LOG/acilis_uretim" > "$LOG/acilis_uretim.log" 2>&1 \
	   && for f in arka.png dugme.png aion.png aion_hale.png aion_parilti.png acilis.json; do cmp -s "$LOG/acilis_uretim/$f" "assets/remake/acilis/$f" || { echo "fark: $f" >> "$LOG/acilis_uretim.log"; false; }; done; then
		echo "ok     acilis_uretim"
	else kalan="$kalan acilis_uretim"; echo "KALDI  acilis_uretim (depodaki resimler koddan uretilenle ayni degil: python3 art/acilis_taslak/sahne_ciz.py calistirip commit'le)"; fi
else echo "atlandi acilis_uretim (python3 / numpy / Pillow yok)"; fi
# kabuk testleri ayarlari res://artifacts/platform-settings.cfg dosyasinda paylasir: onceki bir kosudan (ya da elle denemeden) kalan
# "dogrudan dokunma kapali" gibi bir ayar sonraki testleri sessizce bozmasin
rm -f artifacts/platform-settings.cfg
if sh tests/kontrol.sh > "$LOG/kontrol.log" 2>&1; then echo "ok     kontrol"; else kalan="$kalan kontrol"; echo "KALDI  kontrol"; fi
for t in order_flow cutting module_services stations counter_input ingredient_input bread_preparation \
         economy mouse_slicing platform_input runtime_state module_snapshot regression mouse_knife \
         bahis_input akilli_hedef kapanis dil_cift toplu_siparis eksik_teslim dev_panel kademe_doldurma yardimci_el gelis_ritmi fare_akisi sure_sonu cila ceviri_tarama cop_kutusu dayi_kol pixelfx_hd gun_ortasi_cikis bahis_hedef fritoz_katman ice_aktarma tarif ucan_patates fritoze_koy haptik web_ortam tezgah_yerlesim kesme_efekt modal_fx ret_fx icra sube_ekonomi sehir_kural hikaye dokunma_yakala ilk_dil kayit_yedek soak bildirim_kart yukseltme_karti_yeri depo_ikon ses_cesit firari firari_giris prolog_kagit seri acele tanisma elestirmen itibar elde_malzeme depo_tikla doner_alan sarimsak_kilit doner_kesme_fx dev_konsol ses_kanallari serbest_mod et_patates_doku acilis \
         geri_tusu ceza_yazisi kayit_tur kayit_tasi yuzer_yazi denetim_duzeltme smoke platform_smoke sprite_equivalence; do
	kos "$t" --headless --path . --script tests/$t.gd --quit-after 3000 -- --test
done
# gercek kare dongusu: motorun kendi _process'i + gercek girdi hatti (--fixed-fps: her kare tam 1/60 sn oyun zamani; ~30 sn)
kos gercek_kare --headless --fixed-fps 60 --path . --script tests/gercek_kare.gd --quit-after 20000 -- --test
# yazi tasmasi: her dil ayri calisir (her biri ~20 sn)
for d in tr en de fr es pt; do
	kos "yazi_tasma($d)" --headless --path . --script tests/yazi_tasma.gd --quit-after 3000 -- --test --dil $d
done
for t in counter_design_visual economy_visual mouse_slicing_visual order_flow_visual stations_visual \
         platform_visual ingredient_input_visual ucan_patates_visual fritoze_koy_visual patates_tahtasi_visual kesme_efekt_visual doner_kesme_visual sokak_doner_visual modal_fx_visual ret_fx_visual pixelfx_hd_visual cutting_visual depo_ikon_visual ogretici_karartma_visual firari_visual acilis_gorsel; do
	kos_gpu "$t" --path . --script tests/$t.gd --quit-after 3000 -- --test --gpu-test
done
# testler validation/ altindaki sonuc / goruntu dosyalarini yeniden yazar: kosudan once degisikligi geri al, AMA kasitli guncellenen
# module-snapshot taban dosyasina dokunma (eski surum "git checkout -- validation/" ile bekleyen taban guncellemesini siliyordu)
for f in $(git ls-files -m validation 2> /dev/null); do
	[ "$f" = "validation/module-snapshot-baseline.json" ] || git checkout -q -- "$f" 2> /dev/null
done
if [ -z "$kalan" ]; then echo "HEPSI GECTI"; else echo "KALAN:$kalan"; exit 1; fi
