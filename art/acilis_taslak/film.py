"""Zaman cizelgesi + logo + AION + menu ekleri -> kare(t)."""
import math
import numpy as np
from PIL import Image
from arac import K, W, H, hexc, shade, mixc, glow
from kare2 import Mock, over, up, smooth, HD
from sahne import C
import arayuz as UI
from yazi import yaz, text_w

T_SPLASH = 4.4
T_CAM0, T_CAM1 = 4.1, 7.2
T_LOGO = 9.9
T_MENU = 12.4
T_END = 18.0


class Film(Mock):
    def __init__(self):
        super().__init__()
        self.mask_tr = np.array(Image.open(f"{__import__('os').path.dirname(__file__)}/../../assets/remake/logo/maske_tr.png").convert("RGBA"))
        self.dur = dict(
            cam=lambda t: smooth((t - T_CAM0) / (T_CAM1 - T_CAM0)),
            ic_t0=6.3, ic_f=lambda t: smooth((t - 6.3) / 0.9), ip_t0=5.0, tente_t0=6.0, neon_t0=7.2,
            pencereler=[((16, 96, 14, 20), True, 5.4, 1), ((62, 96, 14, 20), True, 99, 0), ((16, 134, 14, 20), True, 6.4, 2), ((62, 134, 14, 20), True, 7.6, 3),
                        ((384, 78, 14, 22), True, 6.0, 1), ((428, 78, 14, 22), True, 8.0, 2), ((19, 161, 14, 5), False, 5.2, 0), ((62, 176, 14, 18), False, 7.0, 3)],
            sira=[('teyze', 142, 246, 0.0), ('kiz', 176, 252, 1.1), ('cocuk', 262, 249, 2.0), ('bay', 340, 253, 3.3)],
            yuruyen=dict(t0=7.0, x0=520, x1=300, y=250, sure=3.4),
        )

    # ------------------------------------------------------------- logo (HD)
    def logo(self, Hh, t, cy, d):
        u = t - T_LOGO
        if u < 0:
            return d
        # dusus + ziplama (mantiksal y ofseti)
        if u < 0.5:
            p = u / 0.5; off = -120 * (1 - p * p)
        elif u < 0.78:
            q = (u - 0.5) / 0.28; off = -10 * (1 - (2 * q - 1) ** 2)
        elif u < 0.96:
            q = (u - 0.78) / 0.18; off = -3.5 * (1 - (2 * q - 1) ** 2)
        else:
            off = 0.0
        lock = K(548, 174)
        # isitici (arka)
        yak = 5; adim = 0.11
        if u < 0.5:
            fi = 0
        elif u < 0.5 + yak * adim:
            fi = int((u - 0.5) / adim)
        else:
            fi = yak + int(u * 12) % 13
        fi = max(0, min(17, fi))
        fr = self.logo_arka[(fi // 6) * 154:(fi // 6) * 154 + 154, (fi % 6) * 200:(fi % 6) * 200 + 200]
        lock.blit(fr, 174, 0)
        k = int(u * 16) % 64
        sis = self.logo_sis[(k // 8) * 174:(k // 8) * 174 + 174, (k % 8) * 80:(k % 8) * 80 + 80]
        lock.blit(sis, 234, 0)
        plate = self.logo_on[self.dil]
        lock.blit(plate, 0, 74)
        # parilti suprintisi (maske ile)
        gl_u = (u - 1.2) % 4.5 if u > 1.2 else -1.0
        if 0 <= gl_u < 0.9:
            pp = gl_u / 0.9
            bx0 = -20 + pp * (548 + 60)
            yy, xx = np.mgrid[0:100, 0:548]
            band = np.abs((xx + (100 - yy) * 0.5) - bx0)
            core = (band < 4).astype(np.float32); halo = (band < 9).astype(np.float32) * 0.45
            m = (self.mask_tr[..., 3] > 0).astype(np.float32) if self.mask_tr.shape[:2] == (100, 548) else (plate[..., 3] > 0).astype(np.float32)
            a = np.clip(core + halo, 0, 1) * m
            pl = lock.a[74:174, 0:548].astype(np.float32)
            pl[..., :3] = pl[..., :3] * (1 - a[..., None]) + np.array([255, 246, 214], np.float32) * a[..., None]
            lock.a[74:174, 0:548] = pl.astype(np.uint8)
        # yerlestir
        x0 = 94 * HD; y0 = int(round((14 + off - cy) * HD))
        flash = max(0.0, 1 - abs(u - 0.5) / 0.18) if 0.32 < u < 0.7 else 0.0
        over(Hh, lock.a, x0, y0)
        # logonun isigi (isik listesine eklenir)
        d['gl'].append((231, 76 + off, 100, '#ffb050', 0.30 * min(1.0, u * 2)))
        d['gl'].append((231, 36 + off, 56, '#ff9a3a', 0.32 * min(1.0, u * 2)))
        # carpma parlamasi + kivilcim
        if 0.45 < u < 1.4:
            q = (u - 0.5)
            r_ = np.random.RandomState(8)
            for i in range(26):
                ang = r_.rand() * math.pi; sp = 40 + r_.rand() * 90
                px_ = (231 * HD) + (r_.rand() - 0.5) * 380 + math.cos(ang) * sp * max(0, q) * 1.0
                py_ = (101 - cy) * HD + (-math.sin(ang) * sp * max(0, q) + 150 * max(0, q) ** 2)
                al = max(0.0, 1 - q / 0.9)
                if al > 0 and q > 0:
                    sz = 3 if i % 3 else 5
                    Hh[int(py_):int(py_) + sz, int(px_):int(px_) + sz] = Hh[int(py_):int(py_) + sz, int(px_):int(px_) + sz] * (1 - al) + np.array([255, 226, 140], np.float32) * al
        if flash > 0:
            Hh[:] = 255 - (255 - Hh) * (1 - 0.35 * flash)
        # doner buhari
        if u > 1.0:
            for i in range(6):
                ph = (u * 0.5 + i / 6.0) % 1.0
                xx = int((231 + math.sin(ph * 7 + i) * 6) * HD); yy = int((18 - ph * 22 - cy) * HD)
                al = 0.5 * math.sin(ph * math.pi)
                if 0 <= xx < 958 and 0 <= yy < 538:
                    Hh[yy:yy + 4, xx:xx + 4] = Hh[yy:yy + 4, xx:xx + 4] * (1 - al) + np.array([250, 246, 240], np.float32) * al
        return d

    # ------------------------------------------------------------- tum kare
    def render(self, t):
        d0 = self.dur
        cam = d0['cam'](t)
        # logo isigi icin ise once dunya olustur; logo glow'u d['gl']'ye eklemek icin kare icinde cagrilmali
        # -> kare() icindeki isik hesabindan once logo cagrisi: basit yol: onceden gl'e ekle
        self._logo_t = t
        Hh, d, cy = self.kare_ozel(t)
        # splash
        if t < T_SPLASH:
            sk = K(W, H)
            UI.aion_ekran(sk, t)
            fade_in = smooth(t / 0.5)
            fade_out = 1 - smooth((t - 3.8) / 0.6)
            # karartma: yildizli gokyuzu ustune
            dark = 1 - 0.55 * fade_out
            Hh[:] = Hh * (0.35 + 0.65 * (1 - fade_out)) + 0 if False else Hh
            sh = up(np.zeros((H, W, 3), np.float32))
            over(Hh, up(sk.a), 0, 0, al=fade_out)
            Hh[:] = Hh * (fade_in)
        # menu
        mk = K(W, H)
        UI.menu_tahtasi(mk, 372, 108, t, T_MENU)
        if t > T_MENU:
            over(Hh, up(mk.a))
        tk = K(W, H)
        if t > T_MENU + 0.6:
            UI.telif(tk, t)
            over(Hh, up(tk.a), 0, 0, al=min(1.0, (t - T_MENU - 0.6) / 0.6))
        # vinyet
        yy, xx = np.mgrid[0:540, 0:960].astype(np.float32)
        r2 = ((xx - 480) / 560.0) ** 2 + ((yy - 270) / 330.0) ** 2
        vig = 1 - 0.34 * np.clip(r2, 0, 1.6) ** 1.25
        Hh[:] = Hh * vig[..., None]
        if t < 0.5:
            Hh[:] = Hh * smooth(t / 0.5)
        return Image.fromarray(np.clip(Hh, 0, 255).astype(np.uint8))

    def kare_ozel(self, t):
        # Mock.kare'nin logo destekli surumu: isik listesine logo parlamasi eklenir
        d_orig_dunya = self.dunya
        film = self
        def dunya_logo(tt, cam, durum):
            dd = d_orig_dunya(tt, cam, durum)
            u = tt - T_LOGO
            if u >= 0:
                off = 0
                dd['gl'].append((231, 76, 100, '#ffb050', 0.30 * min(1.0, u * 2)))
                dd['gl'].append((231, 36, 56, '#ff9a3a', 0.32 * min(1.0, u * 2)))
            return dd
        self.dunya = dunya_logo
        try:
            Hh, d, cy = self.kare(t, self.dur)
        finally:
            self.dunya = d_orig_dunya
        # logo en ustte (isiklardan sonra, emissive'den once degil sonra - simdilik sonra)
        d2 = dict(gl=[])
        self.logo(Hh, t, cy, d2)
        return Hh, d, cy
