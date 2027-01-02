"""Nimmt den gemalten Schatten aus den Bildern des Ritters.

    python tool/ritter_schatten.py

Die Grube zeichnet unter jede Figur selbst einen Schatten; der Ritter
hatte damit zwei. Ein zweiter Lauf ändert nichts mehr.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ORDNER = Path(__file__).resolve().parent.parent / "assets/Grube"
RAHMEN = 128
DUNKEL = 72
# Ab welcher Zeile der Schatten liegt.
STREIFEN = {
    "Ritter_Idle_Ohne": 111,
    "Ritter_Lauf_Ohne": 112,
    "Ritter_Hieb_Ohne": 111,
    "Ritter_Bogen_Idle": 111,
    "Ritter_Bogen_Lauf": 111,
    "Ritter_Bogen": 111,
}
# So breit ist nur der Schatten, kein Schuh.
MINDESTBREITE = 30

for name, ab in STREIFEN.items():
    pfad = ORDNER / f"{name}.webp"
    bild = np.array(Image.open(pfad).convert("RGBA"))
    weg = 0
    for k in range(bild.shape[1] // RAHMEN):
        teil = bild[ab:, k * RAHMEN : (k + 1) * RAHMEN]
        dunkel = (teil[..., 3] > 0) & (teil[..., :3].max(2) < DUNKEL)
        flaechen, _ = ndimage.label(dunkel, np.ones((3, 3)))
        for nr, ort in enumerate(ndimage.find_objects(flaechen), 1):
            if ort[1].stop - ort[1].start >= MINDESTBREITE:
                teil[flaechen == nr] = 0
                weg += 1
        # Was danach ohne Verbindung zum Bein flach am Boden liegt, war der
        # Rand des Schattens.
        rest, _ = ndimage.label(teil[..., 3] > 0, np.ones((3, 3)))
        for nr, ort in enumerate(ndimage.find_objects(rest), 1):
            flach = ort[0].stop - ort[0].start <= 3
            if ort[0].start > 0 and (flach or (rest == nr).sum() < 20):
                teil[rest == nr] = 0
        # Und die dünnen Striche, die noch am Schuh hängen.
        sichtbar = teil[..., 3] > 0
        duenn = sichtbar & ~ndimage.binary_opening(
            np.pad(sichtbar, 2, mode="edge"), np.ones((2, 2))
        )[2:-2, 2:-2]
        duenn[0] = False
        teil[duenn] = 0
    print(name, "Schatten entfernt:", weg)
    if weg:
        Image.fromarray(bild).save(pfad, lossless=True, quality=100, method=6)
