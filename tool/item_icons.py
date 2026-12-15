"""Zeichnet die Bilder von sieben der zwölf Stücke aus ADR-0077.

Das Vampirset (Fledermaushaube, Nachtmantel, Schattenstiefel, Blutsichel)
steht seit dem 04.11. in `tool/pixel/` (pxl), der Frostreif seit dem 05.11.

Die übrigen Stücke tragen Bilder aus dem Raven-Paket (`assets/RAVEN.md`),
das nur auf Frederiks Rechner liegt. Diese Stücke sind deshalb
**gezeichnet**, mit denselben Werkzeugen wie AktivesBretts Fähigkeiten
(`tool/faehigkeit_icons.py`): Raster 32 × 32, Kontur, Licht und Schatten,
hart vergrössert auf 256 × 256.

Dazu kommen:

* drei Bilder für die Figur (`assets/character/Charakter_<Name>.png`):
  Rüstungen und Helme nehmen den **Umriss** von Lederwams und Lederkappe
  und färben ihn neu ein — so sitzen sie genau, ohne Pillow. Die zwei
  Waffen sind auf dem 64er-Raster der Figur gezeichnet.

Wer ein Bild ändern will, ändert hier die Form und lässt das Skript
laufen; die PNG-Dateien sind Ergebnis, nicht Quelle.

    py tool/item_icons.py

Nur Standardbibliothek.
"""

import math
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(__file__))
import faehigkeit_icons as fi  # noqa: E402

from faehigkeit_icons import (  # noqa: E402
    BRAUN, GOLD, KONTUR, SILBER, STAHL, VIOLETT, VIOLETT_HELL, WEISS, Bild,
    dunkler, farbe, heller,
)

WURZEL = os.path.join(os.path.dirname(__file__), '..', 'assets')

BLUT = farbe('a8305f')
BLUT_HELL = farbe('d65c8f')
NACHT = farbe('2e2340')
NACHT_HELL = farbe('4f3d6e')
IRRLICHT = farbe('c6f2b4')
LEDER = farbe('9a6a3e')
LEDER_HELL = farbe('c48a52')
MOOS = farbe('7a8a4a')
ROST = farbe('b0703a')
SCHIEFER = farbe('6a6f8e')
HANF = farbe('c9b07a')
FEDER = farbe('e8dcc4')


def speichern(bild, pfad):
    """Schreibt [bild] nach [pfad], hart vergrössert auf 256 × 256."""
    raster = len(bild.px)
    faktor = fi.GROESSE // raster
    roh = bytearray()
    for y in range(fi.GROESSE):
        roh.append(0)
        for x in range(fi.GROESSE):
            c = bild.px[y // faktor][x // faktor]
            roh.extend(c if c is not None else (0, 0, 0, 0))
    with open(pfad, 'wb') as f:
        f.write(fi._png(fi.GROESSE, fi.GROESSE, bytes(roh)))
    return pfad


# --- Die Ladenbilder, 32 × 32 ---

def _stiefel(b, c):
    b.vieleck(((10, 4), (19, 4), (19, 22), (28, 24), (28, 29), (8, 29)), c)


def hasenlaeufer():
    b = Bild()
    _stiefel(b, LEDER_HELL)
    # Zwei Hasenohren, die über den Schaft ragen.
    for x in (12, 17):
        b.linie(x, 6, x - 1, 0, 3.2, HANF)
        b.linie(x, 5, x - 1, 1, 1.0, BLUT_HELL)
    b.linie(10, 6, 19, 6, 1.4, BRAUN)
    b.linie(8, 26, 28, 26, 1.2, BRAUN)
    return b.fertig()


# --- Die Figur, 64 × 64 ---


def _lies(pfad):
    """Ein PNG als 64 × 64 Pixel (jeder vierte), RGBA oder None."""
    with open(pfad, 'rb') as f:
        daten = f.read()
    pos, idat = 8, b''
    breite = hoehe = 0
    while pos < len(daten):
        laenge, = struct.unpack('>I', daten[pos:pos + 4])
        art = daten[pos + 4:pos + 8]
        inhalt = daten[pos + 8:pos + 8 + laenge]
        pos += 12 + laenge
        if art == b'IHDR':
            breite, hoehe, tiefe, typ = struct.unpack('>IIBB', inhalt[:10])
            assert tiefe == 8 and typ == 6, (pfad, tiefe, typ)
        elif art == b'IDAT':
            idat += inhalt
    roh = zlib.decompress(idat)
    zeile = breite * 4
    vorher = bytearray(zeile)
    pixel = []
    i = 0
    for _ in range(hoehe):
        filt = roh[i]
        i += 1
        z = bytearray(roh[i:i + zeile])
        i += zeile
        for x in range(zeile):
            a = z[x - 4] if x >= 4 else 0
            o = vorher[x]
            c = vorher[x - 4] if x >= 4 else 0
            if filt == 1:
                z[x] = (z[x] + a) & 255
            elif filt == 2:
                z[x] = (z[x] + o) & 255
            elif filt == 3:
                z[x] = (z[x] + (a + o) // 2) & 255
            elif filt == 4:
                p = a + o - c
                pa, pb, pc = abs(p - a), abs(p - o), abs(p - c)
                z[x] = (z[x] + (a if pa <= pb and pa <= pc
                                else (o if pb <= pc else c))) & 255
        pixel.append(z)
        vorher = z
    schritt = breite // 64
    return [[tuple(pixel[y * schritt][x * schritt * 4:x * schritt * 4 + 4])
             if pixel[y * schritt][x * schritt * 4 + 3] > 0 else None
             for x in range(64)] for y in range(64)]


def _umgefaerbt(vorlage, rampe, flicken=None):
    """Der Umriss von [vorlage], die Helligkeit auf [rampe] abgebildet —
    dunkel bis hell. [flicken] färbt einzelne Felder anders ein."""
    licht = [sum(c[:3]) for row in vorlage for c in row if c is not None]
    tief, hoch = min(licht), max(licht)
    bild = Bild()
    bild.px = [[None] * 64 for _ in range(64)]
    for y, row in enumerate(vorlage):
        for x, c in enumerate(row):
            if c is None:
                continue
            anteil = (sum(c[:3]) - tief) / max(1, hoch - tief)
            stufe = rampe[min(len(rampe) - 1, int(anteil * len(rampe)))]
            if flicken:
                stufe = flicken(x, y, stufe)
            bild.px[y][x] = stufe
    return bild


def _figur_ruestungen():
    vorlage = _lies(os.path.join(WURZEL, 'character',
                                 'Charakter_Lederwams.png'))
    def flicken(x, y, stufe):
        if stufe in (KONTUR,):
            return stufe
        feld = ((x // 6) + (y // 6)) % 4
        return (MOOS, ROST, SCHIEFER, HANF)[feld]

    flick = _umgefaerbt(vorlage, (KONTUR, BRAUN, HANF, HANF), flicken)
    return {'Flickenmantel': flick}


def _figur_helme():
    vorlage = _lies(os.path.join(WURZEL, 'character',
                                 'Charakter_Lederkappe.png'))
    falke = _umgefaerbt(vorlage, (KONTUR, BRAUN, LEDER, LEDER_HELL))
    for x, y in ((40, 4), (41, 3), (42, 2), (43, 1), (41, 4), (42, 3)):
        falke.px[y][x] = FEDER
    return {'Falkenhaube': falke}


LADEN = {
    # Langspeer, Flickenmantel, Falkenhaube, Seelenring, Echostein und
    # Irrlichtamulett sind KI-Vorlagen von AktivesBrett; dieses Skript darf
    # ihre Ladenbilder nicht mehr schreiben.
    'Schuhe/Hasenlaeufer': hasenlaeufer,
}

# Die Grundangriffe Speerstich und Sichelhieb sind seit dem 15.12.2026
# KI-Vorlagen von AktivesBrett und stehen nicht mehr hier.

if __name__ == '__main__':
    for name, zeichne in LADEN.items():
        pfad = os.path.join(WURZEL, *name.split('/')) + '.png'
        os.makedirs(os.path.dirname(pfad), exist_ok=True)
        print(speichern(zeichne(), pfad))
    # Der Langspeer auf der Figur kommt seit dem 30.11.2026 aus
    # tool/figur_posen.py (die Waffe in der Faust ihrer Pose).
    figur = {**_figur_ruestungen(), **_figur_helme()}
    for name, bild in figur.items():
        pfad = os.path.join(WURZEL, 'character', 'Charakter_' + name + '.png')
        print(speichern(bild, pfad))
