"""Teilt die Vorlage des Seltenheitsrahmens in zwei Ebenen.

docs/vorlagen/rahmen/seltenheit_rahmen.png (64 x 76, deckungsgleich mit dem
Holzrahmen) wird zu:

- assets/UI/Seltenheit_Rahmen_Grau.png: alle Grautöne, aufgehellt, sodass
  190 volle Farbe ist — die App färbt sie in der Seltenheit (modulate).
- assets/UI/Seltenheit_Rahmen_Fest.png: alles Farbige und reines Weiß,
  bleibt, wie es ist.

    py tool/seltenheit_rahmen.py
"""
from PIL import Image

QUELLE = "docs/vorlagen/rahmen/seltenheit_rahmen.png"
VOLL = 190

im = Image.open(QUELLE).convert("RGBA")
grau = Image.new("RGBA", im.size, (0, 0, 0, 0))
fest = Image.new("RGBA", im.size, (0, 0, 0, 0))
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = im.getpixel((x, y))
        if a == 0:
            continue
        if r == g == b and r < 255:
            w = min(255, round(r * 255 / VOLL))
            grau.putpixel((x, y), (w, w, w, a))
        else:
            fest.putpixel((x, y), (r, g, b, a))
grau.save("assets/UI/Seltenheit_Rahmen_Grau.png")
fest.save("assets/UI/Seltenheit_Rahmen_Fest.png")
print("ok", im.size)
