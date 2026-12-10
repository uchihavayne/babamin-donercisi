"""Menu tahtasi + dugmeler + bayraklar + AION acilis ekrani (mantiksal 480x270, piksel sanat)."""
import math
import numpy as np
from arac import K, W, H, hexc, shade, mixc
from sahne import C
from yazi import yaz, text_w, aion_harf, altin


def buton(k, x, y, w, h, etiket, ana, olcek=1, yazi='#ffffff', basili=0.0, kilit=False, ikon=None, sp=1):
    ana = C(ana) if isinstance(ana, str) else ana
    dy = 1 if basili > 0.5 else 0
    dark = shade(ana, 0.55); lite = shade(ana, 1.28); mid = shade(ana, 0.82)
    # govde
    k.rect(x + 1, y + 1 + dy, w - 2, h - 2, ana)
    k.rect(x + 1, y + h - 4 + dy, w - 2, 3, mid)
    k.hline(x + 2, y + 1 + dy, w - 4, lite); k.vline(x + 1, y + 2 + dy, h - 5, lite)
    # kontur (koseler kirpik)
    ol = C('#1c1214')
    k.hline(x + 1, y + dy, w - 2, ol); k.hline(x + 1, y + h - 1 + dy, w - 2, ol)
    k.vline(x, y + 1 + dy, h - 2, ol); k.vline(x + w - 1, y + 1 + dy, h - 2, ol)
    k.hline(x + 1, y + h + dy, w - 2, dark) if dy == 0 else None
    # etiket
    if etiket:
        tw = text_w(etiket, olcek, sp)
        tx = x + (w - tw) // 2
        ty = y + (h - 7 * olcek) // 2 + dy - (1 if olcek == 1 else 0) + (1 if olcek == 1 else 0)
        yaz(k, tx, ty, etiket, C(yazi) if isinstance(yazi, str) else yazi, olcek, sp, golge=dark)
    if kilit:
        lx = x + w - 9; ly = y - 7 + dy
        k.rect(lx - 1, ly + 3, 8, 7, C('#1c1214'))
        k.rect(lx, ly + 4, 6, 5, C('#e8d078')); k.frame(lx + 1, ly + 1, 4, 4, C('#e8d078')); k.px(lx + 2, ly + 1, C('#1c1214')); k.px(lx + 3, ly + 1, C('#1c1214'))
        k.vline(lx + 3, ly + 5, 2, C('#3a2a10'))
    if ikon:
        ikon(k, x + w // 2, y + h // 2 + dy)


def ikon_hoparlor(k, cx, cy, c=(255, 255, 255)):
    k.rect(cx - 5, cy - 2, 3, 5, c); k.poly([(cx - 2, cy - 2), (cx + 1, cy - 5), (cx + 1, cy + 5), (cx - 2, cy + 3)], c)
    k.px(cx + 3, cy - 2, c); k.px(cx + 4, cy - 1, c); k.px(cx + 4, cy, c); k.px(cx + 4, cy + 1, c); k.px(cx + 3, cy + 2, c)


def ikon_kupa(k, cx, cy, c=(255, 255, 255)):
    k.rect(cx - 3, cy - 5, 7, 5, c); k.rect(cx - 5, cy - 4, 2, 3, c); k.rect(cx + 4, cy - 4, 2, 3, c)
    k.px(cx - 4, cy - 1, c); k.px(cx + 5, cy - 1, c)
    k.rect(cx - 1, cy, 3, 3, c); k.rect(cx - 3, cy + 3, 7, 2, c)


def ikon_madalya(k, cx, cy, c=(255, 255, 255)):
    k.poly([(cx - 4, cy - 6), (cx - 1, cy - 6), (cx + 1, cy - 1), (cx - 2, cy - 1)], c)
    k.poly([(cx + 4, cy - 6), (cx + 1, cy - 6), (cx - 1, cy - 1), (cx + 2, cy - 1)], shade(c, 0.78))
    k.disc(cx, cy + 2, 4, c); k.px(cx, cy + 2, C('#c8902a')); k.px(cx - 1, cy + 1, C('#c8902a')); k.px(cx + 1, cy + 1, C('#c8902a')); k.px(cx, cy + 3, C('#c8902a')); k.px(cx, cy, C('#c8902a'))


def ikon_tamekran(k, cx, cy, c=(255, 255, 255)):
    for (sx, sy) in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        k.hline(cx + (sx * 5 if sx < 0 else sx * 2), cy + sy * 4, 4, c) if False else None
    for sx in (-1, 1):
        for sy in (-1, 1):
            k.hline(cx + sx * 4 - (3 if sx > 0 else 0), cy + sy * 4, 4, c)
            k.vline(cx + sx * 4 - (0 if sx > 0 else 0) - (0 if sx > 0 else 0), cy + sy * 4 - (3 if sy > 0 else 0), 4, c)


def bayrak(k, x, y, ulke, secili=False):
    w, h = 12, 8
    if ulke == 'tr':
        k.rect(x, y, w, h, C('#d62a2a')); k.disc(x + 4, y + 4, 3, (255, 255, 255)); k.disc(x + 5, y + 4, 2, C('#d62a2a')); k.px(x + 7, y + 3, (255, 255, 255)); k.px(x + 8, y + 4, (255, 255, 255)); k.px(x + 7, y + 5, (255, 255, 255)); k.px(x + 8, y + 3, (255, 255, 255))
    elif ulke == 'en':
        k.rect(x, y, w, h, C('#2a3a8a')); k.line(x, y, x + w - 1, y + h - 1, (255, 255, 255)); k.line(x, y + h - 1, x + w - 1, y, (255, 255, 255))
        k.rect(x + 5, y, 2, h, (255, 255, 255)); k.rect(x, y + 3, w, 2, (255, 255, 255)); k.rect(x + 5, y, 2, h, C('#d62a2a')) if False else None
        k.vline(x + 5, y, h, C('#d62a2a')); k.vline(x + 6, y, h, C('#d62a2a')); k.hline(x, y + 3, w, C('#d62a2a')); k.hline(x, y + 4, w, C('#d62a2a'))
    elif ulke == 'de':
        k.rect(x, y, w, 3, C('#1c1c1c')); k.rect(x, y + 3, w, 2, C('#d62a2a')); k.rect(x, y + 5, w, 3, C('#f2c230'))
    elif ulke == 'fr':
        k.rect(x, y, 4, h, C('#2a3a9a')); k.rect(x + 4, y, 4, h, (245, 245, 245)); k.rect(x + 8, y, 4, h, C('#d62a2a'))
    elif ulke == 'es':
        k.rect(x, y, w, h, C('#d62a2a')); k.rect(x, y + 2, w, 4, C('#f2c230'))
    elif ulke == 'pt':
        k.rect(x, y, 5, h, C('#1a7a3a')); k.rect(x + 5, y, 7, h, C('#d62a2a')); k.disc(x + 5, y + 4, 2, C('#f2c230'))
    k.frame(x - 1, y - 1, w + 2, h + 2, C('#ffd25a') if secili else C('#1c1214'))
    if secili:
        k.frame(x - 2, y - 2, w + 4, h + 4, C('#7a5a1a'), 200)


def tahta(k, x, y, w, h, t=0.0):
    """Ahsap menu tahtasi (zincirli)."""
    # zincirler
    for cx in (x + 14, x + w - 15):
        for i in range(0, 14, 3):
            k.rect(cx, y - 14 + i, 2, 2, C('#8c8fa6'))
            k.px(cx + 1, y - 14 + i + 1, C('#d0d2e4'))
        k.rect(cx - 2, y - 15, 6, 2, C('#4a4c60'))
    # govde
    k.rect(x, y, w, h, C('#7a4a2a'))
    for yy in range(y + 2, y + h - 2, 9):
        k.hline(x + 1, yy, w - 2, C('#5a3420'))
    for yy in range(y + 1, y + h - 2, 9):
        k.hline(x + 1, yy, w - 2, C('#96603a'))
    r = np.random.RandomState(3)
    for _ in range(40):
        k.px(x + 2 + int(r.randint(0, w - 4)), y + 2 + int(r.randint(0, h - 4)), C('#5a3420') if r.rand() < 0.6 else C('#a8703e'))
    k.frame(x, y, w, h, C('#2e1a10')); k.frame(x + 1, y + 1, w - 2, h - 2, C('#b0784a')); k.frame(x + 2, y + 2, w - 4, h - 4, C('#4e2e1a'))
    # civiler
    for (nx, ny) in ((x + 4, y + 4), (x + w - 6, y + 4), (x + 4, y + h - 6), (x + w - 6, y + h - 6)):
        k.rect(nx, ny, 2, 2, C('#c8ccd8')); k.px(nx, ny, (255, 255, 255))


def menu_tahtasi(k, ox, oy, t, t0, mod_serbest=False, secili_dil='tr', kayit=False):
    """Menu tahtasi + dugmeler; t0: giris zamani. Dugmeler sirayla gelir."""
    x, y, w, h = ox, oy, 102, 98
    # giris: tahta yukaridan salinarak iner
    p = max(0.0, min(1.0, (t - t0) / 0.9))
    if p <= 0:
        return
    ease = 1 - (1 - p) ** 3
    sal = math.sin(max(0.0, t - t0) * 4.0) * 3.0 * max(0.0, 1 - (t - t0) / 1.8)
    yy = int(y - (1 - ease) * 140)
    tahta(k, x, yy, w, h)
    bx = x + 8
    def giris(i):
        return max(0.0, min(1.0, (t - t0 - 0.45 - i * 0.13) / 0.35))
    # BASLA
    g = giris(0)
    if g > 0:
        by = yy + 8 + int((1 - g) * 14)
        puls = 1 if (t * 1.6) % 1.0 < 0.15 and g >= 1 else 0
        buton(k, bx - puls, by - puls, 86 + 2 * puls, 22 + 2 * puls, "DEVAM ET" if kayit else "BAŞLA", '#d8362a', 2 if not kayit else 1, sp=1 if not kayit else 2)
    # mod
    g = giris(1)
    if g > 0:
        by = yy + 34 + int((1 - g) * 12)
        buton(k, bx, by, 40, 14, "NORMAL", '#2f9a52' if not mod_serbest else '#2a5a3a', 1)
        buton(k, bx + 41, by, 45, 14, "SERBEST", '#3a3340' if not mod_serbest else '#2f9a52', 1, kilit=not mod_serbest, yazi='#c0b8cc' if not mod_serbest else '#ffffff', sp=0)
    # ikon dugmeleri
    for i, (ik, col) in enumerate(((ikon_hoparlor, '#3a74c8'), (ikon_kupa, '#3a74c8'), (ikon_madalya, '#d89a22'))):
        g = giris(2 + i * 0.5)
        if g > 0:
            by = yy + 54 + int((1 - g) * 12)
            buton(k, bx + i * 29, by, 28, 15, None, col, ikon=lambda kk, cx, cy, _ik=ik: _ik(kk, cx, cy))
    # bayraklar
    g = giris(4)
    if g > 0:
        by = yy + 75 + int((1 - g) * 10)
        for i, d in enumerate(('tr', 'en', 'de', 'fr', 'es', 'pt')):
            bayrak(k, bx + 1 + i * 14, by, d, secili=(d == secili_dil))
    g = giris(5)
    if g > 0:
        yaz(k, x + (w - text_w("EN İYİ: GÜN 12", 1, 1)) // 2, yy + h - 11, "EN İYİ: GÜN 12", C('#ffd25a'), 1, 1, golge=C('#3a2010'))


def telif(k, t):
    yaz(k, 6, 261, "© 2026 AION GAME STUDIO", C('#b9a8e8'), 1, 1, golge=C('#120a30')) if False else None
    s = "© 2026 AION GAME STUDIO"
    yaz(k, 6, 259, s, C('#a898d8'), 1, 1, golge=C('#120a30'))
    v = "V1.0.0"
    yaz(k, W - text_w(v, 1, 1) - 6, 259, v, C('#a898d8'), 1, 1, golge=C('#120a30'))


# ====================================================== AION acilis
def emblem(r=22):
    """Halka + A + saat isaretleri. Doner: (halka K, ic K, tick listesi) 52x52."""
    S = 2 * r + 8
    cx = cy = S // 2
    ring = K(S, S)
    for yy in range(S):
        for xx in range(S):
            d = math.hypot(xx - cx + 0.5, yy - cy + 0.5)
            if r - 3 <= d <= r:
                ring.a[yy, xx] = (255, 255, 255, 255)
    return ring


def aion_ekran(k, t, boyut=(W, H)):
    """Studyo acilisi (t: saniye 0..4.2). k: RGBA K (480x270)."""
    cx, cy = W // 2, 100
    r = 30
    # --- halka (acisal cizim)
    ilerle = max(0.0, min(1.0, (t - 0.5) / 1.3))
    ang_son = ilerle * 2 * math.pi
    altin_ust = C('#fff4b8'); altin_orta = C('#ffcf4a'); altin_alt = C('#c97a18'); kenar = C('#5a300c')
    for yy in range(cy - r - 4, cy + r + 5):
        for xx in range(cx - r - 4, cx + r + 5):
            dx, dy = xx - cx + 0.5, yy - cy + 0.5
            d = math.hypot(dx, dy)
            if r - 3.2 <= d <= r + 0.3:
                a = (math.atan2(dx, -dy)) % (2 * math.pi)
                if a <= ang_son:
                    tt = (yy - (cy - r)) / float(2 * r)
                    col = mixc(altin_ust, altin_orta, min(1, tt * 1.7)) if tt < 0.5 else mixc(altin_orta, altin_alt, (tt - 0.5) * 2)
                    if d >= r - 0.5:
                        col = shade(col, 1.15)
                    elif d <= r - 2.6:
                        col = shade(col, 0.75)
                    k.px(xx, yy, col)
            elif r + 0.3 < d <= r + 1.4 or (r - 4.3 <= d < r - 3.2):
                a = (math.atan2(dx, -dy)) % (2 * math.pi)
                if a <= ang_son:
                    k.px(xx, yy, kenar)
    # parlak ilerleme basi
    if 0 < ilerle < 1:
        hx = cx + math.sin(ang_son) * (r - 1.5); hy = cy - math.cos(ang_son) * (r - 1.5)
        for (dx, dy, al) in ((0, 0, 255), (1, 0, 160), (-1, 0, 160), (0, 1, 160), (0, -1, 160), (2, 0, 70), (-2, 0, 70), (0, 2, 70), (0, -2, 70)):
            k.px(int(hx) + dx, int(hy) + dy, (255, 252, 230), al)
    # saat tikleri (12)
    tk = max(0.0, min(1.0, (t - 1.2) / 0.8))
    for i in range(12):
        a = i * math.pi / 6
        if (a % (2 * math.pi)) <= ang_son and tk > i / 12.0:
            for rr in (r - 6, r - 7):
                k.px(int(cx + math.sin(a) * rr), int(cy - math.cos(a) * rr), altin_orta if i % 3 else (255, 248, 210))
    # --- A harfi (ortada)
    ag = max(0.0, min(1.0, (t - 1.3) / 0.7))
    if ag > 0:
        A = altin(aion_harf('A', 23, 28, 6))
        # alttan yukari ortaya cikis
        hh = int(A.h * ag)
        sub = A.a[A.h - hh:, :]
        k.blit(sub, cx - A.w // 2, cy - A.h // 2 + 1 + (A.h - hh))
        # tepe elmasi
        if ag > 0.95:
            for (dx, dy) in ((0, -1), (-1, 0), (1, 0), (0, 0), (0, 1)):
                k.px(cx + dx, cy - r + 1 + dy, (200, 240, 255) if dy < 1 else (120, 200, 240))
    # --- AION yazisi
    HARF = 'AION'
    gw = 15; gap = 7
    letters = [altin(aion_harf(ch, 22, 28, 6)) for ch in HARF]
    total = sum(l.w for l in letters) + gap * 3
    x = (W - total) // 2
    base_y = 146
    for i, l in enumerate(letters):
        t0 = 1.7 + i * 0.13
        u = max(0.0, min(1.0, (t - t0) / 0.35))
        if u <= 0:
            x += l.w + gap; continue
        ease = 1 - (1 - u) ** 3
        yy = base_y + int((1 - ease) * 14)
        al = int(255 * min(1.0, u * 1.6))
        k.blit(l, x, yy, al=al)
        x += l.w + gap
    # parilti suprintisi (AION uzerinden)
    sw = max(0.0, min(1.0, (t - 2.4) / 0.7))
    if 0 < sw < 1:
        sx = int(-30 + sw * (total + 80)) + (W - total) // 2 - 0
        for yy in range(base_y, base_y + 32):
            bx = sx - (yy - base_y) // 2
            for dx in range(-2, 3):
                xx = bx + dx
                if (W - total) // 2 - 2 <= xx <= (W - total) // 2 + total + 2:
                    # yalniz altin piksellerin ustunde
                    c = k.a[yy, xx] if 0 <= xx < W else None
                    if c is not None and c[3] > 0 and tuple(c[:3]) != tuple(kenar) and tuple(c[:3]) != (42, 20, 8):
                        k.px(xx, yy, (255, 250, 225), 255 if abs(dx) < 2 else 150)
    # --- alt cizgi + GAME STUDIO
    gs = max(0.0, min(1.0, (t - 2.55) / 0.6))
    if gs > 0:
        ly = base_y + 40
        hw = int(60 * gs)
        k.hline(cx - hw, ly, 2 * hw, C('#c9a24a'))
        k.hline(cx - hw + 3, ly + 1, 2 * hw - 6, C('#6a4a18'), 170)
        if gs > 0.5:
            for (dx, dy) in ((0, -1), (-1, 0), (0, 0), (1, 0), (0, 1)):
                k.px(cx + dx, ly + dy, (255, 244, 190))
        txt = "GAME STUDIO"
        n = int(len(txt) * min(1.0, max(0.0, (t - 2.7) / 0.7)))
        sp = 3
        tw = text_w(txt, 1, sp)
        yaz(k, cx - tw // 2, ly + 7, txt[:n], C('#f4e2a8'), 1, sp, golge=C('#2a1a08'))
    sun = max(0.0, min(1.0, (t - 3.15) / 0.5))
    if sun > 0:
        txt = "SUNAR"
        yaz(k, cx - text_w(txt, 1, 3) // 2, base_y + 66, txt, C('#8e80c8'), 1, 3, al=int(255 * sun))
    # pirilti yildizlari
    r_ = np.random.RandomState(4)
    for i in range(14):
        px_ = int(cx + r_.randint(-95, 96)); py_ = int(cy + r_.randint(-30, 75))
        ph = (t * 1.3 + i * 0.37) % 1.0
        if ph < 0.35 and t > 1.8:
            a = int(255 * math.sin(ph / 0.35 * math.pi))
            k.px(px_, py_, (255, 244, 200), a)
            if a > 150:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    k.px(px_ + dx, py_ + dy, (255, 230, 150), a // 2)
