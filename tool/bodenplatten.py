"""Schneidet Frederiks acht Bodenplatten aus der Vorlage.

    python tool/bodenplatten.py

Liest ``docs/vorlagen/boden/bodenplatten.jpg`` (1408 x 704, vier mal zwei
Zellen) und schreibt je Platte ein Bild nach ``assets/Grube/``.

Die Vorlage liegt auf einem Raster von 2,75 Pixeln: 512 x 256 Bildpunkte,
jede Zelle 128, jede Platte 110 breit ab Bildpunkt 9. Je Bildpunkt gilt der
Median seiner Mitte, das nimmt das Rauschen des JPEG weg.

Gras und Moos bekommen dazu einen **Auslauf** (``*_Rand.png``):
durchsichtig, ringsum ``UEBERHANG`` Bildpunkte groesser. Darin setzt sich
nur das Gruen gespiegelt ueber die Kante fort und wird nach
aussen in Bueschen duenner. Ueber die Nachbarn gelegt, verschwindet die
gerade Kante.
"""
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/boden/bodenplatten.jpg"
ZIEL = WURZEL / "assets/Grube"

ZELLE = 128
RAND = 9
PLATTE = 110
FARBEN = 64

NAMEN = [
    ["Glatt", "Risse", "Moos", "Rune"],
    ["Pfuetze", "Gras", "Geroell", "Gitter"],
]

UEBERHANG = 30


def gruen(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (g > r + 3) & (g > b + 14)


# Was auslaeuft, und wie weit (in Bildpunkten).
AUSLAUF = {"Gras": (gruen, 28), "Moos": (gruen, 24)}


def rauschen(kante, korn, saat):
    """Weiches Rauschen zwischen 0 und 1, Flecken etwa ``korn`` gross."""
    wurf = np.random.default_rng(saat).random((kante // korn + 2,) * 2)
    klein = Image.fromarray((wurf * 255).astype(np.uint8))
    gross = klein.resize((klein.width * korn,) * 2, Image.Resampling.BICUBIC)
    return np.asarray(gross)[:kante, :kante] / 255


def auslauf(platte, maske, weite, saat):
    a = np.asarray(platte.convert("RGB")).astype(int)
    a = np.pad(a, ((UEBERHANG,) * 2, (UEBERHANG,) * 2, (0, 0)), "reflect")
    kante = a.shape[0]
    i = np.arange(kante)
    aussen = np.maximum(UEBERHANG - i, i - (kante - 1 - UEBERHANG)).clip(0)
    abstand = np.hypot(aussen[:, None], aussen[None, :])
    dichte = 0.65 * rauschen(kante, 9, saat) + 0.35 * rauschen(kante, 3, saat + 1)
    sichtbar = maske(a) & (abstand > 0) & (dichte > 0.22 + 0.6 * abstand / weite)
    alpha = np.where(sichtbar, 255, 0)
    farbe = np.where(sichtbar[..., None], a, 0)
    return Image.fromarray(np.dstack([farbe, alpha]).astype(np.uint8), "RGBA")


def auf_raster(bild):
    a = np.asarray(bild.convert("RGB"))
    weite = bild.width / (ZELLE * 4)
    hoch, breit = ZELLE * 2, ZELLE * 4
    aus = np.zeros((hoch, breit, 3), np.uint8)

    def mitte(i):
        von = int(i * weite + 0.6)
        return slice(von, max(von + 1, int((i + 1) * weite - 0.3)))

    for y in range(hoch):
        for x in range(breit):
            aus[y, x] = np.median(a[mitte(y), mitte(x)].reshape(-1, 3), axis=0)
    return Image.fromarray(aus)


def main():
    raster = auf_raster(Image.open(VORLAGE))
    for zeile, namen in enumerate(NAMEN):
        for spalte, name in enumerate(namen):
            x, y = spalte * ZELLE + RAND, zeile * ZELLE + RAND
            platte = raster.crop((x, y, x + PLATTE, y + PLATTE))
            platte = platte.quantize(FARBEN, dither=Image.Dither.NONE)
            platte.convert("RGB").save(ZIEL / f"Platte_{name}.png", optimize=True)
            if name in AUSLAUF:
                maske, weite = AUSLAUF[name]
                rand = auslauf(platte, maske, weite, saat=spalte + 10 * zeile)
                rand.save(ZIEL / f"Platte_{name}_Rand.png", optimize=True)


if __name__ == "__main__":
    main()
