#!/bin/sh
# Tum testler: ayristirma + tabanin mantik testleri + gorsel testler (GPU).
# Kullanim (proje kokunden): sh tests/hepsi.sh   -> sonda "HEPSI GECTI" ya da kalanlar
GODOT="${GODOT:-/c/Users/uchih/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
kalan=""
# kabuk testleri ayarlari res://artifacts/platform-settings.cfg dosyasinda paylasir: onceki bir kosudan (ya da elle denemeden) kalan
# "dogrudan dokunma kapali" gibi bir ayar sonraki testleri sessizce bozmasin
rm -f artifacts/platform-settings.cfg
sh tests/kontrol.sh >/dev/null || kalan="$kalan kontrol"
for t in order_flow cutting module_services stations counter_input ingredient_input bread_preparation \
         economy mouse_slicing platform_input runtime_state module_snapshot regression mouse_knife \
         bahis_input akilli_hedef kapanis dil_cift toplu_siparis eksik_teslim dev_panel tek_tik fare_akisi sure_sonu cila ceviri_tarama cop_kutusu gun_ici_kayit bahis_hedef fritoz_katman ice_aktarma tarif ucan_patates fritoze_koy haptik web_ortam tezgah_yerlesim kesme_efekt modal_fx ret_fx icra sube_ekonomi sehir_kural hikaye dokunma_yakala ilk_dil kayit_yedek soak bildirim_kart seri acele tanisma elestirmen itibar elde_malzeme depo_tikla doner_alan sarimsak_kilit doner_kesme_fx dev_konsol ses_kanallari; do
	timeout 300 "$GODOT" --headless --path . --script tests/$t.gd --quit-after 3000 -- --test >/tmp/t_$t.log 2>&1 || kalan="$kalan $t"
	grep -q "SCRIPT ERROR" /tmp/t_$t.log && kalan="$kalan $t(hata)"
done
# yazi tasmasi: her dil ayri calisir (her biri ~20 sn)
for d in tr en de fr es pt; do
	timeout 300 "$GODOT" --headless --path . --script tests/yazi_tasma.gd --quit-after 3000 -- --test --dil $d >/tmp/t_yazi_$d.log 2>&1 || kalan="$kalan yazi_tasma($d)"
	grep -q "SCRIPT ERROR" /tmp/t_yazi_$d.log && kalan="$kalan yazi_tasma($d)(hata)"
done
for t in counter_design_visual economy_visual mouse_slicing_visual order_flow_visual stations_visual \
         platform_visual ingredient_input_visual ucan_patates_visual fritoze_koy_visual patates_tahtasi_visual kesme_efekt_visual doner_kesme_visual modal_fx_visual ret_fx_visual; do
	timeout 300 "$GODOT" --path . --script tests/$t.gd --quit-after 3000 -- --test --gpu-test >/tmp/t_$t.log 2>&1 || kalan="$kalan $t"
	grep -q "SCRIPT ERROR" /tmp/t_$t.log && kalan="$kalan $t(hata)"
done
git checkout -q -- validation/ 2>/dev/null
if [ -z "$kalan" ]; then echo "HEPSI GECTI"; else echo "KALAN:$kalan"; exit 1; fi
