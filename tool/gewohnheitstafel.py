"""Macht aus Frederiks vier Gewohnheitstafeln eine faerbbare.

    python tool/gewohnheitstafel.py

Liest ``docs/vorlagen/gewohnheitstafeln.png`` (vier Tafeln in Tuerkis,
Violett, Pink und Gruen, auf einem Raster von 4,2 Pixeln) und schreibt nach
``assets/UI/``:

* ``Gewohnheit_Tafel.png``: Rahmen und Grund ohne Farbe. Die vier Tafeln
  gleichen sich bis auf ihr Licht, je Kanal der kleinste Wert ist also
  die Tafel ohne Licht.
* ``Gewohnheit_Licht.png``: nur Leiste und Schein links, weiss mit Deckung.
  Die App faerbt sie in der Farbe des Gebiets.

Den Kreis malt die App selbst, er ist herausgerechnet.
"""
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/gewohnheitstafeln.png"
ZIEL = WURZEL / "assets/UI"

RASTER = 4.2
LINKS = 105
OBEN_UNTEN = [(25, 174), (201, 364), (391, 555), (582, 731)]
BREITE, HAELFTE = 270, 17
LICHT = 32  # so viele Spalten traegt das Licht
KREIS = (slice(8, 26), 12, 29)
LEISTE = (slice(13, 21), 3)
MITTE = slice(10, 24)

bild = np.array(Image.open(VORLAGE).convert("RGBA")).astype(float)
xs = (LINKS + (np.arange(BREITE) + 0.5) * RASTER).astype(int)
versatz = (np.arange(HAELFTE) + 0.5) * RASTER


def tafel(oben, unten):
    ys = np.concatenate([oben + versatz, (unten - versatz)[::-1]])
    # Die Mitte gleichmaessig: Die Tafeln sind verschieden hoch.
    ys[MITTE] = np.linspace(ys[MITTE.start], ys[MITTE.stop - 1], MITTE.stop - MITTE.start)
    ys = ys.astype(int)
    t = bild[np.ix_(ys, xs)]
    zeilen, a, b = KREIS
    anteil = np.linspace(0, 1, b - a + 1)[None, :, None]
    t[zeilen, a : b + 1] = (
        t[zeilen, a][:, None] * (1 - anteil) + t[zeilen, b][:, None] * anteil
    )
    return t


tafeln = np.stack([tafel(*z) for z in OBEN_UNTEN])
grund = tafeln[1].copy()
grund[:, :LICHT, :3] = tafeln[:, :, :LICHT, :3].min(axis=0)
# Auch das Dunkelste der vier Leisten ist noch blau: dort steht der Rand
# von rechts.
grund[8:26, :7] = grund[8:26, ::-1][:, :7]
deckt = tafeln[1][..., 3] > 127
grund[..., 3] = np.where(deckt, 255, 0)
grund[~deckt] = 0

# Weich in der Breite, sonst zieht das Dehnen senkrechte Streifen.
innen = grund[MITTE, 9:-9, :3]
rand = np.pad(innen, ((0, 0), (12, 12), (0, 0)), "edge")
grund[MITTE, 9:-9, :3] = np.stack(
    [rand[:, k : k + 25].mean(axis=1) for k in range(innen.shape[1])], axis=1
)

schein = (tafeln[0][..., :3] - grund[..., :3]).max(axis=2)
schein /= np.median(schein[LEISTE])
schein[MITTE, 7:] = schein[MITTE, 7:].mean(axis=0)
# Der Schein geht im Verkleinern unter: etwas kraeftiger, und die Leiste
# wie in der Vorlage zwei Bildpunkte breit.
schein[:, 5:] *= 1.5
schein[9:25, 3:5] = 1
schein[:, LICHT:] = 0
schein[~deckt] = 0
schein = np.where(schein < 0.05, 0, np.clip(schein, 0, 1))
licht = np.full(grund.shape, 255.0)
licht[..., 3] = schein * 255

for name, werte in (("Tafel", grund), ("Licht", licht)):
    Image.fromarray(werte.round().astype(np.uint8)).save(
        ZIEL / f"Gewohnheit_{name}.png", optimize=True
    )
