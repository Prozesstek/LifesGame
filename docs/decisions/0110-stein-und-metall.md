# ADR-0110: Dunkler Stein und Metall statt Holz und Pergament

**Datum:** 30.12.2026
**Status:** Aktiv
**Entschieden von:** Frederik (der Umbau); die sechs Einzelfragen unten sind
Claudes Vorschläge und nicht bestätigt. AktivesBrett hat nicht zugestimmt.

## Kontext

Die Oberfläche bestand aus hellen Pergamentkarten in gemalten Holzrahmen
([ADR-0099](0099-rahmen-auf-gehrung.md)) auf dunklem Leder. Die Spielbilder
wurden seit November dunkler: Höhle, Ruinen, Saal bei Nacht, neue Figuren.
Davor standen die beigen Karten als hellste Fläche des Bildschirms, und
Seltenheit, Magie und Gold gingen auf Beige unter. Frederik wollte eine neue
Palette und eine gemeinsame Designsprache und sah einen Entwurf mit sechs
Fragen. Am 30.12. sagte er: „lass das neue design umbauen“, auf einem eigenen
Branch, damit es sich zurücknehmen lässt.

## Entscheidung

Jede Fläche der App ist dunkler Stein mit abgeschrägten Ecken und einer
dünnen Kante. Licht sagt, was wichtig ist, nicht der Rahmen.

| Stufe | Was | Womit |
|---|---|---|
| ruhig | Karten, Listen | Haarlinie, keine Leuchtkraft |
| bedienbar | Knöpfe | blaues Metall, gedrückt ohne Schatten |
| wichtig | **ein** Knopf je Bildschirm, Belohnungen | goldene Kante |
| wertvoll | Ausrüstung, Fähigkeiten | Schein in der Farbe der Seltenheit |

Die sechs Fragen, umgesetzt nach dem Vorschlag:

1. Die Holzrahmen fallen weg.
2. Das Ladenbild bleibt warm; die Fächer sind dieselben Karten wie im Rucksack.
3. Titel hängen weiter als Schild an Ketten, jetzt dunkel.
4. Das Lesebuch bleibt Papier und ist der einzige helle Grund.
5. Leben ist rot.
6. Erfahrung ist ein helles Elfenbein-Gold, Gold bleibt Gold.

## Begründung

Auf dunklem Grund tragen Farben Bedeutung: Seltenheit, Gebiete, Leben und Mana
sind auf einen Blick zu unterscheiden. Eine Kante aus zwei Pixeln nimmt einer
Karte weniger Platz als zwölf Punkte Holz.

Die Namen `HolzKarte`, `HolzDialog`, `HolzBlatt` und `Holz` **bleiben**. Rund
hundert Stellen rufen sie, und solange sie bleiben, lässt sich der Umbau als
Ganzes zurücknehmen. Umbenannt wird, wenn das Design feststeht.

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Nur die Farben tauschen, Holzrahmen behalten | braunes Holz um blauen Stein sah nach zwei Spielen aus |
| Alles leuchten lassen | wenn jede Karte leuchtet, sagt Leuchten nichts mehr |
| Auch den Laden und das Buch dunkel | der Laden ist ein gemaltes Bild, und lange Texte lesen sich auf Papier besser |

## Konsequenzen

- Leichter: Eine neue Fläche nimmt `Flaeche.karte`, `Flaeche.knopf` oder
  `ItemMaler`; Farben stehen weiter nur in der `Palette`.
- Weg sind der gemalte Rahmen in vier Arten (ADR-0099), Planke und Seil, und
  der **Windstoß über „Heute“**: Zettel an Reißzwecken gibt es nicht mehr.
- Farben für das Buch sind eine eigene Spalte (`GebietFarbe.papier`). Wer eine
  Farbe von Stein auf Papier setzt, bekommt blasse Schrift.
- Die Namen im Code passen nicht mehr zum Bild (`Holz…`, `GebietFarbe.pergament`).
- Die Zeichen der App sind weiter Systemzeichen; eigene in Pixelart sind ein
  eigener Schritt.
