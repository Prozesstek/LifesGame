"""Legt den Hintergrund der Startseite auf sein Raster.

    python tool/startseite_hintergrund.py

Liest ``docs/vorlagen/startseite_nacht.jpeg`` (756 x 1344, Raster von
2 Pixeln) und schreibt ``assets/UI/Startseite_Nacht.png`` mit 378 x 672
Bildpunkten. Die App vergroessert hart, so bleibt jeder Bildpunkt scharf.
"""
from pathlib import Path

from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/startseite_nacht.jpeg"
ZIEL = WURZEL / "assets/UI/Startseite_Nacht.png"
RASTER = 2

bild = Image.open(VORLAGE).convert("RGB")
bild.resize(
    (bild.width // RASTER, bild.height // RASTER), Image.Resampling.BOX
).save(ZIEL, optimize=True)
