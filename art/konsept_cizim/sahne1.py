# -*- coding: utf-8 -*-
import sys
sys.path.insert(0, '/home/user/babamin-donercisi/art/konsept_cizim')
from cz import *
import arka, esya, dukkan, figur, sokak, sokak_fig as F

S = Sahne(1920, 1080, temiz=True, lw=1.25, bg='#3a2f52')
arka.gokyuzu(S)
arka.cami(S, 960, 412, .85, '#7a66a4', .92)
arka.hilal(S, 1196, 168)
arka.bina_sol(S)
arka.bina_sag(S)
dukkan.cephe(S)
dukkan.ic_mekan(S)
esya.isitici(S, 872, 586, 214)
esya.kilim(S, 936, 606, 62, 88)
dukkan.raf_esya(S)
esya.doner(S, 782, 792, 206, 60, 33)
import musteri as M
M.baba(S, 1092, 812, .86)
esya.durum(S, 1230, 706, -58, .62)
dukkan.tezgah(S)
dukkan.tezgah_esya(S)
esya.kedi(S, 1234, 818, .8, fx=True)
dukkan.tente(S)
dukkan.tabela(S)
dukkan.fener(S, 590, 541, '#2fa093', .9)
dukkan.fener(S, 1330, 541, '#f08a3a', .9)

# sokak
sokak.zemin(S)
sokak.basamak(S, 556, 1362, 906)
sokak.su_birikintisi(S, 330, 985, 150, 20, 3)
sokak.su_birikintisi(S, 1500, 1006, 110, 15, 7)
sokak.lamba_diregi(S, 128, 1024, 540)

sokak.guvercin(S, 905, 1004, 1.15)
sokak.guvercin(S, 972, 1022, 1.0, True)
sokak.guvercin(S, 1018, 1000, .85)
with S.layer(box=(40, 940, 300, 120), ws=0):
    S.glow(128, 1010, 180, '#ffc060', .55, ry=34)

# musteriler
F.teyze(S, 478, 1012, 1.0)
F.okullu(S, 645, 1026, .98)
F.cocuk(S, 1378, 1018, .96)
F.memur(S, 1552, 1030, .92)

def vurgu(x, y, r=80, op=.38, ry=None):
    with S.layer(box=(x - r, y - (ry or r), 2 * r, 2 * (ry or r)), ws=0):
        S.glow(x, y, r, '#ffb45a', op, ry=ry)
vurgu(520, 880, 70, .35, 120)
vurgu(700, 880, 60, .35, 130)
vurgu(1330, 900, 50, .32, 100)
vurgu(1500, 880, 70, .3, 150)

# siparis balonlari + simgeler
sokak.balon(S, 466, 625, 122, 92, False, 1)
esya.durum(S, 448, 624, -12, .5)
esya.ayran(S, 500, 646, .5)
sokak.balon(S, 618, 612, 118, 90, False, 2)
esya.patates(S, 594, 636, .6)
esya.ayran(S, 640, 632, .5)
sokak.balon(S, 1376, 672, 104, 80, False, 3)
esya.baklava(S, 1376, 678, .62)
sokak.balon(S, 1548, 596, 130, 98, True, 4)
esya.durum(S, 1546, 598, -6, .72)

with S.layer(box=(700, 560, 200, 240), ws=0):
    R = Rnd(77)
    S.dots([(R.a(720, 880), R.a(590, 790), R.a(.6, 1.6)) for _ in range(30)], '#ffd27a', 1.6, .95, 'over')
    for _ in range(7):
        S.glow(R.a(730, 870), R.a(600, 780), 9, '#ffe9a0', .9)
with S.layer(box=(1640, 760, 300, 300), ws=2.4):
    arka.saksi(S, 1792, 1024, 2.1, '#f0708a', '#4f9a56')
arka.isik_dizisi(S, [(-20, 96), (940, 246), (1940, 112)], 30)

# imza
if not S.temiz: S.ek.append('<text x="86" y="1066" font-family="Liberation Serif, DejaVu Serif, serif" font-style="italic" font-size="19" fill="#5a4658" opacity=".85">Babamın Dönercisi — çizim konsepti</text>')
if not S.temiz: S.ek.append('<text x="1834" y="1066" text-anchor="end" font-family="Liberation Serif, DejaVu Serif, serif" font-style="italic" font-size="17" fill="#5a4658" opacity=".7">ince mürekkep çizgi + sulu boya (kodla çizildi)</text>')

open('/home/user/babamin-donercisi/art/konsept_cizim/sahne1.svg', 'w').write(S.svg(cerceve=False))
print('ok', len(S.out), 'katman')
