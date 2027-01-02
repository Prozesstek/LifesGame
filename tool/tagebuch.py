"""Schneidet das Tagebuch der Gewohnheiten aus Frederiks Vorlagen.

    python tool/tagebuch.py

* ``docs/vorlagen/tagebuch/buch.jpg`` -> ``assets/UI/Tagebuch.png``: das
  Buch ohne die Landschaft darum;
* ``docs/vorlagen/tagebuch/wimpel.png`` -> ``assets/UI/Wimpel.png``: grau
  und kürzer, die App färbt ihn je Gebiet;
* ``docs/vorlagen/tagebuch/schriftband.png`` -> ``Schriftband.png``;
* ``docs/vorlagen/tagebuch/knoepfe.png`` -> ``Knopf_Zurueck.png``,
  ``Medaillon_Plus.png``, ``Medaillon_Level.png`` und ``Stempel.png``.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

WURZEL = Path(__file__).resolve().parent.parent
VORLAGEN = WURZEL / "docs/vorlagen/tagebuch"
ZIEL = WURZEL / "assets/UI"

# Das Buch ist warm, die Landschaft dahinter kalt.
buch = np.array(Image.open(VORLAGEN / "buch.jpg").convert("RGB")).astype(int)
warm = buch[..., 0] > buch[..., 2] + 6
warm[:, 740:] = False
warm = ndimage.binary_closing(np.pad(warm, 6), np.ones((5, 5)))[6:-6, 6:-6]
flaechen, anzahl = ndimage.label(warm)
groessen = ndimage.sum(warm, flaechen, range(1, anzahl + 1))
maske = ndimage.binary_fill_holes(flaechen == 1 + int(np.argmax(groessen)))
maske = ndimage.binary_opening(maske, np.ones((3, 3)))
aus = Image.fromarray(np.dstack([buch, maske * 255]).astype("uint8"))
aus = aus.crop(aus.getchannel("A").getbbox())
aus.save(ZIEL / "Tagebuch.png", optimize=True)
print("Buch", aus.size)

# Der Wimpel ist für vier nebeneinander zu lang: Ein Stück ohne Zier fällt
# heraus.
RAUS = (540, 760)
BREITE = 264
wimpel = np.array(Image.open(VORLAGEN / "wimpel.png").convert("RGBA"))
wimpel[wimpel[..., 3] < 40] = 0
wimpel = np.concatenate([wimpel[: RAUS[0]], wimpel[RAUS[1] :]])
grau = wimpel[..., :3].mean(2)
aus = Image.fromarray(
    np.dstack([grau, grau, grau, wimpel[..., 3]]).astype("uint8")
)
aus = aus.crop(aus.getchannel("A").getbbox())
print("Wimpel", aus.size)
aus.resize((BREITE, round(aus.height * BREITE / aus.width)), Image.LANCZOS).save(
    ZIEL / "Wimpel.png", optimize=True
)


def schneide(vorlage: str, feld: tuple[int, int, int, int], ziel: str) -> None:
    """Ein freigestelltes Bild aus [vorlage], ohne den leeren Rand."""
    bild = np.array(Image.open(VORLAGEN / vorlage).convert("RGBA"))
    bild[bild[..., 3] < 40] = 0
    stueck = Image.fromarray(bild).crop(feld)
    stueck = stueck.crop(stueck.getchannel("A").getbbox())
    stueck.save(ZIEL / ziel, optimize=True)
    print(ziel, stueck.size)


# Die Felder lassen die Beschriftungen der Vorlage draußen.
schneide("schriftband.png", (0, 0, 1344, 756), "Schriftband.png")
schneide("knoepfe.png", (340, 60, 590, 315), "Knopf_Zurueck.png")
schneide("knoepfe.png", (740, 60, 1010, 315), "Medaillon_Plus.png")
schneide("knoepfe.png", (330, 395, 600, 652), "Medaillon_Level.png")
schneide("knoepfe.png", (740, 410, 1050, 645), "Stempel.png")
