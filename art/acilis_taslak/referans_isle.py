"""Referans ana ekran gorselini (kaynak/ana_ekran_referans.webp, 1672x941) oyun varliklarina cevirir.

Kullanim:  python3 art/acilis_taslak/referans_isle.py [CIKTI_KLASORU]   (varsayilan: assets/remake/acilis)

Asamalar (hepsi 1672x941 tam boyutta yapilir, SONRA 960x540 oyun izgarasina kucultulur; katmanlar birbirine birebir oturur):
  1. dugmeleri temizle      sagdaki 3 pisirilmis dugme (BASLA / AYARLAR / CIKIS) kaldirilir, su dokusu yeniden kurulur
  2. yildizlari ayir        gokyuzundeki yildizlar arka plandan cikarilir, ayri parlayan parcalar olarak verilir (oyunda yanip soner)
  3. dugme kaplamasi        kirmizi + koyu dugme cercevesi (icerik silinmis), 3 dilimli
  4. AION logosu            acilis ekrani icin seffaf kesim (+ altin hale + parlak "parilti" kopyasi)
  5. canli noktalar         yildizlar + uzak pencere isiklari + ip isik yerleri (acilis.json "canli"; oyunda yanip soner)
Yalnizca numpy + Pillow kullanilir.
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

KOK = os.path.dirname(os.path.abspath(__file__))
KAYNAK = os.path.join(KOK, "kaynak", "ana_ekran_referans.webp")
GENIS, YUKSEK = 1672, 941
HEDEF = (960, 540)


def yukle():
    return np.asarray(Image.open(KAYNAK).convert("RGB"), dtype=np.float32)


def kutu_bulanik(a, r):
    """r yaricapli kutu bulaniklastirma (kenarlar yansitilir), (H,W,C) ya da (H,W)"""
    if r <= 0:
        return a.copy()
    k = 2 * r + 1
    p = np.pad(a, [(r, r), (r, r)] + [(0, 0)] * (a.ndim - 2), mode="reflect")
    c = np.cumsum(p, axis=0, dtype=np.float64)
    c = np.concatenate([np.zeros((1,) + c.shape[1:]), c], axis=0)
    p = (c[k:] - c[:-k])
    c = np.cumsum(p, axis=1, dtype=np.float64)
    c = np.concatenate([np.zeros((p.shape[0], 1) + c.shape[2:]), c], axis=1)
    p = (c[:, k:] - c[:, :-k])
    return (p / (k * k)).astype(np.float32)


# ------------------------------------------------------------------ 1. dugmeleri temizle
# bosluk dikdortgeni (x0, y0, x1, y1): uc dugmenin tamami + golgeleri
BOSLUK = (1248, 440, 1626, 764)


def harmonik_doldur(img, maske, yineleme=1500):
    """maske==True piksellerini sinir degerlerinden Laplace denklemiyle doldurur (pürüzsüz zemin)"""
    out = img.copy()
    m = maske
    # baslangic: satir bazinda dogrusal ara deger (hizli yakinsama)
    ys, xs = np.where(m)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    alt = out[y0:y1, x0:x1].copy()
    mm = m[y0:y1, x0:x1]
    sol = out[y0:y1, x0 - 1]
    sag = out[y0:y1, x1]
    ust = out[y0 - 1, x0:x1]
    al = out[y1, x0:x1]
    h, w = mm.shape
    tx = (np.arange(w) + 0.5) / w
    ty = (np.arange(h) + 0.5) / h
    yatay = sol[:, None, :] * (1 - tx)[None, :, None] + sag[:, None, :] * tx[None, :, None]
    dikey = ust[None, :, :] * (1 - ty)[:, None, None] + al[None, :, :] * ty[:, None, None]
    alt[mm] = ((yatay + dikey) / 2)[mm]
    out[y0:y1, x0:x1] = alt
    for _ in range(yineleme):
        p = out[y0 - 1:y1 + 1, x0 - 1:x1 + 1]
        ort = (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) / 4
        iç = out[y0:y1, x0:x1]
        iç[mm] = ort[mm]
    return out


def su_kur(im):
    """Dugme bolgesini sudan ibaret yeniden kurar: yumusak zemin + uzak kiyi siluetini sag seritten dosemek
    (rastgele sabit tohum; her calistirmada ayni sonuc)"""
    x0, y0, x1, y1 = BOSLUK
    maske = np.zeros(im.shape[:2], bool)
    maske[y0:y1, x0:x1] = True
    zemin = harmonik_doldur(im, maske)
    sonuc = zemin.copy()
    rng = np.random.default_rng(11)
    gen = x1 - x0
    # --- uzak kiyi (karanlik lacivert siluet, y 624..708): sag seridi aynali dosenir, parlak pencereler seyreltilir
    SY0, SY1 = 622, 708
    sag = im[SY0:SY1, 1626:1672].copy()          # 46 px genis
    # pencere / isik noktalarini ve halelerini laciverte cevir: sicak (R >= B-8) ya da parlak pikseller, 2 px genisletilmis
    def sicak(a_):
        l_ = a_ @ np.array([0.3, 0.59, 0.11], np.float32)
        m_ = (a_[..., 0] >= a_[..., 2] - 8) | (l_ > 95)
        g_ = m_.copy()
        for _ in range(2):
            g_[1:, :] |= g_[:-1, :]
            g_[:-1, :] |= g_[1:, :]
            g_[:, 1:] |= g_[:, :-1]
            g_[:, :-1] |= g_[:, 1:]
        return g_
    for _ in range(4):
        parlak = sicak(sag)
        if not parlak.any():
            break
        yeni_ = sag.copy()
        for yy, xx in zip(*np.where(parlak)):
            ys_ = slice(max(0, yy - 8), min(sag.shape[0], yy + 9))
            xs_ = slice(max(0, xx - 8), min(sag.shape[1], xx + 9))
            ok = ~parlak[ys_, xs_]
            if ok.any():
                yeni_[yy, xx] = np.median(sag[ys_, xs_][ok], axis=0)
        sag = yeni_
    sil = np.zeros((SY1 - SY0, gen, 3), np.float32)
    x = 0
    yon = 1
    while x < gen:
        # her dosemenin boyu rastgele (22..46), baslangici rastgele
        n = int(rng.integers(22, 47))
        bas_ = int(rng.integers(0, sag.shape[1] - n + 1))
        p = sag[:, bas_:bas_ + n][:, ::yon]
        dy = int(rng.integers(-3, 4))
        p = np.roll(p, dy, axis=0)
        n = min(n, gen - x)
        sil[:, x:x + n] = p[:, :n]
        x += n
        yon = -yon
    # dikis yumusatma: yatay 5 px kayan ortalama yalniz dosemenin icinde degil sinirlarinda -> hafif bulaniklastir
    sil_b = kutu_bulanik(sil, 1)
    sil = sil * 0.6 + sil_b * 0.4
    # dikey karisim: siluet bandi ust / alttan zemine solar
    kar = np.ones(SY1 - SY0, np.float32)
    f = 14
    kar[:f] = np.linspace(0, 1, f)
    kar[-f:] = np.linspace(1, 0, f)
    # yatay: bosluk kenarlarinda 10 px solar (orijinal yanlarla dikissiz)
    yk = np.ones(gen, np.float32)
    yk[:16] = np.linspace(0, 1, 16)
    yk[-16:] = np.linspace(1, 0, 16)
    a = kar[:, None] * yk[None, :]
    bolge = sonuc[SY0:SY1, x0:x1]
    sonuc[SY0:SY1, x0:x1] = bolge * (1 - a[..., None]) + sil * a[..., None]
    # --- alt su (y 708..762): sag seridin su vurgulari aynali dosenir (yumusak zemine %75 karisir)
    AY0, AY1 = 708, y1
    sagsu = im[AY0:AY1, 1626:1672].copy()
    su = np.zeros((AY1 - AY0, gen, 3), np.float32)
    x = 0
    yon = 1
    while x < gen:
        n = int(rng.integers(20, 40))
        bas_ = int(rng.integers(0, sagsu.shape[1] - n + 1))
        p_ = sagsu[:, bas_:bas_ + n][:, ::yon]
        n = min(n, gen - x)
        su[:, x:x + n] = p_[:, :n]
        x += n
        yon = -yon
    su = su * 0.5 + kutu_bulanik(su, 1) * 0.5
    kar2 = np.ones(AY1 - AY0, np.float32)
    kar2[:10] = np.linspace(0, 1, 10)
    yk2 = np.ones(gen, np.float32)
    yk2[:12] = np.linspace(0, 1, 12)
    yk2[-12:] = np.linspace(1, 0, 12)
    a2 = (kar2[:, None] * yk2[None, :] * 0.75)[..., None]
    sonuc[AY0:AY1, x0:x1] = sonuc[AY0:AY1, x0:x1] * (1 - a2) + su * a2
    # --- ince dane: orijinal sudaki kucuk piksel gurultusu (sigma olc: bosluk disindaki duz su)
    sonuc[y0:y1, x0:x1] += rng.normal(0, 0.9, (y1 - y0, gen, 1)).astype(np.float32)
    # --- bosluk siniri 8 px icinde orijinale dogru karisim (dikis izi olmasin)
    f = 8
    agirlik = np.ones((y1 - y0, x1 - x0), np.float32)
    for i in range(f):
        a_ = (i + 1) / (f + 1)
        agirlik[i, :] = np.minimum(agirlik[i, :], a_)
        agirlik[-1 - i, :] = np.minimum(agirlik[-1 - i, :], a_)
        agirlik[:, i] = np.minimum(agirlik[:, i], a_)
        agirlik[:, -1 - i] = np.minimum(agirlik[:, -1 - i], a_)
    orijinal = im[y0:y1, x0:x1]
    sonuc[y0:y1, x0:x1] = orijinal * (1 - agirlik[..., None]) + sonuc[y0:y1, x0:x1] * agirlik[..., None]
    return np.clip(sonuc, 0, 255)


# ------------------------------------------------------------------ 2. yildizlari ayir
# yildiz yalniz bu "acik gokyuzu" bolgelerinde aranir (x0, y0, x1, y1): bina / kule / cami / kopru / logo / ay / tabela disinda
YILDIZ_GOK = [(400, 0, 640, 205), (1030, 0, 1180, 235), (1180, 0, 1395, 150), (1395, 0, 1672, 36), (1490, 0, 1672, 140), (1500, 195, 1672, 230),
              (1395, 140, 1460, 230), (1030, 205, 1170, 245)]
YILDIZ_YASAK = [(640, 0, 1030, 200), (1395, 36, 1490, 150)]


def yerel_ortanca(a, r):
    """(H,W) dizisinin (2r+1)^2 penceresindeki ortancasi (kenar yansitmali)"""
    k = 2 * r + 1
    p = np.pad(a, r, mode="reflect")
    H, W = a.shape
    parcalar = [p[dy:dy + H, dx:dx + W] for dy in range(k) for dx in range(k)]
    return np.median(np.stack(parcalar, axis=0), axis=0)


def etiketle(m):
    """4 komsuluklu bagli bilesenler; (etiket dizisi, sayi). Kucuk resimler icin yeterli"""
    H, W = m.shape
    et = np.zeros((H, W), np.int32)
    n = 0
    for y, x in zip(*np.where(m)):
        if et[y, x]:
            continue
        n += 1
        yigin = [(y, x)]
        et[y, x] = n
        while yigin:
            cy, cx = yigin.pop()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < H and 0 <= nx < W and m[ny, nx] and not et[ny, nx]:
                    et[ny, nx] = n
                    yigin.append((ny, nx))
    return et, n


def yildizlari_ayir(im):
    """(yildizsiz resim, yildiz listesi [(x0,y0,x1,y1)], yildiz maskesi). Yildiz = gokte parlak, soluk renkli (az doygun) kucuk leke"""
    H, W, _ = im.shape
    lum = im @ np.array([0.3, 0.59, 0.11], np.float32)
    mx = im.max(axis=2)
    mn = im.min(axis=2)
    doygun = (mx - mn) / np.maximum(mx, 1.0)
    ust = 250
    alt = yerel_ortanca(lum[:ust], 5)
    fark = lum[:ust] - alt
    sicaklik = (im[:ust, :, 0] - im[:ust, :, 2]) / np.maximum(mx[:ust], 1.0)   # sicak (turuncu / sari) isiklar yildiz degil
    aday = (fark > 38) & (lum[:ust] > 135) & (sicaklik < 0.24)
    izin = np.zeros((ust, W), bool)
    for x0, y0, x1, y1 in YILDIZ_GOK:
        izin[y0:min(y1, ust), x0:x1] = True
    for x0, y0, x1, y1 in YILDIZ_YASAK:
        izin[y0:min(y1, ust), x0:x1] = False
    aday &= izin
    maske = np.zeros((H, W), bool)
    maske[:ust] = aday
    et, n = etiketle(maske)
    yildizlar = []
    temiz_maske = np.zeros((H, W), bool)
    for i in range(1, n + 1):
        ys, xs = np.where(et == i)
        if len(ys) > 160 or (ys.max() - ys.min()) > 18 or (xs.max() - xs.min()) > 18:
            continue            # buyuk leke: bulut kenari / isik; yildiz degil
        x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
        yildizlar.append((int(x0), int(y0), int(x1) + 1, int(y1) + 1, len(ys)))
        temiz_maske[ys, xs] = True
    # genislet (parlama halesi dahil)
    gen = temiz_maske.copy()
    for _ in range(2):
        g = gen.copy()
        g[1:, :] |= gen[:-1, :]
        g[:-1, :] |= gen[1:, :]
        g[:, 1:] |= gen[:, :-1]
        g[:, :-1] |= gen[:, 1:]
        gen = g
    out = im.copy()
    # yildiz piksellerini komsu (maske disi) pikselerin ortalamasiyla doldur, birkac tur
    kalan = gen.copy()
    for _ in range(8):
        if not kalan.any():
            break
        p = np.pad(out, ((1, 1), (1, 1), (0, 0)), mode="edge")
        pk = np.pad(kalan, 1, constant_values=False)
        topla = np.zeros_like(out)
        say = np.zeros(kalan.shape, np.float32)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dy == 0 and dx == 0:
                    continue
                ok = ~pk[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
                topla += p[1 + dy:1 + dy + H, 1 + dx:1 + dx + W] * ok[..., None]
                say += ok
        doldur = kalan & (say > 0)
        out[doldur] = (topla[doldur] / say[doldur][:, None])
        kalan &= ~doldur
    return out, yildizlar, gen


# ------------------------------------------------------------------ 5. canli noktalar (oyunda yanip sonen yildiz / pencere isiklari)
UZAK_BOLGE = [(600, 100, 960, 240), (150, 90, 330, 215)]   # 960x540 izgarasinda: karsi kiyi (cami, kopru, evler) + sol siluet (kule, evler)
AMPUL_YERLERI = [(259, 325), (404, 327), (485, 327), (545, 327), (609, 324), (676, 328)]   # tentenin altindaki 6 ip isik (elle; algilama 2'sini kucuk buluyor)


def canli_noktalar(im):
    """Oyunda parlayip sonen noktalar: {"yildiz": [[x, y, r], ...], "isik": [[x, y, genislik, yukseklik, kapanir, kapali_renk(0xRRGGBB)], ...], "ampul": [[x, y], ...]} (960x540 piksel)."""
    H, W, _ = im.shape
    olcek = HEDEF[0] / W
    _, yildizlar, _ = yildizlari_ayir(im)
    yil = []
    for x0, y0, x1, y1, a in yildizlar:
        r = max(1, int(round(max(x1 - x0, y1 - y0) * olcek / 2.0)))
        yil.append([int(round((x0 + x1) / 2.0 * olcek)), int(round((y0 + y1) / 2.0 * olcek)), r])
    lum = im @ np.array([0.3, 0.59, 0.11], np.float32)
    mx = im.max(axis=2)
    sic = (im[..., 0] - im[..., 2]) / np.maximum(mx, 1.0)
    maske = (sic > 0.30) & (lum > 150) & (mx > 190)
    # yalniz uzak bolgeler (tum resimde etiketlemek yavas ve gereksiz)
    sinirli = np.zeros_like(maske)
    for x0, y0, x1, y1 in UZAK_BOLGE:
        sinirli[int(y0 / olcek):int(y1 / olcek), int(x0 / olcek):int(x1 / olcek)] = True
    et, n = etiketle(maske & sinirli)
    isik = []
    for i in range(1, n + 1):
        ys, xs = np.where(et == i)
        a = len(ys)
        w, h = xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
        if a < 3 or a > 90 or w > 12 or h > 12 or a < 0.55 * w * h:
            continue    # buyuk / duzensiz lekeler (minare isigi, kiyi yansimasi) kutu olarak parlatilirsa hayalet dikdortgen gibi gorunur
        bx, by = int(round(xs.min() * olcek)), int(round(ys.min() * olcek))
        bw, bh = max(1, int(round(w * olcek))), max(1, int(round(h * olcek)))
        # cevre halkasinin ortanca rengi: "isik sondu" gorunumu icin
        y0, y1, x0, x1 = max(ys.min() - 3, 0), min(ys.max() + 4, H), max(xs.min() - 3, 0), min(xs.max() + 4, W)
        halka = np.ones((y1 - y0, x1 - x0), bool)
        halka[3:3 + h, 3:3 + w] = False
        halka &= ~(maske[y0:y1, x0:x1])
        px = im[y0:y1, x0:x1][halka] if halka.any() else np.array([[26.0, 22.0, 60.0]])
        med = np.median(px, axis=0)
        renk = (int(med[0]) << 16) | (int(med[1]) << 8) | int(med[2])
        kapanir = 1 if (len(isik) % 4 == 0 and a >= 6 and not (bx > 835 and 130 < by < 205)) else 0   # kopru isiklari hep yanik
        isik.append([bx, by, bw, bh, kapanir, renk])
    return {"yildiz": yil, "isik": isik, "ampul": [list(p) for p in AMPUL_YERLERI]}


# ------------------------------------------------------------------ 3. dugme kaplamalari
def alfa_cikar(orj, zemin, esik=20.0):
    """Cerceve (opak) + yumusak golge icin RGBA: orj uzerindeki cerceveyi, temiz zemine gore ayirir"""
    lo = orj @ np.array([0.3, 0.59, 0.11], np.float32)
    lz = zemin @ np.array([0.3, 0.59, 0.11], np.float32)
    d = np.abs(orj - zemin).max(axis=2)
    # golge: zeminden koyu VE ayni renk tonu (kanal oranlari yakin)
    oran = (orj + 1.0) / (zemin + 1.0)
    ton_farki = oran.max(axis=2) - oran.min(axis=2)
    golge = (lo < lz - 2.0) & (ton_farki < 0.22) & (d < 70)
    a = np.clip((d - esik * 0.6) / (esik * 1.4), 0.0, 1.0)
    rgb = orj.copy()
    ga = np.clip(1.0 - lo / np.maximum(lz, 1.0), 0.0, 1.0)
    rgb[golge] = 0.0
    a = np.where(golge, np.clip(ga * 1.1, 0.0, 0.85), a)
    # cerceve ici: kucuk bosluklari doldur (kapali olmayan dusuk-fark pikselleri): satir icinde iki opak arasi opak yap
    return np.dstack([rgb, a * 255.0])


def kaplama_uret(im, zemin, kutu, sol_bitis, orta_x, susler, ad):
    """kutu=(x0,y0,x1,y1) 1672 olcekli cerceve (golge payli). sol_bitis: sol kapagin son sutunu (dahil degil); orta_x: icerigi olmayan
    ornek sutun; susler: kaldirilacak suslerin kutulari [(x0,y0,x1,y1)] (cerceve icinde, orta sutunla doldurulur).
    Dondurur: sol kapaktan + orta sutunun cogaltilmasindan + sol kapagin aynasindan olusan RGBA cerceve (1672 olcekli, orijinal genislikte)."""
    x0, y0, x1, y1 = kutu
    rgba = alfa_cikar(im[y0:y1, x0:x1], zemin[y0:y1, x0:x1])
    # cerceve silueti: satir basina en sol / en sag ALTIN piksel (kose kertikleri bunu izler); disindaki her sey (zemin sizintisi) silinir
    c = im[y0:y1, x0:x1]
    altin = (c[..., 0] > 190) & (c[..., 1] > 110) & (c[..., 2] < 110) & (c[..., 0] - c[..., 2] > 110)
    satirlar = np.where(altin.any(axis=1))[0]
    ilk, son = int(satirlar.min()), int(satirlar.max())
    xl = np.full(rgba.shape[0], -1, np.int32)
    xr = np.full(rgba.shape[0], -1, np.int32)
    for yy in range(rgba.shape[0]):
        r = min(max(yy, ilk), son)
        xs_ = np.where(altin[r])[0]
        if len(xs_):
            xl[yy], xr[yy] = xs_.min(), xs_.max()
    sutun = np.arange(rgba.shape[1])[None, :]
    icinde = (sutun >= (xl[:, None] - 2)) & (sutun <= (xr[:, None] + 2)) & (xl[:, None] >= 0)
    # cerceve ustunun 1 px ve altinin 6 px otesi (golge) dahil
    dikey = (np.arange(rgba.shape[0]) >= ilk - 1) & (np.arange(rgba.shape[0]) <= son + 6)
    rgba[..., 3] *= (icinde & dikey[:, None])
    gen = x1 - x0
    sol = rgba[:, :sol_bitis - x0].copy()
    orta = rgba[:, orta_x - x0 - 2:orta_x - x0 + 3].mean(axis=1, keepdims=True)
    # susleri orta sutunla doldur (sutun degeri satir basinadir: sol kapak icinde de ayni satir yapisi)
    for (a0, b0, a1, b1) in susler:
        sol[b0 - y0:b1 - y0, a0 - x0:a1 - x0] = orta[b0 - y0:b1 - y0]
    sag = sol[:, ::-1]
    n_orta = gen - sol.shape[1] * 2
    out = np.concatenate([sol, np.repeat(orta, n_orta, axis=1), sag], axis=1)
    return out


# ------------------------------------------------------------------ 4. AION logosu (acilis ekrani)
LOGO_KUTU = (650, 0, 1015, 187)


def logo_kes(im):
    """Logoyu gokyuzunden ayirir: dogrusal gokyuzu modeli -> fark -> saydamlik. Dondurur (RGBA float, kutu)"""
    x0, y0, x1, y1 = LOGO_KUTU
    c = im[y0:y1, x0:x1]
    h, w, _ = c.shape
    sol = np.median(c[:, 0:6], axis=1)          # (h,3)
    sag = np.median(c[:, -6:], axis=1)
    # sinir sutunlarindaki yildiz / leke aykirilarini satirlar arasi ortancayla ele (tek satirlik cizgi olusmasin)
    for dizi in (sol, sag):
        k = 9
        p_ = np.pad(dizi, ((k // 2, k // 2), (0, 0)), mode="edge")
        for ch in range(3):
            dizi[:, ch] = np.median(np.stack([p_[i:i + dizi.shape[0], ch] for i in range(k)], axis=0), axis=0)
    t = (np.arange(w) + 0.5) / w
    zemin = sol[:, None, :] * (1 - t)[None, :, None] + sag[:, None, :] * t[None, :, None]
    d = np.abs(c - zemin).max(axis=2)
    a = np.clip((d - 20.0) / 46.0, 0.0, 1.0)
    # yildiz temizligi: yazi satirlari (y 155..190) disindaki kucuk, soluk (az doygun) lekeler
    mx = c.max(axis=2)
    mn = c.min(axis=2)
    doygun = (mx - mn) / np.maximum(mx, 1.0)
    et, n = etiketle(a > 0.35)
    for i in range(1, n + 1):
        ys, xs = np.where(et == i)
        if (ys.max() - ys.min()) <= 15 and (xs.max() - xs.min()) <= 15 and not (155 <= ys.min() <= 190 or 155 <= ys.max() <= 190):
            if float(doygun[ys, xs].mean()) < 0.40 or float((c[ys, xs, 0] - c[ys, xs, 2]).mean()) < 40.0:
                a[max(0, ys.min() - 2):ys.max() + 3, max(0, xs.min() - 2):xs.max() + 3] = np.where(
                    et[max(0, ys.min() - 2):ys.max() + 3, max(0, xs.min() - 2):xs.max() + 3] == i, 0.0,
                    a[max(0, ys.min() - 2):ys.max() + 3, max(0, xs.min() - 2):xs.max() + 3])
    # karanlik lekeler (gokyuzu modelinin tutmadigi yerler): ortalama parlakligi dusuk bilesenleri sil (altin / krem parcalar parlak)
    lum_c = c @ np.array([0.3, 0.59, 0.11], np.float32)
    et2, n2 = etiketle(a > 0.08)
    for i in range(1, n2 + 1):
        ys, xs = np.where(et2 == i)
        if float(a[ys, xs].max()) < 0.6 or (len(ys) < 400 and float(np.percentile(lum_c[ys, xs], 90)) < 95.0):
            a[ys, xs] = 0.0
    # rengi saydamliktan arindir (siyah / gokyuzu sizintisi olmasin): rgb = (c - zemin*(1-a)) / a
    rgb = np.where(a[..., None] > 0.02, (c - zemin * (1 - a[..., None])) / np.maximum(a[..., None], 0.02), c)
    rgb = np.clip(rgb, 0, 255)
    # kenar piksellerinde rengi komsu opak piksellerden al (koyu halka olmasin)
    return np.dstack([rgb, a * 255.0]), LOGO_KUTU


def rgba_kucult(a, boyut, filtre=Image.LANCZOS):
    return Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8), "RGBA").resize(boyut, filtre)


if __name__ == "__main__":
    cikti = sys.argv[1] if len(sys.argv) > 1 else os.path.join(KOK, "..", "..", "assets", "remake", "acilis")
    os.makedirs(cikti, exist_ok=True)
    im = yukle()
    temiz = su_kur(im)
    OLCEK = HEDEF[0] / GENIS
    meta = {"hd": 2, "boyut": list(HEDEF)}

    # ---- arka plan (960x540)
    arka = Image.fromarray(np.clip(temiz + 0.5, 0, 255).astype(np.uint8)).resize(HEDEF, Image.LANCZOS)
    arka = arka.filter(ImageFilter.UnsharpMask(radius=0.7, percent=45, threshold=2))
    arka.save(os.path.join(cikti, "arka.png"), optimize=True)

    # ---- dugme kaplamalari (960 olcekli, satirlar halinde tek atlas)
    tanim = [
        ("kirmizi", (1260, 450, 1612, 562), 1316, 1322, []),
        ("kirmizi_sade", (1260, 450, 1612, 562), 1316, 1322, [(1279, 484, 1308, 524)]),
        ("koyu", (1272, 570, 1600, 654), 1318, 1322, []),
        ("koyu_sade", (1272, 570, 1600, 654), 1318, 1322, [(1288, 598, 1312, 632)]),
    ]
    parcalar = []
    for ad, kutu, sb, ox, suslar in tanim:
        full = kaplama_uret(im, temiz, kutu, sb, ox, suslar, ad)
        w = int(round(full.shape[1] * OLCEK))
        h = int(round(full.shape[0] * OLCEK))
        kucuk = rgba_kucult(full, (w, h))
        cap = int(round((sb - kutu[0]) * OLCEK))
        parcalar.append((ad, kucuk, cap))
    ay = sum(p[1].height + 2 for p in parcalar)
    ag = max(p[1].width for p in parcalar)
    atlas = Image.new("RGBA", (ag, ay), (0, 0, 0, 0))
    y = 0
    meta["dugme"] = {}
    for ad, kucuk, cap in parcalar:
        atlas.paste(kucuk, (0, y))
        meta["dugme"][ad] = [0, y, kucuk.width, kucuk.height, cap]
        y += kucuk.height + 2
    atlas.save(os.path.join(cikti, "dugme.png"), optimize=True)

    # ---- AION logosu: acilis ekrani icin 2x buyutulmus saydam kesim + altin hale
    logo, kutu = logo_kes(im)
    ys_, xs_ = np.where(logo[..., 3] > 6)
    lx0, lx1, ly0, ly1 = xs_.min(), xs_.max() + 1, ys_.min(), ys_.max() + 1
    kes = logo[ly0:ly1, lx0:lx1]
    buyuk = rgba_kucult(kes, (kes.shape[1] * 2, kes.shape[0] * 2))
    buyuk = buyuk.filter(ImageFilter.UnsharpMask(radius=1.2, percent=60, threshold=2))
    buyuk.save(os.path.join(cikti, "aion.png"), optimize=True)
    # parilti kopyasi: ayni alfa, renkler sicak beyaza dogru parlatilmis (oyun bunu kayan bir bantta asil logonun ustune cizer)
    ar = np.asarray(buyuk, np.float32)
    par = np.clip(ar[..., :3] * 1.22 + np.array([74, 56, 22], np.float32) * (ar[..., 3:4] / 255.0), 0, 255)
    Image.fromarray(np.clip(np.dstack([par, ar[..., 3]]) + 0.5, 0, 255).astype(np.uint8), "RGBA").save(os.path.join(cikti, "aion_parilti.png"), optimize=True)
    # hale: alfa kanalinin genis bulaniklasmasi, altin renkli, kenarlarda 40 px pay
    pay = 40
    al = np.zeros((buyuk.height + pay * 2, buyuk.width + pay * 2), np.float32)
    al[pay:pay + buyuk.height, pay:pay + buyuk.width] = np.asarray(buyuk, np.float32)[..., 3]
    hale = kutu_bulanik(kutu_bulanik(al, 9), 9) * 1.4
    hale = np.clip(hale, 0, 255)
    hrgba = np.dstack([np.full(al.shape, 255.0), np.full(al.shape, 196.0), np.full(al.shape, 92.0), hale])
    Image.fromarray(np.clip(hrgba + 0.5, 0, 255).astype(np.uint8), "RGBA").save(os.path.join(cikti, "aion_hale.png"), optimize=True)
    meta["aion"] = {"w": buyuk.width, "h": buyuk.height, "pay": pay}

    meta["canli"] = canli_noktalar(im)

    with open(os.path.join(cikti, "acilis.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
    print("tamam:", cikti)
