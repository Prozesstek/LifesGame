"""Legt jede Waffe aus ihrem Ladenbild in die Faust ihrer Pose.

Aufruf aus dem Projektordner (Python mit Pillow):

    python tool/figur_posen.py

**Drei Posen** (AktivesBrett, 30.11.2026), deckungsgleich mit
``Charakter.png``: ``Charakter_Schwert.png``, ``Charakter_Bogen.png`` und
``Charakter_Stab.png``. Welche Waffe welche Pose nimmt, steht in
``CharacterFigure.poseFor`` (Dart) und hier in ``WAFFEN``: Stäbe und der
Langspeer wie der Stab, Bögen wie der Bogen, alles andere wie das
Schwert.

Je Waffe entsteht ``assets/character/Charakter_<Name>.png``: das
Ladenbild, gedreht und verkleinert, sodass seine Achse dort liegt, wo in
AktivesBretts Vorlage die Waffe lag, und sein Griff in der Faust. Dazu je
Pose ``Charakter_<Pose>_Hand.png``: die Hände, die **über** Waffe und
Rüstung liegen — die Finger umschließen den Griff.

Die Achse eines Ladenbilds sind die zwei Bildpunkte, die am weitesten
auseinander liegen; ihr unteres Ende ist der Griff. Das sind
Platzhalter, bis es gezeichnete gibt.
"""

import math
from pathlib import Path

from PIL import Image

RAUM = 64
FAKTOR = 4
FIGUR = Path("assets/character")

# Je Pose: wo die Waffe liegt (unteres Ende, oberes Ende, im 64er-Raster),
# wo die Faust ist, und welche Flächen der Pose als Hände über allem
# liegen (links, oben, rechts, unten — rechts und unten ausschließlich).
# Gemessen an AktivesBretts drei Vorlagen.
POSEN = {
    "Schwert": {
        "unten": (19.6, 47.0), "oben": (2.6, 15.8), "faust": (16.2, 41.0),
        "haende": [(11, 37, 21, 44)],
    },
    "Bogen": {
        "unten": (32.2, 57.3), "oben": (12.1, 16.1), "faust": (16.2, 40.3),
        "haende": [(11, 37, 21, 44), (32, 30, 41, 38)],
    },
    "Stab": {
        "unten": (18.6, 62.4), "oben": (12.1, 8.6), "faust": (16.2, 40.3),
        "haende": [(11, 37, 21, 44), (32, 30, 41, 38)],
    },
}

# Ladenbild (unter assets/Waffen/) → Name der Datei auf der Figur, Pose.
WAFFEN = {
    "Boegen/Kurzbogen": ("Kurzbogen", "Bogen"),
    "Boegen/Wurzelbogen": ("Langbogen", "Bogen"),
    "Schwerter/Uebungsklinge": ("Uebungsklinge", "Schwert"),
    "Schwerter/GeschliffeneKlinge": ("GeschliffeneKlinge", "Schwert"),
    "Schwerter/Zweihaender": ("Zweihaender", "Schwert"),
    "Schwerter/Sonnenklinge": ("Sonnenklinge", "Schwert"),
    "Kolben/Streitkolben": ("Streitkolben", "Schwert"),
    "Sicheln/Blutsichel": ("Blutsichel", "Schwert"),
    "Speere/Langspeer": ("Langspeer", "Stab"),
    "Staebe/Kriegsstab": ("Kriegsstab", "Stab"),
    "Staebe/Eichenstab": ("Eichenstab", "Stab"),
    "Staebe/Wanderstab": ("Wanderstab", "Stab"),
    "Staebe/Runenstab": ("Runenstab", "Stab"),
    "Staebe/Sternenstab": ("Sternenstab", "Stab"),
}


def achse(bild):
    """Die zwei Bildpunkte, die am weitesten auseinander liegen; das
    untere zuerst."""
    punkte = [(x, y) for y in range(bild.height) for x in range(bild.width)
              if bild.getpixel((x, y))[3] > 0]
    # Nur der Rand zählt — das spart die Paare im Innern.
    rand = set()
    for y in {p[1] for p in punkte}:
        reihe = [p for p in punkte if p[1] == y]
        rand.add(min(reihe))
        rand.add(max(reihe))
    rand = list(rand)
    a, b = max(((p, q) for i, p in enumerate(rand) for q in rand[i + 1:]),
               key=lambda pq: (pq[0][0] - pq[1][0]) ** 2
               + (pq[0][1] - pq[1][1]) ** 2)
    return (a, b) if a[1] >= b[1] else (b, a)


def farben(bild):
    return sorted({p[:3] for p in bild.get_flattened_data() if p[3] > 0})


def naechste(c, palette):
    return min(palette, key=lambda p: sum((p[i] - c[i]) ** 2 for i in range(3)))


def lege_in_faust(laden: Image.Image, pose: dict) -> Image.Image:
    klein = laden.resize((RAUM, RAUM), Image.NEAREST)
    palette = farben(klein)
    unten, oben = achse(klein)
    sx, sy = oben[0] - unten[0], oben[1] - unten[1]
    tx = pose["oben"][0] - pose["unten"][0]
    ty = pose["oben"][1] - pose["unten"][1]
    drehung = math.atan2(ty, tx) - math.atan2(sy, sx)  # im Uhrzeigersinn
    massstab = math.hypot(tx, ty) / math.hypot(sx, sy)
    t = math.hypot(pose["faust"][0] - pose["unten"][0],
                   pose["faust"][1] - pose["unten"][1]) / math.hypot(tx, ty)
    griff = (unten[0] + t * sx + 0.5, unten[1] + t * sy + 0.5)

    # Jeder Bildpunkt der Figur fragt, welcher Punkt des Ladenbilds auf ihn
    # fällt — rückwärts gerechnet, so bleibt nichts löchrig. Je Punkt die
    # häufigste Farbe von vier Proben, damit dünne Linien nicht wegfallen.
    cos, sin = math.cos(-drehung), math.sin(-drehung)
    aus = Image.new("RGBA", (RAUM, RAUM))
    fx, fy = pose["faust"]
    for y in range(RAUM):
        for x in range(RAUM):
            treffer = {}
            for ox, oy in ((0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)):
                dx, dy = (x + ox - fx) / massstab, (y + oy - fy) / massstab
                qx = griff[0] + cos * dx - sin * dy
                qy = griff[1] + sin * dx + cos * dy
                if 0 <= qx < RAUM and 0 <= qy < RAUM:
                    c = klein.getpixel((int(qx), int(qy)))
                    if c[3] > 0:
                        treffer[c[:3]] = treffer.get(c[:3], 0) + 1
            if sum(treffer.values()) >= 2:
                c = max(treffer, key=treffer.get)
                aus.putpixel((x, y), naechste(c, palette) + (255,))
    return aus


def haende(pose_bild: Image.Image, flaechen) -> Image.Image:
    klein = pose_bild.resize((RAUM, RAUM), Image.NEAREST)
    aus = Image.new("RGBA", (RAUM, RAUM))
    for l, o, r, u in flaechen:
        for y in range(o, u):
            for x in range(l, r):
                c = klein.getpixel((x, y))
                if c[3] > 0:
                    aus.putpixel((x, y), c)
    return aus


def ablegen(bild: Image.Image, name: str) -> None:
    ziel = FIGUR / f"Charakter_{name}.png"
    bild.resize((RAUM * FAKTOR, RAUM * FAKTOR), Image.NEAREST).save(ziel)
    print(ziel)


def main() -> None:
    for name, pose in POSEN.items():
        pose_bild = Image.open(FIGUR / f"Charakter_{name}.webp").convert("RGBA")
        ablegen(haende(pose_bild, pose["haende"]), f"{name}_Hand")
    for pfad, (name, pose) in WAFFEN.items():
        laden = Image.open(Path(f"assets/Waffen/{pfad}.webp")).convert("RGBA")
        ablegen(lege_in_faust(laden, POSEN[pose]), name)


if __name__ == "__main__":
    main()
