"""Macht aus Rahmen 1 der Vorlage die Tafel der vier Gebiete.

    python tool/gebietstafel.py

Liest ``docs/vorlagen/rahmen/acht_rahmen.jpg`` (oben links: Metallecken mit
Runen und eine leuchtende Linie) und schreibt zwei Bilder:

* ``assets/UI/Gebiet_Tafel.png`` -- das Metall, ohne Farbe, innen offen;
* ``assets/UI/Gebiet_Licht.png`` -- Runen und Linie, weiß; die App färbt
  sie in der Farbe des Gebiets.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/rahmen/acht_rahmen.jpg"
ZIEL = WURZEL / "assets/UI"

AUSSCHNITT = (37, 122, 299, 303)
LICHT = 1.7  # die Linie ist in der Vorlage blass
ECKE = 50  # so weit reichen die Runen

bild = np.array(Image.open(VORLAGE).convert("RGB").crop(AUSSCHNITT)).astype(float)
hell = bild.max(2)

# Wie türkis ein Punkt ist: Grau bleibt dunkel, Runen und Linie leuchten.
farbig = bild[..., 1:].mean(2) - bild[..., 0]
linie = np.clip((farbig - 14) / 60 * LICHT, 0, 1)
# Die Runen brauchen eine harte Kante, sonst verlaufen sie klein zu Flecken:
# Es zählt, was heller ist als seine Umgebung.
umgebung = ndimage.gaussian_filter(farbig, 3)
runen = np.clip((farbig - np.maximum(umgebung * 1.05, 22)) / 16, 0, 1)
y, x = np.mgrid[: farbig.shape[0], : farbig.shape[1]]
am_eck = (np.minimum(x, farbig.shape[1] - 1 - x) < ECKE) & (
    np.minimum(y, farbig.shape[0] - 1 - y) < ECKE
)
licht = np.where(am_eck, runen, linie)
licht[ndimage.uniform_filter(licht, 3) < 0.06] = 0

# Der Grund: was von der Mitte aus glatt zusammenhängt.
mitte = bild[bild.shape[0] // 2, bild.shape[1] // 2]
nah = np.abs(bild - mitte).sum(2) < 26
flaechen, _ = ndimage.label(nah)
innen = flaechen == flaechen[bild.shape[0] // 2, bild.shape[1] // 2]
innen = ndimage.binary_fill_holes(innen)

# Unter dem Licht liegt Metall ohne Farbe.
grau = np.stack([hell * 0.84, hell * 0.88, hell], 2)
metall = np.where(farbig[..., None] > 10, np.minimum(grau, 58), bild)
deckt = np.where(innen, 0, 255)
Image.fromarray(np.dstack([metall, deckt]).astype("uint8")).save(
    ZIEL / "Gebiet_Tafel.png", optimize=True
)
weiss = np.full_like(metall, 255)
Image.fromarray(np.dstack([weiss, licht * 255]).astype("uint8")).save(
    ZIEL / "Gebiet_Licht.png", optimize=True
)
print(bild.shape, innen.mean())
