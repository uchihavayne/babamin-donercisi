# pixelfx efektleri (25. tur)

`atlas.png` / `atlas.json`: [pixelfx](https://github.com/patch-gg/pixelfx) (MIT, Copyright (c) 2026 Patch, Copyright (c) 2026 Hugo Duprez)
efektlerinden, oyunun sicak paletiyle **pisirilmis kare dizileri**. Oyun yalniz bu atlasi okur (Node / JavaScript calismaz).
Parca adlari `<efekt>_<kare>`; `atlas.json` > `efekt` tablosu kare sayisi, fps, sure ve donguyu tasir.

| efekt | pixelfx kimligi | boyut / sure | kullanim |
|---|---|---|---|
| `altin` | `pickups/collect-burst` | 112x108 mantik px, 1,4 sn | yukseltme alindiginda rozetin uzerinde |
| `altin_k` | `pickups/collect-burst` | yari boy | basarim bildirimi rozeti |
| `konfeti` | `ui/confetti` | 200x140 mantik px, 3,5 sn (15 fps) | "BORC BITTI" kutlama karti |

Yeniden pisirme (pixelfx depo surumu: 0.3.1, commit 5294518; ayni surum + ayni ayar = ayni bayt):

    git clone --depth 1 https://github.com/patch-gg/pixelfx /gecici/pixelfx
    python3 tools/pixelfx_pisir.py --pixelfx /gecici/pixelfx
    godot --headless --path . --import

Lisans metni: `THIRD_PARTY_NOTICES.txt` ve paketlerle gelen `LICENSES-FULL.txt` (`tools/lisans_yaz.gd` uretir).
