"""Schneidet Frederiks acht Mauerstuecke aus der Vorlage.

    python tool/wandstuecke.py

Liest ``docs/vorlagen/boden/waende.jpg`` (1344 x 756, vier mal zwei Zellen)
und schreibt nach ``assets/Grube/``:

* ``Wand_<Name>.png`` - je Mauerstueck ein Bild, freigestellt. Die Mauer ist
  102 x 94 Bildpunkte, ringsum oben 12 und unten 12 Luft: Gras waechst
  darueber hinaus, Schutt faellt davor.
* ``Wand_Krone.png`` - die Mauer von oben, aus der Deckschicht des glatten
  Stuecks gelegt und abgedunkelt, 102 x 102, waagerecht und senkrecht nahtlos.
* ``Wand_Fackel.png`` - nur die Fackel: was sich vom glatten Stueck
  unterscheidet, ohne den gemalten Schein.

Die Vorlage liegt auf einem Raster von 2,625 Pixeln (512 x 288). Je
Bildpunkt gilt der Median seiner Mitte, wie in ``bodenplatten.py``.
"""
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
VORLAGE = WURZEL / "docs/vorlagen/boden/waende.jpg"
ZIEL = WURZEL / "assets/Grube"

BREIT, HOCH = 512, 288
B, H, LUFT = 102, 94, 12
FARBEN = 64

LINKS = [13, 141, 269, 396]
OBEN = [30, 164]
NAMEN = [["Glatt", "Risse", "Moos", "Runen"], ["Nass", "Bewuchs", "Schutt", "Fackel"]]


def auf_raster(bild):
    a = np.asarray(bild.convert("RGB"))
    weite = bild.width / BREIT
    aus = np.zeros((HOCH, BREIT, 3), np.uint8)

    def mitte(i):
        von = int(i * weite + 0.6)
        return slice(von, max(von + 1, int((i + 1) * weite - 0.3)))

    for y in range(HOCH):
        for x in range(BREIT):
            aus[y, x] = np.median(a[mitte(y), mitte(x)].reshape(-1, 3), axis=0)
    return aus


def freigestellt(a, x, y, wenige_farben=True):
    """Der Ausschnitt samt Luft; der Grund der Vorlage wird durchsichtig.

    Nur was mit dem Rand zusammenhaengt - sonst bekaemen dunkle Fugen
    Loecher.
    """
    stueck = a[y - LUFT : y + H + LUFT, x : x + B].astype(int)
    grund = np.median(a[:12].reshape(-1, 3), axis=0)
    nah = np.abs(stueck - grund).sum(2) < 34
    aussen = np.zeros_like(nah)
    # Vom oberen und unteren Rand aus: Links und rechts stoesst die Mauer an
    # die naechste, dort ist jede dunkle Stelle eine Fuge.
    offen = [(y, x) for y in (0, nah.shape[0] - 1) for x in range(B)]
    while offen:
        y, x = offen.pop()
        if not (0 <= y < nah.shape[0] and 0 <= x < B):
            continue
        if aussen[y, x] or not nah[y, x]:
            continue
        aussen[y, x] = True
        offen += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
    farben = Image.fromarray(stueck.astype(np.uint8))
    if wenige_farben:
        farben = farben.quantize(FARBEN, dither=Image.Dither.NONE).convert("RGB")
    alpha = np.where(aussen, 0, 255)
    farbe = np.where(aussen[..., None], 0, np.asarray(farben))
    return np.dstack([farbe, alpha]).astype(np.uint8)


def krone(glatt):
    """Reihen aus der Oberseite der Deckschicht, jede versetzt."""
    reihe = glatt[LUFT + 1 : LUFT + 18, :, :3].astype(float)
    reihe[-2:] = reihe[-2:] * 0.45
    versatz = [0, 37, 71, 20, 55, 88]
    a = np.concatenate([np.roll(reihe, v, axis=1) for v in versatz])
    a = a * np.array([0.40, 0.42, 0.50])
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def fackel(stueck, glatt):
    f, g = stueck[..., :3].astype(int), glatt[..., :3].astype(int)
    r, b, summe = f[..., 0], f[..., 2], f.sum(2)
    anders = np.abs(f - g).sum(2) > 60
    feuer = (r > 205) & (r > b + 60)
    # Holz und Eisen sind dunkler als der Stein dahinter.
    halter = anders & (summe < g.sum(2) - 25)
    maske = np.zeros(anders.shape, bool)
    # Nur die Mitte, dort haengt sie; darum herum ist es Lichtschein.
    fenster = (slice(LUFT + 18, LUFT + 76), slice(42, 60))
    maske[fenster] = (feuer | halter)[fenster]
    # Der Umriss je Zeile, ohne Loecher. Wo sie vor einer Fuge haengt, ist
    # beides dunkel und die Zeile zu schmal: Dort gilt die Nachbarzeile.
    grenzen = {}
    for y, zeile in enumerate(maske):
        x = np.where(zeile)[0]
        if len(x) >= 4:
            grenzen[y] = (x.min(), min(x.max(), 57))
    unten = max(y for y in grenzen if y < LUFT + 67)
    oben = min(grenzen)
    maske[:] = False
    for y in range(oben, unten + 1):
        nahe = [grenzen[n] for n in range(y - 3, y + 1) if n in grenzen]
        von, bis = grenzen.get(y, nahe[-1])
        if bis - von < 6 and y < oben + 30 and y > oben + 8:
            von, bis = nahe[0]
        maske[y, von : bis + 1] = True
    y, x = np.where(maske)
    aus = np.dstack([f, np.where(maske, 255, 0)]).astype(np.uint8)
    return Image.fromarray(aus[y.min() : y.max() + 1, x.min() : x.max() + 1])


def main():
    a = auf_raster(Image.open(VORLAGE))
    stuecke = {}
    for zeile, namen in enumerate(NAMEN):
        for spalte, name in enumerate(namen):
            stuecke[name] = freigestellt(
                a, LINKS[spalte], OBEN[zeile], wenige_farben=name != "Fackel"
            )
    for name, stueck in stuecke.items():
        if name == "Fackel":
            continue
        Image.fromarray(stueck).save(ZIEL / f"Wand_{name}.png", optimize=True)
    krone(stuecke["Glatt"]).save(ZIEL / "Wand_Krone.png", optimize=True)
    fackel(stuecke["Fackel"], stuecke["Glatt"]).save(
        ZIEL / "Wand_Fackel.png", optimize=True
    )


if __name__ == "__main__":
    main()
