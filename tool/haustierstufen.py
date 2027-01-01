"""Schneidet die sechs Stufen jedes Haustiers aus Frederiks Vorlagen.

    python tool/haustierstufen.py

Liest ``docs/vorlagen/{drachen,vogel,katzen}stufen.png`` (von sich aus
freigestellt, der graue Grund mancher Betrachter ist Farbe unter voller
Transparenz) und schreibt je Stufe ``assets/Haustier/<Tier>_<Stufe>.png``
in der Auflösung der Vorlage. Die Füße stehen auf der Unterkante.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

WURZEL = Path(__file__).resolve().parent.parent
ZIEL = WURZEL / "assets/Haustier"

UNTEN = 522  # darunter steht die Beschriftung
STUFEN = ("Ei", "Schluepfling", "Jung", "Ausgewachsen", "Praechtig", "Uralt")
# Wo in der Vorlage die nächste Stufe beginnt.
GRENZEN = {
    "drachen": ("Drache", (20, 180, 380, 565, 782, 1034, 1344)),
    "vogel": ("Vogel", (20, 180, 390, 580, 800, 1000, 1344)),
    "katzen": ("Katze", (10, 180, 390, 570, 785, 1028, 1344)),
}
# Blasser ist der Saum um die Figuren, kein Teil von ihnen.
SCHWELLE = 40

ZIEL.mkdir(exist_ok=True)
for vorlage, (tier, grenzen) in GRENZEN.items():
    bild = np.array(
        Image.open(WURZEL / f"docs/vorlagen/{vorlage}stufen.png").convert("RGBA")
    )[:UNTEN]
    bild[bild[..., 3] < SCHWELLE] = 0
    # Nach zusammenhängenden Flächen, nicht nach Spalten: Schweif und Flügel
    # zweier Stufen stehen übereinander. Die Mitte entscheidet.
    flaechen, anzahl = ndimage.label(bild[..., 3] > 0, np.ones((3, 3)))
    mitten = [
        (teil[1].start + teil[1].stop) / 2
        for teil in ndimage.find_objects(flaechen)
    ]
    for nr, stufe in enumerate(STUFEN):
        dazu = [
            i + 1
            for i, x in enumerate(mitten)
            if grenzen[nr] <= x < grenzen[nr + 1]
        ]
        teil = bild.copy()
        teil[~np.isin(flaechen, dazu)] = 0
        aus = Image.fromarray(teil)
        aus = aus.crop(aus.getchannel("A").getbbox())
        aus.save(ZIEL / f"{tier}_{stufe}.png", optimize=True)
        print(tier, stufe, aus.size)
