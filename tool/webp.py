"""Macht aus jedem PNG und JPG unter ``assets/`` ein WebP.

    python tool/webp.py

Die App kennt nur WebP (``test/webp_test.dart``): Es ist gut halb so groß.
Die übrigen Werkzeuge schreiben weiter PNG; **danach läuft dieses hier**.

* PNG wird **verlustfrei** umgewandelt und danach Bildpunkt für Bildpunkt
  verglichen. Erst wenn alles stimmt, verschwindet das PNG.
* JPG wird mit Qualität 90 umgewandelt (verlustfrei wäre größer als das JPG).

Braucht Pillow und numpy.
"""

import os
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

ASSETS = Path(__file__).resolve().parent.parent / "assets"


def sichtbar(bild: Image.Image) -> np.ndarray:
    """Farbe mal Deckkraft: Was ganz durchsichtig ist, hat keine Farbe."""
    a = np.asarray(bild.convert("RGBA")).copy()
    a[a[..., 3] == 0] = 0
    return a


def umwandeln(pfad: Path) -> tuple[int, int]:
    ziel = pfad.with_suffix(".webp")
    halb = pfad.with_suffix(".webp.neu")
    bild = Image.open(pfad)
    if pfad.suffix.lower() == ".png":
        bild = bild.convert("RGBA")
        bild.save(halb, "WEBP", lossless=True, quality=100, method=6)
        if not np.array_equal(sichtbar(bild), sichtbar(Image.open(halb))):
            halb.unlink()
            raise ValueError(f"{pfad}: nicht gleich, PNG bleibt liegen")
    else:
        bild.convert("RGB").save(halb, "WEBP", quality=90, method=6)
    vorher, nachher = pfad.stat().st_size, halb.stat().st_size
    os.replace(halb, ziel)
    pfad.unlink()
    return vorher, nachher


def main() -> None:
    bilder = [
        p
        for p in sorted(ASSETS.rglob("*"))
        if p.suffix.lower() in (".png", ".jpg", ".jpeg")
    ]
    with ThreadPoolExecutor(max(2, (os.cpu_count() or 4) // 2)) as pool:
        groessen = list(pool.map(umwandeln, bilder))
    vorher = sum(g[0] for g in groessen) / 1e6
    nachher = sum(g[1] for g in groessen) / 1e6
    print(f"{len(bilder)} Bilder: {vorher:.2f} -> {nachher:.2f} MB")


if __name__ == "__main__":
    sys.exit(main())
