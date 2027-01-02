# ADR-0112: Die Theorie ist ein Bücherregal

**Datum:** 02.01.2027
**Status:** Aktiv
**Entschieden von:** Frederik

## Kontext

Der Baum bestand aus Kreisen und Linien vor der Bibliothek (ADR-0026,
ADR-0097). Frederik brachte einen Entwurf: jeder Knoten ein Buch im Regal,
das aktuelle auf einem Pult, leuchtende Wurzeln dazwischen. Die Bilder dazu
hat Frederik erzeugt, eine Vorschau ist abgenommen.

## Entscheidung

Jedes Gebiet ist ein Regal (`RegalLayout`, `TreeView`). Die Struktur bleibt:
ein Knoten unten, eine Ebene darüber. **Jeder Zustand hat ein Bild**
(`TheorieBuch`):

| Zustand | Buch |
|---|---|
| gelesen | geschlossen, farbig, mit Siegel — gold, wenn alles darunter gelesen ist |
| offen | aufgeschlagen |
| für einen Punkt zu haben | goldene Kette |
| zu teuer, unerreichbar | graue Kette |
| Inhalt folgt | staubig, ohne Zeichen |

Dazu ändert sich die Bedienung:

- **Der Knopf steht in einer Leiste unten**, nicht mehr über dem Startknoten.
  Dort stehen jetzt Bücher.
- **Ein Buch ohne Kinder bleibt beim Antippen im Regal** und wird nur gewählt.
  Ein Thema kommt wie bisher aufs Pult.
- **Ein Vorschlag hängt als Schild im Bogen**, „+2“ daneben zeigt alle
  (ADR-0091 zeigte bis zu drei untereinander).
- Lange Titel haben fürs Schild einen kurzen Namen (`TheoryNode.kurz`); in der
  Leiste und im Buch steht der ganze.

**Der Raum ist aus Holz, nicht aus Stein** (Frederik, nach dem ersten
Ansehen: „das Blau aus der Bibliothek rausmachen“): Karten, Blätter, Knöpfe
und leise Schrift in der Theorie sind warm (`HolzRaum`), das Regal ist so hell
wie der Laden. Wie dort gilt ADR-0110 hier nicht. Blau bleibt nur, was die
Farbe von Geist trägt.

## Begründung

Gelesen wird schon in einem Buch; im Regal sieht man, woher es kommt. Eine
Kette verspricht, dass man etwas öffnen kann, deshalb trägt Angekündigtes
keine. Das Leder liegt in einem eigenen Bild und wird gefärbt, damit die
Farben der Gebiete an einer Stelle bleiben (ADR-0090).

## Verworfene Alternativen

| Alternative | Warum verworfen |
|---|---|
| Ein Bild je Buch und Gebiet | zwanzig Bilder, und eine neue Farbe hieße neu malen |
| Fertiges auch aufgeschlagen, wie im Entwurf | dann sähe Gelesenes aus wie Offenes |
| Wurzeln quer über die Bücher | verdecken Namen; sie laufen durch die Lücken |

## Konsequenzen

- **Ein Thema fasst höchstens sieben Bücher.** `regal_layout_test.dart` fällt
  um, wenn eines mehr bekommt; dann braucht das Regal ein viertes Brett.
- Auf kleinen Handys (360 × 640) rollt das Regal, und das oberste Brett samt
  „Weiterlesen“ steht erst nach dem Rollen im Bild.
- Die gestrichelte Linie zu einem Knoten mit zwei Eltern gibt es nicht mehr.
- Ein neues Knotenzeichen braucht einen Lauf von `tool/theorieregal.py`.
- Der Einstieg vor der ersten Seite bleibt in der Bibliothek.
