# Itemlevel und mehr Beute

> **Gebaut am 23.12.2026** ([ADR-0109](../decisions/0109-itemlevel.md)),
> ohne den Teil „Mehr Beute je Lauf“ — den hat Frederik abgelehnt.
> Tagesdungeon und „In Form“ (Offen 1 und 2): ja. Frederik: Items sollen
> „öfter gefunden werden können und besser mit dem Level werden. Eben wie
> bei Diablo und Path of Exile“.

## Entschieden (Frederik, 23.12.2026)

- **Geschaffte Etagen lassen sich nicht wiederholen**, und es gibt keine
  Beuteläufe. Der Dungeon bleibt, wie er ist, dazu der Tagesdungeon.
- **Ein Item hat nie ein höheres Level als der Charakter.**
- **Auch die Items im Laden steigen mit dem Level.**

## Wie es heute ist

- Werte würfeln auf jeder Etage 85 bis 115 % des Katalogwerts.
- Mit der Etage steigt nur die Seltenheit, in drei Stufen (1, 10, 20);
  ab 20 ändert sich nichts mehr. Das gilt auch im Laden.
- Je Sieg fallen rund 5 bis 7 Stücke. Was am Ende liegt, ist weg; der Bot
  holt etwa die Hälfte.

## Vorschlag

**Itemlevel** = die kleinere Zahl aus Etage und Charakterlevel, im Laden
aus tiefster geschaffter Etage und Charakterlevel, mindestens 1. Jedes
Level über 1 hebt Angriffsschaden, Fähigkeitsstärke, Leben und Abwehr um
**3 % des Katalogwerts**; der Wurf (85 bis 115 %) kommt darauf. Mana,
Manaregeneration und Abklingzeit bleiben, sonst bremst Mana nicht mehr.

Der Preis im Laden bleibt der des Katalogs. Vorhandene Stücke behalten
ihre Werte.

**Mehr Beute je Lauf**, weil es keine Wiederholung gibt:

- Nach einem Sieg gehört einem alles, was noch am Boden liegt (ändert
  ADR-0083).
- Etwa anderthalbmal so viele Stücke fallen (`itemDropChance` 0,13 → 0,20).
- Die Seltenheit steigt ab Etage 20 weiter statt stehenzubleiben.

## Gemessen

Bot, Funkenstoß, Steinhaut und Blütentau, 24 Läufe je Feld, Horde an.
Alle Stücke tragen das volle Itemlevel, ohne Tagesform und nur ein Ring.
Siegquote je Etage:

| Held | Etage | heute | +2 % | +3 % | +5 % |
|---|---|---|---|---|---|
| Level 17, Ungewöhnliches | 16 | 38 % | 96 % | 96 % | 100 % |
| Level 29, bestes Gear | 30 | 42 % | 96 % | 100 % | 100 % |
| | 32 | 0 % | 38 % | 58 % | 96 % |
| | 34 | 0 % | 0 % | 0 % | 25 % |
| Level 50, bestes Gear | 40 | 0 % | 17 % | 67 % | 100 % |
| | 44 | 0 % | 0 % | 0 % | 4 % |

3 % verschieben die Wand um rund zwei bis vier Etagen. Das ist spürbar und
macht die Tiefe nicht geschenkt; **die Gegner müssten nicht nachgestellt
werden**. Nicht gemessen: zwei Ringe, Tagesform, die höhere Fundrate.

## Offen

1. Wirft der Tagesdungeon bei einem Sieg ein Stück? Heute zahlt er nur Ruhm
   (ADR-0072).
2. Findet, wer „In Form“ ist, Selteneres?
3. Zufällige Eigenschaften (Lebensraub, Krit, Mana je Kill) je nach
   Seltenheit: ein eigener, größerer Block danach.

## Beim Bauen zu beachten

- „Alles Schlechtere verkaufen“ und der Pfeil vergleichen erst die
  Seltenheit, dann die Werte (`Loadout.vergleiche`). Mit Itemlevel kann ein
  gewöhnliches Stück ein seltenes schlagen, die Regel muss neu.
- Die „Qualität“ (`GearCopy.quality`) rechnet gegen den Katalogwert und
  zeigte sonst 180 %. Das Exemplar braucht sein Level im Spielstand.
- Mehr Funde sind mehr Verkaufsgold: `runway_sim` zählt heute nur ein Stück
  je Etage und muss erst nachgezogen werden.
