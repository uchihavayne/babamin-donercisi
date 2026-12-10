"""Kareleri uretir (coklu islem) -> PNG dizisi. Kullanim: python3 uret.py CIKTI_KLASORU [fps] [sure]"""
import os, sys, time
from multiprocessing import Pool

_film = None


def _init():
    global _film
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from film import Film
    _film = Film()


def _kare(args):
    i, t, yol = args
    im = _film.render(t)
    im.save(yol)
    return i


if __name__ == '__main__':
    out = sys.argv[1]; fps = int(sys.argv[2]) if len(sys.argv) > 2 else 30; sure = float(sys.argv[3]) if len(sys.argv) > 3 else 18.0
    os.makedirs(out, exist_ok=True)
    n = int(sure * fps)
    isler = [(i, i / float(fps), f"{out}/f_{i:05d}.png") for i in range(n)]
    t0 = time.time()
    with Pool(4, initializer=_init) as p:
        for k, _ in enumerate(p.imap_unordered(_kare, isler, chunksize=4)):
            if k % 60 == 0:
                print(k, "/", n, round(time.time() - t0, 1), "s", flush=True)
    print("bitti", round(time.time() - t0, 1), "s")
