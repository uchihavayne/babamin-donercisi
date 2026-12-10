"""Piksel sanat cizim araclari (numpy). Taslak: oyuna baglanmaz, art/ klasoru Godot'a alinmaz.

Tum sahne 480x270 'mantiksal' piksel; goruntu 2x (960x540) buyutulur. HD parcalar (logo, doner) 2x cozunurlukte ustune biner.
"""
import numpy as np

W, H = 480, 270


def hexc(s):
    s = s.lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], np.float32) / 16.0


class K:
    """RGBA tuval (uint8). Koordinatlar tam sayi; sinir disi yazimlar sessizce atlanir."""

    def __init__(self, w, h, fill=(0, 0, 0, 0)):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4), np.uint8)
        self.a[:] = fill

    # --- temel
    def px(self, x, y, c, al=255):
        if 0 <= x < self.w and 0 <= y < self.h:
            c = tuple(c)
            if al >= 255:
                self.a[y, x, :3] = c[:3]; self.a[y, x, 3] = 255
            else:
                self._mix(x, y, c, al)

    def _mix(self, x, y, c, al):
        d = self.a[y, x]
        a0 = d[3] / 255.0
        a1 = al / 255.0
        ao = a1 + a0 * (1 - a1)
        if ao <= 0:
            return
        for i in range(3):
            d[i] = int((c[i] * a1 + d[i] * a0 * (1 - a1)) / ao)
        d[3] = int(ao * 255)

    def rect(self, x, y, w, h, c, al=255):
        x0, y0, x1, y1 = max(0, x), max(0, y), min(self.w, x + w), min(self.h, y + h)
        if x1 <= x0 or y1 <= y0:
            return
        if al >= 255:
            self.a[y0:y1, x0:x1, :3] = c[:3]; self.a[y0:y1, x0:x1, 3] = 255
        else:
            f = al / 255.0
            reg = self.a[y0:y1, x0:x1].astype(np.float32)
            a0 = reg[..., 3:4] / 255.0
            ao = f + a0 * (1 - f)
            col = (np.array(c[:3], np.float32) * f + reg[..., :3] * a0 * (1 - f)) / np.maximum(ao, 1e-6)
            reg[..., :3] = col; reg[..., 3:4] = ao * 255
            self.a[y0:y1, x0:x1] = np.clip(reg, 0, 255).astype(np.uint8)

    def erase(self, x, y, w, h):
        x0, y0, x1, y1 = max(0, x), max(0, y), min(self.w, x + w), min(self.h, y + h)
        if x1 > x0 and y1 > y0:
            self.a[y0:y1, x0:x1] = 0

    def hline(self, x, y, w, c, al=255):
        self.rect(x, y, w, 1, c, al)

    def vline(self, x, y, h, c, al=255):
        self.rect(x, y, 1, h, c, al)

    def frame(self, x, y, w, h, c, al=255):
        self.hline(x, y, w, c, al); self.hline(x, y + h - 1, w, c, al)
        self.vline(x, y, h, c, al); self.vline(x + w - 1, y, h, c, al)

    def line(self, x0, y0, x1, y1, c, al=255):
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx + dy
        while True:
            self.px(x0, y0, c, al)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy

    def disc(self, cx, cy, r, c, al=255):
        r2 = r * r
        for yy in range(int(cy - r), int(cy + r) + 1):
            for xx in range(int(cx - r), int(cx + r) + 1):
                if (xx - cx) ** 2 + (yy - cy) ** 2 <= r2:
                    self.px(xx, yy, c, al)

    def ell(self, cx, cy, rx, ry, c, al=255):
        for yy in range(int(cy - ry), int(cy + ry) + 1):
            for xx in range(int(cx - rx), int(cx + rx) + 1):
                if ((xx - cx) / max(rx, .5)) ** 2 + ((yy - cy) / max(ry, .5)) ** 2 <= 1.0:
                    self.px(xx, yy, c, al)

    def poly(self, pts, c, al=255):
        ys = [p[1] for p in pts]
        n = len(pts)
        for y in range(int(min(ys)), int(max(ys)) + 1):
            xs = []
            for i in range(n):
                (xa, ya), (xb, yb) = pts[i], pts[(i + 1) % n]
                if ya == yb:
                    continue
                if min(ya, yb) <= y + 0.5 < max(ya, yb):
                    xs.append(xa + (y + 0.5 - ya) * (xb - xa) / (yb - ya))
            xs.sort()
            for i in range(0, len(xs) - 1, 2):
                for x in range(int(round(xs[i])), int(round(xs[i + 1]))):
                    self.px(x, y, c, al)

    def blit(self, spr, x, y, flip=False, al=255):
        """spr: (h,w,4) uint8 dizi ya da K. Ikili alfa 'over'."""
        s = spr.a if isinstance(spr, K) else spr
        if flip:
            s = s[:, ::-1]
        h, w = s.shape[:2]
        x0, y0 = max(0, x), max(0, y)
        x1, y1 = min(self.w, x + w), min(self.h, y + h)
        if x1 <= x0 or y1 <= y0:
            return
        src = s[y0 - y:y1 - y, x0 - x:x1 - x]
        dst = self.a[y0:y1, x0:x1]
        sa = (src[..., 3:4].astype(np.float32) / 255.0) * (al / 255.0)
        da = dst[..., 3:4].astype(np.float32) / 255.0
        ao = sa + da * (1 - sa)
        col = (src[..., :3].astype(np.float32) * sa + dst[..., :3].astype(np.float32) * da * (1 - sa)) / np.maximum(ao, 1e-6)
        dst[..., :3] = np.clip(col, 0, 255).astype(np.uint8)
        dst[..., 3:4] = np.clip(ao * 255, 0, 255).astype(np.uint8)

    def copy(self):
        k = K(self.w, self.h); k.a = self.a.copy(); return k


def spr(rows, cmap):
    """ASCII sprite -> K. '.' ve ' ' saydam."""
    h = len(rows); w = max(len(r) for r in rows)
    k = K(w, h)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in cmap:
                k.a[y, x, :3] = cmap[ch]; k.a[y, x, 3] = 255
    return k


def shade(c, f):
    return tuple(int(max(0, min(255, v * f))) for v in c[:3])


def mixc(a, b, t):
    return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3))


def noise2(w, h, seed, p=0.5):
    r = np.random.RandomState(seed)
    return r.rand(h, w) < p


def glow(layer_rgb, cx, cy, R, col, strength=1.0, steps=4, dither=True, ox=0, oy=0, squash=1.0):
    """Adimli (piksel sanat) 'screen' isik. layer_rgb: (H,W,3) float32 [0..255], yerinde degisir."""
    h, w = layer_rgb.shape[:2]
    x0, x1 = max(0, int(cx - R - 1)), min(w, int(cx + R + 2))
    y0, y1 = max(0, int(cy - R * squash - 1)), min(h, int(cy + R * squash + 2))
    if x1 <= x0 or y1 <= y0:
        return
    yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
    d = np.sqrt(((xx - cx) / R) ** 2 + ((yy - cy) / (R * squash)) ** 2)
    v = np.clip(1.0 - d, 0, 1)
    if dither:
        bay = BAYER4[(yy.astype(int) + oy) % 4, (xx.astype(int) + ox) % 4]
        q = np.floor(v * steps + bay) / steps
    else:
        q = np.floor(v * steps) / steps
    q = np.clip(q, 0, 1) * strength
    c = np.array(col[:3], np.float32)
    reg = layer_rgb[y0:y1, x0:x1]
    # screen: 1-(1-a)(1-b*q)
    reg[:] = 255 - (255 - reg) * (1 - (c / 255.0) * q[..., None])
