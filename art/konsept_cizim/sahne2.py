# -*- coding: utf-8 -*-
"""Oyun ekrani konsepti: ayni cizim diliyle (tam ekran, kagit kenari yok)."""
import sys
sys.path.insert(0, '/home/user/babamin-donercisi/art/konsept_cizim')
from cz import *
import arka, esya, sokak, ekran_a as A, ekran_b as B

S = Sahne(1920, 1080, temiz=True, lw=1.25, bg="#2a2038")

# --- duvarlar + pencere + musteriler
A.duvar_fayans(S, 170, 1750, 0, 660)
A.tas_sutun(S, 0, 182, 3, koyu_sag=True)
A.tas_sutun(S, 1738, 1920, 9, koyu_sag=False)
A.pencere_manzara(S)
KL = S.clip(rrect(A.WX0, A.WY0, A.WX1 - A.WX0, A.WY1 - A.WY0, 0))
A.kiz_bust(S, 800, 376, 1.15, KL)
A.teyze_bust(S, 1100, 380, 1.15, KL)
A.memur_bust(S, 1410, 376, 1.15, KL)
A.cam_yansima(S)
A.kepenk_ve_cerceve(S)
A.denizlik(S)
B.zil(S, 936, 518, 1.0)
B.bahsis_kavanozu(S, 1262, 520, 1.0)
B.raf(S, 372, 226, 186)
B.sarimsak(S, 330, 108, 6)
A.balon_set(S, 800, 220, 'kiz', .82, False, 1)
A.balon_set(S, 1100, 224, 'teyze', .55, False, 2)
A.balon_set(S, 1410, 220, 'memur', .30, True, 4)
with S.layer(box=(1480, 170, 260, 90), ws=1.6):
    S.text(1590, 226, 'ACELE!', 34, '#ff8a3a', '#5a1a0a', 1.8, rot=7, ls=1.5, weight='bold')

# --- tezgah
B.tezgah(S)
esya.isitici(S, 450, 338, 330)
esya.kilim(S, 510, 352, 56, 96)
esya.doner(S, 334, 668, 330, 96, 54)
B.tepsi(S, 520, 664, 140, 66, 'et', 1)
B.tepsi(S, 672, 664, 140, 66, 'patates', 2)
B.tepsi(S, 824, 664, 140, 66, 'tursu', 3)
B.tepsi(S, 976, 664, 140, 66, 'garnitur', 4, kilitli=True)
B.kilitli_tepsi_ort(S, 976, 664, 140, 66)
B.fritoz(S, 1186, 622, 262, 118)
B.sandik(S, 1496, 640, 210, 96)
for cx, t, k in ((590, 'ET', False), (742, 'PATATES', False), (894, 'TURŞU', False), (1046, 'GARNİTÜR', True)):
    B.kart(S, cx, 712, t, 108, k)
B.kart(S, 334, 706, 'DÖNER', 104)
B.kart(S, 1317, 718, 'FRİTÖZ', 112)

# --- dolap gozleri
OY, OH = 826, 170
for x, w in ((196, 290), (500, 290), (804, 290), (1108, 290), (1412, 290)):
    B.oyuk(S, x, OY, w, OH)
B.lavas(S, 341, 930)
B.buzdolabi(S, 528, 842, 236, 140)
B.tatli_vitrin(S, 1428, 838, 258, 150)
# kilitli gozler: sos + kutu
for x in (804, 1108):
    with S.layer(box=(x, OY, 290, OH), ws=0):
        S.fill(rrect(x + 3, OY + 3, 284, OH - 6, 8), '#8a80a8', 's', .0)
        S.raw(f'<rect x="{x + 3}" y="{OY + 3}" width="284" height="{OH - 6}" rx="8" fill="#6a6290" opacity=".55" style="mix-blend-mode:multiply"/>', 'over')
B.kilit(S, 949, OY + 74, 1.5)
B.kilit(S, 1253, OY + 74, 1.5)
B.fiyat(S, 949, OY + 128, '$250')
B.fiyat(S, 1253, OY + 128, '$400')
for cx, t, k in ((341, 'LAVAŞ', False), (645, 'İÇECEK', False), (949, 'SOS', True), (1253, 'KUTU', True), (1557, 'TATLI', False)):
    B.etiket(S, cx, 779, t, 112, k)

# --- cop
B.cop_kutusu(S, 1824, 1046, 1.0)
B.kart(S, 1824, 922, 'ÇÖP', 80)

# --- secim cercevesi + bicak + dilimler
B.secim_cercevesi(S, 214, 324, 244, 354)
for (x, y, r, t) in ((408, 470, -34, 0), (386, 530, 24, 1), (372, 594, -12, 2), (396, 560, 52, 0), (362, 648, 30, 1)):
    B.dilim(S, x, y, r, 1.1, t)
B.izler(S, [(436, 430, 420, 460, 408, 470), (414, 480, 396, 508, 386, 530), (396, 520, 384, 560, 372, 594), (418, 520, 410, 546, 396, 560), (384, 600, 372, 626, 362, 648)])
B.bicak(S, 426, 604, 7, 1.0)
B.kivilcim(S, 398, 540, 10)

# --- HUD
B.gun_karti(S, 26, 24, 3)
B.sayac_levha(S, 178, 28, 164, 62, '1:02', 'saat')
B.borc_etiketi(S, 392, 26)
B.seri_etiketi(S, 716, 30)
B.sayac_levha(S, 1552, 28, 118, 58, '7', 'fis')
B.sayac_levha(S, 1690, 28, 128, 58, '186', 'altin')
B.duraklat(S, 1868, 60, 30)
B.ipucu(S, 540, 1000, 840, 56, 'Fareyi dönerin üstünde yukarı-aşağı gezdir')

open('/home/user/babamin-donercisi/art/konsept_cizim/sahne2.svg', 'w').write(S.svg(cerceve=False))
print('ok', len(S.out), 'katman')
