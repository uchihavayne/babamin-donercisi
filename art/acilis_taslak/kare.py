"""Kare kompozisyonu: katmanlar, gece notrlemesi, isiklar. t: saniye."""
import math
import numpy as np
from arac import K, W, H, hexc, shade, mixc, glow, BAYER4
import sahne as S1
import sahne2 as S2
import sahne3 as S3
from sahne import Y0, WH, C
from sahne2 import OY

NIGHT_MUL = np.array([0.50, 0.50, 0.80], np.float32)
NIGHT_ADD = np.array([4, 3, 16], np.float32)


def grade(rgba, mul=NIGHT_MUL, add=NIGHT_ADD):
    a = rgba.copy().astype(np.float32)
    a[..., :3] = np.clip(a[..., :3] * mul + add, 0, 255)
    return a.astype(np.uint8)


def over(dst_rgb, src_rgba, ox=0, oy=0):
    """dst_rgb (H,W,3) float32, src (h,w,4) uint8 -> yerinde 'over'."""
    h, w = src_rgba.shape[:2]
    H_, W_ = dst_rgb.shape[:2]
    x0, y0 = max(0, ox), max(0, oy); x1, y1 = min(W_, ox + w), min(H_, oy + h)
    if x1 <= x0 or y1 <= y0:
        return
    s = src_rgba[y0 - oy:y1 - oy, x0 - ox:x1 - ox].astype(np.float32)
    a = s[..., 3:4] / 255.0
    dst_rgb[y0:y1, x0:x1] = dst_rgb[y0:y1, x0:x1] * (1 - a) + s[..., :3] * a


class Sahne:
    def __init__(self):
        self.sky = S1.gokyuzu(); S1.ay_ciz(self.sky, 415, 30)
        self.stars = S1.yildizlar()
        self.sil = S1.uzak_siluet()
        self.L, self.Lw = S2.sol_bina()
        self.R, self.Rw = S2.sag_bina()
        self.dk, self.ic = S3.dukkan()
        self.sk = S3.sokak()
        self.lamba = S3.lamba_govde()
        # gece notrlemesi (statik)
        self.g_sil = grade(self.sil.a, np.array([0.8, 0.78, 0.95], np.float32), np.array([0, 0, 6], np.float32))
        self.g_L = grade(self.L.a); self.g_R = grade(self.R.a)
        self.g_dk = grade(self.dk.a, np.array([0.62, 0.58, 0.82], np.float32), np.array([6, 4, 16], np.float32))
        self.g_sk = grade(self.sk.a, np.array([0.55, 0.52, 0.85], np.float32), np.array([4, 3, 14], np.float32))

    def arka(self, t, cam=0.0):
        """Arka plan (insanlar altinda): (H,W,3) float32 dunya->ekran kadraji. cam: 0..1 ilerleme (1 = son)."""
        # ekran satiri i -> dunya y = i + cam_y ; cam_y = -200*(1-cam)
        cy = int(round(-200 * (1 - cam)))
        v0 = cy + 200   # tuval satiri baslangici
        def crop(a, f=1.0):
            off = int(round(v0 * f + (1 - f) * 200 * 0))   # f<1 -> daha az kayar
            # parallax: f ile kayma; son kadrajda (cam=1) hepsi hizali
            shift = int(round((cy + 200) * 1.0))
            return a
        # parallax: katman kaymasi = cy*f  (cy: -200..0) -> goruntude world y' = i + cy*f
        def view(a, f):
            yy = int(round(cy * f)) + 200
            yy = max(0, min(a.shape[0] - H, yy))
            return a[yy:yy + H]
        out = view(self.sky.a, 0.55)[..., :3].astype(np.float32).copy()
        # yildizlar
        self.yildiz_ciz(out, t, int(round(cy * 0.55)))
        over(out, view(self.g_sil, 0.75))
        over(out, view(self.g_L, 1.0)); over(out, view(self.g_R, 1.0))
        over(out, view(self.g_dk, 1.0))
        over(out, view(self.ic.a, 1.0))
        over(out, view(self.g_dk, 1.0)) if False else None
        over(out, view(self.g_sk, 1.0))
        return out

    def yildiz_ciz(self, out, t, cyy):
        for (x, y, kind, ph, sp) in self.stars:
            sy = y - cyy - 0
            sy = y - cyy
            ry = sy + 0
            # dunya y -> ekran: y - cy_f ; sky tuvalde y+200 satiri; gorunum baslangici cyy+200
            scr = (y - cyy)
            if not (0 <= scr < H):
                continue
            lv = int(2 + 1.5 * math.sin(t * sp + ph) + 0.5)
            lv = max(0, min(3, lv - (1 if kind == 0 else 0)))
            c = np.array(S1.STAR_COLS[lv], np.float32)
            out[scr, x] = c
            if kind == 2:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    xx, yy = x + dx, scr + dy
                    if 0 <= xx < W and 0 <= yy < H:
                        out[yy, xx] = out[yy, xx] * 0.45 + c * 0.55


def to_rgb8(a):
    return np.clip(a, 0, 255).astype(np.uint8)
