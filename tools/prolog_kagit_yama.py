#!/usr/bin/env python3
"""prolog_kagit_yama.py: prolog 4. sahnenin icra kagidi (atlas parcasi `p4_kagit`) duzeltmesi (27. tur, "her detayina kadar bak").

Sorun (ilk oyunun ilk ekranlarindan biri): "TOPLAM BORC" etiketi (6 px) + buyuk tutar "$5.000.000" (olcek 2 = 14 px) = 20 px, ama kutunun ici 18 px'ti;
rakamlarin alti kutunun alt kenarini kesiyordu. Ayrica kagidin ust satirindaki kurum adi (TR "ICRA VE IFLAS MUDURLUGU", EN "DEBT ENFORCEMENT OFFICE")
sol ustteki muhur karesinin ustune biniyordu.

Yama (atlas.json DEGISMEZ: parcanin dikdortgeni ve capasi ayni; yalniz iceride piksel degisir):
  1) kutu yukari 2 px, asagi 4 px buyur (ic 18 -> 24 px; pb y -10..12 -> -14..14); 9 dilimli: ust kenar + ic satir tekrari + alt kenar
  2) kutunun altindaki imza karalamasi (10 kucuk koyu cizgi) silinir (artik kutunun icine dusuyordu)
  3) muhur karesinin sagindaki kalin "konu" cubugu silinir: kurum adi muhurun SAGINDA iki satir olarak yazilir (kod: remake_gorsel.f_hdProDebt)

Kaynak model blender/models/prolog_hd.py `p4_kagit()` ayni geometriyle guncellendi; Blender bu ortamda yok, o yuzden atlas dogrudan yamalandi.
Tekrar calistirilabilir (zaten yamaliysa hicbir sey yapmaz).   python3 tools/prolog_kagit_yama.py [--kontrol]
"""
import json, sys
from PIL import Image

KREM = (248, 244, 232, 255)
KOYU_IMZA = (58, 58, 72, 255)
CUBUK = (107, 101, 88, 255)          # #6b6558 kalin konu cubugu
ATLAS = "assets/remake/prolog/atlas.png"
JSON = "assets/remake/prolog/atlas.json"

def main() -> int:
    kontrol = "--kontrol" in sys.argv
    A = json.load(open(JSON))
    x0, y0, w, h = [int(v) for v in A["parca"]["p4_kagit"][:4]]
    im = Image.open(ATLAS).convert("RGBA")
    px = im.load()
    def P(x, y): return px[x0 + x, y0 + y]
    def put(x, y, c): px[x0 + x, y0 + y] = c

    # dosya zaten yamali mi? eski kutunun ust kenari satir 97'de baslar; yamali kutu 93'te baslar
    ust_eski = P(100, 97)
    ust_yeni = P(100, 93)
    yamali = (ust_yeni == (188, 179, 161, 255)) and (P(100, 97) == (242, 238, 222, 255))
    if yamali:
        print("p4_kagit zaten yamali: degisiklik yok")
        return 0
    if kontrol:
        print("p4_kagit YAMALI DEGIL")
        return 1
    assert ust_eski == (188, 179, 161, 255), "beklenen eski kutu bulunamadi: %r" % (ust_eski,)

    KX0, KX1 = 45, 253                 # kutunun x araligi [45, 253)  (pb -54..50)
    # eski kutu satirlari: 97..140 (44 satir): ust kenar 97..100, ic 101..136, alt kenar 137..140
    ust = [[P(x, y) for x in range(KX0, KX1)] for y in range(97, 101)]
    ic = [P(x, 110) for x in range(KX0, KX1)]
    alt = [[P(x, y) for x in range(KX0, KX1)] for y in range(137, 141)]
    # imza karalamasini sil (kutu disinda kalan parcalar dahil): koyu imza rengindeki her piksel
    for y in range(h):
        for x in range(w):
            if P(x, y) == KOYU_IMZA: put(x, y, KREM)
    # eski kutuyu krem yap (ust / alt komsu gri cizgi kalintilari bu dikdortgenin disinda kalir)
    for y in range(97, 141):
        for x in range(KX0, KX1): put(x, y, KREM)
    # kalan komsu cizgi kenarlari (sol / sag kisa parcalar) korunur: yalniz kutu araligi dolduruldu
    # yeni kutu: satir 93..148 (56 satir): ust kenar 93..96, ic 97..144 (48), alt kenar 145..148
    y = 93
    for satir in ust:
        for i, c in enumerate(satir): put(KX0 + i, y, c)
        y += 1
    for _ in range(48):
        for i, c in enumerate(ic): put(KX0 + i, y, c)
        y += 1
    for satir in alt:
        for i, c in enumerate(satir): put(KX0 + i, y, c)
        y += 1
    assert y == 149
    # kalin konu cubugunu sil: pb x -42..14, y 40..45 -> sprite sutun 69..180, satir 31..40
    for yy in range(31, 41):
        for xx in range(69, 181):
            if P(xx, yy) == CUBUK: put(xx, yy, KREM)
    im.save(ATLAS)
    print("p4_kagit yamalandi")
    return 0

if __name__ == "__main__":
    sys.exit(main())
