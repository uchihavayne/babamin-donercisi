"""Ek taslaklar: BASLA gecisi (kamera dukkana dalar -> oyun), prolog ara sahne karesi, kontak sayfasi."""
import os, sys, math
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from film import *
from yazi import yaz, text_w, tr_ust
from arac import K

SP = "/tmp/claude-0/-home-user-babamin-donercisi/8d417d5f-32b6-5e5f-97bd-3e40527decb1/scratchpad"
OUT = f"{SP}/acilis28"


def ease(x):
    x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)


def gecis(film, oyun_png, n_out):
    os.makedirs(n_out, exist_ok=True)
    game = Image.open(oyun_png).convert("RGB").resize((960, 540), Image.NEAREST)
    fps = 30; sure = 2.8
    for i in range(int(fps * sure)):
        t = i / float(fps)
        im = film.render(14.6 + t * 0.6)
        arr = np.array(im).astype(np.float32)
        # BASLA basis parlamasi
        if 0.1 <= t < 0.5:
            a = 0.55 * math.sin((t - 0.1) / 0.4 * math.pi)
            arr[232:276, 760:932] = arr[232:276, 760:932] * (1 - a) + 255 * a
        im = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
        s = 1.0 + 3.9 * ease((t - 0.5) / 1.5)
        cw, ch = 960 / s, 540 / s
        k = ease((t - 0.5) / 1.5)
        ccx = 480 * (1 - k) + 462 * k; ccy = 270 * (1 - k) + 334 * k
        x0 = max(0, min(960 - cw, ccx - cw / 2)); y0 = max(0, min(540 - ch, ccy - ch / 2))
        fr = im.crop((int(x0), int(y0), int(x0 + cw), int(y0 + ch))).resize((960, 540), Image.NEAREST)
        a = np.array(fr).astype(np.float32)
        # sicak beyaz parlama + oyun karesi
        if t >= 1.7:
            w = ease((t - 1.7) / 0.35) if t < 2.05 else 1 - ease((t - 2.05) / 0.5)
            g = np.array(game).astype(np.float32)
            mix = ease((t - 2.0) / 0.6)
            base = a * (1 - mix) + g * mix
            a = base * (1 - w * 0.9) + np.array([255, 240, 210], np.float32) * w * 0.9
        Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(f"{n_out}/g_{i:05d}.png")


def prolog_kare(film, yol):
    im = film.render(9.5)
    arr = np.array(im)
    can = np.zeros((540, 960, 3), np.uint8); can[:] = (6, 5, 14)
    can[69:471] = arr[112:514]
    k = K(960, 540)
    k.hline(0, 68, 960, (60, 48, 90)); k.hline(0, 471, 960, (60, 48, 90))
    s1 = "Babam bu tezgâhta kırk yıl döner kesti."
    s2 = "Ocağı hiç sönmedi. Borcu da hiç bitmedi."
    t1 = tr_ust(s1); t2 = tr_ust(s2)
    yaz(k, (960 - text_w(t1, 3, 1)) // 2, 480, t1, (244, 232, 200), 3, 1, golge=(20, 14, 30))
    yaz(k, (960 - text_w(t2, 2, 1)) // 2, 510, t2, (176, 160, 214), 2, 1, golge=(14, 10, 24))
    for i in range(5):
        k.rect(430 + i * 24, 531, 8, 5, (255, 214, 120) if i == 0 else (74, 62, 104))
    out = Image.fromarray(can).convert("RGBA")
    out.alpha_composite(Image.fromarray(k.a))
    out.convert("RGB").save(yol)


if __name__ == '__main__':
    film = Film()
    if 'gecis' in sys.argv:
        gecis(film, f"{SP}/galeri28/acilis/sokak_000.png", f"{OUT}/gecis")
    if 'prolog' in sys.argv:
        prolog_kare(film, f"{OUT}/teslim/05_prolog_ara_sahne.png")
