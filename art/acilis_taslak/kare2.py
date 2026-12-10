"""Tam kare kompozisyonu (HD 960x540) + zaman cizelgesi. Taslak: oyuna baglanmaz."""
import json, math, os
import numpy as np
from PIL import Image
from arac import K, W, H, hexc, shade, mixc, glow, BAYER4
import sahne as S1, sahne2 as S2, sahne3 as S3, sahne4 as S4
from sahne import Y0, WH, C
from sahne2 import OY
from yazi import yaz, text_w, aion_harf, altin

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
HD = 2


def kayit_ac(klasor, ad):
    j = json.load(open(f"{ROOT}/assets/remake/{klasor}/atlas.json"))
    a = Image.open(f"{ROOT}/assets/remake/{klasor}/atlas.png").convert("RGBA")
    def parca(n):
        x, y, w, h = [int(v) for v in j["parca"][n][:4]]
        return np.array(a.crop((x, y, x + w, y + h)))
    return parca


def smooth(x):
    x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)


def over(dst, src, ox=0, oy=0, al=1.0):
    h, w = src.shape[:2]
    H_, W_ = dst.shape[:2]
    x0, y0 = max(0, ox), max(0, oy); x1, y1 = min(W_, ox + w), min(H_, oy + h)
    if x1 <= x0 or y1 <= y0:
        return
    s = src[y0 - oy:y1 - oy, x0 - ox:x1 - ox].astype(np.float32)
    a = s[..., 3:4] / 255.0 * al
    dst[y0:y1, x0:x1] = dst[y0:y1, x0:x1] * (1 - a) + s[..., :3] * a


def up(a, f=HD):
    return np.repeat(np.repeat(a, f, axis=0), f, axis=1)


class Mock:
    def __init__(self):
        self.s = S1, S2, S3, S4
        self.sky = S1.gokyuzu(); S1.ay_ciz(self.sky, 415, 30)
        self.stars = S1.yildizlar()
        self.sil = S1.uzak_siluet()
        self.L, self.Lw = S2.sol_bina(); self.R, self.Rw = S2.sag_bina()
        self.dk, self.ic = S3.dukkan(); self.sk = S3.sokak(); self.lamba = S3.lamba_govde()
        from kare import grade, NIGHT_MUL, NIGHT_ADD
        self.g_sil = grade(self.sil.a, np.array([0.8, 0.78, 0.95], np.float32), np.array([0, 0, 6], np.float32))
        self.g_L = grade(self.L.a); self.g_R = grade(self.R.a)
        self.g_dk = grade(self.dk.a, np.array([0.66, 0.6, 0.84], np.float32), np.array([8, 5, 16], np.float32))
        self.g_sk = grade(self.sk.a, np.array([0.55, 0.52, 0.85], np.float32), np.array([4, 3, 14], np.float32))
        # HD parcalar
        pr = kayit_ac('prolog', 'prolog')
        self.baba_govde = pr('p1_baba_govde'); self.baba_bas = pr('p1_baba_bas'); self.baba_kirp = pr('p1_baba_bas_kirp'); self.baba_kol = pr('p1_baba_kol')
        lg = f"{ROOT}/assets/remake/logo"
        self.logo_on = {d: np.array(Image.open(f"{lg}/on_{d}.png").convert("RGBA")) for d in ('tr', 'en', 'de', 'es', 'fr', 'pt')}
        self.logo_arka = np.array(Image.open(f"{lg}/arka.png").convert("RGBA"))
        self.logo_sis = np.array(Image.open(f"{lg}/sis.png").convert("RGBA"))
        self.dil = 'tr'
        # insan sprite onbellegi
        self.kisi_c = {}
        self.kisi_yan_c = {}

    # ------------------------------------------------------------ yardimcilar
    def kisi(self, ad, kare):
        key = (ad, kare)
        if key not in self.kisi_c:
            self.kisi_c[key] = S4.kisi_arka(S4.KISILER[ad], kare)
        return self.kisi_c[key]

    def yan(self, adim, sag):
        key = (adim % 4, sag)
        if key not in self.kisi_yan_c:
            self.kisi_yan_c[key] = S4.kisi_yan(dict(boy=28, ust='#3a8a5a', alt='#2a3a6a', sapka='#a83a2a', ten='#e0a878'), adim, sag)
        return self.kisi_yan_c[key]

    def pencere_isik(self, em, gl, t, rect, kemer, t_on, stil, oy=OY):
        x, y, w, h = rect
        if t < t_on:
            return
        dt = t - t_on
        f = 1.0 if dt > 0.45 else (1.0 if int(dt * 16) % 2 == 0 else 0.3)
        if f < 0.5:
            return
        top = y - (w // 2 if kemer else 0)
        for yy in range(top, y + h):
            tt = (yy - top) / float(max(1, y + h - top))
            col = mixc(C('#ffd070'), C('#ff9f45'), tt)
            if kemer and yy < y:
                dy = y - yy
                hw = int(math.sqrt(max(0, (w / 2.0) ** 2 - dy * dy)) + 0.5)
                em.hline(int(x + w / 2.0) - hw, yy + oy, 2 * hw, col)
            else:
                em.hline(x, yy + oy, w, col)
        em.vline(x + w // 2, y + oy, h, C('#7a3b1e')); em.hline(x, y + h // 2 + 1 + oy, w, C('#7a3b1e'))
        if stil == 1:   # silüet
            em.ell(x + w // 2 + 3, y + h - 7 + oy, 2, 2, C('#3a1a10')); em.rect(x + w // 2 + 1, y + h - 5 + oy, 5, 5, C('#3a1a10'))
        elif stil == 2:  # perde
            em.rect(x, y + oy, 3, h, C('#f6e0b0')); em.rect(x + w - 3, y + oy, 3, h, C('#f6e0b0'))
        elif stil == 3:  # bitki
            em.rect(x + 3, y + h - 5 + oy, 4, 4, C('#a8502a')); em.px(x + 4, y + h - 8 + oy, C('#2a8a3a')); em.px(x + 6, y + h - 7 + oy, C('#2a8a3a')); em.px(x + 5, y + h - 9 + oy, C('#3aae4a'))
        gl.append((x + w / 2.0, y + h / 2.0, 20, '#ffb050', 0.42 * f))

    # ------------------------------------------------------------ ana kare (mantiksal)
    def dunya(self, t, cam, durum):
        """Mantiksal cozunurlukte katmanlar. Doner dict: back(K), front(K), fg(K), em(K), gl(list), cy."""
        cy = int(round(-200 * (1 - cam)))
        gl = []
        # --- arka (binalar + ic)
        back = K(W, WH)
        back.blit(self.g_L, 0, 0) if False else None
        # K.blit icin diziler
        back.a[:] = 0
        for arr in (self.g_L, self.g_R, self.ic.a):
            back.blit(arr, 0, 0)
        ic_on = smooth((t - durum['ic_t0']) / 0.9)
        # ic mekan karartma (acilmadan once)
        if ic_on < 1.0:
            sub = back.a[:, 108:354].astype(np.float32)
            reg = sub[..., :3]
            dark = np.array([0.13, 0.12, 0.2], np.float32)
            sub[..., :3] = reg * (dark + (1 - dark) * ic_on)
            back.a[:, 108:354] = sub.astype(np.uint8)
        # ic hareketli
        dyn = K(W, WH)
        S4.isitici_ciz(dyn, t); S4.doner_ciz(dyn, t); S4.kedi_ciz(dyn, t)
        if ic_on < 1.0:
            d = dyn.a.astype(np.float32); d[..., :3] *= (0.13 + 0.87 * ic_on); dyn.a = d.astype(np.uint8)
        back.blit(dyn, 0, 0)
        # --- on
        front = K(W, WH)
        front.blit(self.g_dk, 0, 0)
        te = K(W, WH); S4.tezgah_esya(te, t)
        if ic_on < 1.0:
            d = te.a.astype(np.float32); d[..., :3] *= (0.3 + 0.7 * ic_on); te.a = d.astype(np.uint8)
        front.blit(te, 0, 0)
        # --- fg
        fg = K(W, WH)
        fg.blit(self.g_sk, 0, 0)
        # --- emissive
        em = K(W, WH)
        # pencere isiklari
        for i, (rect, kem, t0, stil) in enumerate(durum['pencereler']):
            self.pencere_isik(em, gl, t, rect, kem, t0, stil)
        # ip isiklar
        S4.ip_isik_ciz(em, gl, t, durum['ip_t0'])
        # tente ampulleri
        for i in range(25):
            bx = 96 - 1 + i * 11 + 5; by = 137
            ton = durum['tente_t0'] + i * 0.05
            if t < ton:
                em.rect(bx, by + OY, 2, 2, C('#3a2e48')); continue
            ph = (t * 6.0 - i * 0.5) % 5.0
            f = 1.0 if ph < 2.0 else 0.62
            col = tuple(int(c * f) for c in (255, 226, 150))
            em.rect(bx, by + OY, 2, 2, col); em.px(bx, by + OY, (255, 250, 220))
            gl.append((bx + 1, by + 1, 8, '#ffd07a', 0.5 * f))
        # fenerler
        for lx in (118, 344):
            sw = math.sin(t * 1.5 + lx) * 2.0
            fx = lx + sw
            em.vline(int(fx), 134 + OY, 4, C('#4a2a16'))
            em.ell(fx, 144 + OY, 4, 6, C('#ff9a3a')); em.ell(fx, 143 + OY, 2, 4, C('#ffd070'))
            em.hline(int(fx) - 2, 138 + OY, 5, C('#7a3a16')); em.hline(int(fx) - 2, 150 + OY, 5, C('#7a3a16'))
            gl.append((fx, 144, 16, '#ff9a3a', 0.5))
        # neon "ACIK"
        f = 1.0
        nt = t - durum['neon_t0']
        if nt < 0:
            f = 0.0
        elif nt < 0.7:
            f = 1.0 if int(nt * 18) % 3 != 1 else 0.25
        if f > 0.5:
            col = (255, 80, 130) if (int(t * 1.2) % 9) != 8 else (200, 60, 100)
            yaz(em, 311, 143 + OY, "AÇIK", col, 1, 1)
            em.frame(307, 139 + OY, 33, 15, (255, 140, 170), 160)
            gl.append((323, 147, 22, '#ff5a8a', 0.4))
        # sokak lambasi
        lam = self.lamba
        fg.blit(lam, 60, 232 - 134 + 4 + OY)
        em.rect(66, 117 + OY + 0, 12, 14, C('#ffe9a0')) if False else None
        # lamba camini yan (emissive) - lamba sprite'inda cam sari zaten
        gl.append((72, 124, 46, '#ffd890', 0.5)); gl.append((72, 238, 40, '#ffd890', 0.35))
        # su birikintileri (dukkan yansimasi)
        tmp = K(W, WH); tmp.blit(back, 0, 0); tmp.blit(front, 0, 0)
        for (pcx, pcy, prx, pry) in ((176, 245, 34, 5), (322, 257, 26, 4), (98, 259, 22, 4)):
            for yy in range(pcy - pry, pcy + pry + 1):
                for xx in range(pcx - prx, pcx + prx + 1):
                    if ((xx - pcx) / float(prx)) ** 2 + ((yy - pcy) / float(pry)) ** 2 > 1.0:
                        continue
                    sy = 2 * 214 - yy + int(round(math.sin(yy * 0.9 + t * 2.2 + xx * 0.05) * 1.4))
                    sx = xx + int(round(math.sin(yy * 1.3 + t * 1.7) * 1.6))
                    if 0 <= sx < W and 0 <= sy + OY < WH:
                        c = tmp.a[sy + OY, sx]
                        base = np.array([30, 26, 74], np.float32)
                        if c[3] > 40:
                            rc = np.array(c[:3], np.float32); gray = rc.mean()
                            rc = rc * 0.45 + gray * 0.55          # soluklastir
                            col = base * 0.62 + rc * 0.36
                        else:
                            col = base
                        edge = ((xx - pcx) / float(prx)) ** 2 + ((yy - pcy) / float(pry)) ** 2 > 0.8
                        if edge:
                            col = col * 0.8 + np.array([70, 60, 120], np.float32) * 0.2
                        fg.px(xx, yy + OY, tuple(int(v) for v in np.clip(col, 0, 255)))
        for i in range(10):    # parilti dalgaciklari
            rx_ = pcx_ = 150 + (i * 37) % 120
            ph = (t * 0.8 + i * 0.37) % 1.0
            if ph < 0.4:
                fg.hline(int(150 + (i * 53) % 60), 243 + (i % 3) - 1 + OY, 2 + int(ph * 4), (200, 190, 255), int(160 * math.sin(ph / 0.4 * math.pi)))
        # guveler (lamba cevresi)
        for i in range(3):
            a = t * (1.6 + i * 0.5) + i * 2.1
            mx = 72 + math.cos(a) * (7 + i * 3); my = 112 + math.sin(a * 1.3) * (6 + i * 2)
            em.px(int(mx), int(my) + OY, (255, 250, 230)); em.px(int(mx) + (1 if math.cos(a) > 0 else -1), int(my) + OY - 1, (200, 200, 230), 140)
        # insanlar + guvercinler (isik gecisinden sonra uste cizilir)
        ppl = K(W, WH)
        self.insanlar(fg, ppl, t, durum)
        for (gx, gy, ph, sg) in ((196, 252, 0.0, True), (214, 256, 1.7, False), (240, 250, 3.1, True)):
            S4.guvercin_ciz(ppl, t, gx, gy, ph, sag=sg)
        # buhar
        S4.buhar_ciz(em, t, [(175, 146, 22, 5), (284, 186, 18, 3), (293, 186, 18, 3), (324, 183, 16, 3)])
        return dict(back=back, front=front, fg=fg, ppl=ppl, em=em, gl=gl, cy=cy)

    def insanlar(self, fg, ppl, t, durum):
        # sirada bekleyenler (arkadan)
        for (ad, x, ayak_y, ph) in durum['sira']:
            fr = 0
            if ad == 'cocuk':
                fr = int(t * 2.2 + ph) % 2
            else:
                fr = 1 if (int(t * 0.7 + ph) % 7 == 0) else 0
            sp = self.kisi(ad, fr)
            bob = 1 if int(t * 1.1 + ph) % 3 == 0 else 0
            fg.ell(x, ayak_y + OY - 1, 10, 2, (14, 10, 32), 150)
            ppl.blit(sp, x - sp.w // 2, ayak_y - sp.h + OY - bob)
        # yuruyen
        w = durum.get('yuruyen')
        if w is not None:
            wt = t - w['t0']
            if wt >= 0:
                x = w['x0'] + (w['x1'] - w['x0']) * smooth(wt / w['sure']) if wt < w['sure'] else w['x1']
                if wt < w['sure']:
                    sp = self.yan(int(wt * 7), w['x1'] < w['x0'] and False or w['x1'] > w['x0'])
                    sag = w['x1'] > w['x0']
                    sp = self.yan(int(wt * 7), sag)
                    ppl.blit(sp, int(x) - sp.w // 2, w['y'] - sp.h + OY)
                else:
                    tt = wt - w['sure']
                    if tt < 0.25:   # donus (daralma)
                        sp = self.yan(0, w['x1'] > w['x0'])
                        sc = max(0.25, 1 - tt / 0.25)
                        nw = max(2, int(sp.w * sc))
                        a = np.array(Image.fromarray(sp.a).resize((nw, sp.h), Image.NEAREST))
                        ppl.blit(a, int(x) - nw // 2, w['y'] - sp.h + OY)
                    else:
                        arka = S4.kisi_arka(dict(boy=28, ust='#3a8a5a', alt='#2a3a6a', sapka='#a83a2a', ten='#e0a878', omuz=10, sac='#2a1c20'), 0)
                        ppl.blit(arka, int(x) - arka.w // 2, w['y'] - arka.h + OY)

    # ------------------------------------------------------------ HD birlestirme
    def kare(self, t, durum, ek=None):
        cam = durum['cam'](t)
        d = self.dunya(t, cam, durum)
        cy = d['cy']
        def view(a, f=1.0):
            yy = int(round(cy * f)) + 200
            yy = max(0, min(a.shape[0] - H, yy))
            return a[yy:yy + H]
        # gokyuzu (0.55) + yildiz + silüet (0.75)
        F = view(self.sky.a, 0.55)[..., :3].astype(np.float32).copy()
        syy = int(round(cy * 0.55))
        for (x, y, kind, ph, sp) in self.stars:
            scr = y - syy
            if not (0 <= scr < H):
                continue
            lv = max(0, min(3, int(2 + 1.5 * math.sin(t * sp + ph) + 0.5) - (1 if kind == 0 else 0)))
            c = np.array(S1.STAR_COLS[lv], np.float32)
            F[scr, x] = c
            if kind == 2:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    xx, yy2 = x + dx, scr + dy
                    if 0 <= xx < W and 0 <= yy2 < H:
                        F[yy2, xx] = F[yy2, xx] * 0.45 + c * 0.55
        over(F, view(self.g_sil, 0.75))
        # bulutlar
        for (bx, by, spd, sd, bw, bh) in ((20, -34, 1.0, 5, 84, 24), (300, -96, 0.7, 8, 96, 26), (380, 46, 1.3, 12, 70, 20)):
            key = ('bulut', sd)
            if key not in self.kisi_c:
                self.kisi_c[key] = S1.bulut_kanvas(sd, bw, bh)
            xx = int((bx + t * spd) % (W + bw)) - bw
            scr = by - syy
            over(F, self.kisi_c[key].a, xx, scr)
        over(F, view(d['back'].a))
        Hh = up(F)
        # --- Baba (HD)
        self.baba(Hh, t, cy, durum)
        # on katmanlar
        over(Hh, up(view(d['front'].a)))
        over(Hh, up(view(d['fg'].a)))
        # --- isiklar
        Lm = np.zeros((H, W, 3), np.float32)
        for (gx, gy, R, col, st) in d['gl']:
            sy = gy - cy
            glow(Lm, gx, sy, R, hexc(col) if isinstance(col, str) else col, st, 4, ox=0, oy=0)
        # ic mekan maskesi: ic isigi uygulanmaz
        mask = np.ones((H, W), np.float32)
        y0 = 136 - cy; y1 = 195 - cy
        mask[max(0, y0):max(0, min(H, y1)), 108:354] = 0.0
        Lm = Lm * mask[..., None]
        # ayak ici sicak zemin havuzu (dukkan -> sokak)
        Lz = np.zeros((H, W, 3), np.float32)
        glow(Lz, 230, 236 - cy, 160, (255, 170, 90), 0.62 * durum['ic_f'](t), 5, squash=0.24)
        glow(Lz, 230, 218 - cy, 120, (255, 190, 110), 0.28 * durum['ic_f'](t), 4, squash=0.4)
        Lm = np.maximum(Lm, Lz)
        U = up(Lm)
        Hh[:] = 255 - (255 - Hh) * (1 - U / 255.0 * 1.0)
        # emissive
        over(Hh, up(view(d['ppl'].a)))
        over(Hh, up(view(d['em'].a)))
        # su birikintisi yansimasi (HD'de degil mantiksal ornekle)
        return Hh, d, cy

    def baba(self, Hh, t, cy, durum):
        ic_on = smooth((t - durum['ic_t0']) / 0.9)
        if ic_on <= 0.02:
            return
        cx = 262; by = 195 - cy   # tezgah ustu (ekran y)
        bob = int(round(math.sin(t * 2.0) * 1))
        g = self.baba_govde; b = self.baba_bas; kirp = self.baba_kirp
        gx = cx * 2 - g.shape[1] // 2; gy = by * 2 - g.shape[0] + 8 + bob
        spr = []
        # kol (dinlenen, goruntude sag): ayna
        kol = self.baba_kol
        over(Hh, g, gx, gy)
        # dinlenen kol
        kol_r = np.array(Image.fromarray(kol).rotate(-70, expand=True, resample=Image.NEAREST))
        over(Hh, kol_r, gx + g.shape[1] - 6, gy + 6)
        # kaldirilan kol + bicak (goruntude sol), sallanir
        ang = 40 + 12 * math.sin(t * 3.0)
        kol_l = np.array(Image.fromarray(kol[:, ::-1]).rotate(-ang, expand=True, resample=Image.NEAREST))
        kx = gx - kol_l.shape[1] + 12; ky = gy - 6
        # bicak: HD sprite olarak ciz
        bk = K(120, 120)
        L0 = 52
        ax, ay = 60, 100
        a_r = math.radians(-(90 - (ang - 40) * 0.8) + 0)
        tipx = ax + math.cos(a_r) * L0 * 0.0
        # bicak govdesi: kol ucundan yukari
        bx0, by0 = 100, 105
        ang2 = math.radians(78 + 10 * math.sin(t * 3.0))
        bxe = bx0 + math.cos(ang2) * 0; bye = by0
        hx, hy = 38, 100 - int(18 * 0)  # yedek
        # kolun el noktasi
        handx = kx + 2; handy = ky + kol_l.shape[0] - 6
        over(Hh, kol_l, kx, ky)
        self.bicak_ciz(Hh, handx + 4, handy - 2, 56, 82 + 8 * math.sin(t * 3.0))
        # kafa (kirp)
        kr = (t % 3.4) > 3.28
        head = kirp if kr else b
        over(Hh, head, cx * 2 - head.shape[1] // 2, gy - head.shape[0] + 16 + bob)

    def bicak_ciz(self, Hh, x, y, L, ang_deg):
        """HD bicak: (x,y) sap ucu; aci derece (0 = sag, 90 = yukari)."""
        a = math.radians(ang_deg)
        dx, dy = math.cos(a), -math.sin(a)
        k = K(960, 540)
        def pt(d, off=0.0):
            px = x + dx * d - dy * off; py = y + dy * d + dx * off
            return (px, py)
        # sap
        k.poly([pt(0, -3), pt(14, -3), pt(14, 3), pt(0, 3)], C('#5a3a22'))
        k.poly([pt(0, -2), pt(14, -2), pt(14, 0), pt(0, 0)], C('#8a5a32'))
        k.poly([pt(12, -4), pt(15, -4), pt(15, 4), pt(12, 4)], C('#c8ccd8'))
        # ağız / bicak
        k.poly([pt(15, -4), pt(L, -3), pt(L + 8, 0), pt(L, 3), pt(15, 4)], C('#d8dde8'))
        k.poly([pt(15, -4), pt(L, -3), pt(L + 8, 0), pt(15, 0)], C('#f6f8ff'))
        # kontur
        for (p0, p1) in ((pt(15, 4), pt(L, 3)), (pt(L, 3), pt(L + 8, 0)), (pt(L + 8, 0), pt(L, -3)), (pt(L, -3), pt(15, -4))):
            k.line(int(p0[0]), int(p0[1]), int(p1[0]), int(p1[1]), C('#4a4e60'))
        over(Hh, k.a)
