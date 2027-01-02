"""Schneidet das Bücherregal der Theorie aus Frederiks Vorlagen.

    python tool/theorieregal.py

Aus ``docs/vorlagen/theorie/`` nach ``assets/Theorie/``:

* ``regal.jpg`` -> ``Regal.jpg`` und ``Wand.jpg``: die Rückwand, mit der
  die App über dem Regal weitermalt;
* ``buecher.jpg`` -> ``Buch_zu``, ``Buch_offen``, ``Kette``,
  ``Kette_gold`` und die goldenen Ränder ``*_Rand``;
* ``pult.jpg`` -> ``Pult``;
* ``schilder.jpg`` -> ``Schild_Holz`` und ``Schild_Messing``, in neun
  Stücken zu dehnen.

**Das Leder liegt je Buch in einem eigenen Bild** (``*_Leder``), grau: Die
App färbt es in der Farbe des Gebiets (ADR-0090).

``Zeichen/<id>.png`` sind die Zeichen der Knoten, aus der Schrift der
Material Icons (Apache 2.0) grob gerastert, weiß. Welche Id welches
Zeichen trägt, liest das Skript aus ``node_icon.dart``.
"""
import re
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFont
from scipy import ndimage

WURZEL = Path(__file__).resolve().parent.parent
VORLAGEN = WURZEL / "docs/vorlagen/theorie"
ZIEL = WURZEL / "assets/Theorie"

# So hell wird das Grau des Leders, bevor die App es einfärbt.
LEDER_HELL = 2.15


def freigestellt(name: str) -> np.ndarray:
    """Die Vorlage ohne ihren Grund aus Magenta."""
    a = np.array(Image.open(VORLAGEN / name).convert("RGB")).astype(int)
    grund = (a[..., 0] - a[..., 1] > 70) & (a[..., 2] - a[..., 1] > 70)
    maske = ndimage.binary_erosion(ndimage.binary_opening(~grund))
    return np.dstack([a, maske * 255])


def sichere(a: np.ndarray, name: str) -> None:
    a = a.copy()
    a[a[..., 3] == 0] = 0
    bild = Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA")
    bild.save(ZIEL / f"{name}.png", optimize=True)
    print(name, bild.size)


def trenne(a: np.ndarray, leder: np.ndarray, name: str) -> None:
    """Legt [leder] grau in ein eigenes Bild, der Rest bleibt farbig."""
    rest = a.copy()
    rest[leder, 3] = 0
    sichere(rest, name)
    grau = np.clip(a[..., :3].mean(2) * LEDER_HELL, 0, 255)
    sichere(np.dstack([grau, grau, grau, leder * 255]), f"{name}_Leder")


def graues_leder(a: np.ndarray, feld: tuple[int, int, int, int]) -> np.ndarray:
    """Das graue Leder im [feld] (links, oben, rechts, unten) des Buchs —
    sonst zählten auch die dunklen Kanten des Holzes mit."""
    rgb = a[..., :3]
    satt = rgb.max(2) - rgb.min(2)
    leder = (satt < 34) & (rgb.mean(2) < 125) & (a[..., 3] > 0)
    links, oben, rechts, unten = feld
    im_feld = np.zeros_like(leder)
    im_feld[oben:unten, links:rechts] = True
    return leder & im_feld


def rand(a: np.ndarray, name: str) -> None:
    """Der goldene Rand um das Buch, das gerade gewählt ist."""
    maske = a[..., 3] > 0
    ring = ndimage.binary_dilation(maske, iterations=5)
    aus = np.zeros((*maske.shape, 4), int)
    aus[ring] = (255, 226, 150, 255)
    sichere(aus, name)


# --- Regal ---------------------------------------------------------------
# Heller als die Vorlage, so hell wie der Laden (Frederik, 02.01.2027):
# die Mitten angehoben, Schwarz und Licht bleiben.
AUFHELLEN = 0.8
regal = Image.open(VORLAGEN / "regal.jpg").convert("RGB")
regal = regal.point([round(255 * (v / 255) ** AUFHELLEN) for v in range(256)] * 3)
# Die Kurve nimmt Farbe mit weg; so bleibt das Holz warm.
regal = ImageEnhance.Color(regal).enhance(1.28)
regal.save(ZIEL / "Regal.jpg", quality=92)
wand = regal.crop((80, 712, 676, 862))
kachel = Image.new("RGB", (wand.width, wand.height * 2))
kachel.paste(wand, (0, 0))
kachel.paste(wand.transpose(Image.FLIP_TOP_BOTTOM), (0, wand.height))
kachel.save(ZIEL / "Wand.jpg", quality=88)

# --- Bücher: nur die schräge Auflage, ohne den Fuß -------------------------
# Alle auf dieselbe Fläche, mit Luft für den goldenen Rand.
B, H, LUFT = 368, 254, 6
buecher = freigestellt("buecher.jpg")


def buch(x: int, breite: int) -> np.ndarray:
    aus = np.zeros((H + 2 * LUFT, B + 2 * LUFT, 4), int)
    links = LUFT + (B - breite) // 2
    aus[LUFT : LUFT + H, links : links + breite] = buecher[
        221 : 221 + H, x : x + breite
    ]
    return aus


zu, offen, kette = buch(71, 347), buch(488, 368), buch(926, 347)
trenne(zu, graues_leder(zu, (74, 0, 302, 208)), "Buch_zu")
rand(zu, "Buch_zu_Rand")

r, g, b = (offen[..., i] for i in range(3))
einband = (r - g > 45) & (g < 75) & (g - b < 22) & (offen[..., 3] > 0)
einband[232 + LUFT :] = False
offen_hell = offen.copy()
offen_hell[..., :3] = offen_hell[..., :3].max(2, keepdims=True)
rest = offen.copy()
rest[einband, 3] = 0
sichere(rest, "Buch_offen")
hell = np.clip(offen_hell[..., 0] * 1.7, 0, 255)
sichere(np.dstack([hell, hell, hell, einband * 255]), "Buch_offen_Leder")
rand(offen, "Buch_offen_Rand")

# Die Kette ist, was das dritte Buch vom ersten unterscheidet.
anders = np.abs(kette[..., :3] - zu[..., :3]).sum(2) > 55
satt = kette[..., :3].max(2) - kette[..., :3].min(2)
glieder = anders & (satt < 22) & (kette[..., 3] > 0)
feld = np.zeros_like(glieder)
feld[62 + LUFT : 182 + LUFT, 48 + 16 : 300 + 16] = True
glieder = ndimage.binary_closing(glieder & feld, iterations=2)
flaechen, anzahl = ndimage.label(glieder)
groessen = ndimage.sum(glieder, flaechen, range(1, anzahl + 1))
glieder = np.isin(flaechen, 1 + np.flatnonzero(groessen > 90))
glieder &= kette[..., 3] > 0
# Unten bleiben nur Schloss und Enden, nicht die Kratzer im Leder.
glieder[178:, 76:150] = False
glieder[172:, 216:276] = False
sichere(np.dstack([kette[..., :3], glieder * 255]), "Kette")
gold = kette[..., :3].mean(2, keepdims=True) * np.array([1.75, 1.25, 0.42])
sichere(np.dstack([gold, glieder * 255]), "Kette_gold")

# --- Pult ------------------------------------------------------------------
pult = freigestellt("pult.jpg")[144:920, 227:797]
# Gezeigt wird es rund 115 Punkte breit.
klein = np.array(
    Image.fromarray(pult.astype("uint8"), "RGBA").resize((400, 545), Image.BOX)
).astype(int)
klein[..., 3] = (klein[..., 3] > 127) * 255
trenne(klein, graues_leder(klein, (72, 0, 324, 234)), "Pult")

# --- Schilder ----------------------------------------------------------------
schilder = Image.fromarray(freigestellt("schilder.jpg").astype("uint8"), "RGBA")
for name, feld, hoehe in (
    ("Schild_Holz", (51, 58, 813, 380), 186),
    ("Schild_Messing", (175, 914, 689, 1055), 78),
):
    s = schilder.crop(feld)
    s = s.resize((round(s.width * hoehe / s.height), hoehe), Image.LANCZOS)
    s.save(ZIEL / f"{name}.png", optimize=True)
    print(name, s.size)

# --- Zeichen -----------------------------------------------------------------
RASTER, MAL = 36, 4
tabelle = dict(
    re.findall(
        r"'(\w+)': Icons\.(\w+)",
        (WURZEL / "lib/theory/widgets/node_icon.dart").read_text("utf8"),
    )
)
flutter = Path(shutil.which("flutter") or Path.home() / "flutter/bin/flutter")
flutter = flutter.resolve().parent.parent
icons = (flutter / "packages/flutter/lib/src/material/icons.dart").read_text("utf8")
schrift = ImageFont.truetype(
    str(
        flutter
        / "bin/cache/artifacts/material_fonts/materialicons-regular.otf"
    ),
    RASTER * 8,
)
for id_, name in tabelle.items():
    code = re.search(rf"IconData {name} = IconData\(\s*0x([0-9a-f]+)", icons)
    gross = Image.new("L", (RASTER * 8, RASTER * 8))
    ImageDraw.Draw(gross).text(
        (RASTER * 4, RASTER * 4),
        chr(int(code[1], 16)),
        font=schrift,
        fill=255,
        anchor="mm",
    )
    maske = gross.resize((RASTER, RASTER), Image.BOX).point(
        lambda v: 255 if v > 110 else 0
    )
    maske = maske.resize((RASTER * MAL, RASTER * MAL), Image.NEAREST)
    weiss = Image.new("RGBA", maske.size, (255, 255, 255, 0))
    weiss.putalpha(maske)
    weiss.save(ZIEL / f"Zeichen/{id_}.png", optimize=True)
print("Zeichen", len(tabelle))
