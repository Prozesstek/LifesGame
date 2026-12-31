"""Schneidet den Runenrahmen hinter „Heute“ aus der Vorlage.

    python tool/runenrahmen.py

Liest ``docs/vorlagen/runenrahmen.png`` (864 x 1152, Raster von 2 Pixeln)
und schreibt ``assets/UI/Runenrahmen.png`` mit 386 x 505 Bildpunkten. Der
Grund innen ist eine Spur durchsichtig, damit der Berg zu ahnen bleibt.
"""
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/runenrahmen.png"
ZIEL = WURZEL / "assets/UI/Runenrahmen.png"

RASTER = 2
LINKS, OBEN = 46, 71
BREITE, HOEHE = 386, 505
RAHMEN = 19  # so breit ist der Stein
GRUND = 0.92

bild = np.array(Image.open(VORLAGE).convert("RGBA"))
ys = OBEN + RASTER * np.arange(HOEHE)
xs = LINKS + RASTER * np.arange(BREITE)
aus = bild[np.ix_(ys, xs)].copy()
deckt = aus[..., 3] > 127
aus[~deckt] = 0
aus[deckt, 3] = 255
aus[RAHMEN:-RAHMEN, RAHMEN:-RAHMEN, 3] = round(255 * GRUND)
Image.fromarray(aus).save(ZIEL, optimize=True)
