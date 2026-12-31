"""Schneidet die Glaskugel hinter den Kreisen der Startseite aus.

    python tool/kreis_kugel.py

Liest ``docs/vorlagen/kreise/kugel.png`` (1024 x 1024) und schreibt
``assets/UI/Kreis_Kugel.png``. Die Vorlage liegt auf einem Raster von
8 Pixeln, die Kugel nimmt 102 x 102 Bildpunkte ein. Je Bildpunkt gilt die
Farbe seiner Mitte; der Rest um die Kugel wird durchsichtig. Abgelegt wird
hart auf das Vierfache vergroessert, damit sie am Handy scharf bleibt.

Damit das Zeichen **im** Glas liegt und nicht darauf, sind es zwei Bilder:
``Kreis_Kugel.png`` dahinter, innen etwas durchsichtig, und
``Kreis_Glanz.png`` davor, nur Licht: die Glanzstellen der Vorlage, dazu
eine gewoelbte Spiegelung oben und der tuerkise Schein unten.
"""
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/kreise/kugel.png"
ZIEL = WURZEL / "assets/UI"

RASTER = 8
RAND = 13
KUGEL = 102
VERGROESSERT = 4
INNEN = 0.85  # hier liegt der helle Innenring
DUENN = 0.5  # Deckung in der Mitte
STUFEN = 16
SCHEIN = (90, 255, 240)
HIMMEL = (190, 232, 255)

mitte = RASTER // 2
punkte = np.array(Image.open(VORLAGE).convert("RGBA"))[
    mitte::RASTER, mitte::RASTER
]
kugel = punkte[RAND : RAND + KUGEL, RAND : RAND + KUGEL].copy()
deckt = kugel[..., 3] > 127
kugel[~deckt] = 0
kugel[deckt, 3] = 255

y, x = (np.mgrid[:KUGEL, :KUGEL] + 0.5) / (KUGEL / 2) - 1
radius = np.hypot(x, y)
innen = deckt & (radius < INNEN)

# --- davor: nur Licht ---
farbe = np.full((KUGEL, KUGEL, 3), 255.0)
rgb = kugel[..., :3].astype(float)
# Glanzstellen der Vorlage: hell und fast ohne Farbe.
staerke = np.clip((rgb.min(axis=2) - 38) / 170, 0, 1) * innen
# Die Spiegelung: eine Linse oben, unten von einem flachen Bogen begrenzt.
linse = (radius < 0.79) & (np.hypot(x / 1.25, y + 0.95) < 0.86)
spiegel = np.where(linse, 0.30 - 0.24 * (y + 0.79) / 0.70, 0)
# Der Schein, den das Licht unten im Glas sammelt.
schein = np.clip((np.hypot(x, y + 0.28) - 0.72) / 0.4, 0, 1) * np.clip(y * 1.8, 0, 1) * 0.6
schein = schein * innen
farbe[spiegel > staerke] = HIMMEL
farbe[schein > np.maximum(staerke, spiegel)] = SCHEIN
deckung = np.maximum.reduce([staerke, spiegel, schein])
# In Stufen, wie gemalt, nicht wie gerechnet.
deckung = np.round(deckung * STUFEN) / STUFEN
glanz = np.dstack([farbe, deckung * 255]).round().astype(np.uint8)

# --- dahinter: in der Mitte am duennsten ---
dicke = np.clip(radius / INNEN, 0, 1) ** 2
kugel[innen, 3] = (255 * (DUENN + (1 - DUENN) * dicke))[innen].astype(np.uint8)

for name, bild in (("Kugel", kugel), ("Glanz", glanz)):
    Image.fromarray(bild).resize(
        (KUGEL * VERGROESSERT,) * 2, Image.Resampling.NEAREST
    ).save(ZIEL / f"Kreis_{name}.png", optimize=True)
